--!strict
-- Small declarative UI helpers. Everything is built in code so the UI ships with the
-- project and scales: a UIScale adapts layouts to phones, tablets, PCs and consoles.
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Theme)

local C = {}

-- new("Frame", { Size = ..., Parent = ... }, { child1, child2 })
function C.new(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className) :: any
	local parent = nil
	for k, v in props or {} do
		if k == "Parent" then
			parent = v
		elseif type(k) == "string" then
			inst[k] = v
		end
	end
	for _, child in children or {} do
		child.Parent = inst
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function C.corner(radius: UDim?): UICorner
	return C.new("UICorner", { CornerRadius = radius or Theme.Radius })
end

function C.stroke(color: Color3?, thickness: number?, transparency: number?): UIStroke
	return C.new(
		"UIStroke",
		{
			Color = color or Theme.Colors.Line,
			Thickness = thickness or 1,
			Transparency = transparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}
	)
end

function C.padding(px: number): UIPadding
	local u = UDim.new(0, px)
	return C.new("UIPadding", { PaddingLeft = u, PaddingRight = u, PaddingTop = u, PaddingBottom = u })
end

function C.list(direction: Enum.FillDirection?, gap: number?, align: Enum.HorizontalAlignment?): UIListLayout
	return C.new("UIListLayout", {
		FillDirection = direction or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
	})
end

function C.panel(props: { [string]: any }): Frame
	local p = table.clone(props)
	p.BackgroundColor3 = p.BackgroundColor3 or Theme.Colors.Panel
	p.BackgroundTransparency = p.BackgroundTransparency or 0.08
	p.BorderSizePixel = 0
	local frame = C.new("Frame", p, { C.corner(), C.stroke(Theme.Colors.Line, 1, 0.3) })
	return frame
end

function C.label(text: string, props: { [string]: any }?): TextLabel
	local p = table.clone(props or {})
	p.Text = text
	p.BackgroundTransparency = 1
	p.Font = p.Font or Theme.Fonts.Body
	p.TextColor3 = p.TextColor3 or Theme.Colors.Text
	p.TextSize = p.TextSize or 16
	p.TextXAlignment = p.TextXAlignment or Enum.TextXAlignment.Left
	p.TextWrapped = if p.TextWrapped == nil then true else p.TextWrapped
	p.Size = p.Size or UDim2.new(1, 0, 0, (p.TextSize :: number) + 6)
	return C.new("TextLabel", p)
end

-- Big, touch-friendly button (min height 44px).
function C.button(text: string, onClick: () -> (), props: { [string]: any }?): TextButton
	local p = table.clone(props or {})
	local color = p.Color or Theme.Colors.Lumen
	p.Color = nil
	p.Text = text
	p.AutoButtonColor = false
	p.BackgroundColor3 = color
	p.TextColor3 = p.TextColor3 or Theme.Colors.Ink
	p.Font = p.Font or Theme.Fonts.Heading
	p.TextSize = p.TextSize or 16
	p.Size = p.Size or UDim2.new(1, 0, 0, 44)
	p.Selectable = true
	local b = C.new("TextButton", p, { C.corner(UDim.new(0, 10)) })
	local base = color
	b.MouseEnter:Connect(function()
		TweenService:Create(b, Theme.Tween, { BackgroundColor3 = base:Lerp(Color3.new(1, 1, 1), 0.15) })
			:Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, Theme.Tween, { BackgroundColor3 = base }):Play()
	end)
	b.Activated:Connect(function()
		local s = b:FindFirstChildOfClass("UIScale") or C.new("UIScale", { Parent = b })
		s.Scale = 0.94
		TweenService:Create(s, Theme.Tween, { Scale = 1 }):Play()
		onClick()
	end)
	return b
end

function C.tween(inst: Instance, goal: { [string]: any }, info: TweenInfo?)
	local t = TweenService:Create(inst, info or Theme.Tween, goal)
	t:Play()
	return t
end

function C.clear(container: Instance)
	for _, child in container:GetChildren() do
		if
			not child:IsA("UIListLayout")
			and not child:IsA("UIPadding")
			and not child:IsA("UIGridLayout")
			and not child:IsA("UICorner")
			and not child:IsA("UIStroke")
		then
			child:Destroy()
		end
	end
end

-- Scrolling list that grows with content.
function C.scroll(props: { [string]: any }): ScrollingFrame
	local p = table.clone(props)
	p.BackgroundTransparency = 1
	p.BorderSizePixel = 0
	p.ScrollBarThickness = 6
	p.ScrollBarImageColor3 = Theme.Colors.Line
	p.AutomaticCanvasSize = Enum.AutomaticSize.Y
	p.CanvasSize = UDim2.new()
	p.ScrollingDirection = Enum.ScrollingDirection.Y
	return C.new("ScrollingFrame", p, { C.list(Enum.FillDirection.Vertical, 10), C.padding(4) })
end

function C.card(parent: Instance, height: number?): Frame
	return C.panel({
		Parent = parent,
		Size = UDim2.new(1, -8, 0, height or 0),
		AutomaticSize = if height then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Colors.PanelSoft,
	})
end

return C
