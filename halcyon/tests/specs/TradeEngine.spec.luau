local TradeEngine = use("src/shared/Domain/TradeEngine")
local Vehicles = use("src/shared/Config/Vehicles")

local defs = {}
for _, v in Vehicles.List do
	defs[v.id] = v
end
local function player(owned)
	local set = {}
	for _, id in owned do
		set[id] = true
	end
	return { vehicles = { owned = set, paint = {} } }
end

describe("TradeEngine", function()
	it("only allows cash-bought vehicles", function()
		expect(TradeEngine.tradeable(defs.kestrel)).toBeTruthy()
		expect(TradeEngine.tradeable(defs.scoot)).toBeFalsy()
		expect(TradeEngine.tradeable(defs.lumen_gt)).toBeFalsy()
		expect(TradeEngine.tradeable(defs.bay_taxi)).toBeFalsy()
		expect(TradeEngine.tradeable(nil)).toBeFalsy()
	end)

	it("swaps after both are ready and the countdown ends", function()
		local A, B = player({ "scoot", "kestrel" }), player({ "scoot", "pebble" })
		local t = TradeEngine.new("a", "b")
		expect((t:setOffer("a", { "kestrel" }, A, defs))).toBeTruthy()
		expect((t:setOffer("b", { "pebble" }, B, defs))).toBeTruthy()
		expect((t:setReady("a", true, 0))).toBeTruthy()
		expect(t.state).toBe("open")
		t:setReady("b", true, 1)
		expect(t.state).toBe("confirming")
		expect(t:tick(3)).toBe(nil)
		expect(t:tick(6)).toBe("execute")
		expect((t:apply(A, B, defs, 6, 6))).toBeTruthy()
		expect(A.vehicles.owned.pebble).toBeTruthy()
		expect(A.vehicles.owned.kestrel).toBe(nil)
		expect(B.vehicles.owned.kestrel).toBeTruthy()
	end)

	it("changing an offer un-readies both sides and cancels the countdown", function()
		local A, B = player({ "kestrel", "pebble" }), player({ "civic_line" })
		local t = TradeEngine.new("a", "b")
		t:setOffer("a", { "kestrel" }, A, defs)
		t:setOffer("b", { "civic_line" }, B, defs)
		t:setReady("a", true, 0)
		t:setReady("b", true, 0)
		expect(t.state).toBe("confirming")
		-- last-second switch (classic scam): must reset
		t:setOffer("a", { "pebble" }, A, defs)
		expect(t.state).toBe("open")
		expect(t.ready.b).toBeFalsy()
		expect(t:tick(10)).toBe(nil)
	end)

	it("rejects unowned, duplicate, untradeable and too many items", function()
		local A = player({ "kestrel", "pebble", "civic_line", "ridgeback", "monarch_gt", "lumen_gt" })
		local t = TradeEngine.new("a", "b")
		expect((t:setOffer("a", { "vale_aurora" }, A, defs))).toBeFalsy()
		expect((t:setOffer("a", { "kestrel", "kestrel" }, A, defs))).toBeFalsy()
		expect((t:setOffer("a", { "lumen_gt" }, A, defs))).toBeFalsy()
		expect((t:setOffer("a", { "kestrel", "pebble", "civic_line", "ridgeback", "monarch_gt" }, A, defs))).toBeFalsy()
		expect((t:setOffer("x", {}, A, defs))).toBeFalsy()
		expect((t:setReady("a", true, 0))).toBeFalsy() -- empty trade
	end)

	it("re-checks ownership and garage space at the moment of the swap", function()
		local A, B = player({ "kestrel" }), player({ "pebble", "civic_line" })
		local t = TradeEngine.new("a", "b")
		t:setOffer("b", { "pebble", "civic_line" }, B, defs)
		t:setOffer("a", { "kestrel" }, A, defs)
		t:setReady("a", true, 0)
		t:setReady("b", true, 0)
		t:tick(10)
		expect((t:apply(A, B, defs, 1, 6))).toBeFalsy() -- A's garage too small
		expect(t.state).toBe("cancelled")
		expect(A.vehicles.owned.kestrel).toBeTruthy()

		local t2 = TradeEngine.new("a", "b")
		t2:setOffer("a", { "kestrel" }, A, defs)
		t2:setReady("a", true, 0)
		t2:setReady("b", true, 0)
		t2:tick(10)
		A.vehicles.owned.kestrel = nil -- sold it during the countdown
		expect((t2:apply(A, B, defs, 6, 6))).toBeFalsy()
		expect(B.vehicles.owned.kestrel).toBe(nil)
	end)
end)
