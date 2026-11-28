--!strict
-- Loads, autosaves and releases player profiles using SessionStore.
-- In Studio without "Enable Studio Access to API Services" it falls back to an in-memory
-- store and says so loudly (nothing will persist in that mode).
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local SessionStore = require(script.Parent.Parent.Data.SessionStore)
local Template = require(script.Parent.Parent.Data.Template)

local STORE_NAME = "Halcyon_Profiles_v1"
local AUTOSAVE_SECONDS = 60

local DataService = {}
DataService.ProfileLoaded = Signal.new() -- (player, profile)
DataService.ProfileReleasing = Signal.new() -- (player, profile) just before final save

local profiles: { [Player]: any } = {}
local store: any
DataService.UsingMemoryStore = false

local function memoryStore()
	local records = {}
	return {
		UpdateAsync = function(_, key, transform)
			local result = transform(records[key])
			if result ~= nil then
				records[key] = result
			end
			return result
		end,
	}
end

local function resolveDataStore()
	local ok, ds = pcall(function()
		local s = DataStoreService:GetDataStore(STORE_NAME)
		-- Probe: throws in Studio when API access is disabled.
		s:GetAsync("__probe")
		return s
	end)
	if ok then
		return ds
	end
	warn(
		"[DataService] DataStores unavailable ("
			.. tostring(ds)
			.. "). Using IN-MEMORY data: nothing will be saved."
	)
	DataService.UsingMemoryStore = true
	return memoryStore()
end

function DataService:Init()
	store = SessionStore.new({
		dataStore = resolveDataStore(),
		template = Template,
		jobId = if RunService:IsStudio() then "studio-" .. game.JobId else game.JobId,
		now = os.time,
		sleep = function(s)
			task.wait(s)
		end,
		log = warn,
	})
end

function DataService:Start()
	local function onPlayer(player: Player)
		local profile, err = store:load("player_" .. player.UserId)
		if not player.Parent then
			if profile then
				store:save(profile, true)
			end
			return
		end
		if not profile then
			player:Kick(
				"We couldn't load your save right now ("
					.. tostring(err)
					.. "). Please rejoin in a minute - your progress is safe."
			)
			return
		end
		profiles[player] = profile
		profile.data.stats.sessions += 1
		if profile.data.stats.firstJoin == 0 then
			profile.data.stats.firstJoin = os.time()
		end
		DataService.ProfileLoaded:Fire(player, profile)
	end

	Players.PlayerAdded:Connect(onPlayer)
	for _, p in Players:GetPlayers() do
		task.spawn(onPlayer, p)
	end

	Players.PlayerRemoving:Connect(function(player)
		local profile = profiles[player]
		if profile then
			DataService.ProfileReleasing:Fire(player, profile)
			profiles[player] = nil
			store:save(profile, true)
		end
	end)

	-- Autosave (also the session-lock heartbeat). Spread saves out to avoid bursts.
	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_SECONDS)
			for player, profile in profiles do
				if profile.active then
					task.spawn(function()
						if not store:save(profile) and profile.lost and player.Parent then
							player:Kick("Your save was opened on another server. Please rejoin.")
						end
					end)
					task.wait(0.25)
				end
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for player, profile in profiles do
			pending += 1
			task.spawn(function()
				DataService.ProfileReleasing:Fire(player, profile)
				store:save(profile, true)
				pending -= 1
			end)
		end
		local started = os.clock()
		while pending > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end

function DataService.get(player: Player): any?
	return profiles[player]
end

-- Waits up to `timeout` seconds for the profile (used by ProcessReceipt).
function DataService.wait(player: Player, timeout: number?): any?
	local limit = os.clock() + (timeout or 15)
	while not profiles[player] and player.Parent and os.clock() < limit do
		task.wait(0.1)
	end
	return profiles[player]
end

function DataService.save(player: Player): boolean
	local profile = profiles[player]
	return profile ~= nil and store:save(profile)
end

function DataService.saveProfile(profile: any): boolean
	return store:save(profile)
end

function DataService.all(): { [Player]: any }
	return profiles
end

return DataService
