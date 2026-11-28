--!strict
-- Weekly District Cup across all servers (see Domain/DistrictCup).
-- Points are buffered per server and added to a shared DataStore record every 2 minutes
-- with UpdateAsync (atomic, so concurrent servers never overwrite each other).
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local DistrictCup = require(Shared.Domain.DistrictCup)
local DailyRotation = require(Shared.Domain.DailyRotation)

local CupService = {}
local S: any
local store: any = nil
local deltas: { [string]: number } = {}
local standings: { { district: string, points: number } } = {}
local lastWinner: string? = nil
local FLUSH_SECONDS = 120

local function weekKey(offset: number?): string
	return "week_" .. (DailyRotation.weekKey(os.time()) + (offset or 0))
end

local function flush()
	if not store then
		return
	end
	local pending = deltas
	deltas = {}
	local ok, err = pcall(function()
		store:UpdateAsync(weekKey(), function(old)
			return DistrictCup.merge(old, pending)
		end)
	end)
	if not ok then
		-- keep the points for the next attempt
		for k, v in pending do
			deltas[k] = (deltas[k] or 0) + v
		end
		warn("[Cup] flush failed: " .. tostring(err))
		return
	end
	local okRead, record = pcall(function()
		return store:GetAsync(weekKey())
	end)
	if okRead then
		standings = DistrictCup.standings(record)
		S.Net.broadcast("Cup", standings)
	end
end

function CupService.add(player: Player, kind: "job" | "event" | "race")
	local profile = S.Data.get(player)
	if not profile then
		return
	end
	local district = DistrictCup.representing(profile.data)
	deltas[district] = (deltas[district] or 0) + DistrictCup.Points[kind]
end

function CupService.standings()
	-- include this server's unflushed points so players see their effort immediately
	local merged = {}
	for _, s in standings do
		merged[s.district] = s.points
	end
	DistrictCup.merge(merged, deltas)
	return DistrictCup.standings(merged)
end

local function claimLastWeek(player: Player, profile)
	if not store then
		return
	end
	local d = profile.data
	local last = DailyRotation.weekKey(os.time()) - 1
	if d.cup.lastClaimed == last then
		return
	end
	local ok, record = pcall(function()
		return store:GetAsync("week_" .. last)
	end)
	if not ok then
		return
	end
	d.cup.lastClaimed = last
	local winner = DistrictCup.winner(record)
	lastWinner = winner
	if winner and DistrictCup.representing(d) == winner then
		S.Economy.applyReward(player, DistrictCup.Reward, "event")
		local name = S.World.world.districtById[winner].name
		S.State.notify(
			player,
			{
				kind = "event",
				title = "District Cup champions!",
				text = name .. " won last week's Cup. +$10,000 for every resident.",
			}
		)
	end
end

function CupService:Init(services)
	S = services
	local ok, s = pcall(function()
		return DataStoreService:GetDataStore("Halcyon_DistrictCup_v1")
	end)
	if ok then
		store = s
	end
end

function CupService:Start()
	S.Data.ProfileLoaded:Connect(function(player, profile)
		claimLastWeek(player, profile)
		S.Net.push(player, "Cup", CupService.standings())
	end)
	task.spawn(function()
		task.wait(10)
		while true do
			flush()
			task.wait(FLUSH_SECONDS)
		end
	end)
	game:BindToClose(function()
		flush()
	end)
end

function CupService.lastWinner(): string?
	return lastWinner
end

return CupService
