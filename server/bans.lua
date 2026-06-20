Bans = {
    cache = {}
}

-- CREATE TABLE IF NOT EXISTS bans (
--     id INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
--     identifier VARCHAR(255),
--     identifier_type VARCHAR(50),
--     reason TEXT,
--     admin TEXT,
--     unban_time INT,
--     banned_at INT,
--     active TINYINT(1) DEFAULT 1
-- );

addEventHandler("onResourceStart", resourceRoot, function()
    local dbConn = exports.rio_accounts:getConnection()
    local result = dbPoll(dbQuery(dbConn, "SELECT * FROM bans"), -1)
    for _, row in ipairs(result) do
        local banID = tonumber(row["id"])

        Bans.cache[banID] = row
    end
end, false, "low")

function getBans()
    return Bans.cache
end

function banPlayerByID(responsible, playerID, reason, duration)
    local bannedAt = getRealTime().timestamp
    local unbanTime = duration > 0 and (bannedAt + duration) or 0

    local result = dbPoll(dbQuery(dbConn, "INSERT INTO bans (identifier, identifier_type, reason, admin, unban_time, banned_at, active) VALUES (?, ?, ?, ?, ?, ?, 1)", playerID, "character_id", reason, responsible, unbanTime, bannedAt), -1)
    if result then
        local banID = tonumber(dbLastInsertID(connection))
        Bans.cache[banID] = {
            id = banID,
            identifier = playerID,
            identifier_type = "character_id",
            reason = reason,
            admin = responsible,
            unban_time = unbanTime,
            banned_at = bannedAt,
            active = 1
        }

        local target = CORE:getPlayerFromID(playerID)
        if target then
            kickPlayer(target, "Você foi banido do servidor.\nMotivo: " .. reason)
        end

        return true
    else
        return false, "Database error"
    end
end

function getCharacterBanByID(characterID)
    for _, ban in pairs(Bans.cache) do
        if tonumber(ban["identifier"]) == tonumber(characterID) and ban["active"] == 1 then
            return ban
        end
    end

    return false
end