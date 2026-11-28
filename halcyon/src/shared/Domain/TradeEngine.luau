--!strict
-- Safe vehicle trading between two players in the same server. Pure logic, unit-tested.
-- Anti-scam rules:
--   * Only cash-bought vehicles can be traded (no Game Pass items, starter or job vehicles).
--   * No cash in trades (keeps bought cash from being moved around).
--   * Changing either offer un-readies BOTH sides.
--   * When both are ready, a 5 second countdown runs; any change cancels it.
--   * Ownership and garage space are re-checked at the moment of the swap.
local TradeEngine = {}
TradeEngine.__index = TradeEngine

TradeEngine.MaxItems = 4
TradeEngine.ConfirmSeconds = 5
TradeEngine.MinLevel = 5

-- tradeable(def) is true for vehicles that may change hands
function TradeEngine.tradeable(def): boolean
	return def ~= nil and def.price ~= nil and def.price > 0 and def.gamePass == nil and def.jobOnly == nil
end

function TradeEngine.new(a: any, b: any)
	return setmetatable({
		a = a,
		b = b,
		offers = { [a] = {}, [b] = {} } :: { [any]: { string } },
		ready = { [a] = false, [b] = false } :: { [any]: boolean },
		state = "open",
		confirmAt = nil :: number?,
	}, TradeEngine)
end

function TradeEngine:other(who: any): any
	return if who == self.a then self.b else self.a
end

function TradeEngine:setOffer(
	who: any,
	items: { string },
	ownedData: any,
	defs: { [string]: any }
): (boolean, string?)
	if self.state ~= "open" and self.state ~= "confirming" then
		return false, "Trade closed."
	end
	if self.offers[who] == nil then
		return false, "Not in this trade."
	end
	if #items > TradeEngine.MaxItems then
		return false, "Up to " .. TradeEngine.MaxItems .. " vehicles per trade."
	end
	local seen = {}
	for _, id in items do
		if seen[id] then
			return false, "Duplicate item."
		end
		seen[id] = true
		if not ownedData.vehicles.owned[id] then
			return false, "You don't own that."
		end
		if not TradeEngine.tradeable(defs[id]) then
			return false, "That vehicle can't be traded."
		end
	end
	self.offers[who] = table.clone(items)
	-- any change resets both sides
	self.ready[self.a] = false
	self.ready[self.b] = false
	self.state = "open"
	self.confirmAt = nil
	return true
end

function TradeEngine:setReady(who: any, ready: boolean, now: number): (boolean, string?)
	if self.ready[who] == nil or (self.state ~= "open" and self.state ~= "confirming") then
		return false, "Trade closed."
	end
	if ready and #self.offers[self.a] == 0 and #self.offers[self.b] == 0 then
		return false, "Add something to trade first."
	end
	self.ready[who] = ready
	if self.ready[self.a] and self.ready[self.b] then
		self.state = "confirming"
		self.confirmAt = now + TradeEngine.ConfirmSeconds
	else
		self.state = "open"
		self.confirmAt = nil
	end
	return true
end

function TradeEngine:cancel()
	self.state = "cancelled"
end

-- Returns "execute" when the countdown finished.
function TradeEngine:tick(now: number): string?
	if self.state == "confirming" and now >= (self.confirmAt :: number) then
		self.state = "executing"
		return "execute"
	end
	return nil
end

local function ownedCount(data, defs): number
	local n = 0
	for id in data.vehicles.owned do
		local def = defs[id]
		if def and not def.gamePass then
			n += 1
		end
	end
	return n
end

-- Validates and performs the swap on both profile data tables (in memory).
-- capacity(data) returns that player's garage size.
function TradeEngine:apply(dataA: any, dataB: any, defs, capA: number, capB: number): (boolean, string?)
	local giveA, giveB = self.offers[self.a], self.offers[self.b]
	for _, id in giveA do
		if not dataA.vehicles.owned[id] or not TradeEngine.tradeable(defs[id]) then
			self.state = "cancelled"
			return false, "An item is no longer available."
		end
		if dataB.vehicles.owned[id] then
			self.state = "cancelled"
			return false, "They already own one of those."
		end
	end
	for _, id in giveB do
		if not dataB.vehicles.owned[id] or not TradeEngine.tradeable(defs[id]) then
			self.state = "cancelled"
			return false, "An item is no longer available."
		end
		if dataA.vehicles.owned[id] then
			self.state = "cancelled"
			return false, "You already own one of those."
		end
	end
	local afterA = ownedCount(dataA, defs) - #giveA + #giveB
	local afterB = ownedCount(dataB, defs) - #giveB + #giveA
	if afterA > capA or afterB > capB then
		self.state = "cancelled"
		return false, "Not enough garage space."
	end
	for _, id in giveA do
		dataA.vehicles.owned[id] = nil
		dataA.vehicles.paint[id] = nil
		dataB.vehicles.owned[id] = true
	end
	for _, id in giveB do
		dataB.vehicles.owned[id] = nil
		dataB.vehicles.paint[id] = nil
		dataA.vehicles.owned[id] = true
	end
	self.state = "done"
	return true
end

return TradeEngine
