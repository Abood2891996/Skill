local Signal = use("src/shared/Util/Signal")
local TableUtil = use("src/shared/Util/TableUtil")
local RateLimiter = use("src/shared/Util/RateLimiter")
local Schema = use("src/shared/Util/Schema")
local Format = use("src/shared/Util/Format")
local Rng = use("src/shared/Util/Rng")

describe("Signal", function()
	it("fires connected handlers and supports disconnect while firing", function()
		local s = Signal.new()
		local calls = 0
		local c1
		c1 = s:Connect(function()
			calls += 1
			c1:Disconnect()
		end)
		s:Connect(function()
			calls += 10
		end)
		s:Fire()
		s:Fire()
		expect(calls).toBe(21)
	end)
end)

describe("TableUtil", function()
	it("reconcile fills missing keys without overwriting", function()
		local data = { cash = 99, stats = { earned = 5 } }
		TableUtil.reconcile(data, { cash = 500, xp = 0, stats = { earned = 0, spent = 0 }, list = { 1, 2 } })
		expect(data.cash).toBe(99)
		expect(data.xp).toBe(0)
		expect(data.stats.earned).toBe(5)
		expect(data.stats.spent).toBe(0)
		expect(#data.list).toBe(2)
	end)
	it("deepCopy creates independent copies", function()
		local a = { x = { y = 1 } }
		local b = TableUtil.deepCopy(a)
		b.x.y = 2
		expect(a.x.y).toBe(1)
	end)
end)

describe("RateLimiter", function()
	it("allows bursts then throttles, refilling over time", function()
		local t = 0
		local rl = RateLimiter.new(2, 3, function()
			return t
		end)
		expect(rl:allow("p")).toBeTruthy()
		expect(rl:allow("p")).toBeTruthy()
		expect(rl:allow("p")).toBeTruthy()
		expect(rl:allow("p")).toBeFalsy()
		t = 0.5 -- +1 token
		expect(rl:allow("p")).toBeTruthy()
		expect(rl:allow("p")).toBeFalsy()
		expect(rl:allow("other")).toBeTruthy()
	end)
end)

describe("Schema", function()
	it("rejects bad network input", function()
		local check = Schema.args({ Schema.id(), Schema.integer(1, 10), Schema.optional(Schema.boolean()) })
		expect((check("courier", 3))).toBeTruthy()
		expect((check("courier", 3, true))).toBeTruthy()
		expect((check("cour ier", 3))).toBeFalsy()
		expect((check("courier", 3.5))).toBeFalsy()
		expect((check("courier", 0 / 0))).toBeFalsy()
		expect((check("courier", math.huge))).toBeFalsy()
		expect((check("courier", 11))).toBeFalsy()
		expect((check("courier", 3, true, "extra"))).toBeFalsy()
		expect((check({}, 3))).toBeFalsy()
		expect((Schema.string(5)("toolong"))).toBeFalsy()
	end)
end)

describe("Format", function()
	it("formats cash", function()
		expect(Format.cash(0)).toBe("$0")
		expect(Format.cash(1234567)).toBe("$1,234,567")
		expect(Format.cash(-500)).toBe("-$500")
		expect(Format.cash(100)).toBe("$100")
		expect(Format.shortCash(2_500_000)).toBe("$2.50M")
		expect(Format.duration(65)).toBe("1:05")
	end)
end)

describe("Rng", function()
	it("is deterministic per seed and stays in range", function()
		local a, b = Rng.new("seed"), Rng.new("seed")
		for _ = 1, 50 do
			expect(a:nextInt()).toBe(b:nextInt())
		end
		local r = Rng.new(42)
		for _ = 1, 500 do
			local v = r:range(3, 7)
			expect(v >= 3 and v <= 7).toBeTruthy()
		end
		local s = r:sample({ 1, 2, 3, 4, 5 }, 3)
		expect(#s).toBe(3)
		expect(s[1] ~= s[2] and s[2] ~= s[3] and s[1] ~= s[3]).toBeTruthy()
	end)
end)
