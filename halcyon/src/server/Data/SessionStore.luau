--!strict
-- Session-locked player data store.
--
-- Why not a third-party module? ProfileStore (loleris, Apache-2.0) is excellent and is the
-- recommended drop-in replacement (see docs/ARCHITECTURE.md). This build environment could
-- not download it, so this module implements the same core guarantees with injectable
-- dependencies, which lets every failure path be unit-tested on the Luau VM:
--
--  * Session lock: a profile can be loaded by only one server at a time. A lock older than
--    `lockTimeout` (server died without releasing) is taken over.
--  * Heartbeat: every autosave refreshes the lock.
--  * Lock theft detection: if another server took the lock, this server stops writing
--    (prevents item duplication through rejoining).
--  * Atomic writes via UpdateAsync, retries with backoff, safe cancel on failure.
--  * Receipt ledger stored with the data so purchase grants and their record save together.
local TableUtil = require(game:GetService("ReplicatedStorage").Shared.Util.TableUtil)

local SessionStore = {}
SessionStore.__index = SessionStore

export type Deps = {
	dataStore: any, -- object with :UpdateAsync(key, transform)
	template: { [string]: any },
	jobId: string,
	now: () -> number,
	sleep: (seconds: number) -> (),
	lockTimeout: number?,
	loadAttempts: number?,
	saveAttempts: number?,
	log: ((string) -> ())?,
}

export type Profile = {
	key: string,
	data: any,
	receipts: { [string]: number }, -- purchaseId -> unix time (persisted)
	confirmed: { [string]: boolean }, -- receipts known to be written to the DataStore
	active: boolean,
	lost: boolean,
	lastSave: number,
}

local MAX_RECEIPTS = 200

function SessionStore.new(deps: Deps)
	return setmetatable({
		deps = deps,
		lockTimeout = deps.lockTimeout or 180,
		loadAttempts = deps.loadAttempts or 8,
		saveAttempts = deps.saveAttempts or 3,
		log = deps.log or function(_) end,
	}, SessionStore)
end

local function trimReceipts(receipts: { [string]: number })
	local list = {}
	for id, t in receipts do
		table.insert(list, { id = id, t = t })
	end
	if #list <= MAX_RECEIPTS then
		return
	end
	table.sort(list, function(a, b)
		return a.t > b.t
	end)
	for i = MAX_RECEIPTS + 1, #list do
		receipts[list[i].id] = nil
	end
end

-- Loads and locks a profile. Returns profile or nil + reason.
function SessionStore:load(key: string): (Profile?, string?)
	local deps = self.deps
	for attempt = 1, self.loadAttempts do
		local lockedByOther = false
		local result: any = nil
		local ok, err = pcall(function()
			deps.dataStore:UpdateAsync(key, function(old)
				lockedByOther = false -- the transform can run more than once
				local record = old or { data = nil, meta = {} }
				record.meta = record.meta or {}
				local lock = record.meta.lock
				local now = deps.now()
				if lock and lock.job ~= deps.jobId and now - lock.time < self.lockTimeout then
					lockedByOther = true
					return nil -- cancel the write; do not touch the record
				end
				record.meta.lock = { job = deps.jobId, time = now }
				record.meta.loads = (record.meta.loads or 0) + 1
				result = record
				return record
			end)
		end)
		if ok and result and not lockedByOther then
			local data = result.data or TableUtil.deepCopy(deps.template)
			TableUtil.reconcile(data, deps.template)
			local receipts = result.meta.receipts or {}
			local confirmed = {}
			for id in receipts do
				confirmed[id] = true
			end
			return {
				key = key,
				data = data,
				receipts = receipts,
				confirmed = confirmed,
				active = true,
				lost = false,
				lastSave = deps.now(),
			}
		end
		if not ok then
			self.log(
				string.format("[SessionStore] load %s attempt %d failed: %s", key, attempt, tostring(err))
			)
		else
			self.log(
				string.format("[SessionStore] %s is locked by another server (attempt %d)", key, attempt)
			)
		end
		if attempt < self.loadAttempts then
			deps.sleep(math.min(2 * attempt, 10))
		end
	end
	return nil, "could not load data (locked or DataStore unavailable)"
end

-- Writes the profile. `release` unlocks it (player leaving / server closing).
-- Returns true when the write is confirmed.
function SessionStore:save(profile: Profile, release: boolean?): boolean
	if not profile.active then
		return false
	end
	local deps = self.deps
	trimReceipts(profile.receipts)
	local snapshot = TableUtil.deepCopy(profile.data)
	local receiptSnapshot = table.clone(profile.receipts)
	for attempt = 1, self.saveAttempts do
		local stolen = false
		local ok, err = pcall(function()
			deps.dataStore:UpdateAsync(profile.key, function(old)
				stolen = false
				local record = old or { meta = {} }
				record.meta = record.meta or {}
				local lock = record.meta.lock
				if lock and lock.job ~= deps.jobId then
					stolen = true
					return nil
				end
				record.data = snapshot
				record.meta.receipts = receiptSnapshot
				record.meta.lock = if release then nil else { job = deps.jobId, time = deps.now() }
				return record
			end)
		end)
		if ok and stolen then
			-- Another server owns this profile now. Stop writing to avoid duplication.
			self.log("[SessionStore] lock lost for " .. profile.key)
			profile.active = false
			profile.lost = true
			return false
		end
		if ok then
			for id in receiptSnapshot do
				profile.confirmed[id] = true
			end
			profile.lastSave = deps.now()
			if release then
				profile.active = false
			end
			return true
		end
		self.log(
			string.format("[SessionStore] save %s attempt %d failed: %s", profile.key, attempt, tostring(err))
		)
		if attempt < self.saveAttempts then
			deps.sleep(attempt)
		end
	end
	return false
end

return SessionStore
