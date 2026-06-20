Transition = {
	pages = {},

	actualPage = "Login",

	alpha = 0,

	animationType = "In",
	tick = getTickCount(),
}

function Transition:setup()
	self.events = {
		render = function(...)
			return self:render(...)
		end,

		click = function(...)
			return self:click(...)
		end,
	}
end

function Transition:start()
	addEventHandler("onClientPreRender", root, Transition.events.render)
	addEventHandler("onClientClick", root, Transition.events.click)
end

function Transition:finish()
	removeEventHandler("onClientPreRender", root, Transition.events.render)
	removeEventHandler("onClientClick", root, Transition.events.click)
end

function Transition:register(name, instance)
	self.pages[name] = instance
	return true
end

function Transition:set(new)
	self.nextPage = new
	self.animationType = "Out"
end

function Transition:render()
	local actualPage = self.pages[self.actualPage]
	local settings = PAGES[self.actualPage]

	-- Alpha
	self.alpha = lerp(self.alpha, self.animationType == "In" and 1 or 0, 0.05)

	-- Camera
	if settings then
		if not self.camera then
			self.camera = settings.Camera
		end

		local fromPosition = Vector(self.camera.Position)
		local toPosition = Vector(settings.Camera.Position)
		local fromDirection = Vector(self.camera.Direction)
		local toDirection = Vector(settings.Camera.Direction)

		self.camera.Position = {
			lerp(fromPosition.x, toPosition.x, 0.025),
			lerp(fromPosition.y, toPosition.y, 0.025),
			lerp(fromPosition.z, toPosition.z, 0.025),
		}

		self.camera.Direction = {
			lerp(fromDirection.x, toDirection.x, 0.025),
			lerp(fromDirection.y, toDirection.y, 0.025),
			lerp(fromDirection.z, toDirection.z, 0.025),
		}

		setCameraMatrix(self.camera.Position[1], self.camera.Position[2], self.camera.Position[3], self.camera.Direction[1], self.camera.Direction[2], self.camera.Direction[3])
	end

	-- Change page
	if self.animationType == "Out" and self.alpha <= 0.1 then
		self.actualPage = self.nextPage
		actualPage = self.pages[self.actualPage]

		self.tick = getTickCount()

		self.animationType = "In"
		actualPage:open()
	end

	actualPage:render(self.alpha)
end

function Transition:click(...)
	local instance = self.pages[self.actualPage]
	instance:click(...)
end

function Transition:getAlpha()
	return self.alpha
end
