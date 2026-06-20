connection = dbConnect("sqlite", "rio_accounts.db")
-- Discord webhook utility
local DISCORD_WEBHOOK = "https://discord.com/api/webhooks/1515800796015362170/o2ukdYK4eigS1ZV_F2_tj4GHiPvCDXOHv3M_9HTWl9KblLbCzXTlJT3rlwpEdPNN1CWi"

function sendDiscordMessage(event, title, message)
    -- Ensure message is a string
    local safeMessage = message or ""
    local payloadTable = {username = title, content = safeMessage}
    local payload = toJSON(payloadTable)
    outputDebugString("[rio_accounts] Sending Discord webhook payload: " .. payload)
    fetchRemote(
        DISCORD_WEBHOOK,
        payload,
        function(data, errno)
            if errno ~= 0 then
                outputDebugString("Discord webhook error (errno=" .. tostring(errno) .. ")")
            else
                outputDebugString("Discord webhook sent successfully. Server response: " .. tostring(data))
            end
        end
    )
end

-- Export function to retrieve DB connection for other resources
exports.rio_accounts = { getConnection = function() return connection end }

addEventHandler("onResourceStart", resourceRoot, function()
	local queries = {
		[[
			CREATE TABLE IF NOT EXISTS accounts (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				account VARCHAR(75),
				password TEXT,
				token VARCHAR(32),
				email TEXT,
				avatar TEXT DEFAULT 'default.png',
				banner TEXT,
				bio TEXT,
				created_at INT,
				points INT DEFAULT 0,
				admin_rank VARCHAR(20) DEFAULT 'User',
				last_login INT,
				whitelist TINYINT(1) DEFAULT 1,
				discord_id VARCHAR(25) DEFAULT NULL,
				connected TINYINT(1) DEFAULT 0
			);
		]],

		[[ CREATE INDEX IF NOT EXISTS idx_account ON accounts(account); ]],

		[[ UPDATE accounts SET connected = '0'; ]],

		[[
			CREATE TABLE IF NOT EXISTS characters (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				account INT,
				name TEXT,
				age INT(2) DEFAULT 18,
				employment TEXT DEFAULT 'Nenhum',
				level INT(3) DEFAULT 0,
				exp INT(15) DEFAULT 0,
				money INT(11) DEFAULT 2500,
				bank INT(11) DEFAULT 2000,
				health INT(3) DEFAULT 100,
				armor INT(3) DEFAULT 0,
				hunger INT(3) DEFAULT 100,
				thirst INT(3) DEFAULT 100,
				phone_number TEXT DEFAULT '',
				sex TEXT DEFAULT 'male',
				color TEXT DEFAULT 'whi',
				skin INT,
				clothes TEXT,
				accessories TEXT DEFAULT '[]',
				hometown TEXT,
				position TEXT,
				inventorySlots INT DEFAULT 24,
				played_time INT DEFAULT 0,
				created_at INT DEFAULT 0
			);
		]],

		[[ CREATE INDEX IF NOT EXISTS idx_characters ON characters(id); ]],

		[[
			CREATE TABLE IF NOT EXISTS bans (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				identifier VARCHAR(255),
				identifier_type VARCHAR(50),
				reason TEXT,
				admin TEXT,
				unban_time INT,
				banned_at INT,
				active TINYINT(1) DEFAULT 1
			);
		]],

		[[ CREATE INDEX IF NOT EXISTS idx_bans ON bans(id); ]],

		[[
			CREATE TABLE IF NOT EXISTS account_devices (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				account_id INT,
				mta_serial TEXT,
				last_used_at INT
			);
		]]
	}

	for _, query in ipairs(queries) do
		dbExec(connection, query)
	end
end, false, "high")

addEventHandler("onDatabaseConnect", root, function()
    connection = source
end)

function getCharacterAccount(characterID)
	local result = dbPoll(dbQuery(connection, "SELECT account FROM characters WHERE id = ?", characterID), -1)
	return result[1] and result[1]["account"] or false
end

function getCharacterByProperty(property, value)
	local result = dbPoll(dbQuery(connection, "SELECT * FROM characters WHERE " .. property .. " = ?", value), -1)
	return result[1]
end

function getAccountCharacters(account)
	local result = dbPoll(dbQuery(connection, "SELECT * FROM characters WHERE account = ?", account), -1)
	return result
end

function getAccountCharactersCount(account)
	local result = dbPoll(dbQuery(connection, "SELECT COUNT(*) AS count FROM characters WHERE account = ?", account), -1)
	return result[1] and tonumber(result[1]["count"]) or 0
end

function createCharacter(player, name, age, sex, color, clothes)
	local accountID = getElementData(player, "account:id")
	if not accountID then
		return false
	end

	local characterWithName = getCharacterByProperty("name", name)
	if characterWithName then
		return false, "Já existe um personagem com este nome."
	end

	local randomHometown = "Los Santos" -- temp

	dbExec(connection, "INSERT INTO characters (account, name, age, sex, color, clothes, skin, hometown, phone_number, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", accountID, name, age, sex, color, toJSON(clothes), sex == "male" and 1 or 12, randomHometown, "9" .. math.random(11111111, 99999999), getRealTime().timestamp)
	return true, "Personagem criado."
end

function createAccount(player, account, email, password)
	local serial = getPlayerSerial(player)
	if not serial then
		return false
	end

	if utf8.find(account, "[  ]+") or utf8.gsub(account, "[  ]+", "") == "" then
		return false, "Seu nome de usuário não pode conter espaços."
	elseif utf8.len(password) < 6 then
		return false, "Sua senha precisa conter mais de 5 caracteres."
		-- elseif not isValidEmail(email) then
		-- 	return false, "Email inválido."
	end

	local result = dbPoll(dbQuery(connection, "SELECT id FROM accounts WHERE account = ? OR email = ? LIMIT 1", account, email), -1)
	if #result > 0 then
		return false, "Email ou nome de usuário já registrados."
	end
	outputDebugString("[rio_accounts] createAccount called for " .. tostring(account))

	local hash = passwordHash(password, "bcrypt", {})
	local token = tostring(math.random(100000, 999999))
	dbExec(connection, "INSERT INTO accounts (account, token, email, password) VALUES (?, ?, ?, ?)", account, token, email, hash)
	outputDebugString("[rio_accounts] Account created: " .. tostring(account))
	-- Notify Discord about new account creation
	sendDiscordMessage("account", "Nova conta criada", "A conta '" .. account .. "' foi criada por " .. getPlayerName(player) .. ".")

	return true, "Conta criada com sucesso."
end

addCommandHandler("testdiscord", function(player, cmd)
    if not isElement(player) then
        outputChatBox("Comando só pode ser usado por jogadores.", source, 255, 0, 0)
        return
    end
    local testMsg = "Teste de webhook enviado por " .. getPlayerName(player)
    sendDiscordMessage("test", "Teste Webhook", testMsg)
    outputChatBox("Mensagem de teste enviada ao Discord.", player, 0, 255, 0)
end)

function loginAccount(player, account, password)
	local query = dbPoll(dbQuery(connection, "SELECT * FROM accounts WHERE account = ? LIMIT 1", account), -1)
	if #query == 0 then
		return false, "Conta inexistente."
	end

	local now = getRealTime().timestamp
    local releaseDate = 1769905800

    -- if now < releaseDate and not exports.rio_whitelist:isAdmin(player) and not VIP_SERIALS[getPlayerSerial(player)] then
    --     return false, "O servidor ainda não está aberto ao público."
    -- end

	local result = query[1]

	if not passwordVerify(password, result.password) then
		return false, "Senha incorreta."
	end

	if tonumber(result.connected) == 1 then
		return false, "Essa conta já está online."
	end

	-- if not (tonumber(result.whitelist) == 1) then
	-- 	return false, "Você não possui whitelist para entrar no servidor, realize-a no nosso site."
	-- end

	-- if not (tonumber(result.discord_id) and #result.discord_id > 15) then
	-- 	return false, "Você precisa vincular sua conta do Discord para entrar no servidor."
	-- end

	local timestamp = getRealTime().timestamp

	
    setElementData(player, "account:name", account)
    setElementData(player, "account:rank", result.admin_rank)
    setElementData(player, "account:id", tonumber(result.id))
	

	if MTA_LOGIN[result.admin_rank] then
		loginPlayerMTA(player, account)
	end

	checkAccountDevices(result.id, getPlayerSerial(player))

	dbExec(connection, "UPDATE accounts SET connected = ?, last_login = ? WHERE id = ?", true, timestamp, result.id)

	sendDiscordMessage("joinquit", "Login na conta", getPlayerName(player):gsub("_", " ") .. " realizou login na conta '" .. account .. "'.")

	return true, "Login realizado."
end

addEventHandler("onPlayerConnect", root, function(playerNick, playerIP, playerUsername, playerSerial)
	sendDiscordMessage("joinquit", "Jogador conectou", playerNick .. " [ " .. playerIP .. " / " .. playerSerial .. " ] entrou no servidor.")
end)

addEventHandler("onPlayerQuit", root, function(quitType, reason)
    local playerAccount = getElementData(source, "account:name") or "Não logado"
    local playerID = getElementData(source, "character:id") or "N/A"
    local msg = "["..playerAccount.."] "..getPlayerName(source):gsub("_", " ").." ("..playerID..") saiu do servidor"
    if reason then
        msg = msg .. " ("..quitType..": "..reason..")"
    else
        msg = msg .. " ("..quitType..")"
    end
    sendDiscordMessage("joinquit", "Jogador saiu", msg)
end)