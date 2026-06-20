Character = {
	cache = {}
}

addEvent("onPlayerCharacterLogin", true)

function Character:save(player)
	local characterID = getElementData(player, "character:id")
	if not characterID then
		return false
	end

	local playerPosition = { getElementPosition(player) }
	local playerRotation = { getElementRotation(player) }
	local playerDimension, playerInterior = getElementDimension(player), getElementInterior(player)

	if isPedInVehicle(player) then
		playerPosition[3] = playerPosition[3] + 1
	end

	local position = toJSON({
		Position = playerPosition,
		Rotation = playerRotation,
		Dimension = playerDimension,
		Interior = playerInterior,
	})

	local health = getElementHealth(player)
	local skin = getElementModel(player)

	local money = getPlayerMoney(player)
	local bank = getElementData(player, "character:bank") or 0

	local hunger = getElementData(player, "character:hunger") or 0
	local thirst = getElementData(player, "character:thirst") or 0

	local employment = getElementData(player, "character:employment") or "Nenhum"

	local level = getElementData(player, "character:level") or 0
	local exp = getElementData(player, "character:xp") or 0

	-- local clothes = getElementData(player, "character:clothes")
	local accessories = getElementData(player, "character:accessories")

	local enteredAt = getElementData(player, "character:enteredAt") or getRealTime().timestamp
	local playedTime = getElementData(player, "character:playedTime") or 0
	playedTime = playedTime + (getRealTime().timestamp - enteredAt)

	dbExec(connection, "UPDATE characters SET position = ?, skin = ?, accessories = ?, health = ?, hunger = ?, thirst = ?, money = ?, bank = ?, employment = ?, level = ?, exp = ?, played_time = ? WHERE id = ?", position, skin, toJSON(accessories), health, hunger, thirst, money, bank, employment, level, exp, playedTime, characterID)

	outputServerLog("[" .. os.date("%x %X") .. "] Character '" .. tostring(characterID) .. "' saved.")
	return true
end

function Character:reply(player)
	local playerID = getElementData(player, "account:id")
	local query = dbPoll(dbQuery(connection, "SELECT * FROM characters WHERE account = ?", playerID), -1)

	triggerClientEvent(player, "onClientReceiveCharacters", resourceRoot, query)
	return true
end

function Character:login(player, characterID)
	local accountID = getElementData(player, "account:id")
	if not accountID then
		return false, "Conta não encontrada."
	end

	local query = dbPoll(dbQuery(connection, "SELECT * FROM characters WHERE id = ? AND account = ? LIMIT 1", characterID, accountID), -1)
	if #query == 0 then
		return false, "Personagem não encontrado."
	end

	local ban = getCharacterBanByID(characterID)
	if ban then
		return false, "Você está banido do servidor até " .. (ban.unban_time == 0 and "infinito" or os.date("%d/%m/%Y %H:%M:%S", ban.unban_time)) .. ".\nMotivo: " .. ban.reason
	end

	local result = query[1]

	local position
	if result.position then
		position = fromJSON(result.position)
	else
		position = HOMETOWNS[result.hometown].Hall
	end

	local x, y, z = unpack(position.Position)
	local rx, ry, rz = unpack(position.Rotation)

	local skin = tonumber(result.skin) or (result.sex == "male" and 1 or 12)
	setPlayerName(player, string.gsub(result.name, " ", "_"))

	setElementData(player, "character:id", result.id)
	setElementData(player, "character:name", result.name)
	setElementData(player, "character:bank", tonumber(result.bank) or 0)
	setElementData(player, "character:gender", result.sex)
	setElementData(player, "character:skinTone", result.color)
	setElementData(player, "character:employment", result.employment or "Nenhum")
	setElementData(player, "character:level", tonumber(result.level) or 0)
	setElementData(player, "character:xp", tonumber(result.exp) or 0)
	setElementData(player, "character:clothes", fromJSON(result.clothes))
	setElementData(player, "character:accessories", result.accessories and fromJSON(result.accessories) or { })
	setElementData(player, "character:hunger", tonumber(result.hunger) or 100)
	setElementData(player, "character:thirst", tonumber(result.thirst) or 100)
	setElementData(player, "character:playedTime", tonumber(result.played_time) or 0)
	setElementData(player, "character:phone", result.phone_number or "????")
	setElementData(player, "character:enteredAt", getRealTime().timestamp)
	setElementData(player, "character:logged", true)

	spawnPlayer(player, x, y, z, rz, skin)
	setElementCollisionsEnabled(player, true)
	setElementModel(player, result.skin)
	setElementInterior(player, position.Interior)
	setElementDimension(player, position.Dimension)
	setElementHealth(player, result.health)
	setPlayerMoney(player, result.money)
	setPedArmor(player, result.armor)
	setElementAlpha(player, 255)

	setElementPosition(player, x, y, z)
	setElementRotation(player, rx, ry, rz)
	setElementFrozen(player, true)
	setTimer(setElementFrozen, 2000, 1, player, false)

	triggerClientEvent("onClientPlayerCharacterLogin", player, result.id)
	triggerEvent("onPlayerCharacterLogin", player, result.id)

	local accountName = getElementData(player, "account:name") or "Não logado"
	if DISCORD then
		DISCORD:sendWebhookMessage("joinquit", "Jogador entrou", "[" .. accountName .. "] " .. getPlayerName(player):gsub("_", " ") .. " (" .. characterID .. ") realizou login no personagem.")
	end

	if not (result.played_time and tonumber(result.played_time) > 0) then
		NOTIFICATIONS:addNotification(player, "Bem-vindo ao RIO Roleplay, você recebeu uma caixa em seu inventário em comemoração da abertura.", "success")
		INVENTORY:giveItem(player, 67, 1)
	end

	return true
end

addEvent("onRequestCharacterCreate", true)
addEventHandler("onRequestCharacterCreate", resourceRoot, function(properties)
	local player = client
	if not player then
		return false
	end

	local clothes = DEFAULT_CLOTHES[properties.sex]
	local overlays = CLOTHES:getDefaultOverlays()

	clothes["hair"] = { cloth = properties.hair, props = { Color = { 0, 0, 0 } } }
	clothes["head"] = properties.head
	clothes["overlays"] = overlays

	local account = getElementData(player, "account:name")
	local playerPoints = getElementData(player, "account:points") or 0

	local currentCharactersCount = getAccountCharactersCount(account)
	local slotPrice = SELECT.Slots_Price[currentCharactersCount + 1] or 0
	if slotPrice > playerPoints then
		return false, "Você não tem pontos suficientes para criar um personagem neste slot."
	end

	local success, message = createCharacter(player, properties.name, properties.age, properties.sex, properties.color, clothes)
	if success then
		triggerClientEvent(player, "onClientCharacterCreated", resourceRoot)
		Character:reply(player)
		setElementData(player, "account:points", playerPoints - slotPrice)
	else
		NOTIFICATIONS:addNotification(player, message, "error")
	end
end)

addEvent("onRequestSelectCharacter", true)
addEventHandler("onRequestSelectCharacter", resourceRoot, function(characterID)
	local player = client
	if not player then
		return false
	end

	Character:login(player, characterID)
	-- setElementModel(player, self.sex == "male" and 1 or 12)
	-- CHARACTERS:loadPlayer(player)
end)

addEventHandler("onPlayerQuit", root, function()
	local accountID = getElementData(source, "account:id")

	if not accountID then
		return
	end

	local points = getElementData(source, "account:points") or 0

	dbExec(connection, "UPDATE accounts SET connected = ?, points = ? WHERE id = ?", false, points, accountID)
	Character:save(source)
end, true, "low")

addEventHandler("onResourceStop", resourceRoot, function()
	for _, player in ipairs(getElementsByType("player")) do
		Character:save(player)
	end
end, false)

setTimer(function()
	for _, player in ipairs(getElementsByType("player")) do
		if getElementData(player, "character:logged") then
			Character:save(player)
		end
	end
end, 15 * 60 * 1000, 0) -- Every 15 minutes

addEventHandler("onPlayerChangeNick", root, function()
	cancelEvent()
end)

function getCharacterNameByID(characterID)
	if not characterID or type(characterID) ~= "number" then
		return false, "Invalid character ID."
	end

	if Character.cache[characterID] then
		return Character.cache[characterID].name
	end

	local query = dbPoll(dbQuery(connection, "SELECT * FROM characters WHERE id = ? LIMIT 1", characterID), -1)
	if #query == 0 then
		return false
	end

	Character.cache[characterID] = query[1]
	return Character.cache[characterID].name
end