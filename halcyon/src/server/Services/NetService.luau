--!strict
-- Every client -> server action is registered here with an argument schema and a rate
-- limit. Handlers only run when both pass. Handlers return (ok, result) to the client.
-- Errors inside handlers are caught and logged; the client gets a generic failure.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage.Shared
local Schema = require(Shared.Util.Schema)
local RateLimiter = require(Shared.Util.RateLimiter)

local NetService = {}

type Handler = {
	check: (...any) -> (boolean, string?),
	limiter: any,
	fn: (player: Player, ...any) -> (boolean, any?),
}

local handlers: { [string]: Handler } = {}
local push: RemoteEvent
local globalLimiter = RateLimiter.new(25, 40) -- across all actions per player
local strikes: { [number]: number } = {}

NetService.Schema = Schema

function NetService:Init()
	local folder = Instance.new("Folder")
	folder.Name = "Net"
	local request = Instance.new("RemoteFunction")
	request.Name = "Request"
	request.Parent = folder
	push = Instance.new("RemoteEvent")
	push.Name = "Push"
	push.Parent = folder
	folder.Parent = ReplicatedStorage

	request.OnServerInvoke = function(player: Player, action: any, ...: any)
		if type(action) ~= "string" then
			return false, "bad request"
		end
		local handler = handlers[action]
		if not handler then
			return false, "unknown action"
		end
		if not globalLimiter:allow(player.UserId) or not handler.limiter:allow(player.UserId) then
			return false, "slow down"
		end
		local valid, why = handler.check(...)
		if not valid then
			-- Malformed input never comes from the real client; count strikes.
			strikes[player.UserId] = (strikes[player.UserId] or 0) + 1
			if (strikes[player.UserId] :: number) >= 30 then
				player:Kick("Connection problem detected. Please rejoin.")
			end
			warn(string.format("[Net] %s rejected %s: %s", player.Name, action, tostring(why)))
			return false, "invalid request"
		end
		local ok, success, result = pcall(handler.fn, player, ...)
		if not ok then
			warn(string.format("[Net] handler %s errored: %s", action, tostring(success)))
			return false, "server error"
		end
		return success, result
	end

	Players.PlayerRemoving:Connect(function(player)
		strikes[player.UserId] = nil
		globalLimiter:reset(player.UserId)
		for _, h in handlers do
			h.limiter:reset(player.UserId)
		end
	end)
end

-- rate: requests per second, burst: short spikes allowed
function NetService.handle(
	action: string,
	checkers: { Schema.Checker },
	rate: number,
	burst: number,
	fn: (Player, ...any) -> (boolean, any?)
)
	assert(handlers[action] == nil, "duplicate handler " .. action)
	handlers[action] = { check = Schema.args(checkers), limiter = RateLimiter.new(rate, burst), fn = fn }
end

-- Names of every registered action (used by tests to fuzz each one).
function NetService.actions(): { string }
	local list = {}
	for name in handlers do
		table.insert(list, name)
	end
	table.sort(list)
	return list
end

function NetService.push(player: Player, event: string, ...: any)
	push:FireClient(player, event, ...)
end

function NetService.broadcast(event: string, ...: any)
	push:FireAllClients(event, ...)
end

return NetService
