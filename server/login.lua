addEvent("onRequestLogin", true)

addEventHandler("onRequestLogin", resourceRoot, function(username, password)
	local player = client
	if not player then
		return false
	end

	local success, state = loginAccount(player, username, password)
	if success then
		Character:reply(player)
		NOTIFICATIONS:addNotification(player, "Login bem sucedido.", "success")
	else
		NOTIFICATIONS:addNotification(player, state, "error")
	end

	removeElementData(player, "waitingResponse")
end)

function loginPlayerMTA(player, accountName)
	local account = getAccount(accountName)
	if not account then
		account = addAccount(accountName, "i=$COB^8<866")
		outputDebugString("[Accounts-Server] Conta MTA criada para '" .. accountName .. "'.")
	end

	if not isObjectInACLGroup("user." .. accountName, aclGetGroup("Admin")) then
		aclGroupAddObject(aclGetGroup("Admin"), "user." .. accountName)
		outputDebugString("[Accounts-Server] Conta MTA '" .. accountName .. "' adicionada ao grupo Admin.")
	end

	if account then
		outputDebugString("[Accounts-Server] Jogador '" .. getPlayerName(player) .. "' logado na conta MTA '" .. accountName .. "'.")
		logIn(player, account, "i=$COB^8<866")
		return true
	else
		return false
	end
end

function checkAccountDevices(accountID, mtaSerial)
	local query = dbPoll(dbQuery(connection, "SELECT * FROM account_devices WHERE account_id = ? AND mta_serial = ? LIMIT 1", accountID, mtaSerial), -1)
	if #query > 0 then
		dbExec(connection, "UPDATE account_devices SET last_used_at = ? WHERE id = ?", getRealTime().timestamp, query[1].id)
		return true
	elseif accountID and mtaSerial then
		dbExec(connection, "INSERT INTO account_devices (account_id, mta_serial, last_used_at) VALUES (?, ?, ?)", accountID, mtaSerial, getRealTime().timestamp)
		return true
	end

	return false
end