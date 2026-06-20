Creation = {
    position = Vector(middle.x - 346 / 2, middle.y - 390 / 2),
}

addEvent("onClientCharacterCreated", true)

addEventHandler("onClientResourceStart", resourceRoot, function()
    Creation:setup()
end)

function Creation:setup()
    self.events = {
        onOptionChange = function(...)
            return self:onOptionChange(...)
        end,
    }

    Transition:register("Creation", self)
end

function Creation:open()
    self.inputs = {}
    self.options = {}

    local options = CREATION.Options

    self.color = "whi"
    self:selectSex("male")

    self.options.hair = Options:new("hair", options[self.sex]["hair"], self.events.onOptionChange)
    self.options.color = Options:new("color", options[self.sex]["color"], self.events.onOptionChange)
    self.options.head = Options:new("head", options[self.sex]["head"], self.events.onOptionChange)

    self.inputs.name = Input:new("text", 345, 51, "Nome", "firstUpperCase")
    self.inputs.name:enableSpaceRemoval(true)
    self.inputs.name:setMaxLength(28)
    self.inputs.surname = Input:new("text", 345, 51, "Sobrenome", "firstUpperCase")
    self.inputs.surname:enableSpaceRemoval(true)
    self.inputs.surname:setMaxLength(28)

    self.inputs.age = Input:new("number", 345, 51, "Alguns", "%s anos")
    self.inputs.age:setMaxLength(2)
end

function Creation:onOptionChange(index, selected)
    local pedElement = Select.peds[self.slot]
    local options = CREATION.Options[self.sex]

    local clothes = getElementData(pedElement, "character:clothes") or {}
    local selected = options[index][selected]

    if index == "hair" then
        self.hair = selected.Model
        -- clothes["hair"] = self.hair

        CLOTHES:applyCloth(pedElement, { cloth = self.hair, props = { color = { 38, 38, 38} } })
    elseif index == "head" then
        local head = "head_" .. selected.Head

        self.head = head
        clothes["head"] = "head_" .. selected.Head

        CLOTHES:applyCloth(pedElement, head)
    elseif index == "color" then
        local color = selected.Color

        setElementData(pedElement, "character:skinTone", color)
        self.color = color
    end
end

function Creation:selectSex(sex)
    local pedElement = Select.peds[self.slot]
    local defaultClothes = DEFAULT_CLOTHES[sex]
    local overlays = CLOTHES:getDefaultOverlays()

    self.sex = sex
    defaultClothes.overlays = overlays

    setElementModel(pedElement, sex == "male" and 1 or 12)
    setElementData(pedElement, "character:gender", sex)
    setElementData(pedElement, "character:skinTone", "whi")
    setElementData(pedElement, "character:clothes", defaultClothes)

    self.options.hair = Options:new("hair", CREATION.Options[sex]["hair"], self.events.onOptionChange)
    self.options.color = Options:new("color", CREATION.Options[sex]["color"], self.events.onOptionChange)
    self.options.head = Options:new("head", CREATION.Options[sex]["head"], self.events.onOptionChange)
end

function Creation:render(alpha)
    self.hovering = nil

    local inputs = self.inputs
    local options = self.options

    -- Draw background
    dxDrawImage(0, 0, screen.x, screen.y, "assets/images/select/gradient.png", 0, 0, 0, tocolor(255, 255, 255, 255 * 0.9 * alpha), false)

    -- Header
    local pos = Vector(54, 54)
    dxDrawText("Criação de personagem", pos.x, pos.y, 234, 36, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-medium", 30, true), "left", "center")
    -- dxDrawText("Criação de personagem", pos.x, pos.y + 39, 282, 30, tocolor(255, 255, 255, 255 * alpha * 0.3), 1, getFont("sf-pro-regular", 25, true), "left", "center")

    -- Draw inputs
    local y = pos.y + 157

    dxDrawRoundedRectangle(pos.x, y, 356, 60, 12, tocolor(0, 0, 0, 255 * 0.15 * alpha), false)
    dxDrawImage(pos.x + (self.sex == "male" and 0 or 178), y, 178, 60, "assets/images/creation/gender_slot.png", self.sex == "male" and 0 or 180, 0, 0, self.sex == "male" and tocolor(57, 72, 203, 255 * alpha) or tocolor(203, 57, 162, 255 * alpha), false)
    dxDrawImage(pos.x + 72, y + 13, 33, 33, "assets/images/creation/male.png", 0, 0, 0, tocolor(255, 255, 255, 255 * (self.sex == "male" and 1 or 0.2) * alpha), false)
    dxDrawImage(pos.x + 253, y + 13, 33, 33, "assets/images/creation/female.png", 0, 0, 0, tocolor(255, 255, 255, 255 * (self.sex == "female" and 1 or 0.2) * alpha), false)

    if isMouseInPosition(pos.x, y, 356, 60) then
        self.hovering = {
            action = "Change sex",
        }
    end

    y = y + 76

    inputs.name:render(pos.x, y, alpha)
    y = y + 60

    inputs.surname:render(pos.x, y, alpha)
    y = y + 60

    inputs.age:render(pos.x, y, alpha)
    y = y + 60

    options.hair:render(pos.x, y, 345, 51, alpha)
    y = y + 60

    options.color:render(pos.x, y, 345, 51, alpha)
    y = y + 60

    options.head:render(pos.x, y, 345, 51, alpha)
    y = y + 60

    -- Button
    dxDrawImage(pos.x + 5, y, 346, 51, "assets/images/button.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)
    if isMouseInPosition(pos.x + 5, y, 346, 51) then
        self.hovering = {
            action = "Finish",
        }
    end

    -- Camera matrix
    local pedElement = Select.peds[self.slot]

    if not self.camera then
        local x, y, z = getPositionFromElementOffset(pedElement, 0.4, 3, 0.5)
        local pedPosition = Vector3({ getPositionFromElementOffset(pedElement, 0.4, 0, 0) })

        self.camera = { x, y, z, pedPosition }
    end

    setCameraMatrix(unpack(self.camera))
end

function Creation:click(button, state, ...)
    if button == "left" and state == "down" then
        local hovering = self.hovering or {}

        for index, instance in pairs(self.inputs) do
            if instance:click(button, state, ...) then
                return true
            end
        end

        for index, instance in pairs(self.options) do
            if instance:click(button, state, ...) then
                return true
            end
        end

        if hovering.action == "Change sex" then
            self:selectSex(self.sex == "male" and "female" or "male")
        elseif hovering.action == "Finish" then
            local name, surname = self.inputs.name:get(), self.inputs.surname:get()
            local age = tonumber(self.inputs.age:get())

            if not (isValidText(name) and isValidText(surname)) then
                NOTIFICATIONS:addNotification("O nome do seu personagem não pode conter caracteres especiais.", "error")
                return false
            end

            if #name < 3 or #name > 18 then
                NOTIFICATIONS:addNotification("O nome do seu personagem deve ter entre 3 e 18 caracteres.", "error")
                return false
            end

            if #surname < 3 or #surname > 18 then
                NOTIFICATIONS:addNotification("O sobrenome do seu personagem deve ter entre 3 e 18 caracteres.", "error")
                return false
            end

            local fullName = name .. " " .. surname
            if #fullName > 20 then
                NOTIFICATIONS:addNotification("O nome completo do seu personagem deve ter até 20 caracteres.", "error")
                return false
            end

            if not age or (age < 18 or age > 90) then
                NOTIFICATIONS:addNotification("A idade do seu personagem deve ser entra 18 e 90 anos.", "error")
                return false
            end

            triggerServerEvent("onRequestCharacterCreate", resourceRoot, {
                name = fullName,
                age = age,
                sex = self.sex,
                head = self.head,
                color = self.color,
                hair = self.hair,
            })
        end
    end

    return false
end

addEventHandler("onClientCharacterCreated", resourceRoot, function()
    Transition:set("Select")
end)
