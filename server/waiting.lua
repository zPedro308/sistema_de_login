VIP_SERIALS = {
    ["719396BA1714FF2E13618B390780B8A1"] = true
}

addRemoteCall("onPlayerRequestWaiting", function()
    local now = getRealTime().timestamp
    local releaseDate = 1769905800

    if now >= releaseDate then
        return false
    end

    if exports.rio_whitelist:isAdmin(client) then
        return false
    end

    if VIP_SERIALS[getPlayerSerial(client)] then
        releaseDate = releaseDate - 600
    end

    local timeLeft = releaseDate - now
    return true, timeLeft
end)