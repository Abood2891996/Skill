local JobEngine = use("src/shared/Domain/JobEngine")
local Rng = use("src/shared/Util/Rng")

local function ctx(now)
	local positions = {
		courier_hub = { x = 0, y = 0, z = 0 },
		hospital = { x = 500, y = 0, z = 0 },
		maple_cafe = { x = 10, y = 0, z = 10 },
		random_location = { x = 300, y = 0, z = 0 },
		fire_site = { x = 100, y = 0, z = 0 },
	}
	return {
		now = now,
		rng = Rng.new(1),
		resolve = function(spec)
			return positions[spec] or error("unresolved " .. spec)
		end,
	}
end

describe("JobEngine", function()
	it("creates a courier task with resolved steps", function()
		local task = JobEngine.createTask("courier", ctx(0), { x = 0, y = 0, z = 5 })
		expect(#task.steps).toBe(2)
		expect(task.steps[1].pos.x).toBe(0)
		expect(task.steps[2].pos.x).toBe(300)
		expect(JobEngine.createTask("nope", ctx(0))).toBe(nil)
	end)

	it("rejects arrivals that are far away or impossibly fast (teleport)", function()
		local task = JobEngine.createTask("courier", ctx(0), { x = 0, y = 0, z = 5 })
		local ok = JobEngine.advance(task, { kind = "arrive", pos = { x = 0, y = 0, z = 2 } }, 1)
		expect(ok).toBeTruthy()
		-- 300 studs in 0.5s = 600 studs/s -> teleport
		local ok2, err = JobEngine.advance(task, { kind = "arrive", pos = { x = 300, y = 0, z = 0 } }, 1.5)
		expect(ok2).toBeFalsy()
		expect(err).toBe("moved impossibly fast")
		local ok3 = JobEngine.advance(task, { kind = "arrive", pos = { x = 200, y = 0, z = 0 } }, 10)
		expect(ok3).toBeFalsy()
		local ok4, _, finished =
			JobEngine.advance(task, { kind = "arrive", pos = { x = 298, y = 0, z = 0 } }, 10)
		expect(ok4).toBeTruthy()
		expect(finished).toBeTruthy()
	end)

	it("hold steps require the full hold duration (server timed) and repeat counts", function()
		local task = JobEngine.createTask("firefighter", ctx(0), { x = 90, y = 0, z = 0 })
		local fire = { x = 100, y = 0, z = 0 }
		expect((JobEngine.advance(task, { kind = "arrive", pos = fire }, 1))).toBeTruthy()
		for i = 1, 3 do
			local t0 = 1 + i * 10
			expect((JobEngine.advance(task, { kind = "hold_start", pos = fire }, t0))).toBeTruthy()
			expect((JobEngine.advance(task, { kind = "hold_end", pos = fire }, t0 + 1))).toBeFalsy()
			local ok, _, finished = JobEngine.advance(task, { kind = "hold_end", pos = fire }, t0 + 3)
			expect(ok).toBeTruthy()
			expect(finished).toBe(i == 3)
		end
	end)

	it("sequence steps need the right order; mistakes reset and reduce pay", function()
		local task = JobEngine.createTask("mechanic", ctx(0), { x = 300, y = 0, z = 0 })
		local p = { x = 300, y = 0, z = 0 }
		expect((JobEngine.advance(task, { kind = "arrive", pos = p }, 1))).toBeTruthy()
		expect((JobEngine.advance(task, { kind = "station", station = "Repair", pos = p }, 2))).toBeFalsy()
		expect((JobEngine.advance(task, { kind = "station", station = "Diagnose", pos = p }, 3))).toBeTruthy()
		expect((JobEngine.advance(task, { kind = "station", station = "Repair", pos = p }, 4))).toBeTruthy()
		local ok, _, finished =
			JobEngine.advance(task, { kind = "station", station = "Test drive", pos = p }, 5)
		expect(ok and finished).toBeTruthy()
		local cashWithMistake = JobEngine.payout(task, 5, { jobLevel = 1 })
		task.mistakes = 0
		local cashClean = JobEngine.payout(task, 5, { jobLevel = 1 })
		expect(cashWithMistake).toBeLessThan(cashClean)
	end)

	it("payout rewards speed, level, co-op helpers and caps helpers", function()
		local fast = JobEngine.createTask("courier", ctx(0))
		local slow = JobEngine.createTask("courier", ctx(0))
		local a = JobEngine.payout(fast, 10, { jobLevel = 1 })
		local b = JobEngine.payout(slow, 200, { jobLevel = 1 })
		expect(a).toBeGreaterThan(b)
		expect(b).toBe(160)
		expect(JobEngine.payout(slow, 200, { jobLevel = 10 })).toBeGreaterThan(b)
		local fire = JobEngine.createTask("firefighter", ctx(0))
		local solo = JobEngine.payout(fire, 50, { jobLevel = 1 })
		local crew = JobEngine.payout(fire, 50, { jobLevel = 1, helpers = 2 })
		local huge = JobEngine.payout(fire, 50, { jobLevel = 1, helpers = 50 })
		local max = JobEngine.payout(fire, 50, { jobLevel = 1, helpers = 4 })
		expect(crew).toBeGreaterThan(solo)
		expect(huge).toBe(max)
	end)

	it("tasks expire", function()
		local task = JobEngine.createTask("courier", ctx(0))
		local ok, err, finished =
			JobEngine.advance(task, { kind = "arrive", pos = { x = 0, y = 0, z = 0 } }, 10_000)
		expect(ok).toBeFalsy()
		expect(err).toBe("task expired")
		expect(finished).toBeTruthy()
	end)
end)
