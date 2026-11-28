--!strict
-- Data-driven quest engine. Pure logic: no Roblox APIs, so it is fully unit-tested.
-- The server feeds it gameplay events; it returns what happened (stage advanced, quest
-- completed, rewards to give). Quest content lives in Config/Story/Quests.
--
-- Player quest state (stored in the profile):
--   { active = { [questId] = { stage = n, progress = { ["1"] = number }, seen = { ["1"] = { [district]=true } } } },
--     completed = { [questId] = true }, flags = { [flag] = true }, choices = { [choiceId] = optionId } }
local QuestEngine = {}
QuestEngine.__index = QuestEngine

export type Event = { type: string, [string]: any }
export type Context = { stat: (name: string) -> number }
export type Result = {
	questId: string,
	kind: "stage" | "complete" | "progress",
	stage: number?,
	rewards: any?,
	flag: string?,
}

function QuestEngine.new(definitions: { any })
	local byId = {}
	for _, def in definitions do
		assert(type(def.id) == "string", "quest without id")
		assert(byId[def.id] == nil, "duplicate quest id " .. def.id)
		assert(type(def.stages) == "table" and #def.stages > 0, "quest " .. def.id .. " has no stages")
		byId[def.id] = def
	end
	-- Validate requirements reference real quests.
	for _, def in definitions do
		for _, req in def.requires or {} do
			assert(byId[req], string.format("quest %s requires unknown quest %s", def.id, req))
		end
	end
	return setmetatable({ defs = definitions, byId = byId }, QuestEngine)
end

function QuestEngine.newState()
	return { active = {}, completed = {}, flags = {}, choices = {} }
end

local function target(objective): number
	if objective.type == "earn" then
		return objective.amount
	elseif objective.type == "stat" then
		return objective.min
	end
	return objective.count or 1
end

function QuestEngine:get(questId: string)
	return self.byId[questId]
end

function QuestEngine:canStart(state, questId: string, ctx: Context): (boolean, string?)
	local def = self.byId[questId]
	if not def then
		return false, "unknown quest"
	end
	if state.active[questId] then
		return false, "already active"
	end
	if state.completed[questId] and (def.kind == "main" or def.kind == "side") then
		return false, "already completed"
	end
	for _, req in def.requires or {} do
		if not state.completed[req] then
			return false, "requires " .. req
		end
	end
	if def.requiresFlag and not state.flags[def.requiresFlag] then
		return false, "requires flag"
	end
	if def.minLevel and ctx.stat("level") < def.minLevel then
		return false, "level too low"
	end
	return true
end

function QuestEngine:start(state, questId: string, ctx: Context): (boolean, string?)
	local ok, err = self:canStart(state, questId, ctx)
	if not ok then
		return false, err
	end
	state.active[questId] = { stage = 1, progress = {}, seen = {} }
	return true
end

-- Starts every main quest whose requirements are met (or every quest `filter` accepts).
-- Returns ids started.
function QuestEngine:autoStart(state, ctx: Context, filter: ((any) -> boolean)?): { string }
	local started = {}
	for _, def in self.defs do
		local eligible = if filter then filter(def) else def.kind == "main"
		if eligible and not state.completed[def.id] and not state.active[def.id] then
			if self:start(state, def.id, ctx) then
				table.insert(started, def.id)
			end
		end
	end
	return started
end

-- Does this event advance this objective? Returns the increment (0 = no match).
local function match(objective, event: Event): number
	local t = objective.type
	if t == "stat" then
		return 0 -- evaluated separately
	end
	if t ~= event.type then
		return 0
	end
	if t == "talk" then
		return if event.npc == objective.npc then 1 else 0
	elseif t == "reach" then
		return if event.location == objective.location then 1 else 0
	elseif t == "interact" then
		return if event.target == objective.target then 1 else 0
	elseif t == "job" then
		if objective.job and event.job ~= objective.job then
			return 0
		end
		if objective.jobs and not table.find(objective.jobs, event.job) then
			return 0
		end
		return 1
	elseif t == "earn" then
		return if type(event.amount) == "number" and event.amount > 0 then math.floor(event.amount) else 0
	elseif t == "collect" then
		if objective.district and event.district ~= objective.district then
			return 0
		end
		return 1
	elseif t == "buy_vehicle" then
		if objective.vehicle and event.vehicle ~= objective.vehicle then
			return 0
		end
		if objective.class and event.class ~= objective.class then
			return 0
		end
		return 1
	elseif t == "choice" then
		if event.choiceId ~= objective.choiceId then
			return 0
		end
		for _, option in objective.options do
			if option.id == event.option then
				return 1
			end
		end
		return 0
	elseif t == "race" then
		if objective.race and event.race ~= objective.race then
			return 0
		end
		return 1
	elseif t == "vehicle_spawned" or t == "open_house" or t == "event_join" then
		return 1
	elseif t == "visit_district" then
		return 1 -- de-duplicated by `seen`
	end
	return 0
end

-- Progress is keyed by tostring(objective index): DataStores reject sparse numeric arrays
-- (e.g. only objective 2 started), so the saved shape is always a string-keyed dictionary.
local function key(i: number): string
	return tostring(i)
end
QuestEngine.key = key

local function stageComplete(stageDef, progress): boolean
	for i, objective in stageDef.objectives do
		if (progress[key(i)] or 0) < target(objective) then
			return false
		end
	end
	return true
end

-- Advances stages that are complete; returns results. Also checks `stat` objectives.
function QuestEngine:_settle(state, questId: string, ctx: Context, results: { Result })
	local def = self.byId[questId]
	local q = state.active[questId]
	while q do
		local stageDef = def.stages[q.stage]
		for i, objective in stageDef.objectives do
			if objective.type == "stat" then
				q.progress[key(i)] = math.min(ctx.stat(objective.stat), objective.min)
			end
		end
		if not stageComplete(stageDef, q.progress) then
			return
		end
		if q.stage >= #def.stages then
			state.active[questId] = nil
			state.completed[questId] = true
			table.insert(results, { questId = questId, kind = "complete", rewards = def.rewards })
			return
		end
		q.stage += 1
		q.progress = {}
		q.seen = {}
		table.insert(results, { questId = questId, kind = "stage", stage = q.stage })
	end
end

-- Feed one gameplay event. Returns everything that changed.
function QuestEngine:handle(state, event: Event, ctx: Context): { Result }
	local results: { Result } = {}
	-- Iterate over a snapshot of ids because completing quests mutates `active`.
	local ids = {}
	for id in state.active do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, questId in ids do
		local def = self.byId[questId]
		local q = state.active[questId]
		if def and q then
			local stageDef = def.stages[q.stage]
			local changed = false
			for i, objective in stageDef.objectives do
				local inc = match(objective, event)
				if inc > 0 then
					if objective.type == "visit_district" then
						local k = key(i)
						q.seen[k] = q.seen[k] or {}
						if q.seen[k][event.district] then
							inc = 0
						else
							q.seen[k][event.district] = true
						end
					elseif objective.type == "choice" then
						if state.choices[objective.choiceId] == nil then
							state.choices[objective.choiceId] = event.option
							for _, option in objective.options do
								if option.id == event.option and option.flag then
									state.flags[option.flag] = true
									table.insert(results, {
										questId = questId,
										kind = "progress",
										flag = option.flag,
										rewards = def.flagRewards and def.flagRewards[option.flag],
									})
								end
							end
						end
					end
					if inc > 0 then
						local k = key(i)
						local before = q.progress[k] or 0
						q.progress[k] = math.min(before + inc, target(objective))
						changed = changed or q.progress[k] ~= before
					end
				end
			end
			if changed then
				table.insert(results, { questId = questId, kind = "progress", stage = q.stage })
			end
			self:_settle(state, questId, ctx, results)
		end
	end
	return results
end

-- Re-evaluates stat objectives (call after level/rep/shard changes).
function QuestEngine:refresh(state, ctx: Context): { Result }
	local results = {}
	local ids = {}
	for id in state.active do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, id in ids do
		self:_settle(state, id, ctx, results)
	end
	return results
end

-- Which active quest stage is waiting on this NPC? Used to pick dialogue.
function QuestEngine:talkKey(state, npcId: string): string?
	local ids = {}
	for id in state.active do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, id in ids do
		local q = state.active[id]
		local stageDef = self.byId[id].stages[q.stage]
		for _, objective in stageDef.objectives do
			if objective.type == "talk" and objective.npc == npcId then
				return id .. ":" .. q.stage
			end
		end
	end
	return nil
end

-- What the client shows in the quest tracker.
function QuestEngine:view(state, questId: string)
	local def = self.byId[questId]
	local q = state.active[questId]
	if not def or not q then
		return nil
	end
	local stageDef = def.stages[q.stage]
	local objectives = {}
	for i, objective in stageDef.objectives do
		table.insert(objectives, {
			label = objective.label,
			type = objective.type,
			progress = q.progress[key(i)] or 0,
			target = target(objective),
			location = objective.location,
			npc = objective.npc,
			target_id = objective.target,
			options = if objective.type == "choice" then objective.options else nil,
			choiceId = objective.choiceId,
		})
	end
	return {
		id = def.id,
		title = def.title,
		kind = def.kind,
		chapter = def.chapter,
		premise = def.premise,
		stage = q.stage,
		stages = #def.stages,
		text = stageDef.text,
		objectives = objectives,
		rewards = def.rewards,
	}
end

return QuestEngine
