--!strict
-- Job task generation and server-side validation. Pure logic.
-- A task is a list of concrete steps. The client reports "I arrived", "I held the prompt",
-- "I pressed station X" - the server checks position, travel speed and timing for each.
local JobsConfig = require(script.Parent.Parent.Config.Jobs)
local Economy = require(script.Parent.Parent.Config.Economy)

local JobEngine = {}

export type Vec = { x: number, y: number, z: number }
export type Step = {
	kind: string,
	pos: Vec?,
	seconds: number?,
	label: string?,
	stations: { string }?,
	order: { string }?,
	cursor: number?,
	mistakes: number?,
	holdStartedAt: number?,
	timeBonus: number?,
	repeatLeft: number?,
}
export type Task = {
	jobId: string,
	steps: { Step },
	index: number,
	startedAt: number,
	lastPos: Vec?,
	lastTime: number,
	mistakes: number,
	done: boolean,
}
export type Ctx = {
	now: number,
	resolve: (spec: string) -> Vec, -- "hub", "random_location", "fire_site", or a location id
	rng: { range: (any, number, number) -> number },
}

local byId = {}
for _, job in JobsConfig.List do
	byId[job.id] = job
end
JobEngine.Jobs = byId

local function dist(a: Vec, b: Vec): number
	local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end
JobEngine.distance = dist

function JobEngine.createTask(jobId: string, ctx: Ctx, startPos: Vec?): Task?
	local job = byId[jobId]
	if not job then
		return nil
	end
	local steps = {}
	for _, template in job.steps do
		local step: Step = {
			kind = template.kind,
			seconds = template.seconds,
			label = template.label,
			timeBonus = template.timeBonus,
		}
		if template.at then
			local spec = if template.at == "hub" then job.hub else template.at
			step.pos = ctx.resolve(spec)
		end
		if template.kind == "sequence" then
			local stations = template.stations
			local length = template.orderLength or #stations
			local order = {}
			if template.orderLength then
				for i = 1, length do
					order[i] = stations[ctx.rng:range(1, #stations)]
				end
			else
				order = table.clone(stations)
			end
			step.stations = stations
			step.order = order
			step.cursor = 1
			step.mistakes = 0
		end
		if template.repeatCount then
			step.repeatLeft = template.repeatCount
		end
		table.insert(steps, step)
	end
	-- Hold/sequence steps without their own position happen where the previous step was.
	local lastPos: Vec? = startPos
	for _, step in steps do
		if step.pos then
			lastPos = step.pos
		else
			step.pos = lastPos
		end
	end
	return {
		jobId = jobId,
		steps = steps,
		index = 1,
		startedAt = ctx.now,
		lastPos = startPos,
		lastTime = ctx.now,
		mistakes = 0,
		done = false,
	}
end

-- Checks a reported position is near the step and physically reachable since last check.
local function validatePosition(task: Task, step: Step, pos: Vec, now: number): (boolean, string?)
	if step.pos and dist(pos, step.pos) > JobsConfig.StepRadius then
		return false, "too far from objective"
	end
	if task.lastPos then
		local elapsed = math.max(now - task.lastTime, 0.05)
		local speed = dist(pos, task.lastPos) / elapsed
		if speed > JobsConfig.MaxTravelSpeed then
			return false, "moved impossibly fast"
		end
	end
	return true
end

-- input.kind: "arrive" | "hold_start" | "hold_end" | "station"
-- Returns ok, err, finished
function JobEngine.advance(
	task: Task,
	input: { kind: string, pos: Vec?, station: string? },
	now: number
): (boolean, string?, boolean)
	if task.done then
		return false, "task finished", true
	end
	if now - task.startedAt > JobsConfig.MaxTaskSeconds then
		task.done = true
		return false, "task expired", true
	end
	local step = task.steps[task.index]
	local pos = input.pos

	local function nextStep()
		if pos then
			task.lastPos = pos
		end
		task.lastTime = now
		task.index += 1
		if task.index > #task.steps then
			task.done = true
			return true, nil, true
		end
		return true, nil, false
	end

	if step.kind == "goto" or step.kind == "deliver" then
		if input.kind ~= "arrive" or not pos then
			return false, "expected arrival", false
		end
		local ok, err = validatePosition(task, step, pos, now)
		if not ok then
			return false, err, false
		end
		return nextStep()
	elseif step.kind == "hold" then
		if not pos then
			return false, "missing position", false
		end
		local ok, err = validatePosition(task, step, pos, now)
		if not ok then
			return false, err, false
		end
		if input.kind == "hold_start" then
			step.holdStartedAt = now
			task.lastPos = pos
			task.lastTime = now
			return true, nil, false
		elseif input.kind == "hold_end" then
			if not step.holdStartedAt or now - step.holdStartedAt < (step.seconds or 0) - 0.15 then
				return false, "held too briefly", false
			end
			step.holdStartedAt = nil
			if step.repeatLeft and step.repeatLeft > 1 then
				step.repeatLeft -= 1
				task.lastPos = pos
				task.lastTime = now
				return true, nil, false
			end
			return nextStep()
		end
		return false, "expected hold", false
	elseif step.kind == "sequence" then
		if input.kind ~= "station" or type(input.station) ~= "string" then
			return false, "expected station", false
		end
		if pos then
			local ok, err = validatePosition(task, step, pos, now)
			if not ok then
				return false, err, false
			end
		end
		local order = step.order :: { string }
		if order[step.cursor :: number] == input.station then
			step.cursor = (step.cursor :: number) + 1
			if (step.cursor :: number) > #order then
				return nextStep()
			end
			return true, nil, false
		end
		-- Wrong station: start the order again. Mistakes reduce the tip.
		step.mistakes = (step.mistakes :: number) + 1
		task.mistakes += 1
		step.cursor = 1
		return false, "wrong station", false
	end
	return false, "unknown step", false
end

export type PayoutModifiers = {
	jobLevel: number,
	prosperity: number?, -- multiplier from district prosperity
	event: number?, -- multiplier from active world event
	vip: boolean?,
	helpers: number?, -- other players who helped (co-op jobs)
	tip: number?, -- taxi rider tip multiplier (1.0 - 1.4)
	crew: boolean?, -- a crewmate is working nearby (+5%)
}

-- Returns cash, xp, rep for a finished task.
function JobEngine.payout(task: Task, now: number, mods: PayoutModifiers): (number, number, number)
	local job = byId[task.jobId]
	local mult = 1 + Economy.JobLevelPayBonus * (math.clamp(mods.jobLevel, 1, Economy.JobMaxLevel) - 1)
	-- Speed bonus: up to +50% if finished well inside the time target.
	for _, step in task.steps do
		if step.timeBonus then
			local elapsed = now - task.startedAt
			mult *= 1 + 0.5 * math.clamp(1 - elapsed / step.timeBonus, 0, 1)
			break
		end
	end
	-- Precision: each mistake trims 10% (max -40%).
	mult *= 1 - math.min(task.mistakes * 0.1, 0.4)
	mult *= mods.prosperity or 1
	mult *= mods.event or 1
	if mods.vip then
		mult *= 1.1
	end
	mult *= math.clamp(mods.tip or 1, 1, 1.5)
	if mods.crew then
		mult *= 1.05
	end
	local helpers = math.min(mods.helpers or 0, JobsConfig.CoopMaxHelpers)
	if job.coop and helpers > 0 then
		mult *= 1 + JobsConfig.CoopBonusPerHelper * helpers
	end
	local cash = math.floor(job.basePay * mult + 0.5)
	local xp = math.floor(job.xp * (1 + 0.05 * helpers) + 0.5)
	return cash, xp, job.repPerTask
end

return JobEngine
