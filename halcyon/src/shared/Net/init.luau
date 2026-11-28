--!strict
-- Client-side networking helper. One RemoteFunction ("Request") for client -> server
-- actions, one RemoteEvent ("Push") for server -> client updates. The server validates
-- every request (Server/Services/NetService); the client never decides outcomes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}

local folder: Folder? = nil
local listeners: { [string]: { (...any) -> () } } = {}

local function getFolder(): Folder
	if not folder then
		folder = ReplicatedStorage:WaitForChild("Net") :: Folder
	end
	return folder :: Folder
end

-- Returns ok, result... Never throws.
function Net.request(action: string, ...: any): (boolean, ...any)
	assert(RunService:IsClient(), "Net.request is client-only")
	local remote = getFolder():WaitForChild("Request") :: RemoteFunction
	local results = table.pack(pcall(remote.InvokeServer, remote, action, ...))
	if not results[1] then
		return false, "network error"
	end
	return table.unpack(results, 2, results.n)
end

function Net.on(event: string, fn: (...any) -> ())
	assert(RunService:IsClient(), "Net.on is client-only")
	if not listeners[event] then
		listeners[event] = {}
	end
	table.insert(listeners[event], fn)
end

if RunService:IsClient() then
	task.spawn(function()
		local push = getFolder():WaitForChild("Push") :: RemoteEvent
		push.OnClientEvent:Connect(function(event: string, ...)
			for _, fn in listeners[event] or {} do
				task.spawn(fn, ...)
			end
		end)
	end)
end

return Net
