screen = Vector2(guiGetScreenSize())
middle = Vector2(screen.x / 2, screen.y / 2)

_dxDrawText = dxDrawText
function dxDrawText(text, x, y, w, h, ...)
	return _dxDrawText(text, x, y, w + x, h + y, ...)
end

function Vector(x, y, z)
	if type(x) == "table" then
		return { x = x[1], y = x[2], z = x[3] }
	end
	return { x = x, y = y, z = z }
end

_getCursorPosition = getCursorPosition
function getCursorPosition()
	local cursor = Vector(_getCursorPosition())
	return cursor.x * screen.x, cursor.y * screen.y
end

function isMouseInPosition(x, y, w, h)
	if not isCursorShowing() then
		return false
	end

	local cursor = Vector(getCursorPosition())
	return (cursor.x > x and cursor.x < x + w) and (cursor.y > y and cursor.y < y + h)
end

local fontsCache = {}
function getFont(font, size, fromAssets, ...)
	size = size or 10
	size = math.ceil(size * (72 / 96))

	if not fontsCache[font] then
		fontsCache[font] = {}
	end

	if not fontsCache[font][size] then
		fontsCache[font][size] = fromAssets and ASSETS:getFont(font, size, ...) or dxCreateFont("assets/fonts/" .. font .. ".ttf", size, ...)
	end

	return fontsCache[font][size] or "default"
end

function lerp(a, b, t)
	return a + (b - a) * t
end

-- Tabela para armazenar os retângulos
local lastTick = 0
local clearTimer = false
local roundedRectangles = {}

function dxDrawRoundedRectangle(x, y, w, h, radius, color, post)
	if not radius or radius < 1 then
		return dxDrawRectangle(x, y, w, h, color, post)
	end

	w = (w > 1) and w or 1
	h = (h > 1) and h or 1

	local identify = ("%d_%d_%d"):format(radius, w, h)
	if not roundedRectangles[identify] then
		roundedRectangles[identify] = svgCreate(w, h, [[
            <svg width="]] .. w .. [[" height="]] .. h .. [[">
                <rect x="0" y="0" width="]] .. w .. [[" height="]] .. h .. [[" rx="]] .. radius .. [[" ry="]] .. radius .. [[" fill="white" />
            </svg>
        ]])
	end

	if not clearTimer then
		clearTimer = setTimer(function() -- free memory
			if (getTickCount() - lastTick) > 1000 then
				for _, svg in pairs(roundedRectangles) do
					destroyElement(svg)
				end

				killTimer(sourceTimer)
				clearTimer = false
				roundedRectangles = {}
			end
		end, 1000, 0)
	end

	lastTick = getTickCount()

	local blend = dxGetBlendMode()
	-- dxSetBlendMode("modulate_add")
	dxDrawImage(x, y, w, h, roundedRectangles[identify], 0, 0, 0, color, post)
	-- dxSetBlendMode(blend)
end

function clamp(number, min, max)
	if number < min then
		return min
	elseif number > max then
		return max
	end
	return number
end

function getPositionFromElementOffset(element, offX, offY, offZ)
	local m = getElementMatrix(element)

	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]

	return x, y, z
end

function formatNumber(number, stepper)
	local left, center, right = string.match(math.floor(number), "^([^%d]*%d)(%d*)(.-)$")
	return left .. string.reverse(string.gsub(string.reverse(center), "(%d%d%d)", "%1" .. (stepper or "."))) .. right
end

function isValidText(text)
	return not string.match(text, "%d") and not string.match(text, "%W")
end

function capitalize(str)
	if str == "" then
		return
	end
	local first = str:sub(1, 1)
	local last = str:sub(2)
	return first:upper() .. last:lower()
end
