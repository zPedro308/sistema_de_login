Waiting = {
	position = Vector(middle.x - 422 / 2, middle.y - 576 / 2),
}

addEventHandler("onClientResourceStart", resourceRoot, function()
	Waiting:setup()

    if not getElementData(localPlayer, "character:logged") then
        Thread:create(function()
            local status, timeLeft = requestRemoteCall("onPlayerRequestWaiting")
            if status and timeLeft then
                Waiting.remaining = timeLeft
                Transition:set("Waiting")
            else
                Transition:set("Login")
                Login:open()
            end
        end)
    end
end)

function Waiting:setup()
	Transition:register("Waiting", self)
end

function Waiting:open(remaining)
    self.browser = createBrowser(screen.x, screen.y, true, true)
    addEventHandler("onClientBrowserCreated", self.browser, function()
        loadBrowserURL(self.browser, "http://mta/local/assets/html/index.html")
    end, false)

    self.startedAt = getRealTime().timestamp
end

function Waiting:render(alpha)
	self.hovering = nil

	local pos = self.position
	local inputs = self.inputs

    local now = getTickCount()

    local timeRemaining = math.max(self.remaining - (getRealTime().timestamp - self.startedAt), 0)

    dxDrawRectangle(0, 0, screen.x, screen.y, tocolor(15, 15, 15, 255 * 0.4 * alpha), false)

    if timeRemaining > 86400 then
        dxDrawText(math.ceil(timeRemaining / 86400) .. " dias restantes", 0, 0, screen.x, screen.y, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-bold", 72, true), "center", "center", false, false)
    else
        local hours = math.floor(timeRemaining / 3600)
        local minutes = math.floor((timeRemaining % 3600) / 60)
        local seconds = math.floor(timeRemaining % 60)
        local formatted = string.format("%02d:%02d:%02d", hours, minutes, seconds)
        dxDrawText(formatted, 0, 0, screen.x, screen.y, tocolor(255, 255, 255, 255 * alpha), 1, getFont("sf-pro-bold", 72, true), "center", "center", false, false)
    end

    dxDrawImage(0, 0, screen.x, screen.y, self.browser, 0, 0, 0, tocolor(255, 255, 255), false)

    if self.music and isElement(self.music) then
        local fftMul = 0
        local FFT = getSoundFFTData(self.music, 2048, 0)

        if FFT then
            FFT[1] = math.sqrt(FFT[1]) * 2

            if FFT[1] < 0 then
                FFT[1] = 0
            elseif FFT[1] > 1 then
                FFT[1] = 1
            end

            fftMul = FFT[1]

            dxDrawImage(0, 0, screen.x, screen.y, "assets/images/music.png", 0, 0, 0, tocolor(255, 255, 255, 255 * FFT[1]))
        end
    end

    if timeRemaining <= 0 and not self.success then
        executeBrowserJavascript(self.browser, "window.postMessage(" .. toJSON({ type = "createConfetti" }) .. "[0])")
        Transition:set("Login")
        self.success = true
    elseif timeRemaining <= 54 and not self.music then
        self.music = playSound("assets/sounds/music.mp3", false)
        setSoundVolume(self.music, 0.1)
        setSoundPosition(self.music, math.max(0, 54 - timeRemaining))
        createTrayNotification("A contagem regressiva está quase no fim! Prepare-se para entrar no servidor.")
    end
end

function Waiting:click(button, state, ...)
	return false
end
