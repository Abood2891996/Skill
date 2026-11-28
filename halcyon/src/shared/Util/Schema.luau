--!strict
-- Tiny runtime type checker for anything that crosses the network.
-- Every RemoteFunction argument is validated with one of these before a handler runs.
-- A checker returns (ok, errorMessage).
local Schema = {}

export type Checker = (value: any) -> (boolean, string?)

function Schema.string(maxLen: number?): Checker
	local limit = maxLen or 64
	return function(v)
		if type(v) ~= "string" then
			return false, "expected string"
		end
		if #v > limit then
			return false, "string too long"
		end
		if not utf8.len(v) then
			return false, "invalid utf8"
		end
		return true
	end
end

-- Identifier: short ASCII key such as "courier" or "ch1_last_ferry".
function Schema.id(): Checker
	return function(v)
		if type(v) ~= "string" or #v == 0 or #v > 48 or not string.match(v, "^[%w_%-]+$") then
			return false, "expected id"
		end
		return true
	end
end

function Schema.number(min: number?, max: number?): Checker
	return function(v)
		if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
			return false, "expected finite number"
		end
		if (min and v < min) or (max and v > max) then
			return false, "number out of range"
		end
		return true
	end
end

function Schema.integer(min: number?, max: number?): Checker
	local num = Schema.number(min, max)
	return function(v)
		local ok, err = num(v)
		if not ok then
			return ok, err
		end
		if math.floor(v) ~= v then
			return false, "expected integer"
		end
		return true
	end
end

function Schema.boolean(): Checker
	return function(v)
		return type(v) == "boolean", "expected boolean"
	end
end

function Schema.oneOf(values: { any }): Checker
	return function(v)
		if table.find(values, v) then
			return true
		end
		return false, "unexpected value"
	end
end

function Schema.optional(inner: Checker): Checker
	return function(v)
		if v == nil then
			return true
		end
		return inner(v)
	end
end

-- Validates a full argument list against a list of checkers. Extra arguments are rejected.
function Schema.args(checkers: { Checker }): (...any) -> (boolean, string?)
	return function(...)
		local n = select("#", ...)
		if n > #checkers then
			return false, "too many arguments"
		end
		for i, check in checkers do
			local ok, err = check((select(i, ...)))
			if not ok then
				return false, string.format("arg %d: %s", i, err or "invalid")
			end
		end
		return true
	end
end

return Schema
