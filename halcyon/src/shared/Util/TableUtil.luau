--!strict
local TableUtil = {}

function TableUtil.deepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value :: any do
		copy[TableUtil.deepCopy(k)] = TableUtil.deepCopy(v)
	end
	return (copy :: any) :: T
end

-- Fills in keys that exist in `template` but are missing from `data` (used when the save
-- format grows). Never removes or overwrites keys the player already has.
function TableUtil.reconcile(data: { [any]: any }, template: { [any]: any })
	for k, v in template do
		if data[k] == nil then
			data[k] = TableUtil.deepCopy(v)
		elseif type(v) == "table" and type(data[k]) == "table" and next(v) ~= nil and #v == 0 then
			-- Only recurse into dictionary-style templates; arrays are player-owned lists.
			TableUtil.reconcile(data[k], v)
		end
	end
	return data
end

function TableUtil.count(t: { [any]: any }): number
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

function TableUtil.keys(t: { [any]: any }): { any }
	local out = {}
	for k in t do
		table.insert(out, k)
	end
	return out
end

function TableUtil.deepFreeze<T>(t: T): T
	if type(t) == "table" and not table.isfrozen(t :: any) then
		for _, v in t :: any do
			TableUtil.deepFreeze(v)
		end
		table.freeze(t :: any)
	end
	return t
end

return TableUtil
