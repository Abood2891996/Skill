-- Halcyon unit test runner for the standalone Luau VM (tests/luaurun).
-- Usage: luaurun tests/run.luau
-- It emulates just enough of Roblox's module system (script.Parent / game:GetService) for
-- pure modules to load unchanged. Modules that touch real engine APIs are not loaded here.
local ROOT = __root .. "/.."

local cache = {}
local proxyMeta = {}

local function makeProxy(path)
	return setmetatable({ __path = path }, proxyMeta)
end

proxyMeta.__index = function(self, key)
	local path = rawget(self, "__path")
	if key == "Parent" then
		return makeProxy((path:match("^(.*)/[^/]+$")))
	end
	return makeProxy(path .. "/" .. key)
end

local fakeGame
local function requireProxy(proxy)
	local path = rawget(proxy, "__path")
	if cache[path] ~= nil then
		return cache[path]
	end
	local file = path .. ".luau"
	local src = __readfile(file)
	local isInit = false
	if not src then
		file = path .. "/init.luau"
		src = __readfile(file)
		isInit = true
	end
	assert(src, "module not found: " .. path)
	local fn = __load("local script, require, game = ...; " .. src, file)
	-- For init.luau, `script` is the folder itself (Rojo semantics).
	local scriptProxy = if isInit then makeProxy(path) else makeProxy(path)
	local result = fn(scriptProxy, requireProxy, fakeGame)
	cache[path] = result
	return result
end

fakeGame = {
	GetService = function(_, name)
		if name == "ReplicatedStorage" then
			return { Shared = makeProxy(ROOT .. "/src/shared") }
		elseif name == "ServerScriptService" then
			return { Server = makeProxy(ROOT .. "/src/server") }
		end
		local mocked = rawget(_G, "__mockServices")
		if mocked and mocked[name] then
			return mocked[name]
		end
		error("service not available in unit tests: " .. name)
	end,
}

-- Tiny test framework --------------------------------------------------------
local passed, failed = 0, 0
local failures = {}
local currentSuite = ""

local function deepEqual(a, b)
	if type(a) ~= type(b) then
		return false
	end
	if type(a) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not deepEqual(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local function expect(actual)
	local e = {}
	function e.toBe(expected)
		if actual ~= expected then
			error(string.format("expected %s, got %s", tostring(expected), tostring(actual)), 2)
		end
	end
	function e.toEqual(expected)
		if not deepEqual(actual, expected) then
			error("tables differ", 2)
		end
	end
	function e.toBeTruthy()
		if not actual then
			error("expected truthy, got " .. tostring(actual), 2)
		end
	end
	function e.toBeFalsy()
		if actual then
			error("expected falsy, got " .. tostring(actual), 2)
		end
	end
	function e.toBeNear(expected, eps)
		if math.abs(actual - expected) > (eps or 1e-6) then
			error(string.format("expected ~%s, got %s", tostring(expected), tostring(actual)), 2)
		end
	end
	function e.toBeGreaterThan(x)
		if not (actual > x) then
			error(string.format("expected > %s, got %s", tostring(x), tostring(actual)), 2)
		end
	end
	function e.toBeLessThan(x)
		if not (actual < x) then
			error(string.format("expected < %s, got %s", tostring(x), tostring(actual)), 2)
		end
	end
	return e
end

local env = {
	describe = function(name, fn)
		currentSuite = name
		fn()
	end,
	it = function(name, fn)
		local ok, err = pcall(fn)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(failures, currentSuite .. " > " .. name .. "\n    " .. tostring(err))
		end
	end,
	expect = expect,
	use = function(path)
		return requireProxy(makeProxy(ROOT .. "/" .. path))
	end,
	deepEqual = deepEqual,
}
env.loadMock = function()
	local src = __readfile(ROOT .. "/tests/mock/Roblox.luau")
	local M = __load(src, "tests/mock/Roblox.luau")()
	_G.__mockServices = M.services
	return M
end

local SPECS = {
	"Util.spec",
	"Progression.spec",
	"Wallet.spec",
	"QuestEngine.spec",
	"QuestContent.spec",
	"JobEngine.spec",
	"SessionStore.spec",
	"ReceiptProcessor.spec",
	"Economy.spec",
	"Config.spec",
	"WorldSmoke.spec",
}

for _, name in SPECS do
	local file = ROOT .. "/tests/specs/" .. name .. ".luau"
	local src = __readfile(file)
	assert(src, "missing spec " .. file)
	local fn = __load("local describe, it, expect, use, deepEqual, loadMock = ...; " .. src, file)
	local ok, err = pcall(fn, env.describe, env.it, env.expect, env.use, env.deepEqual, env.loadMock)
	if not ok then
		failed += 1
		table.insert(failures, name .. " (load error)\n    " .. tostring(err))
	end
end

for _, f in failures do
	print("FAIL " .. f)
end
print(string.format("\n%d passed, %d failed", passed, failed))
if failed > 0 then
	error("tests failed")
end
