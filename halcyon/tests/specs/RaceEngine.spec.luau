local RaceEngine = use("src/shared/Domain/RaceEngine")
local Races = use("src/shared/Config/Races")

local opts = { radius = 30, maxSpeed = 190, lobby = 20, countdown = 5, startRadius = 60 }
local def = { checkpoints = { { 0, 0, 0 }, { 500, 0, 0 }, { 500, 0, 500 }, { 0, 0, 0 } }, timeLimit = 120 }
local function p(x, z)
	return { x = x, y = 0, z = z }
end

describe("RaceEngine", function()
	it("runs lobby -> countdown -> running -> finished with placings", function()
		local race = RaceEngine.new(def, opts, 0)
		expect((race:join("a", p(10, 0)))).toBeTruthy()
		expect((race:join("b", p(0, 20)))).toBeTruthy()
		expect((race:join("a", p(10, 0)))).toBeFalsy()
		expect((race:join("far", p(400, 0)))).toBeFalsy()
		expect(race:tick(5)).toBe(nil)
		expect(race:tick(20)).toBe("countdown")
		expect((race:join("late", p(0, 0)))).toBeFalsy()
		expect(race:update("a", p(500, 0), 22)).toBe(nil) -- not running yet
		expect(race:tick(25)).toBe("running")
		expect(race:update("a", p(495, 0), 30)).toBe("checkpoint")
		expect(race:update("b", p(500, 5), 31)).toBe("checkpoint")
		expect(race:update("a", p(500, 500), 36)).toBe("checkpoint")
		expect(race:update("a", p(0, 0), 41)).toBe("finish")
		expect(race:update("b", p(500, 500), 40)).toBe("checkpoint")
		expect(race:update("b", p(0, 0), 45)).toBe("finish")
		expect(race:place("a")).toBe(1)
		expect(race:place("b")).toBe(2)
		expect(race:results()[1].time).toBe(16)
		expect(race:tick(46)).toBe("finished")
	end)

	it("ignores checkpoints out of order and impossible speeds", function()
		local race = RaceEngine.new(def, opts, 0)
		race:join("a", p(0, 0))
		race:tick(20)
		race:tick(25)
		expect(race:update("a", p(500, 500), 40)).toBe(nil) -- skipped checkpoint 2
		expect(race:update("a", p(500, 0), 25.5)).toBe(nil) -- 500 studs in 0.5s
		expect(race:update("a", p(500, 0), 28)).toBe("checkpoint")
	end)

	it("marks racers who run out of time or leave as DNF", function()
		local race = RaceEngine.new(def, opts, 0)
		race:join("a", p(0, 0))
		race:join("b", p(0, 0))
		race:tick(20)
		race:tick(25)
		race:leave("b")
		expect(race:tick(200)).toBe("finished")
		expect(race.racers.a.dnf).toBeTruthy()
		expect(race:results()[1].place).toBe(nil)
	end)

	it("every configured race is valid and its gold time is achievable at top car speed", function()
		for _, r in Races.List do
			local engine = RaceEngine.new(r, opts, 0)
			local total = 0
			for i = 2, #engine.checkpoints do
				local a, b = engine.checkpoints[i - 1], engine.checkpoints[i]
				total += math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
			end
			local topSpeed = if r.kind == "boat" then 62 else 108
			local best = total / topSpeed
			if best > r.gold then
				error(
					r.id
						.. ": gold "
						.. r.gold
						.. "s is impossible (needs "
						.. math.floor(best)
						.. "s at top speed)"
				)
			end
			if total / 46 < r.gold * 0.8 then
				error(r.id .. ": gold time is too easy")
			end
			expect(r.timeLimit > r.gold * 2).toBeTruthy()
		end
	end)
end)
