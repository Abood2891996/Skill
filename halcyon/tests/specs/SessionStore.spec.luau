local SessionStore = use("src/server/Data/SessionStore")
local TableUtil = use("src/shared/Util/TableUtil")

-- In-memory DataStore that mimics UpdateAsync semantics: the transform receives a copy,
-- may be invoked more than once, returning nil cancels the write. Can inject failures.
local function mockDataStore()
	local ds = { records = {}, failNext = 0, runTransformTwice = false, writes = 0 }
	function ds:UpdateAsync(key, transform)
		if self.failNext > 0 then
			self.failNext -= 1
			error("DataStore request failed (simulated 503)")
		end
		if self.runTransformTwice then
			transform(TableUtil.deepCopy(self.records[key]))
		end
		local result = transform(TableUtil.deepCopy(self.records[key]))
		if result ~= nil then
			self.records[key] = TableUtil.deepCopy(result)
			self.writes += 1
		end
		return result
	end
	return ds
end

local clock = 1000
local function store(ds, job, extra)
	local deps = {
		dataStore = ds,
		template = { cash = 500, stats = { earned = 0 }, inventory = {} },
		jobId = job,
		now = function()
			return clock
		end,
		sleep = function(s)
			clock += s
		end,
		lockTimeout = 180,
		loadAttempts = 3,
	}
	for k, v in extra or {} do
		deps[k] = v
	end
	return SessionStore.new(deps)
end

describe("SessionStore", function()
	it("creates new profiles from the template and saves changes", function()
		local ds = mockDataStore()
		local s = store(ds, "A")
		local p = s:load("u1")
		expect(p.data.cash).toBe(500)
		p.data.cash = 900
		expect(s:save(p)).toBeTruthy()
		expect(ds.records.u1.data.cash).toBe(900)
		expect(ds.records.u1.meta.lock.job).toBe("A")
	end)

	it("reconciles new template keys into old saves", function()
		local ds = mockDataStore()
		ds.records.u2 = { data = { cash = 42 }, meta = {} }
		local p = store(ds, "A"):load("u2")
		expect(p.data.cash).toBe(42)
		expect(p.data.stats.earned).toBe(0)
	end)

	it("blocks a second server while the session lock is fresh", function()
		local ds = mockDataStore()
		local a, b = store(ds, "A"), store(ds, "B")
		local pa = a:load("u3")
		expect(pa ~= nil).toBeTruthy()
		local pb = b:load("u3") -- 3 attempts, sleeps 2+4 = 6s total, lock still fresh
		expect(pb).toBe(nil)
	end)

	it("hands over the lock cleanly once the first server releases", function()
		local ds = mockDataStore()
		local a, b = store(ds, "A"), store(ds, "B")
		local pa = a:load("u4")
		pa.data.cash = 1234
		expect(a:save(pa, true)).toBeTruthy()
		expect(pa.active).toBeFalsy()
		local pb = b:load("u4")
		expect(pb.data.cash).toBe(1234)
	end)

	it("takes over a stale lock from a crashed server, and the old server stops writing", function()
		local ds = mockDataStore()
		local a, b = store(ds, "A"), store(ds, "B")
		local pa = a:load("u5")
		pa.data.cash = 1
		clock += 500 -- server A "crashed": no heartbeat for longer than lockTimeout
		local pb = b:load("u5")
		expect(pb ~= nil).toBeTruthy()
		pb.data.cash = 777
		expect(b:save(pb)).toBeTruthy()
		-- Server A wakes up and tries to save stale data: must be refused.
		expect(a:save(pa)).toBeFalsy()
		expect(pa.lost).toBeTruthy()
		expect(ds.records.u5.data.cash).toBe(777)
	end)

	it("retries transient DataStore failures on load and save", function()
		local ds = mockDataStore()
		local s = store(ds, "A")
		ds.failNext = 2
		local p = s:load("u6")
		expect(p ~= nil).toBeTruthy()
		ds.failNext = 2
		p.data.cash = 5
		expect(s:save(p)).toBeTruthy()
		ds.failNext = 10
		expect(s:save(p)).toBeFalsy() -- all attempts fail: reported as failure, not success
		expect(p.active).toBeTruthy() -- still owned; a later save can succeed
	end)

	it("is safe when UpdateAsync runs the transform more than once", function()
		local ds = mockDataStore()
		ds.runTransformTwice = true
		local a, b = store(ds, "A"), store(ds, "B")
		local p = a:load("u7")
		expect(p ~= nil).toBeTruthy()
		expect(b:load("u7")).toBe(nil)
	end)

	it("persists receipts with the data and marks them confirmed only after a write", function()
		local ds = mockDataStore()
		local s = store(ds, "A")
		local p = s:load("u8")
		local stamped = clock
		p.receipts["purchase-1"] = stamped
		ds.failNext = 10
		s:save(p)
		expect(p.confirmed["purchase-1"] == nil).toBeTruthy()
		ds.failNext = 0
		s:save(p)
		expect(p.confirmed["purchase-1"]).toBeTruthy()
		expect(ds.records.u8.meta.receipts["purchase-1"]).toBe(stamped)
	end)
end)
