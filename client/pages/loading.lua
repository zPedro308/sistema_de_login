Loading = {
	position = Vector(middle.x - 102 / 2, middle.y - 118 / 2),
}

addEventHandler("onClientResourceStart", resourceRoot, function()
	Loading:setup()
end)

function Loading:setup()
	Transition:register("Loading", self)
end

function Loading:open()
	self.opened = getTickCount()
end

function Loading:render(alpha)
	local pos = self.position

	local now = getTickCount()

	-- Draw background
	dxDrawImage(0, 0, screen.x, screen.y, "assets/images/background.png", 0, 0, 0, tocolor(255, 255, 255), false)

	-- Draw logo
	dxDrawImage(pos.x, pos.y, 102, 50, "assets/images/logo.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)

	-- Draw loading
	self.rotation = (self.rotation or 0) + 5
	dxDrawImage(pos.x + 32, pos.y + 78, 40, 40, "assets/images/loading.png", self.rotation, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)

	-- Timer
	if (now - self.opened) >= 2000 and Transition.nextPage == "Loading" then
		Transition:set("Select")
	end
end

function Loading:click(button, state) end
