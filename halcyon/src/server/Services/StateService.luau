--!strict
-- Builds the client's read-only view of a player's profile and pushes it when it changes
-- (debounced). The client renders this; it never writes it back.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Progression = require(Shared.Domain.Progression)
local Standing = require(Shared.Domain.Standing)
local Stamps = require(Shared.Domain.Stamps)

local StateService = {}
local S: any
local dirtySet: { [Player]: boolean } = {}

function StateService:Init(services)
	S = services
end

local function build(player: Player, data: any)
	local level, into, need = Progression.fromTotalXp(data.xp)
	local netWorth = Standing.netWorth(data)
	local tier = Standing.tier(netWorth)
	local jobs = {}
	for id, j in data.jobs do
		jobs[id] = { level = Progression.jobLevel(j.xp), xp = j.xp, tasks = j.tasks }
	end
	local nextStamp = Stamps.nextReward(data.stamps.count)
	return {
		cash = data.cash,
		level = level,
		xpInto = into,
		xpNeed = need,
		rep = data.rep,
		repTier = Standing.repTier(data.rep),
		tier = { id = tier.id, name = tier.name, color = tier.color },
		netWorth = netWorth,
		title = data.title,
		titles = data.titles,
		cosmetics = data.cosmetics,
		vehicles = data.vehicles,
		properties = data.properties,
		quests = S.Quests.views(player),
		flags = data.quests.flags,
		shards = data.shards,
		races = data.races,
		boost = S.Economy.boost(player),
		offers = S.Quests.offerNpcs(player),
		jobsDone = data.stats.jobsDone,
		crew = S.Crews.view(player),
		shardCount = data.stats.shards,
		stamps = { count = data.stamps.count, next = nextStamp },
		jobs = jobs,
		job = S.Jobs.view(player),
		passes = S.Monetization.ownedPasses(player),
		settings = data.settings,
		earned = data.stats.earned,
		tutorial = data.tutorial,
		cashProductsToday = data.stats.cashProductsToday,
	}
end

function StateService:Start()
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.25 then
			return
		end
		elapsed = 0
		for player in dirtySet do
			dirtySet[player] = nil
			local profile = S.Data.get(player)
			if profile and player.Parent then
				local ok, view = pcall(build, player, profile.data)
				if ok then
					S.Net.push(player, "State", view)
				else
					warn("[State] build failed: " .. tostring(view))
				end
			end
		end
	end)
	S.Data.ProfileLoaded:Connect(function(player)
		StateService.dirty(player)
	end)
end

function StateService.dirty(player: Player)
	dirtySet[player] = true
end

-- Toast notification: { kind, title, text }
function StateService.notify(player: Player, note: { [string]: any })
	S.Net.push(player, "Notify", note)
end

return StateService
