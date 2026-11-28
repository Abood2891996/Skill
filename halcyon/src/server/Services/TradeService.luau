--!strict
-- Safe vehicle trading (rules in Domain/TradeEngine). Both players must stand close
-- together, both must be level 5+, and both saves are written right after the swap.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local TradeEngine = require(Shared.Domain.TradeEngine)
local VehiclesConfig = require(Shared.Config.Vehicles)
local Telemetry = require(script.Parent.Telemetry)

local TradeService = {}
local S: any
local defs = {}
for _, v in VehiclesConfig.List do
	defs[v.id] = v
end
local trades: { [Player]: any } = {}
local requests: { [Player]: { from: Player, expires: number } } = {}
local logStore: any = nil
local NEAR = 40

local function data(p: Player)
	local profile = S.Data.get(p)
	return profile and profile.data
end

local function near(a: Player, b: Player, radius: number): boolean
	local pa, pb = S.Zone.rootPosition(a), S.Zone.rootPosition(b)
	return pa ~= nil and pb ~= nil and (pa - pb).Magnitude <= radius
end

local function viewFor(trade, me: Player)
	local other = trade:other(me)
	return {
		with = other.DisplayName,
		mine = trade.offers[me],
		theirs = trade.offers[other],
		myReady = trade.ready[me],
		theirReady = trade.ready[other],
		state = trade.state,
		confirmIn = if trade.confirmAt then math.max(0, trade.confirmAt - os.clock()) else nil,
	}
end

local function push(trade)
	for _, p in { trade.a, trade.b } do
		if p.Parent then
			S.Net.push(p, "Trade", viewFor(trade, p))
		end
	end
end

local function close(trade, reason: string?)
	for _, p in { trade.a, trade.b } do
		if trades[p] == trade then
			trades[p] = nil
		end
		if p.Parent then
			S.Net.push(p, "Trade", nil)
			if reason then
				S.State.notify(p, { kind = "info", title = "Trade", text = reason })
			end
		end
	end
	if trade.state ~= "done" then
		trade:cancel()
	end
end

local function execute(trade)
	local a, b = trade.a, trade.b
	local da, db = data(a), data(b)
	if not da or not db then
		close(trade, "Trade cancelled.")
		return
	end
	S.Vehicles.despawn(a)
	S.Vehicles.despawn(b)
	local ok, err = trade:apply(da, db, defs, S.Vehicles.capacity(a), S.Vehicles.capacity(b))
	if not ok then
		close(trade, err)
		return
	end
	-- Persist both sides immediately.
	S.Data.save(a)
	S.Data.save(b)
	local offerA, offerB = table.clone(trade.offers[a]), table.clone(trade.offers[b])
	task.spawn(function()
		if logStore then
			pcall(function()
				logStore:SetAsync(string.format("t%d_%d_%d", a.UserId, b.UserId, os.time()), {
					a = tostring(a.UserId),
					b = tostring(b.UserId),
					gaveA = table.concat(offerA, ","),
					gaveB = table.concat(offerB, ","),
					time = os.time(),
				})
			end)
		end
	end)
	Telemetry.custom(a, "TradeCompleted", 1)
	Telemetry.custom(b, "TradeCompleted", 1)
	S.State.dirty(a)
	S.State.dirty(b)
	close(trade, "Trade complete! Check your garage.")
end

function TradeService:Init(services)
	S = services
	local ok, s = pcall(function()
		return DataStoreService:GetDataStore("Halcyon_TradeLog_v1")
	end)
	if ok then
		logStore = s
	end
end

function TradeService:Start()
	local Schema = S.Net.Schema
	local function eligible(p: Player): (boolean, string?)
		if trades[p] then
			return false, "Already trading."
		end
		if S.Economy.level(p) < TradeEngine.MinLevel then
			return false, "Trading unlocks at level " .. TradeEngine.MinLevel .. "."
		end
		return true
	end

	S.Net.handle("TradeRequest", { Schema.integer(1, 2 ^ 53) }, 0.3, 2, function(player, userId)
		local target = Players:GetPlayerByUserId(userId)
		if not target or target == player or not data(target) then
			return false, "That player isn't here."
		end
		local ok, err = eligible(player)
		if not ok then
			return false, err
		end
		local ok2, err2 = eligible(target)
		if not ok2 then
			return false, target.DisplayName .. ": " .. tostring(err2)
		end
		if not near(player, target, NEAR) then
			return false, "Stand next to them to trade."
		end
		requests[target] = { from = player, expires = os.clock() + 30 }
		S.Net.push(target, "TradeRequest", { from = player.DisplayName, userId = player.UserId })
		return true
	end)

	S.Net.handle("TradeRespond", { Schema.boolean() }, 0.5, 2, function(player, accept)
		local req = requests[player]
		requests[player] = nil
		if not req or req.expires < os.clock() or not req.from.Parent then
			return false, "That request expired."
		end
		if not accept then
			S.State.notify(
				req.from,
				{ kind = "info", title = "Trade", text = player.DisplayName .. " declined." }
			)
			return true
		end
		if trades[player] or trades[req.from] or not near(player, req.from, NEAR) then
			return false, "Can't start the trade now."
		end
		local trade = TradeEngine.new(req.from, player)
		trades[player] = trade
		trades[req.from] = trade
		push(trade)
		return true
	end)

	S.Net.handle("TradeOffer", { Schema.string(200) }, 2, 4, function(player, csv)
		local trade = trades[player]
		local d = data(player)
		if not trade or not d then
			return false, "No trade open."
		end
		local items = {}
		for id in csv:gmatch("[%w_]+") do
			table.insert(items, id)
		end
		local ok, err = trade:setOffer(player, items, d, defs)
		push(trade)
		return ok, err
	end)

	S.Net.handle("TradeReady", { Schema.boolean() }, 2, 4, function(player, ready)
		local trade = trades[player]
		if not trade then
			return false, "No trade open."
		end
		local ok, err = trade:setReady(player, ready, os.clock())
		push(trade)
		return ok, err
	end)

	S.Net.handle("TradeCancel", {}, 1, 2, function(player)
		local trade = trades[player]
		if trade then
			close(trade, player.DisplayName .. " cancelled the trade.")
		end
		return true
	end)

	Players.PlayerRemoving:Connect(function(p)
		requests[p] = nil
		local trade = trades[p]
		if trade then
			close(trade, "The other player left.")
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.25)
			local seen = {}
			for _, trade in trades do
				if not seen[trade] then
					seen[trade] = true
					local ok, err = pcall(function()
						if not near(trade.a, trade.b, NEAR * 1.5) then
							close(trade, "You walked too far apart.")
						elseif trade:tick(os.clock()) == "execute" then
							execute(trade)
						elseif trade.state == "confirming" then
							push(trade)
						end
					end)
					if not ok then
						warn("[Trade] " .. tostring(err))
						close(trade, "Trade cancelled.")
					end
				end
			end
		end
	end)
end

return TradeService
