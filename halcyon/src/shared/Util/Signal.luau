--!strict
-- Minimal synchronous signal. Pure Luau: no Roblox API, so it runs in unit tests too.
local Signal = {}
Signal.__index = Signal

export type Connection = { Disconnect: (self: Connection) -> (), Connected: boolean }

function Signal.new()
	return setmetatable({ _handlers = {} :: { [number]: any } }, Signal)
end

function Signal:Connect(fn: (...any) -> ())
	local handler = { fn = fn, Connected = true }
	table.insert(self._handlers, handler)
	local signal = self
	function handler.Disconnect(h)
		h.Connected = false
		local index = table.find(signal._handlers, h)
		if index then
			table.remove(signal._handlers, index)
		end
	end
	return handler
end

function Signal:Fire(...: any)
	-- Copy so handlers can disconnect while firing.
	for _, handler in table.clone(self._handlers) do
		if handler.Connected then
			handler.fn(...)
		end
	end
end

function Signal:DisconnectAll()
	for _, handler in self._handlers do
		handler.Connected = false
	end
	table.clear(self._handlers)
end

return Signal
