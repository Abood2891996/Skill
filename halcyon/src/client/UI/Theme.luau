--!strict
-- Halcyon visual identity: deep harbour navy, Lumen teal, sunset coral, brass gold.
local Theme = {
	Colors = {
		Ink = Color3.fromRGB(10, 14, 24),
		Panel = Color3.fromRGB(16, 22, 36),
		PanelSoft = Color3.fromRGB(26, 34, 54),
		Line = Color3.fromRGB(48, 60, 88),
		Text = Color3.fromRGB(240, 244, 250),
		TextDim = Color3.fromRGB(150, 162, 186),
		Lumen = Color3.fromRGB(90, 230, 255),
		Coral = Color3.fromRGB(255, 120, 100),
		Gold = Color3.fromRGB(255, 205, 100),
		Good = Color3.fromRGB(110, 225, 150),
		Bad = Color3.fromRGB(255, 95, 95),
		Robux = Color3.fromRGB(30, 200, 120),
	},
	Fonts = {
		Display = Enum.Font.GothamBlack,
		Heading = Enum.Font.GothamBold,
		Body = Enum.Font.GothamMedium,
		Mono = Enum.Font.RobotoMono,
	},
	Radius = UDim.new(0, 14),
	Tween = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	TweenSlow = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
}
return Theme
