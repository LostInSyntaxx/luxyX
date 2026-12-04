--!strict
--[[
	luxyX - Core/Theme.luau
	Color palettes, typography tokens, and live theme registry.
	Default "Midnight" theme matches the sleek dark dashboard aesthetic.
]]

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)

export type ThemePalette = {
	WindowBackground: Color3,
	WindowBorder: Color3,
	TabBarBackground: Color3,
	TabBarBorder: Color3,
	TabActiveBackground: Color3,
	TabActiveBorder: Color3,
	TabHoverBackground: Color3,
	Surface: Color3,
	SurfaceHover: Color3,
	SurfaceBorder: Color3,
	Card: Color3,
	CardHover: Color3,
	CardBorder: Color3,
	CardBorderHover: Color3,
	InputBackground: Color3,
	InputBorder: Color3,
	InputFocusBorder: Color3,
	BadgeBackground: Color3,
	BadgeText: Color3,
	TextPrimary: Color3,
	TextSecondary: Color3,
	TextMuted: Color3,
	Accent: Color3,
	AccentHover: Color3,
	ToggleOff: Color3,
	ToggleKnob: Color3,
	TrafficRed: Color3,
	TrafficYellow: Color3,
	TrafficGreen: Color3,
	ChevronBackground: Color3,
	ChevronBorder: Color3,
	TooltipBackground: Color3,
	TooltipBorder: Color3,
	ScrollBar: Color3,
	Divider: Color3,
	Success: Color3,
	Warning: Color3,
	Danger: Color3,
	Info: Color3,
}

local Theme = {}

Theme.Changed = Signal.new()

Theme.Presets = {
	Midnight = {
		WindowBackground = Color3.fromRGB(11, 11, 17),
		WindowBorder = Color3.fromRGB(36, 36, 48),
		TabBarBackground = Color3.fromRGB(15, 15, 22),
		TabBarBorder = Color3.fromRGB(30, 30, 41),
		TabActiveBackground = Color3.fromRGB(30, 30, 40),
		TabActiveBorder = Color3.fromRGB(68, 68, 84),
		TabHoverBackground = Color3.fromRGB(22, 22, 31),
		Surface = Color3.fromRGB(18, 18, 25),
		SurfaceHover = Color3.fromRGB(23, 23, 32),
		SurfaceBorder = Color3.fromRGB(33, 33, 45),
		Card = Color3.fromRGB(24, 24, 32),
		CardHover = Color3.fromRGB(31, 31, 41),
		CardBorder = Color3.fromRGB(58, 58, 72),
		CardBorderHover = Color3.fromRGB(84, 84, 102),
		InputBackground = Color3.fromRGB(26, 26, 35),
		InputBorder = Color3.fromRGB(44, 44, 58),
		InputFocusBorder = Color3.fromRGB(92, 92, 118),
		BadgeBackground = Color3.fromRGB(240, 240, 246),
		BadgeText = Color3.fromRGB(14, 14, 20),
		TextPrimary = Color3.fromRGB(245, 245, 250),
		TextSecondary = Color3.fromRGB(146, 146, 162),
		TextMuted = Color3.fromRGB(108, 108, 124),
		Accent = Color3.fromRGB(52, 211, 105),
		AccentHover = Color3.fromRGB(68, 224, 120),
		ToggleOff = Color3.fromRGB(38, 38, 50),
		ToggleKnob = Color3.fromRGB(250, 250, 252),
		TrafficRed = Color3.fromRGB(239, 83, 80),
		TrafficYellow = Color3.fromRGB(245, 184, 65),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(23, 23, 32),
		ChevronBorder = Color3.fromRGB(43, 43, 57),
		TooltipBackground = Color3.fromRGB(21, 21, 29),
		TooltipBorder = Color3.fromRGB(58, 58, 74),
		ScrollBar = Color3.fromRGB(56, 56, 72),
		Divider = Color3.fromRGB(34, 34, 46),
		Success = Color3.fromRGB(52, 211, 105),
		Warning = Color3.fromRGB(245, 184, 65),
		Danger = Color3.fromRGB(239, 83, 80),
		Info = Color3.fromRGB(96, 165, 250),
	},

	Obsidian = {
		WindowBackground = Color3.fromRGB(9, 9, 11),
		WindowBorder = Color3.fromRGB(39, 39, 42),
		TabBarBackground = Color3.fromRGB(14, 14, 17),
		TabBarBorder = Color3.fromRGB(32, 32, 36),
		TabActiveBackground = Color3.fromRGB(28, 28, 32),
		TabActiveBorder = Color3.fromRGB(72, 72, 80),
		TabHoverBackground = Color3.fromRGB(21, 21, 25),
		Surface = Color3.fromRGB(17, 17, 20),
		SurfaceHover = Color3.fromRGB(23, 23, 27),
		SurfaceBorder = Color3.fromRGB(34, 34, 39),
		Card = Color3.fromRGB(24, 24, 27),
		CardHover = Color3.fromRGB(32, 32, 36),
		CardBorder = Color3.fromRGB(63, 63, 70),
		CardBorderHover = Color3.fromRGB(92, 92, 102),
		InputBackground = Color3.fromRGB(24, 24, 28),
		InputBorder = Color3.fromRGB(45, 45, 52),
		InputFocusBorder = Color3.fromRGB(113, 113, 122),
		BadgeBackground = Color3.fromRGB(244, 244, 245),
		BadgeText = Color3.fromRGB(9, 9, 11),
		TextPrimary = Color3.fromRGB(250, 250, 250),
		TextSecondary = Color3.fromRGB(161, 161, 170),
		TextMuted = Color3.fromRGB(113, 113, 122),
		Accent = Color3.fromRGB(139, 92, 246),
		AccentHover = Color3.fromRGB(157, 116, 250),
		ToggleOff = Color3.fromRGB(39, 39, 44),
		ToggleKnob = Color3.fromRGB(250, 250, 250),
		TrafficRed = Color3.fromRGB(239, 83, 80),
		TrafficYellow = Color3.fromRGB(245, 184, 65),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(24, 24, 27),
		ChevronBorder = Color3.fromRGB(46, 46, 52),
		TooltipBackground = Color3.fromRGB(20, 20, 24),
		TooltipBorder = Color3.fromRGB(63, 63, 70),
		ScrollBar = Color3.fromRGB(63, 63, 70),
		Divider = Color3.fromRGB(36, 36, 42),
		Success = Color3.fromRGB(52, 211, 105),
		Warning = Color3.fromRGB(245, 184, 65),
		Danger = Color3.fromRGB(239, 83, 80),
		Info = Color3.fromRGB(96, 165, 250),
	},

	Ocean = {
		WindowBackground = Color3.fromRGB(10, 14, 23),
		WindowBorder = Color3.fromRGB(30, 44, 66),
		TabBarBackground = Color3.fromRGB(13, 19, 31),
		TabBarBorder = Color3.fromRGB(26, 38, 58),
		TabActiveBackground = Color3.fromRGB(22, 34, 54),
		TabActiveBorder = Color3.fromRGB(56, 84, 126),
		TabHoverBackground = Color3.fromRGB(18, 27, 43),
		Surface = Color3.fromRGB(15, 22, 36),
		SurfaceHover = Color3.fromRGB(20, 29, 46),
		SurfaceBorder = Color3.fromRGB(29, 42, 64),
		Card = Color3.fromRGB(19, 28, 45),
		CardHover = Color3.fromRGB(25, 37, 58),
		CardBorder = Color3.fromRGB(46, 67, 100),
		CardBorderHover = Color3.fromRGB(72, 102, 148),
		InputBackground = Color3.fromRGB(21, 31, 50),
		InputBorder = Color3.fromRGB(38, 56, 86),
		InputFocusBorder = Color3.fromRGB(56, 189, 248),
		BadgeBackground = Color3.fromRGB(224, 242, 254),
		BadgeText = Color3.fromRGB(10, 18, 32),
		TextPrimary = Color3.fromRGB(241, 245, 249),
		TextSecondary = Color3.fromRGB(148, 163, 184),
		TextMuted = Color3.fromRGB(100, 116, 139),
		Accent = Color3.fromRGB(56, 189, 248),
		AccentHover = Color3.fromRGB(86, 204, 252),
		ToggleOff = Color3.fromRGB(30, 44, 66),
		ToggleKnob = Color3.fromRGB(248, 250, 252),
		TrafficRed = Color3.fromRGB(239, 83, 80),
		TrafficYellow = Color3.fromRGB(245, 184, 65),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(20, 30, 48),
		ChevronBorder = Color3.fromRGB(38, 55, 84),
		TooltipBackground = Color3.fromRGB(15, 23, 38),
		TooltipBorder = Color3.fromRGB(48, 70, 105),
		ScrollBar = Color3.fromRGB(51, 74, 110),
		Divider = Color3.fromRGB(30, 44, 66),
		Success = Color3.fromRGB(52, 211, 105),
		Warning = Color3.fromRGB(245, 184, 65),
		Danger = Color3.fromRGB(239, 83, 80),
		Info = Color3.fromRGB(56, 189, 248),
	},

	Crimson = {
		WindowBackground = Color3.fromRGB(15, 11, 14),
		WindowBorder = Color3.fromRGB(48, 34, 42),
		TabBarBackground = Color3.fromRGB(20, 14, 18),
		TabBarBorder = Color3.fromRGB(40, 28, 35),
		TabActiveBackground = Color3.fromRGB(38, 24, 32),
		TabActiveBorder = Color3.fromRGB(92, 54, 72),
		TabHoverBackground = Color3.fromRGB(28, 19, 24),
		Surface = Color3.fromRGB(23, 17, 21),
		SurfaceHover = Color3.fromRGB(29, 21, 26),
		SurfaceBorder = Color3.fromRGB(44, 31, 38),
		Card = Color3.fromRGB(30, 22, 27),
		CardHover = Color3.fromRGB(38, 28, 34),
		CardBorder = Color3.fromRGB(72, 50, 62),
		CardBorderHover = Color3.fromRGB(108, 72, 90),
		InputBackground = Color3.fromRGB(32, 23, 28),
		InputBorder = Color3.fromRGB(56, 39, 48),
		InputFocusBorder = Color3.fromRGB(244, 63, 94),
		BadgeBackground = Color3.fromRGB(255, 241, 242),
		BadgeText = Color3.fromRGB(24, 12, 16),
		TextPrimary = Color3.fromRGB(250, 245, 247),
		TextSecondary = Color3.fromRGB(168, 146, 158),
		TextMuted = Color3.fromRGB(122, 104, 114),
		Accent = Color3.fromRGB(244, 63, 94),
		AccentHover = Color3.fromRGB(251, 88, 114),
		ToggleOff = Color3.fromRGB(48, 35, 42),
		ToggleKnob = Color3.fromRGB(252, 250, 251),
		TrafficRed = Color3.fromRGB(239, 83, 80),
		TrafficYellow = Color3.fromRGB(245, 184, 65),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(30, 21, 26),
		ChevronBorder = Color3.fromRGB(54, 38, 47),
		TooltipBackground = Color3.fromRGB(25, 18, 22),
		TooltipBorder = Color3.fromRGB(72, 50, 62),
		ScrollBar = Color3.fromRGB(74, 52, 64),
		Divider = Color3.fromRGB(46, 32, 40),
		Success = Color3.fromRGB(52, 211, 105),
		Warning = Color3.fromRGB(245, 184, 65),
		Danger = Color3.fromRGB(244, 63, 94),
		Info = Color3.fromRGB(96, 165, 250),
	},
}

-- Resolve modern crisp geometric sans-serif with safe fallback
local function resolveFont(family: string, weight: Enum.FontWeight, fallbackEnum: Enum.Font): Font
	local ok, font = pcall(function()
		return Font.new(family, weight, Enum.FontStyle.Normal)
	end)
	if ok and font then
		return font
	end
	return Font.fromEnum(fallbackEnum)
end

Theme.Fonts = {
	Regular = resolveFont("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.Font.Gotham),
	Medium = resolveFont("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.Font.GothamMedium),
	SemiBold = resolveFont("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.Font.GothamBold),
	Bold = resolveFont("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.Font.GothamBold),
	ExtraBold = resolveFont("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.ExtraBold, Enum.Font.GothamBlack),
	Mono = resolveFont("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium, Enum.Font.Code),
}

-- Active theme table (mutated in place so existing references stay updated)
Theme.Current = table.clone(Theme.Presets.Midnight) :: ThemePalette
Theme.CurrentName = "Midnight"

-- Bindings: list of { Instance, Property, Key } for live theme switching
local bindings: { { instance: Instance, property: string, key: string } } = {}

function Theme.Bind(instance: Instance, property: string, key: string)
	local color = (Theme.Current :: any)[key]
	if color ~= nil then
		(instance :: any)[property] = color
	end
	table.insert(bindings, {
		instance = instance,
		property = property,
		key = key,
	})
end

function Theme.Register(name: string, palette: { [string]: Color3 })
	local merged = table.clone(Theme.Presets.Midnight)
	for k, v in pairs(palette) do
		(merged :: any)[k] = v
	end
	Theme.Presets[name] = merged
end

function Theme.Set(themeOrName: string | { [string]: Color3 })
	local source: { [string]: Color3 }? = nil
	if type(themeOrName) == "string" then
		source = Theme.Presets[themeOrName]
		assert(source ~= nil, `[luxyX.Theme] Unknown theme "{themeOrName}"`)
		Theme.CurrentName = themeOrName
	elseif type(themeOrName) == "table" then
		source = themeOrName
		Theme.CurrentName = "Custom"
	end

	if not source then
		return
	end

	for k, v in pairs(Theme.Presets.Midnight) do
		(Theme.Current :: any)[k] = source[k] or v
	end

	-- Update all live bound instances and prune destroyed ones
	for i = #bindings, 1, -1 do
		local b = bindings[i]
		if b.instance.Parent == nil then
			table.remove(bindings, i)
		else
			local newColor = (Theme.Current :: any)[b.key]
			if newColor ~= nil then
				pcall(function()
					(b.instance :: any)[b.property] = newColor
				end)
			end
		end
	end

	Theme.Changed:Fire(Theme.Current, Theme.CurrentName)
end

function Theme.GetNames(): { string }
	local names = {}
	for name in pairs(Theme.Presets) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

return Theme
