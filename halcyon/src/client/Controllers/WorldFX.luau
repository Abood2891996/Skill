--!strict
-- Client-only world effects (cost nothing on the server):
-- spinning landmarks, personal shard visibility, weather, fireworks, cutscenes, the
-- telescope, and a personal world change after the story ending.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(script.Parent.Parent.UI.Theme)
local C = require(script.Parent.Parent.UI.Components)
local State = require(script.Parent.State)

local WorldFX = {}
local gui: ScreenGui
local camera = Workspace.CurrentCamera

------------------------------------------------------------------ SPINNERS
type Spin = {
	part: BasePart,
	base: CFrame,
	children: { { part: BasePart, offset: CFrame } },
	axis: string,
	speed: number,
}
local spinners: { [BasePart]: Spin } = {}

local function addSpinner(inst: Instance)
	if not inst:IsA("BasePart") then
		return
	end
	local children = {}
	for _, c in inst:GetChildren() do
		if c:IsA("BasePart") then
			table.insert(children, { part = c, offset = inst.CFrame:ToObjectSpace(c.CFrame) })
		end
	end
	spinners[inst] = {
		part = inst,
		base = inst.CFrame,
		children = children,
		axis = (inst:GetAttribute("SpinAxis") :: string?) or "Y",
		speed = (inst:GetAttribute("SpinSpeed") :: number?) or 1.2,
	}
end

local function startSpinners()
	for _, p in CollectionService:GetTagged("Spinner") do
		addSpinner(p)
	end
	CollectionService:GetInstanceAddedSignal("Spinner"):Connect(addSpinner)
	CollectionService:GetInstanceRemovedSignal("Spinner"):Connect(function(p)
		spinners[p :: BasePart] = nil
	end)
	local t = 0
	RunService.RenderStepped:Connect(function(dt)
		t += dt
		for part, s in spinners do
			if not part.Parent then
				spinners[part] = nil
				continue
			end
			local angle = t * s.speed
			local rot = if s.axis == "Z" then CFrame.Angles(angle, 0, 0) else CFrame.Angles(0, angle, 0)
			part.CFrame = s.base * rot
			for _, child in s.children do
				-- keep gondola-style children upright
				local cf = part.CFrame * child.offset
				child.part.CFrame = CFrame.new(cf.Position) * (s.base - s.base.Position)
			end
		end
	end)
end

------------------------------------------------------------------ SHARDS
local function refreshShards()
	local data = State.data
	if not data then
		return
	end
	local reveal = Workspace:GetAttribute("ShardReveal") == true
	for _, shard in CollectionService:GetTagged("LumenShard") do
		local part = shard :: BasePart
		local id = part:GetAttribute("ShardId")
		local collected = data.shards[id] == true
		part.LocalTransparencyModifier = if collected then 1 else 0
		local prompt = part:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Enabled = not collected
		end
		local light = part:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = not collected
		end
		local highlight = part:FindFirstChild("Reveal")
		if reveal and not collected and not highlight then
			C.new("Highlight", {
				Name = "Reveal",
				Parent = part,
				FillColor = Theme.Colors.Lumen,
				OutlineColor = Color3.new(1, 1, 1),
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			})
		elseif (not reveal or collected) and highlight then
			highlight:Destroy()
		end
	end
end

------------------------------------------------------------------ WEATHER
local rainPart: BasePart? = nil
local lowGraphics = false
local function applyWeather()
	local storm = Workspace:GetAttribute("Weather") == "storm"
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then
		TweenService:Create(
			atmo,
			TweenInfo.new(4),
			{ Density = if storm then 0.55 else 0.32, Haze = if storm then 3 else 1.6 }
		):Play()
	end
	if storm and not rainPart then
		local p = C.new("Part", {
			Name = "Rain",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 1,
			Size = Vector3.new(120, 1, 120),
			Parent = Workspace,
		})
		C.new("ParticleEmitter", {
			Parent = p,
			Rate = if lowGraphics then 250 else 900,
			Lifetime = NumberRange.new(0.8),
			Speed = NumberRange.new(90),
			EmissionDirection = Enum.NormalId.Bottom,
			Size = NumberSequence.new(0.12),
			Transparency = NumberSequence.new(0.3),
			Color = ColorSequence.new(Color3.fromRGB(180, 200, 230)),
			LightInfluence = 1,
			Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
			Squash = NumberSequence.new(4),
		})
		rainPart = p
	elseif not storm and rainPart then
		rainPart:Destroy()
		rainPart = nil
	end
end

------------------------------------------------------------------ FIREWORKS
local function burst(at: Vector3)
	local p = C.new("Part", {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		Transparency = 1,
		Size = Vector3.one,
		Position = at,
		Parent = Workspace,
	})
	local color = Color3.fromHSV(math.random(), 0.8, 1)
	local e = C.new("ParticleEmitter", {
		Parent = p,
		Rate = 0,
		Lifetime = NumberRange.new(1.2, 1.8),
		Speed = NumberRange.new(40, 70),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 2.5,
		Acceleration = Vector3.new(0, -18, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 0) }),
		Color = ColorSequence.new(color, Color3.new(1, 1, 1)),
		LightEmission = 1,
	})
	local light = C.new("PointLight", { Parent = p, Color = color, Range = 60, Brightness = 4 })
	e:Emit(120)
	TweenService:Create(light, TweenInfo.new(1.2), { Brightness = 0 }):Play()
	task.delay(3, function()
		p:Destroy()
	end)
end

local function skyShow(info)
	local spire = State.locations.spire_lobby or Vector3.zero
	task.spawn(function()
		local stop = os.clock() + math.min(info.duration or 60, 180)
		while os.clock() < stop do
			burst(spire + Vector3.new(math.random(-500, 500), math.random(250, 420), math.random(200, 900)))
			task.wait(math.random() * 0.6 + 0.2)
		end
	end)
end

------------------------------------------------------------------ CINEMATICS
local function letterbox(lines: { string }, color: Color3, focus: Vector3?)
	local top = C.new("Frame", {
		Parent = gui,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 90,
	})
	local bottom = C.new("Frame", {
		Parent = gui,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 90,
	})
	C.tween(top, { Size = UDim2.new(1, 0, 0.12, 0) }, Theme.TweenSlow)
	C.tween(bottom, { Size = UDim2.new(1, 0, 0.16, 0) }, Theme.TweenSlow)
	local text = C.label("", {
		Parent = bottom,
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 20,
		TextColor3 = color,
		ZIndex = 91,
	})
	local oldType = camera.CameraType
	if focus then
		camera.CameraType = Enum.CameraType.Scriptable
		local goal = CFrame.lookAt(focus + Vector3.new(160, 90, 160), focus)
		TweenService:Create(camera, TweenInfo.new(#lines * 3.2, Enum.EasingStyle.Sine), { CFrame = goal })
			:Play()
	end
	for _, line in lines do
		text.Text = line
		text.TextTransparency = 1
		C.tween(text, { TextTransparency = 0 }, Theme.TweenSlow)
		task.wait(3.2)
	end
	camera.CameraType = oldType
	C.tween(top, { Size = UDim2.new(1, 0, 0, 0) }, Theme.TweenSlow)
	C.tween(bottom, { Size = UDim2.new(1, 0, 0, 0) }, Theme.TweenSlow).Completed:Wait()
	top:Destroy()
	bottom:Destroy()
end

local CUTSCENES = {
	ledger = {
		color = Theme.Colors.Gold,
		lines = {
			'"If you are reading this, the last ferry brought you here. Good."',
			'"The Lumen Heart powered every light in Halcyon. Victor wanted to own it - and sell the light back to us."',
			'"So I broke it into thirty pieces and hid them where only a curious soul would look."',
			'"Find them. Then decide what this city deserves." - Iris Vale',
		},
	},
	second_ledger = {
		color = Theme.Colors.Gold,
		lines = {
			'"The Blackout was never Victor\'s doing alone. The whole council knew - and looked away."',
			'"I hid the Heart, and then I hid myself, so nobody could make me give it back."',
			'"Now the city has its light again. The only question left is whether it deserves its founder."',
		},
	},
	iris_revealed = {
		color = Theme.Colors.Lumen,
		focus = "spire_lobby",
		lines = {
			"The Halcyon Wire runs a special edition. The ferry horn sounds three times.",
			"Iris Vale steps into the sunlight at Port Lumen for the first time in ten years.",
		},
	},
	iris_secret = {
		color = Theme.Colors.TextDim,
		lines = {
			"You close the Second Ledger and hand it back.",
			'"Thank you," she says. "Some stories are better kept." The archive goes quiet again.',
		},
	},
	ending_public = {
		color = Theme.Colors.Lumen,
		focus = "spire_lobby",
		lines = {
			"The Heart clicks into the Spire's crown.",
			"For the first time in ten years, the Skyline Spire glows teal.",
			"Every window in Halcyon lights up at once. Somewhere below, Marlo is crying. He'll deny it.",
		},
	},
	ending_private = {
		color = Theme.Colors.Coral,
		focus = "spire_lobby",
		lines = {
			"Victor's handshake is cold. The cheque is not.",
			"The Spire glows - Ashgrove gold, and only for those who pay.",
			"Juno's headline tomorrow will not be kind. But you can afford not to read it.",
		},
	},
}

local function applyEndingLook()
	local flags = State.data and State.data.flags
	if not flags then
		return
	end
	local color = if flags.ending_public
		then Color3.fromRGB(80, 240, 230)
		elseif flags.ending_private then Color3.fromRGB(255, 200, 80)
		else nil
	if not color then
		return
	end
	for _, ring in CollectionService:GetTagged("SpireRing") do
		(ring :: BasePart).Color = color
	end
	for _, crown in CollectionService:GetTagged("SpireCrown") do
		local c = crown :: BasePart
		c.Color = color
		c.Material = Enum.Material.Neon
		local light = c:FindFirstChildOfClass("PointLight")
		if light then
			light.Color = color
			light.Brightness = 3
		end
	end
end

function WorldFX.cinematic(lines: { string }, color: Color3, focus: Vector3?)
	letterbox(lines, color, focus)
end

-- Low graphics (Phone > Me > Settings): fewer post effects and particles on older phones.
local function applyGraphics()
	local low = State.data and State.data.settings and State.data.settings.lowGraphics == true
	if low == lowGraphics then
		return
	end
	lowGraphics = low
	for _, effect in Lighting:GetChildren() do
		if effect:IsA("BloomEffect") or effect:IsA("SunRaysEffect") then
			effect.Enabled = not low
		end
	end
	if rainPart then
		local emitter = rainPart:FindFirstChildOfClass("ParticleEmitter")
		if emitter then
			emitter.Rate = if low then 250 else 900
		end
	end
end

function WorldFX.start(parent: ScreenGui)
	gui = parent
	startSpinners()
	State.Changed:Connect(function()
		refreshShards()
		applyEndingLook()
		applyGraphics()
	end)
	CollectionService:GetInstanceAddedSignal("LumenShard"):Connect(refreshShards)
	Workspace:GetAttributeChangedSignal("ShardReveal"):Connect(refreshShards)
	Workspace:GetAttributeChangedSignal("Weather"):Connect(applyWeather)
	applyWeather()
	RunService.RenderStepped:Connect(function()
		if rainPart then
			rainPart.Position = camera.CFrame.Position + Vector3.new(0, 60, 0)
		end
	end)
	Net.on("Fireworks", function(pos)
		for i = 1, 8 do
			task.delay(
				i * 0.4,
				burst,
				pos + Vector3.new(math.random(-30, 30), math.random(20, 60), math.random(-30, 30))
			)
		end
	end)
	Net.on("SkyShow", skyShow)
	Net.on("Cutscene", function(id)
		local cs = CUTSCENES[id]
		if cs then
			letterbox(cs.lines, cs.color, cs.focus and State.locations[cs.focus])
			applyEndingLook()
		end
	end)
	Net.on("Telescope", function(target)
		local old = camera.CameraType
		camera.CameraType = Enum.CameraType.Scriptable
		local character = Players.LocalPlayer.Character
		local head = character and character:FindFirstChild("Head") :: BasePart?
		if head then
			camera.CFrame = CFrame.lookAt(head.Position, target + Vector3.new(0, 300, 0))
			camera.FieldOfView = 20
			task.wait(6)
		end
		camera.FieldOfView = 70
		camera.CameraType = old
	end)
end

return WorldFX
