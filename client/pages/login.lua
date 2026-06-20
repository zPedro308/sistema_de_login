Login = {
	position = Vector(middle.x - 422 / 2, middle.y - 576 / 2),
}

addEvent("onClientPlayerLogin", true)

addEventHandler("onClientResourceStart", resourceRoot, function()
	Login:setup()

	if not getElementData(localPlayer, "character:logged") then
		-- Login:open()
	end
end)

function Login:setup()
	self.newsText = dxGetTextWidth("Novidades", 1, getFont("rubik", 20)) -- Não existe font "rubik" aqui e nem "assets" -> agora existe :)
	-- self.newsText = dxGetTextWidth("Novidades", 1, getFont("sf-pro-medium", 20, true))

	Transition:register("Login", self)
end

function Login:open()
	self.inputs = {}

	self.newsCurrent = 1
	self.newsTime = getTickCount()

	self.inputs.username = Input:new("text", 421, 62, "Usuário", false, "user-icon")
	self.inputs.password = Input:new("password", 421, 62, "Senha", false, "pass-icon")

	local username = CONFIGS:getProperty("username") or ""
	local password = CONFIGS:getProperty("password") or ""

	self.inputs.username:set(username)
	self.inputs.password:set(decodeString("base64", password))

	self.openedAt = getTickCount()
end

function Login:render(alpha)
	self.hovering = nil

	local pos = self.position
	local inputs = self.inputs
	local now = getTickCount()

	-- Draw background
	dxDrawImage(0, 0, screen.x, screen.y, "assets/images/background.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)

	-- Draw logo on top
	dxDrawImage(40, 30, 43, 21, "assets/images/logo.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)

	-- Draw logo
	dxDrawImage(pos.x + 155, pos.y - 20, 102, 50, "assets/images/logo.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)

	dxDrawRectangle(pos.x + 200, pos.y + 45, 20, 2, tocolor(255, 255, 255, 255 * alpha), false)

	dxDrawText("Você não possui uma conta?\nCrie em nosso site #ff9900rioroleplay.online", pos.x, pos.y + 62, 422, 36, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-regular", 14, true), "center", "center", false, false, false, true)

	-- Draw inputs
	inputs.username:render(pos.x, pos.y + 115, alpha)
	inputs.password:render(pos.x, pos.y + 189, alpha)

	-- Draw button
	dxDrawImage(pos.x, pos.y + 274, 422, 62, "assets/images/button.png", 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)
	if isMouseInPosition(pos.x, pos.y + 274, 422, 62) then
		self.hovering = {
			action = "Login",
		}
	end

	-- Draw news
	if (now - self.newsTime) >= 10000 then
		self.newsTime = getTickCount()
		self.newsCurrent = self.newsCurrent + 1

		if self.newsCurrent > #NEWS then
			self.newsCurrent = 1
		end
	end

	local textSize = self.newsText - 422 + 8
	local newsCurrent = NEWS[self.newsCurrent]

	local newsHovering = isMouseInPosition(pos.x, pos.y + 400, 426, 158)
	self.newsAnimation = lerp(self.newsAnimation or 0, newsHovering and 1 or 0, 0.1)

	dxDrawText("Novidades", pos.x, pos.y + 362, 188, 26, tocolor(255, 255, 255, 255 * alpha), 1, getFont("rubik", 20), "left", "center", false)
	dxDrawRectangle(pos.x + self.newsText + 8 - textSize, pos.y + 374, textSize, 1, tocolor(255, 255, 255, 255 * alpha), false)

	dxDrawImage(pos.x, pos.y + 400, 426, 158, newsCurrent.Image, 0, 0, 0, tocolor(255, 255, 255, 255 * alpha), false)

	-- Description
	dxDrawRectangle(pos.x, pos.y + 400, 426, 158, tocolor(0, 0, 0, 255 * 0.7 * self.newsAnimation * alpha), false)
	dxDrawText(newsCurrent.Description, pos.x + 91, pos.y + 400 + 21, 245, 117, tocolor(255, 255, 255, 255 * self.newsAnimation * alpha), 1, getFont("sf-pro-regular", 15, true), "center", "center", false, true)

	dxDrawText(#getElementsByType("player") .. " jogadores conectados atualmente", screen.x - 30, 34, 390, 30, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-regular", 17, true), "right", "center", false)

	local now = getTickCount()
	local timeLapsed = now - self.openedAt

	if Waiting.browser then
		dxDrawImage(0, 0, screen.x, screen.y, Waiting.browser, 0, 0, 0, tocolor(255, 255, 255), false)

		if timeLapsed >= 20000 then
			destroyElement(Waiting.browser)
			Waiting.browser = nil
		end
	end

	if Waiting.music and (timeLapsed >= 30000) then
		setSoundVolume(Waiting.music, lerp(getSoundVolume(Waiting.music), 0, 0.01))

		if getSoundVolume(Waiting.music) <= 0.001 then
			stopSound(Waiting.music)
			Waiting.music = nil
		end
	end
end

function Login:click(button, state, ...)
	if button == "left" and state == "down" then
		local hovering = self.hovering or {}

		for index, instance in pairs(self.inputs) do
			if instance:click(button, state, ...) then
				return true
			end
		end

		if hovering.action == "Login" then
			if getElementData(localPlayer, "waitingResponse") then
				NOTIFICATIONS:addNotification("Você já está aguardando uma resposta do servidor.", "error")
				return false
			end

			local username, password = self.inputs.username:get(), self.inputs.password:get()
			if #username == 0 then
				NOTIFICATIONS:addNotification("Você não pode tentar logar sem informar o nome de usuário.", "error")
				return false
			end

			CONFIGS:setProperties({ username = username, password = encodeString("base64", password) })
			setElementData(localPlayer, "waitingResponse", true)
			triggerServerEvent("onRequestLogin", resourceRoot, username, password)
		end
	end

	return false
end
