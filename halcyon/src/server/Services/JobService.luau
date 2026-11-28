--!strict
-- Jobs: shifts, task generation, server-side step validation, payouts and co-op.
-- Arrival is detected by the server from the character's position (no client "I arrived"
-- remote to fake). Hold steps use server-side ProximityPrompts, timed by the server.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local JobEngine = require(Shared.Domain.JobEngine)
local Progression = require(Shared.Domain.Progression)
local JobsConfig = require(Shared.Config.Jobs)
local Kit = require(script.Parent.Parent.World.Kit)
local Telemetry = require(script.Parent.Telemetry)

local JobService = {}
local S: any

type Shift = {
	jobId: string,
	task: any?,
	district: string?,
	marker: BasePart?,
	helpers: { [Player]: boolean },
	nextAt: number,
}
local shifts: { [Player]: Shift } = {}

local function v3(p: Vector3)
	return { x = p.X, y = p.Y, z = p.Z }
end
local function toVector(p): Vector3
	return Vector3.new(p.x, p.y, p.z)
end

local function clearMarker(shift: Shift)
	if shift.marker then
		shift.marker:Destroy()
		shift.marker = nil
	end
end

local function currentStep(shift: Shift)
	return shift.task and shift.task.steps[shift.task.index]
end

local function pushStep(player: Player)
	S.State.dirty(player)
	S.Net.push(player, "JobStep", JobService.view(player))
end

local function resolver(player: Player)
	local origin = S.Zone.rootPosition(player) or Vector3.zero
	return function(spec: string)
		if spec == "random_location" or spec == "fire_site" then
			-- Pick an address that's a real trip away (150-900 studs).
			local best = S.World.randomAddress(nil)
			for _ = 1, 12 do
				local candidate = S.World.randomAddress(nil)
				local d = (candidate - origin).Magnitude
				if d > 150 and d < 900 then
					best = candidate
					break
				end
			end
			return v3(best)
		end
		local pos = S.World.location(spec)
		return v3(pos or origin)
	end
end

-- Builds the physical prompt for hold steps (fire, patient, rider).
local function buildHoldMarker(player: Player, shift: Shift)
	clearMarker(shift)
	local step = currentStep(shift)
	if not step or step.kind ~= "hold" or not step.pos then
		return
	end
	local job = JobEngine.Jobs[shift.jobId]
	local part = Kit.part({
		Name = "JobTarget",
		Size = Vector3.new(4, 4, 4),
		CFrame = CFrame.new(toVector(step.pos) + Vector3.new(0, 2, 0)),
		Transparency = 1,
		CanCollide = false,
		Parent = workspace,
	})
	if shift.jobId == "firefighter" then
		local fire = Instance.new("Fire")
		fire.Size = 14
		fire.Heat = 18
		fire.Parent = part
		local smoke = Instance.new("Smoke")
		smoke.RiseVelocity = 8
		smoke.Opacity = 0.15
		smoke.Parent = part
	end
	local prompt = Kit.prompt(part, step.label or "Work", job.name, step.seconds, 16)
	prompt.PromptButtonHoldBegan:Connect(function(who)
		JobService.input(who, player, "hold_start")
	end)
	prompt.Triggered:Connect(function(who)
		JobService.input(who, player, "hold_end")
	end)
	shift.marker = part
end

local function newTask(player: Player)
	local shift = shifts[player]
	if not shift then
		return
	end
	local start = S.Zone.rootPosition(player)
	shift.task = JobEngine.createTask(shift.jobId, {
		now = os.clock(),
		resolve = resolver(player),
		rng = S.World.rng(),
	}, start and v3(start))
	shift.helpers = {}
	local last = shift.task.steps[#shift.task.steps]
	shift.district = last.pos and S.World.districtAt(toVector(last.pos))
	buildHoldMarker(player, shift)
	pushStep(player)
end

local function finishTask(player: Player)
	local shift = shifts[player]
	local profile = S.Data.get(player)
	if not shift or not shift.task or not profile then
		return
	end
	local data = profile.data
	data.jobs[shift.jobId] = data.jobs[shift.jobId] or { xp = 0, tasks = 0 }
	local record = data.jobs[shift.jobId]
	local helpers = 0
	for helper in shift.helpers do
		if helper ~= player and helper.Parent then
			helpers += 1
		end
	end
	local cash, xp, rep = JobEngine.payout(shift.task, os.clock(), {
		jobLevel = Progression.jobLevel(record.xp),
		prosperity = S.Prosperity.payMultiplier(shift.district),
		event = S.Events.jobMultiplier(shift.jobId),
		vip = S.Monetization.hasPerk(player, "job_pay_10"),
		helpers = helpers,
	})
	record.xp += xp
	record.tasks += 1
	data.stats.jobsDone += 1
	S.Economy.grantCash(player, cash, "job", shift.jobId)
	S.Economy.addXp(player, xp)
	S.Economy.addRep(player, rep)
	S.Prosperity.contribute(shift.district, "job")
	S.State.notify(player, {
		kind = "pay",
		title = "+" .. cash,
		text = JobEngine.Jobs[shift.jobId].name
			.. (if helpers > 0 then string.format(" (crew bonus x%d)", helpers) else ""),
	})
	if data.stats.jobsDone == 1 then
		Telemetry.onboarding(player, "first_job")
	end
	S.Quests.event(player, { type = "job", job = shift.jobId })
	-- Helpers get a share for co-op jobs (full XP, half pay) - rewards teamwork.
	for helper in shift.helpers do
		if helper ~= player and helper.Parent and S.Data.get(helper) then
			S.Economy.grantCash(helper, math.floor(cash / 2), "job", shift.jobId)
			S.Economy.addXp(helper, xp)
			S.Economy.addRep(helper, rep)
			S.State.notify(
				helper,
				{ kind = "pay", title = "+" .. math.floor(cash / 2), text = "Helped " .. player.DisplayName }
			)
		end
	end
	clearMarker(shift)
	shift.task = nil
	shift.nextAt = os.clock() + 2.5
	pushStep(player)
end

-- `who` performed an action on `owner`'s task (they differ for co-op helpers).
function JobService.input(who: Player, owner: Player, kind: string, station: string?)
	local shift = shifts[owner]
	if not shift or not shift.task then
		return
	end
	local job = JobEngine.Jobs[shift.jobId]
	if who ~= owner then
		local helperShift = shifts[who]
		if not job.coop or not helperShift or helperShift.jobId ~= shift.jobId then
			return
		end
		shift.helpers[who] = true
	end
	local pos = S.Zone.rootPosition(who)
	if not pos then
		return
	end
	-- Helpers' positions don't feed the owner's travel-speed check.
	local input = { kind = kind, pos = v3(pos), station = station }
	if who ~= owner then
		shift.task.lastPos = nil
	end
	local ok, err, finished = JobEngine.advance(shift.task, input, os.clock())
	if finished and shift.task.done and ok then
		finishTask(owner)
	elseif finished then
		S.State.notify(owner, { kind = "warn", title = "Task failed", text = tostring(err) })
		clearMarker(shift)
		shift.task = nil
		shift.nextAt = os.clock() + 3
		pushStep(owner)
	elseif ok then
		local step = currentStep(shift)
		if step and step.kind == "hold" and not (shift.marker and shift.marker.Parent) then
			buildHoldMarker(owner, shift)
		elseif step and step.kind ~= "hold" then
			clearMarker(shift)
		end
		pushStep(owner)
	elseif err == "wrong station" then
		S.State.notify(
			owner,
			{ kind = "warn", title = "Wrong order", text = "Start again from the first item." }
		)
		pushStep(owner)
	end
end

function JobService.view(player: Player)
	local shift = shifts[player]
	if not shift then
		return nil
	end
	local step = currentStep(shift)
	local job = JobEngine.Jobs[shift.jobId]
	return {
		jobId = shift.jobId,
		name = job.name,
		step = step and {
			kind = step.kind,
			pos = step.pos,
			label = step.label,
			order = step.order,
			cursor = step.cursor,
			stations = step.stations,
			seconds = step.seconds,
			repeatLeft = step.repeatLeft,
		},
		index = shift.task and shift.task.index or 0,
		total = shift.task and #shift.task.steps or 0,
		startedAt = shift.task and shift.task.startedAt,
		waiting = shift.task == nil,
	}
end

function JobService.onShift(player: Player): string?
	local s = shifts[player]
	return s and s.jobId
end

local function endShift(player: Player)
	local shift = shifts[player]
	if shift then
		clearMarker(shift)
		shifts[player] = nil
		S.Vehicles.despawnJobVehicle(player)
		S.State.dirty(player)
		S.Net.push(player, "JobStep", nil)
	end
end

function JobService:Init(services)
	S = services
end

function JobService:Start()
	local Schema = S.Net.Schema
	S.Net.handle("StartShift", { Schema.id() }, 0.5, 2, function(player, jobId)
		if not JobEngine.Jobs[jobId] then
			return false, "unknown job"
		end
		endShift(player)
		shifts[player] = { jobId = jobId, helpers = {}, nextAt = 0 }
		local job = JobEngine.Jobs[jobId]
		if job.vehicle then
			S.Vehicles.spawnJobVehicle(player, job.vehicle)
		end
		newTask(player)
		S.State.notify(player, { kind = "job", title = job.name, text = "Shift started. Follow the marker." })
		return true
	end)
	S.Net.handle("EndShift", {}, 0.5, 2, function(player)
		endShift(player)
		return true
	end)
	-- Mechanic diagnostics are pressed in the UI; still position-checked on the server.
	S.Net.handle("JobStation", { Schema.string(24) }, 4, 6, function(player, station)
		local shift = shifts[player]
		if not shift or shift.jobId ~= "mechanic" then
			return false, "not on that job"
		end
		JobService.input(player, player, "station", station)
		return true
	end)

	-- Physical café stations
	local function hookStation(part: Instance)
		local prompt = part:FindFirstChildOfClass("ProximityPrompt")
		if not prompt then
			return
		end
		prompt.Triggered:Connect(function(player)
			local shift = shifts[player]
			if shift and shift.jobId == part:GetAttribute("Job") then
				JobService.input(player, player, "station", part:GetAttribute("Station"))
			else
				-- co-op: help any barista on shift nearby
				for owner, s in shifts do
					if owner ~= player and s.jobId == part:GetAttribute("Job") and shifts[player] then
						JobService.input(player, owner, "station", part:GetAttribute("Station"))
						break
					end
				end
			end
		end)
	end
	for _, p in CollectionService:GetTagged("JobStation") do
		hookStation(p)
	end

	Players.PlayerRemoving:Connect(endShift)

	-- Arrival detection + next task scheduling
	task.spawn(function()
		while true do
			task.wait(0.4)
			local now = os.clock()
			for player, shift in shifts do
				-- One player's problem must never stop the loop for everyone.
				local ok, err = pcall(function()
					if not shift.task then
						if now >= shift.nextAt then
							newTask(player)
						end
						return
					end
					if now - shift.task.startedAt > JobsConfig.MaxTaskSeconds then
						JobService.input(player, player, "arrive") -- expires the task
						return
					end
					local step = currentStep(shift)
					local pos = S.Zone.rootPosition(player)
					if step and pos and step.pos and (step.kind == "goto" or step.kind == "deliver") then
						if (pos - toVector(step.pos)).Magnitude <= JobsConfig.StepRadius - 2 then
							JobService.input(player, player, "arrive")
						end
					end
				end)
				if not ok then
					warn("[Jobs] " .. player.Name .. ": " .. tostring(err))
				end
			end
		end
	end)
end

return JobService
