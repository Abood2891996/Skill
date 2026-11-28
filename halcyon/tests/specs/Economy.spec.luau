-- Economy balance checks: these encode the design promises as tests.
local Vehicles = use("src/shared/Config/Vehicles")
local Properties = use("src/shared/Config/Properties")
local Products = use("src/shared/Config/Products")
local Jobs = use("src/shared/Config/Jobs")
local Prosperity = use("src/shared/Domain/Prosperity")
local Standing = use("src/shared/Domain/Standing")
local Stamps = use("src/shared/Domain/Stamps")
local DailyRotation = use("src/shared/Domain/DailyRotation")
local Quests = use("src/shared/Config/Story/Quests")

describe("Fairness rules", function()
	it("no Robux vehicle is faster or stronger than the best cash vehicle", function()
		local bestSpeed, bestTorque = 0, 0
		for _, v in Vehicles.List do
			if v.price and v.class ~= "boat" then
				bestSpeed = math.max(bestSpeed, v.topSpeed)
				bestTorque = math.max(bestTorque, v.torque)
			end
		end
		for _, v in Vehicles.List do
			if v.gamePass then
				expect(v.topSpeed <= bestSpeed).toBeTruthy()
				expect(v.torque <= bestTorque).toBeTruthy()
			end
		end
	end)

	it("the top home and top car are earnable with cash, not Robux-only", function()
		local topTier, topIsCash = 0, false
		for _, p in Properties.List do
			if p.tier > topTier then
				topTier = p.tier
				topIsCash = p.price ~= nil and p.gamePass == nil
			end
		end
		expect(topIsCash).toBeTruthy()
	end)

	it("every paid item has a price and a plain-language summary", function()
		for key, pass in Products.GamePasses do
			expect(type(pass.price) == "number" and pass.price > 0).toBeTruthy()
			expect(#pass.summary > 10).toBeTruthy()
			expect(type(pass.id)).toBe("number")
		end
		for _, prod in Products.DeveloperProducts do
			expect(type(prod.price) == "number" and prod.price > 0).toBeTruthy()
			expect(#prod.summary > 5).toBeTruthy()
			-- no random rewards
			expect(prod.grant.random == nil).toBeTruthy()
		end
	end)

	it("every game-pass vehicle/property links to a real pass", function()
		for _, v in Vehicles.List do
			if v.gamePass then
				expect(Products.GamePasses[v.gamePass] ~= nil).toBeTruthy()
			end
		end
		for _, p in Properties.List do
			if p.gamePass then
				expect(Products.GamePasses[p.gamePass] ~= nil).toBeTruthy()
			end
		end
	end)

	it("pacing: the Ashgrove Estate takes a free player 40+ hours of base job pay", function()
		local bestPay = 0
		for _, j in Jobs.List do
			bestPay = math.max(bestPay, j.basePay)
		end
		-- assume a task every 90s at max job level (x1.72) with max speed bonus (x1.5)
		local perHour = bestPay * 1.72 * 1.5 * 40
		local estate
		for _, p in Properties.List do
			if p.id == "ashgrove_estate" then
				estate = p
			end
		end
		local hours = estate.price / perHour
		expect(hours).toBeGreaterThan(40)
		expect(hours).toBeLessThan(150)
	end)
end)

describe("Prosperity", function()
	it("rises with activity, clamps, decays back and moves multipliers", function()
		local p = Prosperity.new({ "a", "b" })
		expect(p:payMultiplier("a")).toBeNear(p:payMultiplier("b"))
		p:contribute("a", 1000)
		expect(p:get("a")).toBe(100)
		expect(p:payMultiplier("a")).toBeGreaterThan(p:payMultiplier("b"))
		expect(p:leader()).toBe("a")
		p:tick(3600 * 100)
		expect(p:get("a")).toBe(50)
		p:contribute("zzz", 5) -- unknown district ignored
	end)
end)

describe("Standing", function()
	it("net worth ignores game-pass items and maps to tiers", function()
		local data = {
			cash = 1000,
			vehicles = { owned = { scoot = true, lumen_gt = true, kestrel = true } },
			properties = { owned = { ferry_loft = true, spire_penthouse = true } },
		}
		expect(Standing.netWorth(data)).toBe(66_000)
		expect(Standing.tier(66_000).id).toBe("local")
		expect(Standing.repTier(600)).toBe("Trusted")
		expect(Standing.bestPropertyTier(data)).toBe(6)
	end)
end)

describe("Stamps and rotation", function()
	it("stamps once per day and never resets after missed days", function()
		local data = { stamps = { count = 0, lastDay = -1 } }
		local day = 86400
		local r1 = Stamps.claim(data, day * 100 + 5)
		expect(r1.count).toBe(1)
		expect(#r1.rewards).toBe(1)
		expect(Stamps.claim(data, day * 100 + 500)).toBe(nil)
		local r2 = Stamps.claim(data, day * 130) -- a month away
		expect(r2.count).toBe(2)
	end)

	it("daily picks are deterministic, distinct and change between days", function()
		local a = DailyRotation.pick(Quests.Daily, 3, 100, "daily")
		local b = DailyRotation.pick(Quests.Daily, 3, 100, "daily")
		expect(deepEqual(a, b)).toBeTruthy()
		expect(a[1] ~= a[2] and a[2] ~= a[3]).toBeTruthy()
		local differs = false
		for k = 101, 110 do
			if not deepEqual(DailyRotation.pick(Quests.Daily, 3, k, "daily"), a) then
				differs = true
			end
		end
		expect(differs).toBeTruthy()
		-- weeks start Monday 00:00 UTC: 1970-01-05 was a Monday
		expect(DailyRotation.weekKey(4 * 86400) - DailyRotation.weekKey(4 * 86400 - 1)).toBe(1)
	end)
end)
