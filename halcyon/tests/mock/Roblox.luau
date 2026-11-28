-- Roblox engine SIMULATION for tests on the standalone Luau VM.
--
-- What it provides: real Vector3/CFrame math, an Instance tree with attributes, tags and
-- signals, a cooperative task scheduler with virtual time (task.spawn/wait/delay/defer),
-- Players with characters, in-memory DataStores (with failure injection),
-- MarketplaceService, TextService, a RemoteFunction/RemoteEvent client<->server loopback,
-- and enough GUI/Tween/Input services for the client controllers to run.
--
-- What it is NOT: physics, rendering, replication, streaming or real Roblox services. A
-- passing simulation means "no runtime errors and correct logic in these scenarios", not
-- "verified in Roblox Studio".
local M = {}
local realOs = os

------------------------------------------------------------------ virtual time
M.clockT = 0
M.unix = 86400 * 20500 + 9 * 3600 -- a fixed, realistic date
os = setmetatable({
	clock = function()
		return M.clockT
	end,
	time = function(t)
		if t then
			return realOs.time(t)
		end
		return math.floor(M.unix)
	end,
}, { __index = realOs })

M.warnings = {}
warn = function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	table.insert(M.warnings, table.concat(parts, " "))
end

------------------------------------------------------------------ scheduler
M.threads = {}
M.errors = {}
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then
		table.insert(M.errors, tostring(err))
	end
end
M.resume = resume

task = {
	spawn = function(fn, ...)
		local co = if type(fn) == "thread" then fn else coroutine.create(fn)
		resume(co, ...)
		return co
	end,
	defer = function(fn, ...)
		local co = coroutine.create(fn)
		table.insert(M.threads, { co = co, wake = M.clockT, args = table.pack(...) })
		return co
	end,
	delay = function(t, fn, ...)
		local co = coroutine.create(fn)
		table.insert(M.threads, { co = co, wake = M.clockT + (t or 0), args = table.pack(...) })
		return co
	end,
	wait = function(t)
		if not coroutine.isyieldable() then
			error("task.wait called on the main thread (would freeze Roblox)", 2)
		end
		local start = M.clockT
		table.insert(M.threads, { co = coroutine.running(), wake = M.clockT + math.max(t or 0, 1 / 30) })
		coroutine.yield()
		return M.clockT - start
	end,
	cancel = function(co)
		for i, th in M.threads do
			if th.co == co then
				table.remove(M.threads, i)
				return
			end
		end
	end,
}

------------------------------------------------------------------ signals
local function newSignal()
	local s = { handlers = {} }
	function s:Connect(fn)
		local h = { fn = fn, Connected = true }
		table.insert(self.handlers, h)
		function h:Disconnect()
			h.Connected = false
		end
		return h
	end
	function s:Once(fn)
		local h
		h = self:Connect(function(...)
			h:Disconnect()
			fn(...)
		end)
		return h
	end
	function s:Wait()
		return nil
	end
	function s:Fire(...)
		for _, h in table.clone(self.handlers) do
			if h.Connected then
				task.spawn(h.fn, ...)
			end
		end
	end
	function s:FireSync(...)
		for _, h in table.clone(self.handlers) do
			if h.Connected then
				h.fn(...)
			end
		end
	end
	return s
end
M.newSignal = newSignal

------------------------------------------------------------------ Vector3
local V = {}
V.__index = function(v, k)
	if k == "X" then
		return v.x
	elseif k == "Y" then
		return v.y
	elseif k == "Z" then
		return v.z
	elseif k == "Magnitude" then
		return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
	elseif k == "Unit" then
		local m = math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
		if m == 0 then
			return M.v3(0, 0, 0)
		end
		return M.v3(v.x / m, v.y / m, v.z / m)
	end
	return V[k]
end
function M.v3(x, y, z)
	return setmetatable({ x = x or 0, y = y or 0, z = z or 0, __type = "Vector3" }, V)
end
V.__add = function(a, b)
	return M.v3(a.x + b.x, a.y + b.y, a.z + b.z)
end
V.__sub = function(a, b)
	return M.v3(a.x - b.x, a.y - b.y, a.z - b.z)
end
V.__unm = function(a)
	return M.v3(-a.x, -a.y, -a.z)
end
V.__mul = function(a, b)
	if type(a) == "number" then
		return M.v3(b.x * a, b.y * a, b.z * a)
	end
	if type(b) == "number" then
		return M.v3(a.x * b, a.y * b, a.z * b)
	end
	return M.v3(a.x * b.x, a.y * b.y, a.z * b.z)
end
V.__div = function(a, b)
	return M.v3(a.x / b, a.y / b, a.z / b)
end
V.__eq = function(a, b)
	return a.x == b.x and a.y == b.y and a.z == b.z
end
V.__tostring = function(v)
	return string.format("%.1f, %.1f, %.1f", v.x, v.y, v.z)
end
function V.Dot(a, b)
	return a.x * b.x + a.y * b.y + a.z * b.z
end
function V.Cross(a, b)
	return M.v3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
end
function V.Lerp(a, b, t)
	return a + (b - a) * t
end
local function checkFinite(v, what)
	assert(
		v.x == v.x
			and v.y == v.y
			and v.z == v.z
			and math.abs(v.x) < 1e9
			and math.abs(v.y) < 1e9
			and math.abs(v.z) < 1e9,
		"non-finite " .. tostring(what)
	)
end
M.checkFinite = checkFinite
Vector3 = {
	new = M.v3,
	zero = M.v3(0, 0, 0),
	one = M.v3(1, 1, 1),
	xAxis = M.v3(1, 0, 0),
	yAxis = M.v3(0, 1, 0),
	zAxis = M.v3(0, 0, 1),
}

------------------------------------------------------------------ CFrame
local CF = {}
local function cf(p, rx, ry, rz)
	return setmetatable({ p = p, rx = rx, ry = ry, rz = rz, __type = "CFrame" }, CF)
end
local function rot(c, v)
	return c.rx * v.x + c.ry * v.y + c.rz * v.z
end
CF.__index = function(c, k)
	if k == "Position" then
		return c.p
	elseif k == "X" then
		return c.p.x
	elseif k == "Y" then
		return c.p.y
	elseif k == "Z" then
		return c.p.z
	elseif k == "LookVector" then
		return -c.rz
	elseif k == "RightVector" then
		return c.rx
	elseif k == "UpVector" then
		return c.ry
	end
	return CF[k]
end
CF.__mul = function(a, b)
	if getmetatable(b) == CF then
		return cf(a.p + rot(a, b.p), rot(a, b.rx), rot(a, b.ry), rot(a, b.rz))
	end
	return a.p + rot(a, b)
end
CF.__add = function(a, v)
	return cf(a.p + v, a.rx, a.ry, a.rz)
end
CF.__sub = function(a, v)
	return cf(a.p - v, a.rx, a.ry, a.rz)
end
function CF.Inverse(c)
	local rx = M.v3(c.rx.x, c.ry.x, c.rz.x)
	local ry = M.v3(c.rx.y, c.ry.y, c.rz.y)
	local rz = M.v3(c.rx.z, c.ry.z, c.rz.z)
	local inv = cf(M.v3(), rx, ry, rz)
	return cf(-(rot(inv, c.p)), rx, ry, rz)
end
function CF.ToObjectSpace(a, b)
	return a:Inverse() * b
end
function CF.Lerp(a, b, t)
	return cf(a.p:Lerp(b.p, t), b.rx, b.ry, b.rz)
end
local function I(p)
	return cf(p, M.v3(1, 0, 0), M.v3(0, 1, 0), M.v3(0, 0, 1))
end
CFrame = {
	new = function(x, y, z)
		if type(x) == "table" then
			return I(x)
		end
		return I(M.v3(x or 0, y or 0, z or 0))
	end,
	identity = I(M.v3()),
	Angles = function(ax, ay, az)
		local function rxm(a)
			local c, s = math.cos(a), math.sin(a)
			return cf(M.v3(), M.v3(1, 0, 0), M.v3(0, c, s), M.v3(0, -s, c))
		end
		local function rym(a)
			local c, s = math.cos(a), math.sin(a)
			return cf(M.v3(), M.v3(c, 0, -s), M.v3(0, 1, 0), M.v3(s, 0, c))
		end
		local function rzm(a)
			local c, s = math.cos(a), math.sin(a)
			return cf(M.v3(), M.v3(c, s, 0), M.v3(-s, c, 0), M.v3(0, 0, 1))
		end
		return rxm(ax) * rym(ay) * rzm(az)
	end,
	lookAt = function(eye, target)
		local f = target - eye
		assert(f.Magnitude > 0, "CFrame.lookAt with zero direction")
		f = f.Unit
		local right = f:Cross(M.v3(0, 1, 0))
		if right.Magnitude < 1e-6 then
			right = M.v3(1, 0, 0)
		end
		right = right.Unit
		return cf(eye, right, right:Cross(f), -f)
	end,
	fromMatrix = function(p, vx, vy, vz)
		return cf(p, vx, vy, vz or vx:Cross(vy))
	end,
}

------------------------------------------------------------------ value types
local function record(kind)
	return function(...)
		return { __type = kind, ... }
	end
end
local function color(r, g, b)
	return {
		__type = "Color3",
		R = r,
		G = g,
		B = b,
		Lerp = function(a)
			return a
		end,
	}
end
Color3 = {
	fromRGB = function(r, g, b)
		assert(
			type(r) == "number" and type(g) == "number" and type(b) == "number",
			"Color3.fromRGB needs 3 numbers"
		)
		return color(r / 255, g / 255, b / 255)
	end,
	new = function(r, g, b)
		return color(r or 0, g or 0, b or 0)
	end,
	fromHSV = function(h, s, v)
		assert(
			type(h) == "number" and type(s) == "number" and type(v) == "number",
			"Color3.fromHSV needs 3 numbers"
		)
		return color(v, v, v)
	end,
}
PhysicalProperties = { new = record("PhysicalProperties") }
ColorSequence = { new = record("ColorSequence") }
ColorSequenceKeypoint = { new = record("ColorSequenceKeypoint") }
NumberSequence = { new = record("NumberSequence") }
NumberSequenceKeypoint = { new = record("NumberSequenceKeypoint") }
NumberRange = { new = record("NumberRange") }
UDim = { new = record("UDim") }
UDim2 = { new = record("UDim2"), fromOffset = record("UDim2"), fromScale = record("UDim2") }
local function v2(x, y)
	return { __type = "Vector2", X = x or 0, Y = y or 0 }
end
Vector2 = { new = v2, zero = v2(0, 0), one = v2(1, 1) }
TweenInfo = { new = record("TweenInfo") }
RaycastParams = {
	new = function()
		return {}
	end,
}
local enumMeta = {}
enumMeta.__index = function(t, k)
	local v = setmetatable({ Name = k, __path = rawget(t, "__path") .. "." .. k }, enumMeta)
	rawset(t, k, v)
	return v
end
enumMeta.__tostring = function(t)
	return rawget(t, "__path")
end
Enum = setmetatable({ __path = "Enum" }, enumMeta)

------------------------------------------------------------------ CollectionService
M.tags = {}
local tagAdded, tagRemoved = {}, {}
local function tagSignal(map, tag)
	map[tag] = map[tag] or newSignal()
	return map[tag]
end

------------------------------------------------------------------ Instances
local Inst = {}
local BASEPARTS = {
	Part = true,
	WedgePart = true,
	SpawnLocation = true,
	VehicleSeat = true,
	Seat = true,
	TrussPart = true,
	MeshPart = true,
}
local GUIOBJECTS = {
	Frame = true,
	TextLabel = true,
	TextButton = true,
	TextBox = true,
	ScrollingFrame = true,
	ImageLabel = true,
	ImageButton = true,
}
local EVENTS = {
	Triggered = true,
	PromptButtonHoldBegan = true,
	PromptButtonHoldEnded = true,
	Changed = true,
	Touched = true,
	Activated = true,
	MouseEnter = true,
	MouseLeave = true,
	MouseButton1Click = true,
	OnClientEvent = true,
	OnServerEvent = true,
	CharacterAdded = true,
	CharacterRemoving = true,
	Ended = true,
	FocusLost = true,
	PlayerAdded = true,
	PlayerRemoving = true,
	UserSubscriptionStatusChanged = true,
	PlayerMembershipChanged = true,
	ChildAdded = true,
	InputBegan = true,
	InputEnded = true,
	InputChanged = true,
	ChildRemoved = true,
	Died = true,
	AncestryChanged = true,
	DescendantAdded = true,
}

local methods = {}
function methods:IsA(cls)
	local c = rawget(self, "ClassName")
	if c == cls or cls == "Instance" then
		return true
	end
	if cls == "BasePart" then
		return BASEPARTS[c] == true
	elseif cls == "GuiObject" then
		return GUIOBJECTS[c] == true
	elseif cls == "GuiButton" then
		return c == "TextButton" or c == "ImageButton"
	elseif cls == "Light" then
		return c == "PointLight" or c == "SpotLight" or c == "SurfaceLight"
	elseif cls == "PostEffect" then
		return c == "BloomEffect"
			or c == "ColorCorrectionEffect"
			or c == "SunRaysEffect"
			or c == "BlurEffect"
			or c == "DepthOfFieldEffect"
	elseif cls == "Seat" then
		return c == "Seat"
	elseif cls == "LuaSourceContainer" then
		return false
	end
	return false
end
function methods:GetChildren()
	return table.clone(rawget(self, "_children"))
end
function methods:GetDescendants()
	local out = {}
	local function walk(i)
		for _, c in rawget(i, "_children") do
			table.insert(out, c)
			walk(c)
		end
	end
	walk(self)
	return out
end
function methods:FindFirstChild(name, recursive)
	for _, c in rawget(self, "_children") do
		if c.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in rawget(self, "_children") do
			local f = c:FindFirstChild(name, true)
			if f then
				return f
			end
		end
	end
	return nil
end
function methods:FindFirstChildOfClass(cls)
	for _, c in rawget(self, "_children") do
		if rawget(c, "ClassName") == cls then
			return c
		end
	end
	return nil
end
function methods:FindFirstChildWhichIsA(cls, recursive)
	for _, c in rawget(self, "_children") do
		if c:IsA(cls) then
			return c
		end
	end
	if recursive then
		for _, c in rawget(self, "_children") do
			local f = c:FindFirstChildWhichIsA(cls, true)
			if f then
				return f
			end
		end
	end
	return nil
end
function methods:FindFirstAncestorOfClass(cls)
	local p = self.Parent
	while p do
		if rawget(p, "ClassName") == cls then
			return p
		end
		p = p.Parent
	end
	return nil
end
function methods:FindFirstAncestorWhichIsA(cls)
	local p = self.Parent
	while p do
		if p:IsA(cls) then
			return p
		end
		p = p.Parent
	end
	return nil
end
function methods:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then
			return true
		end
		p = p.Parent
	end
	return false
end
function methods:WaitForChild(name)
	local c = self:FindFirstChild(name)
	if not c then
		error("WaitForChild would wait forever for " .. tostring(name) .. " under " .. tostring(self.Name), 2)
	end
	return c
end
local function untagAll(inst)
	for tag, list in M.tags do
		local i = table.find(list, inst)
		if i then
			table.remove(list, i)
			tagSignal(tagRemoved, tag):Fire(inst)
		end
	end
end
function methods:Destroy()
	for _, d in self:GetDescendants() do
		untagAll(d)
		rawset(d, "_destroyed", true)
	end
	untagAll(self)
	self.Parent = nil
	rawset(self, "_destroyed", true)
end
function methods:ClearAllChildren()
	for _, c in self:GetChildren() do
		c:Destroy()
	end
end
function methods:SetAttribute(k, v)
	rawget(self, "_attrs")[k] = v
	local sigs = rawget(self, "_attrSignals")
	if sigs[k] then
		sigs[k]:Fire()
	end
end
function methods:GetAttribute(k)
	return rawget(self, "_attrs")[k]
end
function methods:GetAttributes()
	return table.clone(rawget(self, "_attrs"))
end
function methods:GetAttributeChangedSignal(k)
	local sigs = rawget(self, "_attrSignals")
	sigs[k] = sigs[k] or newSignal()
	return sigs[k]
end
function methods:GetPropertyChangedSignal(k)
	local sigs = rawget(self, "_propSignals")
	sigs[k] = sigs[k] or newSignal()
	return sigs[k]
end
function methods:AddTag(tag)
	M.tags[tag] = M.tags[tag] or {}
	if not table.find(M.tags[tag], self) then
		table.insert(M.tags[tag], self)
		tagSignal(tagAdded, tag):Fire(self)
	end
end
function methods:RemoveTag(tag)
	local list = M.tags[tag]
	if list then
		local i = table.find(list, self)
		if i then
			table.remove(list, i)
		end
	end
end
function methods:HasTag(tag)
	return M.tags[tag] ~= nil and table.find(M.tags[tag], self) ~= nil
end
function methods:GetTags()
	local out = {}
	for tag, list in M.tags do
		if table.find(list, self) then
			table.insert(out, tag)
		end
	end
	return out
end
function methods:PivotTo(c)
	local primary = rawget(self, "_props").PrimaryPart
	if primary then
		primary.CFrame = c
	end
	rawget(self, "_props").CFrame = c
end
function methods:GetPivot()
	local props = rawget(self, "_props")
	if props.PrimaryPart then
		return props.PrimaryPart.CFrame
	end
	return props.CFrame or CFrame.new()
end
function methods:SetNetworkOwner() end
function methods:SetNetworkOwnershipAuto() end
function methods:SetProp(k, v)
	rawget(self, "_props")[k] = v
end
function methods:Kick(message)
	rawset(self, "_kicked", message or "")
	M.removePlayer(self)
end
function methods:MoveTo(pos)
	rawset(self, "_moveTarget", pos)
end
function methods:Emit() end
function methods:Play()
	rawget(self, "_props").IsPlaying = true
end
function methods:Stop()
	rawget(self, "_props").IsPlaying = false
end
function methods:RequestStreamAroundAsync() end
function methods:CaptureFocus() end
function methods:ReleaseFocus() end
-- RemoteFunction / RemoteEvent loopback
function methods:InvokeServer(...)
	local handler = rawget(self, "_props").OnServerInvoke
	assert(handler, "no OnServerInvoke")
	return handler(M.localPlayer, ...)
end
function methods:FireClient(player, ...)
	M.pushes[player] = M.pushes[player] or {}
	table.insert(M.pushes[player], table.pack(...))
	if player == M.localPlayer then
		self.OnClientEvent:Fire(...)
	end
end
function methods:FireAllClients(...)
	for _, p in M.services.Players:GetChildren() do
		if rawget(p, "ClassName") == "Player" then
			self:FireClient(p, ...)
		end
	end
end
-- Players
function methods:GetPlayers()
	local out = {}
	for _, c in rawget(self, "_children") do
		if rawget(c, "ClassName") == "Player" then
			table.insert(out, c)
		end
	end
	return out
end
function methods:GetPlayerByUserId(id)
	for _, p in self:GetPlayers() do
		if p.UserId == id then
			return p
		end
	end
	return nil
end
function methods:GetPlayerFromCharacter(character)
	for _, p in self:GetPlayers() do
		if p.Character == character then
			return p
		end
	end
	return nil
end
function methods:GetNameFromUserIdAsync(id)
	return "User" .. tostring(id)
end
function methods:CreateHumanoidModelFromDescription()
	return M.rig("NPC")
end
-- Workspace
function methods:Raycast(origin)
	local road = M.new("Part")
	road.Name = "Road"
	return {
		Instance = road,
		Position = M.v3(origin.X, 0.4, origin.Z),
		Normal = M.v3(0, 1, 0),
		Material = Enum.Material.Asphalt,
	}
end
function methods:GetServerTimeNow()
	return M.unix
end
function methods:GetPartBoundsInRadius()
	return {}
end
-- Terrain
function methods:Clear() end
M.terrainFills = {}
function methods:FillBlock(c, size, material)
	table.insert(M.terrainFills, { center = c.Position, size = size, material = material })
	checkFinite(c.Position, "terrain")
	checkFinite(size, "terrain size")
end
function methods:FillBall(p)
	checkFinite(p, "terrain ball")
end
function methods:FillWedge() end
-- Lighting
function methods:GetMinutesAfterMidnight()
	return (rawget(self, "_props").ClockTime or 12) * 60
end
function methods:SetMinutesAfterMidnight(m)
	rawget(self, "_props").ClockTime = (m % 1440) / 60
end

Inst.__index = function(self, k)
	if methods[k] then
		return methods[k]
	end
	local props = rawget(self, "_props")
	if k == "Position" and props.CFrame then
		return props.CFrame.Position
	end
	local v = props[k]
	if v ~= nil then
		return v
	end
	if EVENTS[k] then
		local sigs = rawget(self, "_events")
		sigs[k] = sigs[k] or newSignal()
		return sigs[k]
	end
	for _, c in rawget(self, "_children") do
		if c.Name == k then
			return c
		end
	end
	if k == "AssemblyLinearVelocity" or k == "MoveDirection" or k == "Velocity" then
		return M.v3()
	end
	if k == "AbsoluteSize" or k == "AbsolutePosition" then
		return Vector2.new(0, 0)
	end
	return nil
end
Inst.__newindex = function(self, k, v)
	local props = rawget(self, "_props")
	if k == "Parent" then
		local old = props.Parent
		if old then
			local list = rawget(old, "_children")
			local i = table.find(list, self)
			if i then
				table.remove(list, i)
			end
		end
		props.Parent = v
		if v then
			table.insert(rawget(v, "_children"), self)
		end
		return
	end
	if k == "Position" then
		props.CFrame = CFrame.new(v)
		return
	end
	if type(v) == "table" and v.__type == "CFrame" then
		checkFinite(v.Position, k)
	elseif type(v) == "table" and v.__type == "Vector3" then
		checkFinite(v, k)
	end
	props[k] = v
	local sigs = rawget(self, "_propSignals")
	if sigs[k] then
		sigs[k]:Fire()
	end
end
Inst.__tostring = function(self)
	return tostring(rawget(self, "_props").Name)
end

M.created = {}
local function new(className)
	local self = setmetatable({
		ClassName = className,
		_props = { Name = className },
		_children = {},
		_attrs = {},
		_attrSignals = {},
		_propSignals = {},
		_events = {},
	}, Inst)
	M.created[className] = (M.created[className] or 0) + 1
	local props = rawget(self, "_props")
	if className == "VehicleSeat" then
		props.ThrottleFloat = 0
		props.SteerFloat = 0
	elseif className == "Humanoid" then
		props.Health = 100
		props.Sit = false
	end
	return self
end
Instance = { new = new }
M.new = new

function M.rig(name)
	local model = new("Model")
	model.Name = name
	local root = new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = M.v3(2, 2, 1)
	root.CFrame = CFrame.new(0, 5, 0)
	root.Parent = model
	local head = new("Part")
	head.Name = "Head"
	head.Size = M.v3(1, 1, 1)
	head.CFrame = CFrame.new(0, 6.5, 0)
	head.Parent = model
	local humanoid = new("Humanoid")
	humanoid.Name = "Humanoid"
	humanoid.WalkSpeed = 16
	humanoid.Parent = model
	model.PrimaryPart = root
	return model
end

------------------------------------------------------------------ services
local function service(className)
	local s = new(className)
	s.Name = className
	return s
end
local workspaceInst = service("Workspace")
local terrain = new("Terrain")
terrain.Name = "Terrain"
terrain.Parent = workspaceInst
local camera = new("Camera")
camera.Name = "Camera"
camera.ViewportSize = v2(1280, 760)
camera.CFrame = CFrame.new(0, 50, 0)
camera.FieldOfView = 70
camera.Parent = workspaceInst
workspaceInst.CurrentCamera = camera
workspace = workspaceInst

local lighting = service("Lighting")
lighting.ClockTime = 9

M.pushes = {}
M.prompts = {}
M.ownedPasses = {}
M.subscribed = {}
M.closeHandlers = {}
M.isClient = false
M.dataStores = {}

local function dataStore(name)
	local ds = { name = name, records = {}, failNext = 0, writes = 0 }
	local function maybeFail()
		if ds.failNext > 0 then
			ds.failNext -= 1
			error("DataStore request failed (simulated)")
		end
	end
	-- Real DataStores accept arrays; the save shape here is all dictionaries, and this
	-- assertion enforces that rule end-to-end.
	local function copyValue(v)
		if type(v) ~= "table" then
			return v
		end
		local out = {}
		for k, x in v do
			if type(k) == "number" then
				assert(
					k == math.floor(k) and k >= 1 and k <= #v,
					"DataStore rejects sparse/non-integer array keys in " .. name
				)
			else
				assert(type(k) == "string", "DataStore rejects " .. type(k) .. " keys in " .. name)
			end
			assert(type(x) ~= "function" and type(x) ~= "userdata", "DataStore can't store " .. type(x))
			if type(x) == "table" then
				assert(x.__type == nil, "DataStore can't store Roblox type " .. tostring(x.__type))
			end
			out[k] = copyValue(x)
		end
		return out
	end
	function ds:UpdateAsync(key, transform)
		maybeFail()
		local result = transform(copyValue(self.records[key]))
		if result ~= nil then
			self.records[key] = copyValue(result)
			self.writes += 1
		end
		return result
	end
	function ds:GetAsync(key)
		maybeFail()
		return copyValue(self.records[key])
	end
	function ds:SetAsync(key, value)
		maybeFail()
		self.records[key] = copyValue(value)
		self.writes += 1
	end
	function ds:GetSortedAsync(ascending, size)
		local list = {}
		for k, v in self.records do
			table.insert(list, { key = k, value = v })
		end
		table.sort(list, function(a, b)
			if ascending then
				return a.value < b.value
			end
			return a.value > b.value
		end)
		local page = {}
		for i = 1, math.min(size, #list) do
			page[i] = list[i]
		end
		return {
			GetCurrentPage = function()
				return page
			end,
			IsFinished = true,
		}
	end
	function ds:IncrementAsync(key, delta)
		maybeFail()
		self.records[key] = (self.records[key] or 0) + (delta or 1)
		return self.records[key]
	end
	return ds
end

local function tweenObject(inst, goal)
	local completed = newSignal()
	function completed:Wait()
		return Enum.PlaybackState.Completed
	end
	function completed:Once(fn)
		task.spawn(fn, Enum.PlaybackState.Completed)
	end
	return {
		Play = function()
			for k, v in goal do
				inst[k] = v
			end
		end,
		Cancel = function() end,
		Completed = completed,
	}
end

local heartbeat, renderStepped, stepped = newSignal(), newSignal(), newSignal()

M.services = {
	Workspace = workspaceInst,
	Lighting = lighting,
	Players = service("Players"),
	ReplicatedStorage = service("ReplicatedStorage"),
	ServerScriptService = service("ServerScriptService"),
	ServerStorage = service("ServerStorage"),
	SoundService = service("SoundService"),
	StarterGui = service("StarterGui"),
	CollectionService = {
		GetTagged = function(_, tag)
			return table.clone(M.tags[tag] or {})
		end,
		GetInstanceAddedSignal = function(_, tag)
			return tagSignal(tagAdded, tag)
		end,
		GetInstanceRemovedSignal = function(_, tag)
			return tagSignal(tagRemoved, tag)
		end,
		HasTag = function(_, inst, tag)
			return inst:HasTag(tag)
		end,
	},
	RunService = {
		Heartbeat = heartbeat,
		RenderStepped = renderStepped,
		Stepped = stepped,
		IsStudio = function()
			return false
		end,
		IsClient = function()
			return M.isClient
		end,
		IsServer = function()
			return not M.isClient
		end,
	},
	DataStoreService = {
		GetDataStore = function(_, name)
			M.dataStores[name] = M.dataStores[name] or dataStore(name)
			return M.dataStores[name]
		end,
		GetOrderedDataStore = function(_, name)
			M.dataStores["ordered:" .. name] = M.dataStores["ordered:" .. name] or dataStore(name)
			return M.dataStores["ordered:" .. name]
		end,
	},
	MarketplaceService = setmetatable({
		PromptGamePassPurchaseFinished = newSignal(),
		PromptProductPurchaseFinished = newSignal(),
		UserOwnsGamePassAsync = function(_, userId, passId)
			return M.ownedPasses[userId .. ":" .. passId] == true
		end,
		GetUserSubscriptionStatusAsync = function(_, player, subId)
			local on = M.subscribed[player.UserId .. ":" .. subId] == true
			return { IsSubscribed = on, IsRenewing = on }
		end,
		PromptGamePassPurchase = function(_, player, id)
			table.insert(M.prompts, { kind = "pass", player = player, id = id })
		end,
		PromptProductPurchase = function(_, player, id)
			table.insert(M.prompts, { kind = "product", player = player, id = id })
		end,
		PromptSubscriptionPurchase = function(_, player, id)
			table.insert(M.prompts, { kind = "subscription", player = player, id = id })
		end,
	}, {}),
	TextService = {
		FilterStringAsync = function(_, text)
			return {
				GetNonChatStringForBroadcastAsync = function()
					-- simulate Roblox hashing one rude word
					return (text:gsub("[Bb][Aa][Dd][Ww][Oo][Rr][Dd]", "#######"))
				end,
			}
		end,
	},
	AnalyticsService = setmetatable({}, {
		__index = function(_, k)
			return function(_self, ...)
				M.analytics = M.analytics or {}
				table.insert(M.analytics, { k, ... })
			end
		end,
	}),
	TweenService = {
		Create = function(_, inst, _info, goal)
			return tweenObject(inst, goal)
		end,
	},
	UserInputService = {
		TouchEnabled = false,
		KeyboardEnabled = true,
		GamepadEnabled = false,
		MouseEnabled = true,
		InputBegan = newSignal(),
		InputEnded = newSignal(),
		InputChanged = newSignal(),
		GetFocusedTextBox = function()
			return nil
		end,
		IsKeyDown = function()
			return false
		end,
		IsGamepadButtonDown = function()
			return false
		end,
		GetMouseLocation = function()
			return v2(0, 0)
		end,
	},
	ContextActionService = {
		actions = {},
		BindAction = function(self, name, fn)
			self.actions[name] = fn
		end,
		UnbindAction = function(self, name)
			self.actions[name] = nil
		end,
	},
	GuiService = { SelectedObject = nil },
	MessagingService = {
		PublishAsync = function() end,
		SubscribeAsync = function()
			return { Disconnect = function() end }
		end,
	},
}
M.services.StarterGui.SetCoreGuiEnabled = function() end

M.game = {
	JobId = "mock-server-1",
	PlaceId = 1,
	BindToClose = function(_, fn)
		table.insert(M.closeHandlers, fn)
	end,
	GetService = function(_, name)
		return M.services[name]
	end,
}
M.workspace = workspaceInst

------------------------------------------------------------------ players
local nextUserId = 1000
function M.addPlayer(name, opts)
	opts = opts or {}
	nextUserId += 1
	local p = new("Player")
	p.Name = name
	p:SetProp("UserId", opts.userId or nextUserId)
	p:SetProp("DisplayName", name)
	p:SetProp("MembershipType", opts.premium and Enum.MembershipType.Premium or Enum.MembershipType.None)
	local gui = new("PlayerGui")
	gui.Name = "PlayerGui"
	gui.Parent = p
	local character = M.rig(name)
	character.Parent = workspaceInst
	p:SetProp("Character", character)
	p.Parent = M.services.Players
	M.services.Players.PlayerAdded:Fire(p)
	return p
end
function M.removePlayer(p)
	if p.Parent == nil then
		return
	end
	M.services.Players.PlayerRemoving:Fire(p)
	p.Parent = nil
	if p.Character then
		p.Character.Parent = nil
	end
end
function M.moveTo(player, pos)
	player.Character:PivotTo(CFrame.new(pos + M.v3(0, 3, 0)))
end
function M.setClient(player)
	M.localPlayer = player
	M.services.Players:SetProp("LocalPlayer", player)
	M.isClient = true
end

------------------------------------------------------------------ time
function M.advance(seconds, step)
	step = step or 0.1
	local target = M.clockT + seconds
	while M.clockT < target - 1e-9 do
		M.clockT += step
		M.unix += step
		heartbeat:FireSync(step)
		if M.isClient then
			renderStepped:FireSync(step)
		end
		local due = {}
		for i = #M.threads, 1, -1 do
			if M.threads[i].wake <= M.clockT then
				table.insert(due, table.remove(M.threads, i))
			end
		end
		table.sort(due, function(a, b)
			return a.wake < b.wake
		end)
		for _, th in due do
			if coroutine.status(th.co) == "suspended" then
				if th.args then
					resume(th.co, table.unpack(th.args, 1, th.args.n))
				else
					resume(th.co)
				end
			end
		end
	end
end

-- Runs fn in a coroutine (so it may yield) and advances time until it finishes.
function M.run(fn, ...)
	local results
	local co = coroutine.create(function(...)
		results = table.pack(fn(...))
	end)
	resume(co, ...)
	local guard = 0
	while coroutine.status(co) ~= "dead" and guard < 600 do
		M.advance(0.1)
		guard += 1
	end
	assert(coroutine.status(co) == "dead", "M.run: function never finished")
	return table.unpack(results or {}, 1, results and results.n or 0)
end

function M.countParts(root)
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

function M.takeErrors()
	local e = M.errors
	M.errors = {}
	return e
end

return M
