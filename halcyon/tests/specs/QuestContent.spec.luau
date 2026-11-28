-- Validates the real story content: every reference must point at something that exists.
local Quests = use("src/shared/Config/Story/Quests")
local Characters = use("src/shared/Config/Story/Characters")
local Districts = use("src/shared/Config/Districts")
local Jobs = use("src/shared/Config/Jobs")
local Vehicles = use("src/shared/Config/Vehicles")
local Status = use("src/shared/Config/Status")
local QuestEngine = use("src/shared/Domain/QuestEngine")

local KNOWN_TYPES = {
	talk = true,
	reach = true,
	interact = true,
	job = true,
	earn = true,
	vehicle_spawned = true,
	buy_vehicle = true,
	collect = true,
	visit_district = true,
	open_house = true,
	event_join = true,
	stat = true,
	choice = true,
	race = true,
}
local STATS = { level = true, rep = true, shards = true, propertyTier = true, netWorth = true }

local all = {}
for _, q in Quests.Story do
	table.insert(all, q)
end
for _, q in Quests.Daily do
	table.insert(all, q)
end
for _, q in Quests.Seasonal do
	table.insert(all, q)
end
for _, q in Quests.Weekly do
	table.insert(all, q)
end

local jobIds, vehicleIds, districtIds = {}, {}, {}
for _, j in Jobs.List do
	jobIds[j.id] = true
end
for _, v in Vehicles.List do
	vehicleIds[v.id] = true
end
for _, d in Districts.List do
	districtIds[d.id] = true
end

describe("Quest content", function()
	it("builds into a valid engine (unique ids, valid requirements)", function()
		local engine = QuestEngine.new(all)
		expect(engine ~= nil).toBeTruthy()
	end)

	it("every objective references real NPCs, locations, jobs, vehicles and stats", function()
		local problems = {}
		for _, q in all do
			for si, stage in q.stages do
				expect(type(stage.text) == "string" or q.kind ~= "main").toBeTruthy()
				for _, o in stage.objectives do
					local where = q.id .. " stage " .. si
					if not KNOWN_TYPES[o.type] then
						table.insert(problems, where .. ": unknown type " .. tostring(o.type))
					end
					if o.type == "talk" and not Characters.NPCs[o.npc] then
						table.insert(problems, where .. ": unknown npc " .. o.npc)
					end
					if o.type == "reach" and not Districts.Locations[o.location] then
						table.insert(problems, where .. ": unknown location " .. o.location)
					end
					if o.type == "job" and o.job and not jobIds[o.job] then
						table.insert(problems, where .. ": unknown job " .. o.job)
					end
					if o.jobs then
						for _, j in o.jobs do
							if not jobIds[j] then
								table.insert(problems, where .. ": unknown job " .. j)
							end
						end
					end
					if o.type == "buy_vehicle" and o.vehicle and not vehicleIds[o.vehicle] then
						table.insert(problems, where .. ": unknown vehicle")
					end
					if o.type == "collect" and o.district and not districtIds[o.district] then
						table.insert(problems, where .. ": unknown district")
					end
					if o.type == "stat" and not STATS[o.stat] then
						table.insert(problems, where .. ": unknown stat " .. o.stat)
					end
				end
			end
			for _, r in
				{
					q.rewards or {},
					table.unpack((function()
						local list = {}
						for _, fr in q.flagRewards or {} do
							table.insert(list, fr)
						end
						return list
					end)()),
				}
			do
				if r.title and not Status.Titles[r.title] then
					table.insert(problems, q.id .. ": unknown title " .. r.title)
				end
			end
		end
		if #problems > 0 then
			error(table.concat(problems, "\n"))
		end
	end)

	it("every NPC stands at a real location and quest-dialogue keys point at talk stages", function()
		local byId = {}
		for _, q in all do
			byId[q.id] = q
		end
		for npcId, npc in Characters.NPCs do
			expect(Districts.Locations[npc.location] ~= nil).toBeTruthy()
			for key in npc.lines or {} do
				local qid, stage = key:match("^(.-):(%d+)$")
				local q = byId[qid]
				if not q then
					error(npcId .. " has dialogue for unknown quest " .. key)
				end
				local s = q.stages[tonumber(stage)]
				if not s then
					error(npcId .. " dialogue for missing stage " .. key)
				end
				local found = false
				for _, o in s.objectives do
					if o.type == "talk" and o.npc == npcId then
						found = true
					end
				end
				if not found then
					error(npcId .. " dialogue key " .. key .. " is not a talk stage for them")
				end
			end
		end
	end)

	it("the main story is a single chain from ch1_arrival to ch6_choice", function()
		local engine = QuestEngine.new(Quests.Story)
		local state = QuestEngine.newState()
		local ctx = {
			stat = function()
				return 0
			end,
		}
		local order = {}
		for _ = 1, 50 do
			local started = engine:autoStart(state, ctx)
			if #started == 0 then
				break
			end
			for _, id in started do
				table.insert(order, id)
				state.active[id] = nil
				state.completed[id] = true
			end
		end
		expect(order[1]).toBe("ch1_arrival")
		expect(order[#order]).toBe("ch6_choice")
		local mains = 0
		for _, q in Quests.Story do
			if q.kind == "main" then
				mains += 1
			end
		end
		expect(#order).toBe(mains)
	end)
end)
