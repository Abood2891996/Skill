local ReceiptProcessor = use("src/server/Data/ReceiptProcessor")

local function setup()
	local profile = { active = true, receipts = {}, confirmed = {}, data = { cash = 0 } }
	local env = { saveWorks = true, grants = 0, saves = 0 }
	local deps = {
		getProfile = function(userId)
			if userId == 1 then
				return profile
			end
			return nil
		end,
		grant = function(p, productId)
			if productId == 999 then
				return false, "unknown product"
			end
			p.data.cash += 100
			env.grants += 1
			return true
		end,
		save = function(p)
			env.saves += 1
			if env.saveWorks then
				for id in p.receipts do
					p.confirmed[id] = true
				end
				return true
			end
			return false
		end,
		now = function()
			return 1
		end,
	}
	return profile, env, deps
end

local function receipt(id, product, player)
	return { PlayerId = player or 1, ProductId = product or 10, PurchaseId = id }
end

describe("ReceiptProcessor", function()
	it("grants once and confirms after save", function()
		local profile, env, deps = setup()
		expect(ReceiptProcessor.process(receipt("p1"), deps)).toBe("PurchaseGranted")
		expect(profile.data.cash).toBe(100)
		-- Roblox may call again (e.g. on another join): no second grant
		expect(ReceiptProcessor.process(receipt("p1"), deps)).toBe("PurchaseGranted")
		expect(env.grants).toBe(1)
	end)

	it("does not report success when the save fails, and never double-grants on retry", function()
		local profile, env, deps = setup()
		env.saveWorks = false
		expect(ReceiptProcessor.process(receipt("p2"), deps)).toBe("NotProcessedYet")
		expect(profile.data.cash).toBe(100)
		expect(ReceiptProcessor.process(receipt("p2"), deps)).toBe("NotProcessedYet")
		expect(env.grants).toBe(1)
		env.saveWorks = true
		expect(ReceiptProcessor.process(receipt("p2"), deps)).toBe("PurchaseGranted")
		expect(env.grants).toBe(1)
		expect(profile.data.cash).toBe(100)
	end)

	it("waits when the player's data is not loaded", function()
		local _, env, deps = setup()
		expect(ReceiptProcessor.process(receipt("p3", 10, 2), deps)).toBe("NotProcessedYet")
		expect(env.grants).toBe(0)
	end)

	it("does not record a receipt when the grant itself fails", function()
		local profile, _, deps = setup()
		expect(ReceiptProcessor.process(receipt("p4", 999), deps)).toBe("NotProcessedYet")
		expect(profile.receipts.p4 == nil).toBeTruthy()
	end)

	it("treats distinct purchases of the same product as separate grants", function()
		local profile, env, deps = setup()
		ReceiptProcessor.process(receipt("a"), deps)
		ReceiptProcessor.process(receipt("b"), deps)
		expect(env.grants).toBe(2)
		expect(profile.data.cash).toBe(200)
	end)

	it("refuses when the profile was released or lost", function()
		local profile, env, deps = setup()
		profile.active = false
		expect(ReceiptProcessor.process(receipt("p5"), deps)).toBe("NotProcessedYet")
		expect(env.grants).toBe(0)
	end)
end)
