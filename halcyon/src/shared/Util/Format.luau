--!strict
local Format = {}

-- 1234567 -> "$1,234,567"
function Format.cash(amount: number): string
	local negative = amount < 0
	local s = tostring(math.floor(math.abs(amount)))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then
		out = out:sub(2)
	end
	return (if negative then "-$" else "$") .. out
end

-- 1250000 -> "$1.25M"
function Format.shortCash(amount: number): string
	local abs = math.abs(amount)
	local sign = if amount < 0 then "-" else ""
	if abs >= 1e9 then
		return string.format("%s$%.2fB", sign, abs / 1e9)
	elseif abs >= 1e6 then
		return string.format("%s$%.2fM", sign, abs / 1e6)
	elseif abs >= 1e4 then
		return string.format("%s$%.1fK", sign, abs / 1e3)
	end
	return Format.cash(amount)
end

function Format.duration(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	local h = seconds // 3600
	local m = (seconds % 3600) // 60
	local s = seconds % 60
	if h > 0 then
		return string.format("%dh %02dm", h, m)
	end
	return string.format("%d:%02d", m, s)
end

return Format
