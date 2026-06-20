Options = {}

function Options:new(index, list, callback)
	local instance = {}

	instance.index = index
	instance.selected = 1
	instance.list = list
	instance.callback = callback

	callback(index, 1)

	setmetatable(instance, {
		__index = self,
	})

	return instance
end

function Options:render(x, y, w, h, alpha)
	self.hovering = nil

	local selected = self.selected
	local option = self.list[selected]

	-- Rectangle
	dxDrawRoundedRectangle(x, y, w, h, 12, tocolor(0, 0, 0, 255 * 0.15 * alpha), false)

	-- Arrows
	dxDrawImage(x + 14, y + 16, 12, 20, "assets/images/options-arrow.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)
	if isMouseInPosition(x + 14, y + 16, 12, 20) then
		self.hovering = {
			action = "Previous",
		}
	end

	dxDrawImage(x + 319, y + 16, 12, 20, "assets/images/options-arrow.png", 180, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)
	if isMouseInPosition(x + 319, y + 16, 12, 20) then
		self.hovering = {
			action = "Next",
		}
	end

	-- Actual option
	if not option then
		print(selected)
	end

	dxDrawText(option.Name, x, y, w, h, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-regular", 16, true), "center", "center")
end

function Options:click(button, state)
	local hovering = self.hovering or {}

	if button == "left" and state == "down" then
		if hovering.action == "Previous" then
			self.selected = self.selected - 1

			if self.selected <= 0 then
				self.selected = #self.list
			end

			self.callback(self.index, self.selected)

			return true
		elseif hovering.action == "Next" then
			self.selected = self.selected + 1

			if self.selected > #self.list then
				self.selected = 1
			end

			self.callback(self.index, self.selected)

			return true
		end
	end

	return false
end
