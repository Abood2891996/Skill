--!strict
-- Race sessions: lobby -> countdown -> running -> finished. Pure logic, unit-tested.
-- The server feeds racer positions; checkpoints must be hit in order and no faster than
-- MaxSpeed allows between them (teleport protection).
local RaceEngine = {}
RaceEngine.__index = RaceEngine

export type Vec = { x: number, y: number, z: number }
export type Racer = {
	id: any,
	cp: number,
	lastT: number,
	lastPos: Vec?,
	finished: boolean,
	time: number?,
	dnf: boolean,
}

local function dist(a: Vec, b: Vec): number
	local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

-- def: { checkpoints = {{x,y,z}...}, timeLimit }, opts: { radius, maxSpeed, lobby, countdown }
function RaceEngine.new(def, opts, now: number)
	local cps = {}
	for i, c in def.checkpoints do
		cps[i] = { x = c[1], y = c[2], z = c[3] }
	end
	assert(#cps >= 2, "a race needs at least 2 checkpoints")
	return setmetatable({
		def = def,
		checkpoints = cps,
		opts = opts,
		state = "lobby",
		createdAt = now,
		startAt = nil :: number?,
		racers = {} :: { [any]: Racer },
		order = {} :: { any },
		finishOrder = {} :: { any },
	}, RaceEngine)
end

function RaceEngine:join(id: any, pos: Vec): (boolean, string?)
	if self.state ~= "lobby" then
		return false, "This race has already started."
	end
	if self.racers[id] then
		return false, "You're already in this race."
	end
	if dist(pos, self.checkpoints[1]) > self.opts.startRadius then
		return false, "Drive to the start line first."
	end
	self.racers[id] = { id = id, cp = 1, lastT = 0, lastPos = nil, finished = false, time = nil, dnf = false }
	table.insert(self.order, id)
	return true
end

function RaceEngine:leave(id: any)
	local r = self.racers[id]
	if r and not r.finished then
		r.dnf = true
	end
end

function RaceEngine:count(): number
	return #self.order
end

-- Moves lobby -> countdown when the lobby time is up; countdown -> running at startAt.
function RaceEngine:tick(now: number): string?
	if self.state == "lobby" and now - self.createdAt >= self.opts.lobby then
		self.state = "countdown"
		self.startAt = now + self.opts.countdown
		return "countdown"
	elseif self.state == "countdown" and now >= (self.startAt :: number) then
		self.state = "running"
		for _, r in self.racers do
			r.lastT = now
		end
		return "running"
	elseif self.state == "running" then
		local active = 0
		for _, r in self.racers do
			if not r.finished and not r.dnf then
				if now - (self.startAt :: number) > self.def.timeLimit then
					r.dnf = true
				else
					active += 1
				end
			end
		end
		if active == 0 then
			self.state = "finished"
			return "finished"
		end
	end
	return nil
end

-- Feed a racer's position. Returns "checkpoint", "finish" or nil.
function RaceEngine:update(id: any, pos: Vec, now: number): string?
	local r = self.racers[id]
	if self.state ~= "running" or not r or r.finished or r.dnf then
		return nil
	end
	local target = self.checkpoints[r.cp + 1]
	if not target or dist(pos, target) > self.opts.radius then
		return nil
	end
	local from = if r.cp == 1 then self.checkpoints[1] else self.checkpoints[r.cp]
	local minTime = dist(from, target) / self.opts.maxSpeed
	if now - r.lastT < minTime * 0.95 then
		return nil -- too fast to be real: ignore this hit
	end
	r.cp += 1
	r.lastT = now
	if r.cp >= #self.checkpoints then
		r.finished = true
		r.time = now - (self.startAt :: number)
		table.insert(self.finishOrder, id)
		return "finish"
	end
	return "checkpoint"
end

function RaceEngine:place(id: any): number?
	return table.find(self.finishOrder, id)
end

function RaceEngine:results()
	local list = {}
	for i, id in self.finishOrder do
		table.insert(list, { id = id, place = i, time = self.racers[id].time })
	end
	for _, id in self.order do
		if not table.find(self.finishOrder, id) then
			table.insert(list, { id = id, place = nil, time = nil })
		end
	end
	return list
end

return RaceEngine
