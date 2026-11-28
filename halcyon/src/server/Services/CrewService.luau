--!strict
-- Crews: social clubs that persist across servers. Every change runs inside an
-- UpdateAsync transform with Domain/CrewEngine rules, so two servers can never corrupt a
-- crew. Invites are for players in the same server (no cross-server spam).
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrewEngine = require(ReplicatedStorage.Shared.Domain.CrewEngine)

local CrewService = {}
local S: any
local store: any = nil
local crews: { [string]: any } = {} -- cache of crews with online members
local invites: { [Player]: { crewId: string, from: Player, expires: number } } = {}
local pendingRep: { [string]: number } = {}

local function data(player: Player)
	local profile = S.Data.get(player)
	return profile and profile.data
end

local function crewOf(player: Player)
	local d = data(player)
	return d and d.crew.id ~= "" and crews[d.crew.id] or nil
end

-- Runs a CrewEngine operation atomically. op(crew) returns ok, err, extra.
local function mutate(crewId: string, op: (any) -> (boolean, string?, any)): (boolean, string?, any)
	if not store then
		return false, "Crews are unavailable right now."
	end
	local ok, err, extra = false, "Crew not found.", nil
	local success, failure = pcall(function()
		store:UpdateAsync(crewId, function(crew)
			ok, err, extra = false, "Crew not found.", nil
			if not crew or crew.disbanded then
				return nil
			end
			ok, err, extra = op(crew)
			if not ok then
				return nil
			end
			if extra == "disband" then
				return { disbanded = true, id = crewId }
			end
			crews[crewId] = crew
			return crew
		end)
	end)
	if not success then
		warn("[Crews] " .. tostring(failure))
		return false, "Crew service is busy. Try again."
	end
	if ok and extra == "disband" then
		crews[crewId] = nil
	end
	return ok, err, extra
end

local function refreshMembers(crewId: string)
	for _, p in Players:GetPlayers() do
		local d = data(p)
		if d and d.crew.id == crewId then
			S.Social.refreshNameplate(p)
			S.State.dirty(p)
		end
	end
end

local function clear(player: Player)
	local d = data(player)
	if d then
		d.crew.id = ""
		S.Social.refreshNameplate(player)
		S.State.dirty(player)
	end
end

function CrewService.tag(player: Player): string?
	local crew = crewOf(player)
	return crew and crew.tag
end

function CrewService.view(player: Player)
	local crew = crewOf(player)
	if not crew then
		local invite = invites[player]
		if invite and invite.expires > os.clock() and crews[invite.crewId] then
			local c = crews[invite.crewId]
			return { invite = { name = c.name, tag = c.tag, from = invite.from.DisplayName } }
		end
		return nil
	end
	local members = {}
	for id, m in crew.members do
		table.insert(
			members,
			{
				userId = tonumber(id),
				name = m.name,
				role = m.role,
				online = Players:GetPlayerByUserId(tonumber(id) :: number) ~= nil,
			}
		)
	end
	table.sort(members, function(a, b)
		local rank = { owner = 3, officer = 2, member = 1 }
		if rank[a.role] ~= rank[b.role] then
			return rank[a.role] > rank[b.role]
		end
		return a.name < b.name
	end)
	return {
		id = crew.id,
		name = crew.name,
		tag = crew.tag,
		rep = crew.rep + (pendingRep[crew.id] or 0),
		members = members,
		myRole = CrewEngine.role(crew, player.UserId),
	}
end

-- Is a crewmate within `radius` studs? (+5% job pay when working near your crew)
function CrewService.crewmateNearby(player: Player, radius: number): boolean
	local d = data(player)
	local pos = S.Zone.rootPosition(player)
	if not d or d.crew.id == "" or not pos then
		return false
	end
	for _, other in Players:GetPlayers() do
		local od = other ~= player and data(other)
		if od and od.crew.id == d.crew.id then
			local op = S.Zone.rootPosition(other)
			if op and (op - pos).Magnitude <= radius then
				return true
			end
		end
	end
	return false
end

function CrewService.contribute(player: Player, rep: number)
	local d = data(player)
	if d and d.crew.id ~= "" and rep > 0 then
		pendingRep[d.crew.id] = (pendingRep[d.crew.id] or 0) + rep
	end
end

local function flushRep()
	local pending = pendingRep
	pendingRep = {}
	for crewId, amount in pending do
		local ok = mutate(crewId, function(crew)
			crew.rep = (crew.rep or 0) + math.floor(amount)
			return true
		end)
		if not ok and crews[crewId] then
			pendingRep[crewId] = (pendingRep[crewId] or 0) + amount -- retry later
		end
	end
end

local function loadCrew(player: Player, d)
	if d.crew.id == "" or not store then
		return
	end
	local ok, crew = pcall(function()
		return store:GetAsync(d.crew.id)
	end)
	if not ok then
		return -- keep membership; try again next session
	end
	if not crew or crew.disbanded or not crew.members[tostring(player.UserId)] then
		d.crew.id = ""
		S.State.notify(
			player,
			{ kind = "info", title = "Crew", text = "You are no longer in your old crew." }
		)
		return
	end
	crews[crew.id] = crew
end

function CrewService:Init(services)
	S = services
	local ok, s = pcall(function()
		return DataStoreService:GetDataStore("Halcyon_Crews_v1")
	end)
	if ok then
		store = s
	end
end

function CrewService:Start()
	S.Data.ProfileLoaded:Connect(function(player, profile)
		loadCrew(player, profile.data)
		S.Social.refreshNameplate(player)
		S.State.dirty(player)
	end)
	Players.PlayerRemoving:Connect(function(p)
		invites[p] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(120)
			flushRep()
		end
	end)
	game:BindToClose(flushRep)

	local Schema = S.Net.Schema
	S.Net.handle("CreateCrew", { Schema.string(24), Schema.string(4) }, 0.5, 4, function(player, name, tag)
		local d = data(player)
		if not d then
			return false
		end
		if d.crew.id ~= "" then
			return false, "Leave your crew first."
		end
		if S.Economy.level(player) < CrewEngine.CreateLevel then
			return false, "Reach level " .. CrewEngine.CreateLevel .. " to start a crew."
		end
		if d.cash < CrewEngine.CreateCost then
			return false, "Starting a crew costs $25,000."
		end
		local ok, cleanName, cleanTag = CrewEngine.validate(name, tag)
		if not ok then
			return false, cleanName
		end
		local filteredName = S.Vehicles.filterText(player, cleanName :: string)
		local filteredTag = S.Vehicles.filterText(player, cleanTag :: string)
		if filteredName ~= cleanName or filteredTag ~= cleanTag then
			return false, "That name isn't allowed."
		end
		local id = string.format("c%d_%d", player.UserId, os.time())
		local created = false
		local success = pcall(function()
			store:UpdateAsync(id, function(old)
				created = false
				if old then
					return nil
				end
				created = true
				return CrewEngine.new(
					id,
					cleanName :: string,
					cleanTag :: string,
					player.UserId,
					player.DisplayName,
					os.time()
				)
			end)
		end)
		if not success or not created then
			return false, "Couldn't create the crew. Try again."
		end
		S.Economy.spendCash(player, CrewEngine.CreateCost, "crew", "create")
		crews[id] = CrewEngine.new(
			id,
			cleanName :: string,
			cleanTag :: string,
			player.UserId,
			player.DisplayName,
			os.time()
		)
		d.crew.id = id
		S.Social.refreshNameplate(player)
		S.State.dirty(player)
		S.News.post(
			string.format("NEW CREW: %s founded [%s] %s", player.DisplayName, cleanTag, cleanName),
			"people"
		)
		return true
	end)

	S.Net.handle("CrewInvite", { Schema.integer(1, 2 ^ 53) }, 0.5, 3, function(player, userId)
		local crew = crewOf(player)
		local target = Players:GetPlayerByUserId(userId)
		if not crew or not CrewEngine.canInvite(crew, player.UserId) then
			return false, "Only crew owners and officers can invite."
		end
		local td = target and data(target)
		if not target or target == player or not td then
			return false, "That player isn't here."
		end
		if td.crew.id ~= "" then
			return false, target.DisplayName .. " is already in a crew."
		end
		invites[target] = { crewId = crew.id, from = player, expires = os.clock() + 120 }
		S.State.notify(
			target,
			{
				kind = "social",
				title = "Crew invite",
				text = player.DisplayName
					.. " invited you to ["
					.. crew.tag
					.. "] "
					.. crew.name
					.. ". Open Phone > Me to accept.",
			}
		)
		S.State.dirty(target)
		return true
	end)

	S.Net.handle("CrewRespond", { Schema.boolean() }, 0.5, 2, function(player, accept)
		local invite = invites[player]
		invites[player] = nil
		local d = data(player)
		if not invite or invite.expires < os.clock() or not d then
			S.State.dirty(player)
			return false, "That invite has expired."
		end
		if not accept then
			S.State.dirty(player)
			return true
		end
		if d.crew.id ~= "" then
			return false, "You're already in a crew."
		end
		local ok, err = mutate(invite.crewId, function(crew)
			return CrewEngine.join(crew, player.UserId, player.DisplayName, os.time())
		end)
		if not ok then
			return false, err
		end
		d.crew.id = invite.crewId
		refreshMembers(invite.crewId)
		return true
	end)

	S.Net.handle("CrewLeave", {}, 0.5, 2, function(player)
		local d = data(player)
		if not d or d.crew.id == "" then
			return false, "You're not in a crew."
		end
		local crewId = d.crew.id
		local ok, err = mutate(crewId, function(crew)
			local removed, why, disband = CrewEngine.remove(crew, player.UserId, player.UserId)
			return removed, why, if disband then "disband" else nil
		end)
		if not ok and err ~= "Crew not found." then
			return false, err
		end
		clear(player)
		refreshMembers(crewId)
		return true
	end)

	S.Net.handle("CrewKick", { Schema.integer(1, 2 ^ 53) }, 0.5, 2, function(player, userId)
		local d = data(player)
		if not d or d.crew.id == "" then
			return false
		end
		local crewId = d.crew.id
		local ok, err = mutate(crewId, function(crew)
			local removed, why = CrewEngine.remove(crew, player.UserId, userId)
			return removed, why
		end)
		if not ok then
			return false, err
		end
		local target = Players:GetPlayerByUserId(userId)
		if target then
			clear(target)
			S.State.notify(
				target,
				{ kind = "info", title = "Crew", text = "You were removed from the crew." }
			)
		end
		refreshMembers(crewId)
		return true
	end)

	S.Net.handle("CrewPromote", { Schema.integer(1, 2 ^ 53) }, 0.5, 2, function(player, userId)
		local d = data(player)
		if not d or d.crew.id == "" then
			return false
		end
		local ok, err = mutate(d.crew.id, function(crew)
			return CrewEngine.promote(crew, player.UserId, userId)
		end)
		if ok then
			refreshMembers(d.crew.id)
		end
		return ok, err
	end)
end

return CrewService
