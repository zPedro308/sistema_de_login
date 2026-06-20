-- function generateShortID()
--     local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
--     local shortID = ""

--     for _ = 1, 6 do
--         shortID = shortID .. chars:sub(math.random(1, #chars), math.random(1, #chars))
--     end

--     return shortID
-- end

function generateToken(length)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789+!@#$%^&*()-_=<>?"
    local token = ""

    for _ = 1, length do
        local random = math.random(1, #chars)
        token = token .. chars:sub(random, random)
    end

    return token
end