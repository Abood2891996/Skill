--!strict
-- Connects the pure QuestEngine to the live game: turns gameplay into quest events, gives
-- rewards, rotates daily/weekly missions and serves NPC dialogue.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local QuestEngine = require(Shared.Domain.QuestEngine)
local DailyRotation = require(Shared.Domain.DailyRotation)
local Quests = require(Shared.Config.Story.Quests)
local Characters = require(Shared.Config.Story.Characters)
local Standing = require(Shared.Domain.Standing)
local Telemetry = require(script.Parent.Telemetry)
local Season = require(Shared.Domain.Season)

local QuestService = {}
local S: any
local engine: any

local all = {}
for _, q in Quests.Story do
	table.insert(all, q)
end
for _, q in Quests.Daily do
	table.insert(all, q)
end
for _, q in Quests.Weekly do
	table.insert(all, q)
end
for _, q in Quests.Seasonal do
	table.insert(all, q)
end

-- Main story always; seasonal chains only during their season.
local function autoFilter(def): boolean
	if def.kind == "main" then
		return true
	end
	if def.kind == "seasonal" then
		local current = Season.at(os.time())
		return def.season == current.id
	end
	return false
end

local function ctx(player: Player)
	return {
		stat = function(name: string)
			return S.Economy.stat(player, name)
		end,
	}
end

local function state(player: Player)
	local profile = S.Data.get(player)
	return profile and profile.data.quests
end

-- Replaces last period's daily/weekly missions with this period's.
local function rotate(player: Player)
	local q = state(player)
	if not q then
		return
	end
	local now = os.time()
	local function swap(key: number, keyField: string, pool, count: number, salt: string)
		if q[keyField] == key then
			return
		end
		q[keyField] = key
		for _, def in pool do
			q.active[def.id] = nil
			q.completed[def.id] = nil
		end
		for _, id in DailyRotation.pick(pool, count, key, salt) do
			engine:start(q, id, ctx(player))
		end
	end
	swap(DailyRotation.dayKey(now), "dailyKey", Quests.Daily, Quests.DailyCount, "daily")
	swap(DailyRotation.weekKey(now), "weeklyKey", Quests.Weekly, Quests.WeeklyCount, "weekly")
	-- New season: clear last season's chain so it can be played again next year.
	local _, seasonKey = Season.at(now)
	if q.seasonKey ~= seasonKey then
		q.seasonKey = seasonKey
		for _, def in Quests.Seasonal do
			q.active[def.id] = nil
			q.completed[def.id] = nil
		end
	end
end

local function process(player: Player, results)
	local profile = S.Data.get(player)
	if not profile then
		return
	end
	for _, r in results do
		local def = engine:get(r.questId)
		if r.kind == "complete" then
			S.State.notify(
				player,
				{ kind = "quest", title = "Mission complete", text = def.title, rewards = def.rewards }
			)
			S.Economy.applyReward(player, def.rewards, "quest")
			Telemetry.custom(
				player,
				"QuestComplete",
				1,
				{ [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = def.id }
			)
			if def.id == "ch1_arrival" then
				Telemetry.onboarding(player, "met_marlo")
			elseif def.id == "ch1_postcard" then
				Telemetry.onboarding(player, "chapter1_done")
			end
			if def.rewards and def.rewards.news then
				S.News.post(
					string.format(
						"BREAKING: %s brings the light back to Halcyon - full story in the Wire",
						player.DisplayName
					),
					"story"
				)
			end
		elseif r.kind == "stage" then
			local view = engine:view(profile.data.quests, r.questId)
			if view then
				S.State.notify(player, { kind = "objective", title = def.title, text = view.text })
			end
		end
		if r.flag and r.rewards then
			S.Economy.applyReward(player, r.rewards, "quest")
		end
		if r.flag == "ending_public" then
			S.News.post(
				string.format(
					"THE SPIRE SHINES AGAIN: %s returned the Lumen Heart to the people",
					player.DisplayName
				),
				"story"
			)
			S.Net.push(player, "Cutscene", "ending_public")
		elseif r.flag == "iris_revealed" then
			S.News.post(
				string.format(
					"IRIS VALE IS ALIVE: %s brings Halcyon's founder home after ten years",
					player.DisplayName
				),
				"story"
			)
			S.Net.push(player, "Cutscene", "iris_revealed")
		elseif r.flag == "iris_secret" then
			S.Net.push(player, "Cutscene", "iris_secret")
		elseif r.flag == "ending_private" then
			S.News.post("Ashgrove Holdings announces 'exclusive' power deal. Critics outraged.", "story")
			S.Net.push(player, "Cutscene", "ending_private")
		end
	end
	local started = engine:autoStart(profile.data.quests, ctx(player), autoFilter)
	for _, id in started do
		local def = engine:get(id)
		S.State.notify(player, {
			kind = "quest",
			title = if def.chapter then "Chapter " .. def.chapter else "New mission",
			text = def.title,
		})
	end
	if #started > 0 then
		process(player, engine:refresh(profile.data.quests, ctx(player)))
	end
	S.State.dirty(player)
end

function QuestService:Init(services)
	S = services
	engine = QuestEngine.new(all)
	QuestService.engine = engine
end

function QuestService.event(player: Player, event)
	local q = state(player)
	if not q then
		return
	end
	process(player, engine:handle(q, event, ctx(player)))
end

function QuestService.refresh(player: Player)
	local q = state(player)
	if q then
		process(player, engine:refresh(q, ctx(player)))
	end
end

function QuestService.views(player: Player)
	local q = state(player)
	if not q then
		return {}
	end
	local list = {}
	for id in q.active do
		local v = engine:view(q, id)
		if v then
			table.insert(list, v)
		end
	end
	local order = { main = 1, side = 2, seasonal = 3, daily = 4, weekly = 5 }
	table.sort(list, function(a, b)
		if a.kind ~= b.kind then
			return (order[a.kind] or 9) < (order[b.kind] or 9)
		end
		return a.id < b.id
	end)
	local completedMain, totalMain = 0, 0
	for _, def in Quests.Story do
		if def.kind == "main" then
			totalMain += 1
			if q.completed[def.id] then
				completedMain += 1
			end
		end
	end
	return { active = list, story = { done = completedMain, total = totalMain } }
end

local function fill(text: string, player: Player): string
	return (text:gsub("{name}", player.DisplayName))
end

-- NPC ids that have a side mission ready for this player (shown as a blue "?").
function QuestService.offerNpcs(player: Player): { string }
	local q = state(player)
	local out = {}
	if not q then
		return out
	end
	for _, def in Quests.Story do
		if
			def.kind == "side"
			and def.giver
			and engine:canStart(q, def.id, ctx(player))
			and not table.find(out, def.giver)
		then
			table.insert(out, def.giver)
		end
	end
	return out
end

-- Called by NPCService when a player talks to an NPC. Returns dialogue for the client.
function QuestService.talk(player: Player, npcId: string)
	local npc = Characters.NPCs[npcId]
	local q = state(player)
	if not npc or not q then
		return nil
	end
	local key = engine:talkKey(q, npcId)
	local lines
	if key and npc.lines and npc.lines[key] then
		lines = npc.lines[key]
	else
		local tier = Standing.repTier(S.Economy.stat(player, "rep"))
		if npc.repLines and npc.repLines[tier] then
			lines = { npc.repLines[tier] }
		else
			lines = { npc.idle[math.random(1, #npc.idle)] }
		end
	end
	local filled = {}
	for i, line in lines do
		filled[i] = fill(line, player)
	end
	-- Side quests this NPC can offer
	local offers = {}
	for _, def in Quests.Story do
		if def.kind == "side" and def.giver == npcId and engine:canStart(q, def.id, ctx(player)) then
			table.insert(
				offers,
				{ id = def.id, title = def.title, premise = def.premise, rewards = def.rewards }
			)
		end
	end
	return {
		npc = npcId,
		name = npc.name,
		role = npc.role,
		lines = filled,
		offers = offers,
		hasQuest = key ~= nil,
	}
end

function QuestService:Start()
	S.Data.ProfileLoaded:Connect(function(player)
		rotate(player)
		local q = state(player)
		engine:autoStart(q, ctx(player), autoFilter)
		QuestService.refresh(player)
	end)
	-- Daily rotation for long sessions
	task.spawn(function()
		while true do
			task.wait(60)
			for player in S.Data.all() do
				rotate(player)
				S.State.dirty(player)
			end
		end
	end)
	S.Zone.LocationEntered:Connect(function(player, id)
		QuestService.event(player, { type = "reach", location = id })
	end)
	S.Zone.DistrictEntered:Connect(function(player, id)
		QuestService.event(player, { type = "visit_district", district = id })
	end)
	S.Economy.CashEarned:Connect(function(player, amount)
		QuestService.event(player, { type = "earn", amount = amount })
	end)
	S.Economy.LevelUp:Connect(function(player)
		QuestService.refresh(player)
	end)

	local Schema = S.Net.Schema
	S.Net.handle("AcceptQuest", { Schema.id() }, 1, 3, function(player, questId)
		local q = state(player)
		local def = engine:get(questId)
		if not q or not def or def.kind ~= "side" then
			return false, "not available"
		end
		local ok, err = engine:start(q, questId, ctx(player))
		if ok then
			S.State.notify(player, { kind = "quest", title = "Side mission", text = def.title })
			QuestService.refresh(player)
		end
		return ok, err
	end)
	S.Net.handle("Choose", { Schema.id(), Schema.id() }, 1, 2, function(player, choiceId, option)
		local q = state(player)
		if not q or q.choices[choiceId] ~= nil then
			return false, "already chosen"
		end
		QuestService.event(player, { type = "choice", choiceId = choiceId, option = option })
		return true
	end)
	S.Net.handle("AbandonQuest", { Schema.id() }, 1, 2, function(player, questId)
		local q = state(player)
		local def = engine:get(questId)
		if q and def and def.kind == "side" and q.active[questId] then
			q.active[questId] = nil
			S.State.dirty(player)
			return true
		end
		return false, "cannot abandon"
	end)
end

return QuestService
