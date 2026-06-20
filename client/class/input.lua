Input = {}

function Input:new(type, width, height, placeholder, format, icon)
	local instance = {}

	instance.type = type

	instance.gui = guiCreateEdit(0, 0, 0, 0, "", false)
	instance.width = width
	instance.height = height
	instance.placeholder = placeholder
	instance.format = format
	instance.icon = icon

	instance.animation = 0

	instance.active = false
	instance.hovering = false

	instance.events = {
		onFocus = function(...)
			return instance:onFocus(...)
		end,

		onBlur = function(...)
			return instance:onBlur(...)
		end,

		onChanged = function(...)
			return instance:onChanged(...)
		end,
	}

	addEventHandler("onClientGUIChanged", instance.gui, instance.events.onChanged)
	addEventHandler("onClientGUIFocus", instance.gui, instance.events.onFocus)
	addEventHandler("onClientGUIBlur", instance.gui, instance.events.onBlur)

	setmetatable(instance, {
		__index = self,
	})

	return instance
end

function Input:render(x, y, alpha)
	local w, h = self.width, self.height

	local guiText = guiGetText(self.gui)

	local usePlaceholder = #guiText == 0
	local renderText = usePlaceholder and self.placeholder or guiText

	if self.type == "password" and not usePlaceholder then
		renderText = string.gsub(renderText, ".", "•")
	elseif self.format == "firstUpperCase" then
		renderText = capitalize(renderText)
	elseif self.format then
		renderText = string.format(self.format, renderText)
	end

	local textWidth = dxGetTextWidth(renderText, 1, getFont("sf-pro-regular", 15, true), false)

	local hovering = isMouseInPosition(x, y, w, h)
	self.hovering = hovering

	local animation = lerp(self.animation, self.active and 1 or 0, 0.1)
	self.animation = animation

	dxDrawRoundedRectangle(x, y, w, h, 12, tocolor(255, 255, 255, 255 * 0.05 * alpha), false)
	dxDrawRoundedRectangle(x + 2, y + 2, w - 4, h - 4, 12, tocolor(0, 0, 0, 255 * 0.05 * alpha), false)

	if self.icon then
		dxDrawImage(x + 14, y + 16, 30, 30, "assets/images/" .. self.icon .. ".png", 0, 0, 0, tocolor(255, 255, 255, 255 * 0.3 * alpha), false)
	end

	local leftPadding = self.icon and 54 or 14
	dxDrawText(renderText, x + leftPadding, y, w - leftPadding - 10, h, tocolor(255, 255, 255, 255 * (0.5 + 0.5 * animation) * alpha), 1, getFont("sf-pro-regular", 15, true), textWidth > (w - leftPadding) and "right" or "left", "center", true)

	return hovering
end

function Input:click(button, state)
	if button == "left" and state == "down" and self.hovering then
		guiFocus(self.gui)
		return true
	end

	return false
end

function Input:set(text)
	guiSetText(self.gui, text)
	guiEditSetCaretIndex(self.gui, #text)
	return true
end

function Input:get()
	return guiGetText(self.gui)
end

function Input:onChanged()
	local inputText = self:get()

	local result = inputText

	if self.type == "number" then
		result = string.gsub(result, "[^0-9.-]+", "")
	elseif self.format == "firstUpperCase" then
		result = capitalize(result)
	end

	if self.removeSpace then
		result = string.gsub(result, " ", "")
	end

	guiSetText(source, result)
end

function Input:onFocus(...)
	guiSetInputMode("no_binds_when_editing")
	self.active = true
end

function Input:onBlur(...)
	guiSetInputMode("allow_binds")
	self.active = false
end

function Input:setMaxLength(length)
	return guiEditSetMaxLength(self.gui, length)
end

function Input:enableSpaceRemoval(bool)
	self.removeSpace = bool
end