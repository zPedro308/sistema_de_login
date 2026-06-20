Select = {
    position = Vector(54, 54),
}

local blackTexture = dxCreateTexture(1, 1)

addEvent("onClientPlayerCharacterLogin", true)
addEvent("onClientReceiveCharacters", true)

addEventHandler("onClientResourceStart", resourceRoot, function()
    Select:setup()
end)

function Select:setup()
    self.shader = ASSETS:createShaderElement("tex_simple_replace", 0, 0, false, "all")
    dxSetShaderValue(self.shader, "Tex0", blackTexture)

    self.characters = {}

    Transition:register("Select", self)
    -- Transition:set("Select")
end

function Select:open()
    self.animations = {
        background = 1,
    }
end

function Select:createPeds()
    if self.peds then
        for slot, pedElement in pairs(self.peds) do
            destroyElement(pedElement)
        end
    end

    self.peds = {}

    local playerDimension = getElementDimension(localPlayer)

    for slot, data in ipairs(SELECT.Peds) do
        local character = self.characters[slot]

        local ped = createPed(character and character.skin or math.random(2, 7), unpack(data.Position))
        setElementFrozen(ped, true)
        setElementDimension(ped, playerDimension)

        if character and character.clothes then
            local clothes = fromJSON(character.clothes)
            local accessories = fromJSON(character.accessories)

            setElementData(ped, "character:gender", character.sex)
            setElementData(ped, "character:skinTone", character.color)
            setTimer(setElementData, 200, 1, ped, "character:clothes", clothes)

            if accessories then 
                setElementData(ped, "character:accessories", accessories)
            end
        else
            -- setElementAlpha(ped, 0)
            engineApplyShaderToWorldTexture(self.shader, "*", ped)
        end

        -- setPedAnimation(ped, unpack(data.Animation))

        self.peds[slot] = ped
    end
end

function Select:render(alpha)
    self.hovering = false

    self.animations.background = lerp(self.animations.background, self.selected and 0.7 or 1, 0.1)
    dxDrawImage(0, 0, screen.x, screen.y, "assets/images/select/gradient.png", 0, 0, 0, tocolor(255, 255, 255, 255 * self.animations.background * alpha), false)

    -- Header
    local pos = Vector(54, 54)
    dxDrawText("Selecione seu personagem", pos.x, pos.y, 282, 30, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-regular", 25, true), "left", "center")

    -- Players
    dxDrawText(#getElementsByType("player") .. " jogadores conectados atualmente.", screen.x - 424, screen.y - 76, 390, 30, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-regular", 17, true), "right", "center")

    -- Slots
    local pos = Vector(pos.x, middle.y - 336 / 2)
    for slot = 1, 3 do
        local pos = Vector(pos.x, pos.y + 116 * (slot - 1))

        local character = self.characters[slot]

        dxDrawImage(pos.x, pos.y, 356, 104, "assets/images/select/slot.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)
        dxDrawImage(pos.x + 349, pos.y + 26, 7, 52, "assets/images/select/selected.png", 0, 0, 0, self.selected == slot and tocolor(SERVER_COLOR[1], SERVER_COLOR[2], SERVER_COLOR[3], 255 * alpha) or tocolor(255, 255, 255, 255 * 0.3 * alpha), false)

        if isMouseInPosition(pos.x, pos.y, 356, 104) then
            self.hovering = {
                action = "Select character",
                slot = slot,
            }
        end

        if character then
            local nameWidth = dxGetTextWidth(character.name, 1, getFont("sf-pro-medium", 19, true), false)
            local playedTime = character.played_time

            local playedTimeText = "Jogou por menos de 1 minuto"
            if playedTime >= 60 then
                local hours = math.floor(playedTime / 60 / 60)
                playedTimeText = hours .. " horas jogadas"
            elseif playedTime >= 1 then
                local minutes = math.floor(playedTime / 60)
                playedTimeText = minutes .. " minutos jogados"
            elseif playedTime == 0 then
                playedTimeText = "Nunca jogado"
            end

            dxDrawImage(pos.x + 22, pos.y + 22, 60, 60, "assets/images/person.png", 0, 0, 0, tocolor(SERVER_COLOR[1], SERVER_COLOR[2], SERVER_COLOR[3], 255 * alpha), false)

            dxDrawText(character.name, pos.x + 100, pos.y + 31, 128, 23, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-medium", 19, true), "left", "center")
            dxDrawText("#" .. character.id, pos.x + 100 + 5 + nameWidth, pos.y + 31, 128, 23, tocolor(255, 255, 255, 255 * 0.2 * alpha), 1, getFont("sf-pro-regular", 19, true), "left", "center")
            dxDrawText(playedTimeText, pos.x + 100, pos.y + 58, 94, 14, tocolor(255, 255, 255, 255 * 0.4 * alpha), 1, getFont("sf-pro-regular", 12, true), "left", "center")

            if not self.firstCharacterID then
                self.firstCharacterID = character.id
            end
        else
            local slotPrice = SELECT.Slots_Price[slot]

            dxDrawImage(pos.x + 22, pos.y + 22, 60, 60, "assets/images/blocked.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)

            dxDrawText("Criar personagem", pos.x + 100, pos.y + 31, 128, 23, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-medium", 19, true), "left", "center")
            dxDrawText(slotPrice == 0 and "Gratuito" or "PV " .. formatNumber(slotPrice, "."), pos.x + 100, pos.y + 58, 94, 14, tocolor(255, 255, 255, 255 * 0.4 * alpha), 1, getFont("sf-pro-regular", 12, true), "left", "center")
        end
    end

    if self.selected then
        -- Button
        dxDrawImage(pos.x + 5, pos.y + 359, 346, 51, "assets/images/select-button.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)
        if isMouseInPosition(pos.x + 5, pos.y + 359, 346, 51) then
            self.hovering = {
                action = "Start",
            }
        end

        -- Camera
        local slot = self.selected

        if not self.animations.camera then
            local cameraMatrix = { getCameraMatrix() }
            self.animations.camera = cameraMatrix
        end

        local properties = SELECT.Peds[slot]
        local pedElement = self.peds[slot]

        local x, y, z = getPositionFromElementOffset(pedElement, 0.4, 3, 0.5)
        local pedPosition = Vector3({ getPositionFromElementOffset(pedElement, 0.4, 0, 0) })

        local camera = self.animations.camera
        local animation = {
            lerp(camera[1], x, 0.06),
            lerp(camera[2], y, 0.06),
            lerp(camera[3], z, 0.06),
            lerp(camera[4], pedPosition.x, 0.06),
            lerp(camera[5], pedPosition.y, 0.06),
            lerp(camera[6], pedPosition.z, 0.06),
        }

        setCameraMatrix(unpack(animation))
        self.animations.camera = animation
    end

    -- Footer
    do
        local pos = Vector(60, screen.y - 92)

        local premiumPoints = getElementData(localPlayer, "account:points") or 0
        local avatar = AVATARS:getAvatarTextureFromCharacterID(self.firstCharacterID or "")

        dxDrawImage(pos.x, pos.y, 50, 50, avatar[2], 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)
        dxDrawText(Select.accountName or "", pos.x + 70, pos.y, 148, 25, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-medium", 26, true), "left", "center")
        dxDrawText("PV " .. formatNumber(premiumPoints), pos.x + 70, pos.y + 25, 148, 25, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-medium", 14, true), "left", "center")
    end

    if Waiting.music then
		setSoundVolume(Waiting.music, lerp(getSoundVolume(Waiting.music), 0, 0.01))

		if getSoundVolume(Waiting.music) <= 0.001 then
			stopSound(Waiting.music)
			Waiting.music = nil
		end
	end
end

function Select:click(button, state)
    local hovering = self.hovering or {}

    if button == "left" and state == "down" then
        if hovering.action == "Select character" then
            self.selected = hovering.slot
        elseif hovering.action == "Start" then
            local slot = self.selected
            local character = self.characters[slot]

            if character then
                triggerServerEvent("onRequestSelectCharacter", resourceRoot, character.id)
            else
                local slotPrice = SELECT.Slots_Price[slot]
                local playerPoints = getElementData(localPlayer, "account:points") or 0

                if slotPrice > playerPoints then
                    INTERFACE:addNotification("Você não tem pontos suficientes para criar um personagem neste slot.", "error")
                    return
                end

                Creation.slot = self.selected
                Transition:set("Creation")
            end
        end
    end
end

addEventHandler("onClientReceiveCharacters", resourceRoot, function(characters)
    Select.accountName = Login.inputs.username:get()
    Transition:set("Loading")

    Select.characters = characters
    Select:createPeds()
end)

addEventHandler("onClientPlayerCharacterLogin", localPlayer, function()
    INTERFACE:setWidgetVisible("all", true)
    Core:finish()
end)
