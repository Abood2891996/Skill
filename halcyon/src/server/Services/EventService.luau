--!strict
-- Scheduled world events, weather and paid server-wide celebrations (Sky Show).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EventsConfig = require(ReplicatedStorage.Shared.Config.Events)
local Standing = require(ReplicatedStorage.Shared.Domain.Standing)

local GALA_MIN_NET_WORTH = 750_000 -- Elite class and above
local GALA_INVITES = 3

local EventService = {}
local S: any

local activeEvent: any = nil
local endsAt = 0
local joined: { [Player]: boolean } = {}
local galaInvites: { [Player]: number } = {} -- invites sent this event
local galaGuests: { [Player]: boolean } = {}

function EventService.active()
	return activeEvent
end

function EventService.jobMultiplier(jobId: string): number
	if activeEvent and activeEvent.effects.jobPay then
		return activeEvent.effects.jobPay[jobId] or 1
	end
	return 1
end

function EventService.shopMultiplier(): number
	if activeEvent and activeEvent.effects.shopDiscount then
		return 1 - activeEvent.effects.shopDiscount
	end
	return 1
end

function EventService.openHouseMultiplier(): number
	return if activeEvent and activeEvent.effects.openHouseRepMultiplier
		then activeEvent.effects.openHouseRepMultiplier
		else 1
end

local function eventView()
	if not activeEvent then
		return nil
	end
	local district = S.World.world.districtById[activeEvent.district]
	return {
		id = activeEvent.id,
		name = activeEvent.name,
		description = activeEvent.description,
		district = activeEvent.district,
		districtName = district and district.name,
		center = district and Vector3.new(district.center[1], district.elevation, district.center[2]),
		endsAt = endsAt,
		serverTime = Workspace:GetServerTimeNow(),
	}
end

local function credit(player: Player)
	if not activeEvent or joined[player] then
		return
	end
	joined[player] = true
	local profile = S.Data.get(player)
	if profile then
		profile.data.stats.eventsJoined += 1
	end
	S.Economy.addRep(player, 5)
	S.Economy.grantCash(player, 400, "event")
	S.Quests.event(player, { type = "event_join" })
	S.Cup.add(player, "event")
	S.Prosperity.contribute(activeEvent.district, "event")
	S.State.notify(
		player,
		{ kind = "event", title = activeEvent.name, text = "You're part of it! +5 reputation" }
	)
end

local function startEvent(def)
	activeEvent = def
	endsAt = Workspace:GetServerTimeNow() + def.duration
	joined = {}
	galaInvites = {}
	galaGuests = {}
	if def.effects.weather then
		Workspace:SetAttribute("Weather", def.effects.weather)
	end
	if def.effects.lightsOut then
		S.World.setBlackout(true)
	end
	Workspace:SetAttribute("ShardReveal", def.effects.shardReveal == true)
	S.Net.broadcast("WorldEvent", eventView())
	S.News.post(
		string.format(
			"%s in %s: %s",
			def.name:upper(),
			S.World.world.districtById[def.district].name,
			def.description
		),
		"event"
	)
	-- Players already in the district are credited
	for _, p in Players:GetPlayers() do
		if S.Zone.district(p) == def.district then
			credit(p)
		end
	end
end

local function endEvent()
	if not activeEvent then
		return
	end
	if activeEvent.effects.lightsOut then
		S.World.setBlackout(false)
	end
	Workspace:SetAttribute("Weather", "clear")
	Workspace:SetAttribute("ShardReveal", false)
	activeEvent = nil
	S.Net.broadcast("WorldEvent", nil)
end

local function pickEvent()
	local pool, total = {}, 0
	for _, e in EventsConfig.List do
		if not e.nightOnly or S.World.isNight() then
			table.insert(pool, e)
			total += e.weight
		end
	end
	local roll = S.World.rng():next() * total
	for _, e in pool do
		roll -= e.weight
		if roll <= 0 then
			return e
		end
	end
	return pool[1]
end

function EventService.skyShow(buyer: Player)
	S.Net.broadcast("SkyShow", { by = buyer.DisplayName, duration = 120 })
	S.News.post(string.format("SKY SHOW over the bay tonight, courtesy of %s!", buyer.DisplayName), "people")
end

function EventService:Init(services)
	S = services
end

-- Exposed for tests and admin tools: starts an event by id right now.
function EventService.startNow(id: string)
	for _, e in EventsConfig.List do
		if e.id == id then
			startEvent(e)
			return true
		end
	end
	return false
end

function EventService.canHostGala(player: Player): boolean
	local profile = S.Data.get(player)
	return activeEvent ~= nil
		and activeEvent.id == "golden_hour"
		and profile ~= nil
		and Standing.netWorth(profile.data) >= GALA_MIN_NET_WORTH
end

function EventService:Start()
	S.Net.handle("GalaInvite", { S.Net.Schema.integer(1, 2 ^ 53) }, 0.5, 3, function(player, userId)
		if not activeEvent or activeEvent.id ~= "golden_hour" then
			return false, "Gala invitations open during the Golden Hour Gala."
		end
		if not EventService.canHostGala(player) then
			return false, "Only Elite residents (net worth $750k+) can invite guests."
		end
		local guest = game:GetService("Players"):GetPlayerByUserId(userId)
		if not guest or guest == player or not S.Data.get(guest) then
			return false, "That player isn't here."
		end
		if galaGuests[guest] then
			return false, guest.DisplayName .. " is already on the guest list."
		end
		if (galaInvites[player] or 0) >= GALA_INVITES then
			return false, "You've used all " .. GALA_INVITES .. " invitations for this Gala."
		end
		galaInvites[player] = (galaInvites[player] or 0) + 1
		galaGuests[guest] = true
		S.Economy.applyReward(guest, { rep = 10, title = "title_gala_guest" }, "event")
		S.Economy.addRep(player, 5)
		S.State.notify(
			guest,
			{
				kind = "event",
				title = "You're invited!",
				text = player.DisplayName
					.. " invited you to the Golden Hour Gala in Crestview Hills. +10 reputation",
			}
		)
		S.State.notify(
			player,
			{
				kind = "social",
				title = "Invitation sent",
				text = guest.DisplayName .. " is on your guest list.",
			}
		)
		return true
	end)

	Workspace:SetAttribute("Weather", "clear")
	S.Zone.DistrictEntered:Connect(function(player, district)
		if activeEvent and activeEvent.district == district then
			credit(player)
		end
	end)
	S.Data.ProfileLoaded:Connect(function(player)
		S.Net.push(player, "WorldEvent", eventView())
	end)
	Players.PlayerRemoving:Connect(function(p)
		joined[p] = nil
		galaInvites[p] = nil
		galaGuests[p] = nil
	end)
	task.spawn(function()
		task.wait(90) -- let new servers settle before the first event
		while true do
			startEvent(pickEvent())
			while Workspace:GetServerTimeNow() < endsAt do
				task.wait(1)
				-- Neon Night: dancing on the Tideline Stage earns reputation
				if activeEvent and activeEvent.effects.repZone then
					local stage = S.World.location(activeEvent.effects.repZone)
					for _, p in Players:GetPlayers() do
						local pos = S.Zone.rootPosition(p)
						if stage and pos and (pos - stage).Magnitude < 40 and math.random() < 0.05 then
							S.Economy.addRep(p, 1)
						end
					end
				end
			end
			endEvent()
			task.wait(S.World.rng():range(EventsConfig.IntervalMin, EventsConfig.IntervalMax))
		end
	end)
end

return EventService
