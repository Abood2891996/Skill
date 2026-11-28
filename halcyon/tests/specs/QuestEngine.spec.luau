local QuestEngine = use("src/shared/Domain/QuestEngine")

local defs = {
	{
		id = "a",
		kind = "main",
		stages = {
			{ objectives = { { type = "talk", npc = "marlo" } } },
			{ objectives = { { type = "job", count = 2 }, { type = "reach", location = "hub" } } },
		},
		rewards = { cash = 10 },
	},
	{
		id = "b",
		kind = "main",
		requires = { "a" },
		stages = {
			{ objectives = { { type = "stat", stat = "level", min = 5 } } },
			{ objectives = { { type = "visit_district", count = 2 } } },
		},
		rewards = { cash = 20 },
	},
	{
		id = "c",
		kind = "main",
		requires = { "b" },
		stages = {
			{
				objectives = {
					{
						type = "choice",
						choiceId = "x",
						options = {
							{ id = "left", flag = "went_left" },
							{ id = "right", flag = "went_right" },
						},
					},
				},
			},
		},
		rewards = { cash = 30 },
		flagRewards = { went_left = { title = "L" } },
	},
	{
		id = "e",
		kind = "daily",
		stages = {
			{
				objectives = {
					{ type = "earn", amount = 100 },
					{ type = "job", jobs = { "fire", "medic" }, count = 1 },
				},
			},
		},
		rewards = {},
	},
}

local level = 1
local ctx = {
	stat = function(name)
		if name == "level" then
			return level
		end
		return 0
	end,
}

describe("QuestEngine", function()
	it("rejects duplicate ids and unknown requirements", function()
		expect((pcall(QuestEngine.new, { defs[1], defs[1] }))).toBeFalsy()
		expect((pcall(QuestEngine.new, { defs[2] }))).toBeFalsy()
	end)

	it("auto-starts only quests whose requirements are met", function()
		local engine = QuestEngine.new(defs)
		local state = QuestEngine.newState()
		local started = engine:autoStart(state, ctx)
		expect(#started).toBe(1)
		expect(started[1]).toBe("a")
	end)

	it("runs a full chain: stages, counts, stats, dedup, choices and flags", function()
		local engine = QuestEngine.new(defs)
		local state = QuestEngine.newState()
		engine:autoStart(state, ctx)
		expect(engine:talkKey(state, "marlo")).toBe("a:1")
		engine:handle(state, { type = "talk", npc = "someone_else" }, ctx)
		expect(state.active.a.stage).toBe(1)
		engine:handle(state, { type = "talk", npc = "marlo" }, ctx)
		expect(state.active.a.stage).toBe(2)
		engine:handle(state, { type = "job", job = "taxi" }, ctx)
		engine:handle(state, { type = "job", job = "taxi" }, ctx)
		engine:handle(state, { type = "job", job = "taxi" }, ctx) -- extra counts are capped
		expect(state.active.a.progress["1"]).toBe(2)
		local results = engine:handle(state, { type = "reach", location = "hub" }, ctx)
		local completed = false
		for _, r in results do
			if r.kind == "complete" and r.questId == "a" then
				completed = true
				expect(r.rewards.cash).toBe(10)
			end
		end
		expect(completed).toBeTruthy()
		expect(state.completed.a).toBeTruthy()

		-- b is now startable; stat objective waits for level 5
		engine:autoStart(state, ctx)
		engine:refresh(state, ctx)
		expect(state.active.b.stage).toBe(1)
		level = 5
		engine:refresh(state, ctx)
		expect(state.active.b.stage).toBe(2)
		engine:handle(state, { type = "visit_district", district = "grid" }, ctx)
		engine:handle(state, { type = "visit_district", district = "grid" }, ctx)
		expect(state.active.b.progress["1"]).toBe(1)
		engine:handle(state, { type = "visit_district", district = "port" }, ctx)
		expect(state.completed.b).toBeTruthy()

		engine:autoStart(state, ctx)
		engine:handle(state, { type = "choice", choiceId = "x", option = "nope" }, ctx)
		expect(state.active.c ~= nil).toBeTruthy()
		local r = engine:handle(state, { type = "choice", choiceId = "x", option = "left" }, ctx)
		expect(state.flags.went_left).toBeTruthy()
		expect(state.flags.went_right == nil).toBeTruthy()
		expect(state.completed.c).toBeTruthy()
		local gotFlagReward = false
		for _, x in r do
			if x.flag == "went_left" and x.rewards and x.rewards.title == "L" then
				gotFlagReward = true
			end
		end
		expect(gotFlagReward).toBeTruthy()
		-- completed main quests can't be restarted
		expect((engine:start(state, "a", ctx))).toBeFalsy()
	end)

	it("earn objectives accumulate amounts and job lists filter", function()
		local engine = QuestEngine.new(defs)
		local state = QuestEngine.newState()
		expect((engine:start(state, "e", ctx))).toBeTruthy()
		engine:handle(state, { type = "earn", amount = 60 }, ctx)
		engine:handle(state, { type = "earn", amount = -1000 }, ctx)
		engine:handle(state, { type = "job", job = "taxi" }, ctx)
		expect(state.active.e.progress["1"]).toBe(60)
		expect(state.active.e.progress["2"] == nil).toBeTruthy()
		engine:handle(state, { type = "job", job = "medic" }, ctx)
		engine:handle(state, { type = "earn", amount = 60 }, ctx)
		expect(state.completed.e).toBeTruthy()
	end)

	it("view exposes tracker data", function()
		local engine = QuestEngine.new(defs)
		local state = QuestEngine.newState()
		engine:autoStart(state, ctx)
		local v = engine:view(state, "a")
		expect(v.stage).toBe(1)
		expect(v.stages).toBe(2)
		expect(v.objectives[1].target).toBe(1)
	end)
end)

describe("QuestEngine save shape", function()
	it("never produces numeric (sparse-array) keys in saved state", function()
		local engine = QuestEngine.new(defs)
		local state = QuestEngine.newState()
		engine:start(state, "e", ctx)
		engine:handle(state, { type = "job", job = "fire" }, ctx) -- only objective 2 progresses
		local function check(t)
			for k, v in t do
				if type(k) == "number" then
					error("numeric key in saved quest state")
				end
				if type(v) == "table" then
					check(v)
				end
			end
		end
		check(state)
	end)
end)
