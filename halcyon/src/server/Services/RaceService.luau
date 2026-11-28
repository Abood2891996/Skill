--!strict
-- Street and boat races. Join at the start line in your own vehicle; after a short lobby
-- (so friends can join) a countdown starts. Checkpoints are validated on the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local RacesConfig = require(Shared.Config.Races)
local RaceEngine = require(Shared.Domain.RaceEngine)
local Format = require(Shared.Util.Format)

local RaceService = {}
local S: any

local byId = {}
for _, r in RacesConfig.List do
	byId[r.id] = r
end
local sessions: { [string]: any } = {}
local racing: { [Player]: string } = {}
local serverRecords: { [string]: number } = {}

local OPTS = {
	radius = RacesConfig.CheckpointRadius,
	maxSpeed = RacesConfig.MaxSpeed,
	lobby = RacesConfig.LobbySeconds,
	countdown = RacesConfig.CountdownSeconds,
	startRadius = RacesConfig.StartRadius,
}

local function v3(p: Vector3)
	return { x = p.X, y = p.Y, z = p.Z }
end

local function stateFor(player: Player, session, extra: { [string]: any }?)
	local r = session.racers[player]
	local view = {
		raceId = session.def.id,
		name = session.def.name,
		state = session.state,
		cp = r and r.cp or 1,
		total = #session.checkpoints,
		checkpoints = session.def.checkpoints,
		racers = session:count(),
		startIn = if session.state == "countdown"
			then math.max(0, (session.startAt :: number) - os.clock())
			else nil,
		lobbyIn = if session.state == "lobby"
			then math.max(0, session.opts.lobby - (os.clock() - session.createdAt))
			else nil,
		elapsed = if session.state == "running" then os.clock() - (session.startAt :: number) else nil,
	}
	for k, v in extra or {} do
		view[k] = v
	end
	return view
end

local function pushAll(session, extra)
	for id in session.racers do
		local player = id :: Player
		if player.Parent then
			S.Net.push(player, "RaceState", stateFor(player, session, extra))
		end
	end
end

local function reward(player: Player, session)
	local profile = S.Data.get(player)
	if not profile then
		return
	end
	local d = profile.data
	local def = session.def
	local r = session.racers[player]
	local place = session:place(player)
	local multiplayer = session:count() >= 2
	local prize = if multiplayer
			and place
			and RacesConfig.PlaceRewards[place]
		then RacesConfig.PlaceRewards[place]
		else RacesConfig.FinishReward
	local record = d.races[def.id] or { best = 0, gold = false, runs = 0 }
	d.races[def.id] = record
	record.runs += 1
	local cash = prize.cash
	local notes = {}
	if record.best == 0 or r.time < record.best then
		if record.best ~= 0 then
			cash += RacesConfig.PersonalBestBonus
			table.insert(notes, "new personal best")
		end
		record.best = math.floor(r.time * 100) / 100
	end
	if r.time <= def.gold and not record.gold then
		record.gold = true
		cash += RacesConfig.GoldMedalBonus
		table.insert(notes, "GOLD MEDAL")
		local golds = 0
		for _, rec in d.races do
			if rec.gold then
				golds += 1
			end
		end
		if golds == #RacesConfig.List then
			S.Economy.applyReward(player, { title = "title_racer" }, "event")
		end
	end
	S.Economy.grantCash(player, cash, "event", def.id)
	S.Economy.addRep(player, prize.rep)
	S.Quests.event(player, { type = "race", race = def.id })
	S.Cup.add(player, "race")
	local timeText = string.format("%.2fs", r.time)
	S.State.notify(player, {
		kind = "event",
		title = (if place and multiplayer then "#" .. place .. "  " else "") .. def.name .. "  " .. timeText,
		text = "+" .. Format.cash(cash) .. (if #notes > 0 then " · " .. table.concat(notes, " · ") else ""),
	})
	if not serverRecords[def.id] or r.time < serverRecords[def.id] then
		serverRecords[def.id] = r.time
		if multiplayer or r.time <= def.gold then
			S.News.post(
				string.format("TRACK RECORD: %s sets %s on the %s", player.DisplayName, timeText, def.name),
				"people"
			)
		end
	end
	S.State.dirty(player)
end

function RaceService.leave(player: Player)
	local id = racing[player]
	if id and sessions[id] then
		sessions[id]:leave(player)
	end
	racing[player] = nil
	S.Net.push(player, "RaceState", nil)
end

function RaceService.view(player: Player)
	local id = racing[player]
	return id and sessions[id] and stateFor(player, sessions[id])
end

function RaceService:Init(services)
	S = services
end

function RaceService:Start()
	local Schema = S.Net.Schema
	S.Net.handle("JoinRace", { Schema.id() }, 0.5, 2, function(player, raceId)
		local def = byId[raceId]
		if not def then
			return false, "Unknown race."
		end
		if racing[player] then
			return false, "You're already in a race."
		end
		if S.Jobs.onShift(player) then
			return false, "End your shift first."
		end
		if not S.Vehicles.isDriving(player, def.kind == "boat") then
			return false,
				if def.kind == "boat"
					then "Drive your own boat to the start."
					else "Drive your own car or bike to the start."
		end
		local pos = S.Zone.rootPosition(player)
		if not pos then
			return false, "No character."
		end
		local session = sessions[raceId]
		if session and session.state ~= "lobby" then
			return false, "A race is under way. Next one starts when it ends."
		end
		if not session then
			session = RaceEngine.new(def, OPTS, os.clock())
			sessions[raceId] = session
		end
		local ok, err = session:join(player, v3(pos))
		if not ok then
			if session:count() == 0 then
				sessions[raceId] = nil
			end
			return false, err
		end
		racing[player] = raceId
		pushAll(session)
		-- Invite nearby players with a toast
		for _, other in Players:GetPlayers() do
			if other ~= player and not racing[other] then
				local otherPos = S.Zone.rootPosition(other)
				if otherPos and (otherPos - pos).Magnitude < 300 then
					S.State.notify(
						other,
						{
							kind = "event",
							title = def.name .. " lobby",
							text = player.DisplayName .. " is racing - join at the start line!",
						}
					)
				end
			end
		end
		return true
	end)
	S.Net.handle("LeaveRace", {}, 1, 2, function(player)
		RaceService.leave(player)
		return true
	end)

	Players.PlayerRemoving:Connect(RaceService.leave)

	task.spawn(function()
		while true do
			task.wait(0.2)
			local now = os.clock()
			for raceId, session in sessions do
				local ok, err = pcall(function()
					local ev = session:tick(now)
					if ev == "countdown" or ev == "running" then
						pushAll(session)
					end
					if session.state == "running" then
						for id, racer in session.racers do
							local player = id :: Player
							if not player.Parent then
								session:leave(player)
							elseif not racer.finished and not racer.dnf then
								-- leaving your vehicle disqualifies you
								if not S.Vehicles.isDriving(player, session.def.kind == "boat") then
									session:leave(player)
									S.State.notify(
										player,
										{
											kind = "warn",
											title = "Disqualified",
											text = "You left your vehicle.",
										}
									)
									racing[player] = nil
									S.Net.push(player, "RaceState", nil)
								else
									local pos = S.Zone.rootPosition(player)
									local result = pos and session:update(player, v3(pos), now)
									if result == "checkpoint" then
										S.Net.push(player, "RaceState", stateFor(player, session))
									elseif result == "finish" then
										reward(player, session)
										racing[player] = nil
										S.Net.push(
											player,
											"RaceState",
											stateFor(
												player,
												session,
												{ finishedTime = racer.time, place = session:place(player) }
											)
										)
									end
								end
							end
						end
					end
					if session.state == "finished" then
						for id in session.racers do
							if racing[id :: Player] == raceId then
								racing[id :: Player] = nil
								S.Net.push(id :: Player, "RaceState", nil)
							end
						end
						sessions[raceId] = nil
					end
				end)
				if not ok then
					warn("[Races] " .. raceId .. ": " .. tostring(err))
					sessions[raceId] = nil
				end
			end
		end
	end)
end

return RaceService
