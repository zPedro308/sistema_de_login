Core = {}

addEventHandler("onClientResourceStart", resourceRoot, function()
	SERVER_COLOR = CORE:getServerColor()

	if not getElementData(localPlayer, "character:logged") then
		Transition:setup()
		Core:start()
	end
end)

addEventHandler("onClientResourceStop", resourceRoot, function()
	setCameraTarget(localPlayer)
end)

function Core:start()
	showChat(false)
	showCursor(true)

	fadeCamera(true)

	Transition:start()
	UI:setActiveUI("Accounts")
end

function Core:finish()
	showCursor(false)

	UI:setActiveUI(false)
	Transition:finish()
	setCameraTarget(localPlayer)
end