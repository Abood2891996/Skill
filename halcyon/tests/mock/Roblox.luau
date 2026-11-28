-- Minimal Roblox engine mock for smoke tests on the standalone Luau VM.
-- Implements real Vector3/CFrame math and a generic Instance tree. It is NOT Roblox:
-- physics, rendering, replication and engine services are not simulated.
local M = {}

------------------------------------------------------------------ Vector3
local V = {}
V.__index = function(v, k)
	if k == "X" then return v.x elseif k == "Y" then return v.y elseif k == "Z" then return v.z
	elseif k == "Magnitude" then return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
	elseif k == "Unit" then local m = math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z); return M.v3(v.x / m, v.y / m, v.z / m)
	end
	return V[k]
end
function M.v3(x, y, z) return setmetatable({ x = x or 0, y = y or 0, z = z or 0, __type = "Vector3" }, V) end
V.__add = function(a, b) return M.v3(a.x + b.x, a.y + b.y, a.z + b.z) end
V.__sub = function(a, b) return M.v3(a.x - b.x, a.y - b.y, a.z - b.z) end
V.__unm = function(a) return M.v3(-a.x, -a.y, -a.z) end
V.__mul = function(a, b)
	if type(a) == "number" then return M.v3(b.x * a, b.y * a, b.z * a) end
	if type(b) == "number" then return M.v3(a.x * b, a.y * b, a.z * b) end
	return M.v3(a.x * b.x, a.y * b.y, a.z * b.z)
end
V.__div = function(a, b) return M.v3(a.x / b, a.y / b, a.z / b) end
V.__eq = function(a, b) return a.x == b.x and a.y == b.y and a.z == b.z end
function V.Dot(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end
function V.Cross(a, b) return M.v3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x) end
function V.Lerp(a, b, t) return a + (b - a) * t end
local function checkFinite(v, what)
	assert(v.x == v.x and v.y == v.y and v.z == v.z and math.abs(v.x) < 1e9 and math.abs(v.y) < 1e9 and math.abs(v.z) < 1e9, "non-finite " .. what)
end
M.checkFinite = checkFinite
Vector3 = { new = M.v3, zero = M.v3(0, 0, 0), one = M.v3(1, 1, 1), xAxis = M.v3(1, 0, 0), yAxis = M.v3(0, 1, 0), zAxis = M.v3(0, 0, 1) }

------------------------------------------------------------------ CFrame (rotation as columns rx, ry, rz)
local CF = {}
local function cf(p, rx, ry, rz) return setmetatable({ p = p, rx = rx, ry = ry, rz = rz, __type = "CFrame" }, CF) end
local function rot(c, v) return c.rx * v.x + c.ry * v.y + c.rz * v.z end
CF.__index = function(c, k)
	if k == "Position" then return c.p
	elseif k == "X" then return c.p.x elseif k == "Y" then return c.p.y elseif k == "Z" then return c.p.z
	elseif k == "LookVector" then return -c.rz
	elseif k == "RightVector" then return c.rx
	elseif k == "UpVector" then return c.ry
	end
	return CF[k]
end
CF.__mul = function(a, b)
	if getmetatable(b) == CF then
		return cf(a.p + rot(a, b.p), rot(a, b.rx), rot(a, b.ry), rot(a, b.rz))
	end
	return a.p + rot(a, b)
end
CF.__add = function(a, v) return cf(a.p + v, a.rx, a.ry, a.rz) end
CF.__sub = function(a, v) return cf(a.p - v, a.rx, a.ry, a.rz) end
function CF.Inverse(c)
	-- transpose rotation
	local rx = M.v3(c.rx.x, c.ry.x, c.rz.x)
	local ry = M.v3(c.rx.y, c.ry.y, c.rz.y)
	local rz = M.v3(c.rx.z, c.ry.z, c.rz.z)
	local inv = cf(M.v3(), rx, ry, rz)
	return cf(-(rot(inv, c.p)), rx, ry, rz)
end
function CF.ToObjectSpace(a, b) return a:Inverse() * b end
local I = function(p) return cf(p, M.v3(1, 0, 0), M.v3(0, 1, 0), M.v3(0, 0, 1)) end
CFrame = {
	new = function(x, y, z)
		if type(x) == "table" then return I(x) end
		return I(M.v3(x or 0, y or 0, z or 0))
	end,
	identity = I(M.v3()),
	Angles = function(ax, ay, az)
		local function rxm(a) local c, s = math.cos(a), math.sin(a); return cf(M.v3(), M.v3(1, 0, 0), M.v3(0, c, s), M.v3(0, -s, c)) end
		local function rym(a) local c, s = math.cos(a), math.sin(a); return cf(M.v3(), M.v3(c, 0, -s), M.v3(0, 1, 0), M.v3(s, 0, c)) end
		local function rzm(a) local c, s = math.cos(a), math.sin(a); return cf(M.v3(), M.v3(c, s, 0), M.v3(-s, c, 0), M.v3(0, 0, 1)) end
		return rxm(ax) * rym(ay) * rzm(az)
	end,
	lookAt = function(eye, target)
		local f = (target - eye)
		assert(f.Magnitude > 0, "lookAt with zero direction")
		f = f.Unit
		local up = M.v3(0, 1, 0)
		local right = f:Cross(up)
		if right.Magnitude < 1e-6 then right = M.v3(1, 0, 0) end
		right = right.Unit
		local up2 = right:Cross(f)
		return cf(eye, right, up2, -f)
	end,
	fromMatrix = function(p, vx, vy, vz)
		return cf(p, vx, vy, vz or vx:Cross(vy))
	end,
}

------------------------------------------------------------------ simple value types
local function record(kind) return function(...) return { __type = kind, ... } end end
Color3 = {
	fromRGB = function(r, g, b) assert(r and g and b, "Color3.fromRGB needs 3 numbers"); return { __type = "Color3", R = r / 255, G = g / 255, B = b / 255, Lerp = function(a) return a end } end,
	new = function(r, g, b) return { __type = "Color3", R = r or 0, G = g or 0, B = b or 0, Lerp = function(a) return a end } end,
	fromHSV = function(h, s, v) return { __type = "Color3", R = v, G = v, B = v, H = h, S = s, Lerp = function(a) return a end } end,
}
PhysicalProperties = { new = record("PhysicalProperties") }
ColorSequence = { new = record("ColorSequence") }
NumberSequence = { new = record("NumberSequence") }
NumberRange = { new = record("NumberRange") }
UDim = { new = record("UDim") }
UDim2 = { new = record("UDim2"), fromOffset = record("UDim2"), fromScale = record("UDim2") }
Vector2 = { new = record("Vector2"), zero = { __type = "Vector2" } }
RaycastParams = { new = function() return {} end }
local enumMeta = {}
enumMeta.__index = function(t, k)
	local v = setmetatable({ Name = k, __path = rawget(t, "__path") .. "." .. k }, enumMeta)
	rawset(t, k, v)
	return v
end
Enum = setmetatable({ __path = "Enum" }, enumMeta)

------------------------------------------------------------------ Instances
M.tags = {}
local Inst = {}
local BASEPARTS = { Part = true, WedgePart = true, SpawnLocation = true, VehicleSeat = true, Seat = true, TrussPart = true }
local function signal()
	return { Connect = function() return { Disconnect = function() end } end, Once = function() end, Wait = function() end }
end
local methods = {}
function methods:IsA(cls)
	local c = rawget(self, "ClassName")
	if c == cls then return true end
	if cls == "BasePart" then return BASEPARTS[c] == true end
	if cls == "Light" then return c == "PointLight" or c == "SpotLight" or c == "SurfaceLight" end
	if cls == "PostEffect" then return c == "BloomEffect" or c == "ColorCorrectionEffect" or c == "SunRaysEffect" end
	if cls == "Instance" then return true end
	return false
end
function methods:GetChildren() return table.clone(rawget(self, "_children")) end
function methods:GetDescendants()
	local out = {}
	local function walk(i) for _, c in rawget(i, "_children") do table.insert(out, c); walk(c) end end
	walk(self)
	return out
end
function methods:FindFirstChild(name, recursive)
	for _, c in rawget(self, "_children") do if c.Name == name then return c end end
	if recursive then for _, c in rawget(self, "_children") do local f = c:FindFirstChild(name, true); if f then return f end end end
	return nil
end
function methods:FindFirstChildOfClass(cls) for _, c in rawget(self, "_children") do if rawget(c, "ClassName") == cls then return c end end return nil end
function methods:FindFirstChildWhichIsA(cls) for _, c in rawget(self, "_children") do if c:IsA(cls) then return c end end return nil end
function methods:FindFirstAncestorOfClass(cls) local p = self.Parent; while p do if rawget(p, "ClassName") == cls then return p end; p = p.Parent end return nil end
function methods:WaitForChild(name) return self:FindFirstChild(name) end
function methods:Destroy() self.Parent = nil; rawset(self, "_destroyed", true) end
function methods:SetAttribute(k, v) rawget(self, "_attrs")[k] = v end
function methods:GetAttribute(k) return rawget(self, "_attrs")[k] end
function methods:GetAttributeChangedSignal() return signal() end
function methods:GetPropertyChangedSignal() return signal() end
function methods:AddTag(tag) M.tags[tag] = M.tags[tag] or {}; table.insert(M.tags[tag], self) end
function methods:RemoveTag(tag) local list = M.tags[tag]; if list then local i = table.find(list, self); if i then table.remove(list, i) end end end
function methods:HasTag(tag) return M.tags[tag] ~= nil and table.find(M.tags[tag], self) ~= nil end
function methods:PivotTo(c) rawget(self, "_props").CFrame = c end
function methods:GetPivot() return rawget(self, "_props").CFrame or CFrame.new() end
function methods:SetNetworkOwner() end
function methods:Clear() end
function methods:FillBlock(c, size) checkFinite(c.Position, "terrain"); checkFinite(size, "terrain size") end
function methods:FillBall(p) checkFinite(p, "terrain ball") end
function methods:FillWedge() end

Inst.__index = function(self, k)
	if methods[k] then return methods[k] end
	local props = rawget(self, "_props")
	if k == "Position" and props.CFrame then return props.CFrame.Position end
	local v = props[k]
	if v ~= nil then return v end
	if k == "Triggered" or k == "PromptButtonHoldBegan" or k == "PromptButtonHoldEnded" or k == "Changed" or k == "Touched" or k == "Activated" then
		return signal()
	end
	-- child lookup by name (like Roblox)
	for _, c in rawget(self, "_children") do if c.Name == k then return c end end
	return nil
end
Inst.__newindex = function(self, k, v)
	local props = rawget(self, "_props")
	if k == "Parent" then
		local old = props.Parent
		if old then
			local list = rawget(old, "_children")
			local i = table.find(list, self)
			if i then table.remove(list, i) end
		end
		props.Parent = v
		if v then table.insert(rawget(v, "_children"), self) end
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
end

M.created = {}
local function new(className)
	local self = setmetatable({ ClassName = className, _props = { Name = className }, _children = {}, _attrs = {} }, Inst)
	M.created[className] = (M.created[className] or 0) + 1
	return self
end
Instance = { new = new }
M.new = new

------------------------------------------------------------------ services
local workspaceInst = new("Workspace")
workspaceInst.Name = "Workspace"
local terrain = new("Terrain")
terrain.Name = "Terrain"
terrain.Parent = workspaceInst
workspace = workspaceInst
local lighting = new("Lighting")
M.services = {
	Workspace = workspaceInst,
	Lighting = lighting,
	CollectionService = {
		GetTagged = function(_, tag) return table.clone(M.tags[tag] or {}) end,
		GetInstanceAddedSignal = function() return signal() end,
		GetInstanceRemovedSignal = function() return signal() end,
	},
	Players = {
		CreateHumanoidModelFromDescription = function() error("not mocked") end,
		GetPlayers = function() return {} end,
		PlayerAdded = signal(),
		PlayerRemoving = signal(),
	},
}
M.workspace = workspaceInst

function M.countParts(root)
	local n = 0
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end

return M
