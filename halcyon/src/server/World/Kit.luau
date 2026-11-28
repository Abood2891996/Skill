--!strict
-- Small building blocks for code-generated geometry. Defaults are tuned for performance:
-- anchored, no shadows for small parts, simple collision for decoration.
local Kit = {}

export type PartProps = { [string]: any }

function Kit.part(props: PartProps): BasePart
	local className = props.ClassName or "Part"
	local p = Instance.new(className) :: any
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in props do
		if k ~= "ClassName" and k ~= "Parent" and k ~= "Tags" then
			p[k] = v
		end
	end
	if
		props.Size
		and (props.Size.X < 6 and props.Size.Y < 6 and props.Size.Z < 6)
		and props.CastShadow == nil
	then
		p.CastShadow = false
	end
	if props.Tags then
		for _, tag in props.Tags do
			p:AddTag(tag)
		end
	end
	p.Parent = props.Parent
	return p
end

function Kit.model(name: string, parent: Instance, atomic: boolean?): Model
	local m = Instance.new("Model")
	m.Name = name
	if atomic then
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	end
	m.Parent = parent
	return m
end

function Kit.rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- Adds a text sign on one face of a part.
function Kit.sign(part: BasePart, text: string, opts: { [string]: any }?): TextLabel
	local o = opts or {}
	local gui = Instance.new("SurfaceGui")
	gui.Face = o.face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = o.ppu or 24
	gui.LightInfluence = o.lightInfluence or 0
	gui.Brightness = o.brightness or 1.4
	gui.MaxDistance = o.maxDistance or 600
	gui.ResetOnSpawn = false
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = o.background or Color3.fromRGB(14, 16, 24)
	label.BackgroundTransparency = if o.background then 0 else 1
	label.TextColor3 = o.color or Color3.fromRGB(255, 255, 255)
	label.Font = o.font or Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.05, 0)
	pad.PaddingRight = UDim.new(0.05, 0)
	pad.PaddingTop = UDim.new(0.08, 0)
	pad.PaddingBottom = UDim.new(0.08, 0)
	pad.Parent = label
	gui.Parent = part
	return label
end

function Kit.prompt(
	parent: Instance,
	action: string,
	object: string,
	hold: number?,
	distance: number?
): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.ObjectText = object
	prompt.HoldDuration = hold or 0
	prompt.MaxActivationDistance = distance or 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = parent
	return prompt
end

function Kit.light(parent: BasePart, color: Color3, range: number, brightness: number?, kind: string?): Light
	local l = Instance.new(kind or "PointLight") :: any
	l.Color = color
	l.Range = range
	l.Brightness = brightness or 1.5
	l.Shadows = false
	l.Parent = parent
	return l
end

return Kit
