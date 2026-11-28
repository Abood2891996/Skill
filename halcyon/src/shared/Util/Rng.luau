--!strict
-- Deterministic seeded RNG (xorshift32). Used for world generation and daily mission
-- rotation so every server produces the same city and the same daily missions.
local Rng = {}
Rng.__index = Rng

local function hashString(s: string): number
	local h = 2166136261
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		h = (h * 16777619) % 4294967296
	end
	return h
end

function Rng.new(seed: number | string)
	local s = if type(seed) == "string" then hashString(seed) else math.floor(seed) % 4294967296
	if s == 0 then
		s = 0x9E3779B9
	end
	return setmetatable({ _state = s }, Rng)
end

function Rng:nextInt(): number
	local x = self._state
	x = bit32.bxor(x, bit32.lshift(x, 13))
	x = bit32.bxor(x, bit32.rshift(x, 17))
	x = bit32.bxor(x, bit32.lshift(x, 5))
	self._state = x
	return x
end

-- Float in [0, 1)
function Rng:next(): number
	return self:nextInt() / 4294967296
end

-- Integer in [min, max]
function Rng:range(min: number, max: number): number
	return min + math.floor(self:next() * (max - min + 1))
end

function Rng:pick<T>(list: { T }): T
	return list[self:range(1, #list)]
end

-- Returns `count` distinct items from list (Fisher–Yates on a copy).
function Rng:sample<T>(list: { T }, count: number): { T }
	local copy = table.clone(list)
	for i = #copy, 2, -1 do
		local j = self:range(1, i)
		copy[i], copy[j] = copy[j], copy[i]
	end
	local out = {}
	for i = 1, math.min(count, #copy) do
		out[i] = copy[i]
	end
	return out
end

Rng.hashString = hashString

return Rng
