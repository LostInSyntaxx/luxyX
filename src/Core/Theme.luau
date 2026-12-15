--!strict
--[[
	luxyX - Core/Theme.luau
	Color palettes, typography tokens, and live theme registry.
	Default "Noir" theme uses pure carbon #0A0A0A, elevated #171717 surfaces,
	razor-thin hairline borders, and high-contrast #FFFFFF white action buttons.
]]

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)

export type ThemePalette = {
	WindowBackground: Color3,
	WindowBorder: Color3,
	SidebarBackground: Color3,
	TopBarBackground: Color3,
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
	InsetBackground: Color3,
	InsetHover: Color3,
	InsetBorder: Color3,
	InputBackground: Color3,
	InputBorder: Color3,
	InputFocusBorder: Color3,
	ButtonBackground: Color3,
	ButtonHover: Color3,
	ButtonActive: Color3,
	ButtonText: Color3,
	ButtonBorder: Color3,
	BadgeBackground: Color3,
	BadgeText: Color3,
	TextPrimary: Color3,
	TextSecondary: Color3,
	TextMuted: Color3,
	Accent: Color3,
	AccentHover: Color3,
	AccentText: Color3,
	ToggleOff: Color3,
	ToggleKnobOn: Color3,
	ToggleKnobOff: Color3,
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
	-- Primary v2.0 signature palette: #0A0A0A canvas + #171717 surfaces + #FFFFFF white buttons
	Noir = {
		WindowBackground = Color3.fromRGB(10, 10, 10), -- #0A0A0A
		WindowBorder = Color3.fromRGB(38, 38, 38), -- #262626
		SidebarBackground = Color3.fromRGB(14, 14, 14), -- #0E0E0E
		TopBarBackground = Color3.fromRGB(10, 10, 10), -- #0A0A0A
		TabBarBackground = Color3.fromRGB(14, 14, 14), -- #0E0E0E
		TabBarBorder = Color3.fromRGB(32, 32, 32), -- #202020
		TabActiveBackground = Color3.fromRGB(23, 23, 23), -- #171717
		TabActiveBorder = Color3.fromRGB(46, 46, 46), -- #2E2E2E
		TabHoverBackground = Color3.fromRGB(20, 20, 20), -- #141414
		Surface = Color3.fromRGB(23, 23, 23), -- #171717
		SurfaceHover = Color3.fromRGB(31, 31, 31), -- #1F1F1F
		SurfaceBorder = Color3.fromRGB(38, 38, 38), -- #262626
		Card = Color3.fromRGB(23, 23, 23), -- #171717
		CardHover = Color3.fromRGB(30, 30, 30), -- #1E1E1E
		CardBorder = Color3.fromRGB(42, 42, 42), -- #2A2A2A
		CardBorderHover = Color3.fromRGB(68, 68, 68), -- #444444
		InsetBackground = Color3.fromRGB(14, 14, 14), -- #0E0E0E
		InsetHover = Color3.fromRGB(20, 20, 20), -- #141414
		InsetBorder = Color3.fromRGB(36, 36, 36), -- #242424
		InputBackground = Color3.fromRGB(10, 10, 10), -- #0A0A0A
		InputBorder = Color3.fromRGB(42, 42, 42), -- #2A2A2A
		InputFocusBorder = Color3.fromRGB(255, 255, 255), -- #FFFFFF crisp focus ring
		ButtonBackground = Color3.fromRGB(255, 255, 255), -- #FFFFFF white button
		ButtonHover = Color3.fromRGB(232, 232, 232), -- #E8E8E8
		ButtonActive = Color3.fromRGB(212, 212, 212), -- #D4D4D4
		ButtonText = Color3.fromRGB(10, 10, 10), -- #0A0A0A
		ButtonBorder = Color3.fromRGB(255, 255, 255), -- #FFFFFF
		BadgeBackground = Color3.fromRGB(255, 255, 255), -- #FFFFFF
		BadgeText = Color3.fromRGB(10, 10, 10), -- #0A0A0A
		TextPrimary = Color3.fromRGB(250, 250, 250), -- #FAFAFA
		TextSecondary = Color3.fromRGB(163, 163, 163), -- #A3A3A3
		TextMuted = Color3.fromRGB(115, 115, 115), -- #737373
		Accent = Color3.fromRGB(255, 255, 255), -- #FFFFFF
		AccentHover = Color3.fromRGB(230, 230, 230), -- #E6E6E6
		AccentText = Color3.fromRGB(10, 10, 10), -- #0A0A0A
		ToggleOff = Color3.fromRGB(38, 38, 38), -- #262626
		ToggleKnobOn = Color3.fromRGB(10, 10, 10), -- #0A0A0A on white track
		ToggleKnobOff = Color3.fromRGB(163, 163, 163), -- #A3A3A3 on dark track
		ToggleKnob = Color3.fromRGB(255, 255, 255),
		TrafficRed = Color3.fromRGB(239, 83, 80),
		TrafficYellow = Color3.fromRGB(245, 184, 65),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(15, 15, 15), -- #0F0F0F
		ChevronBorder = Color3.fromRGB(40, 40, 40), -- #282828
		TooltipBackground = Color3.fromRGB(23, 23, 23), -- #171717
		TooltipBorder = Color3.fromRGB(52, 52, 52), -- #343434
		ScrollBar = Color3.fromRGB(56, 56, 56), -- #383838
		Divider = Color3.fromRGB(34, 34, 34), -- #222222
		Success = Color3.fromRGB(34, 197, 94), -- #22C55E
		Warning = Color3.fromRGB(245, 158, 11), -- #F59E0B
		Danger = Color3.fromRGB(239, 68, 68), -- #EF4444
		Info = Color3.fromRGB(229, 229, 229), -- #E5E5E5
	},

	-- Emerald Monochrome: #0A0A0A + #171717 + crisp white buttons + emerald accent
	CarbonEmerald = {
		WindowBackground = Color3.fromRGB(10, 10, 10),
		WindowBorder = Color3.fromRGB(38, 38, 38),
		SidebarBackground = Color3.fromRGB(14, 14, 14),
		TopBarBackground = Color3.fromRGB(10, 10, 10),
		TabBarBackground = Color3.fromRGB(14, 14, 14),
		TabBarBorder = Color3.fromRGB(32, 32, 32),
		TabActiveBackground = Color3.fromRGB(23, 23, 23),
		TabActiveBorder = Color3.fromRGB(46, 46, 46),
		TabHoverBackground = Color3.fromRGB(20, 20, 20),
		Surface = Color3.fromRGB(23, 23, 23),
		SurfaceHover = Color3.fromRGB(31, 31, 31),
		SurfaceBorder = Color3.fromRGB(38, 38, 38),
		Card = Color3.fromRGB(23, 23, 23),
		CardHover = Color3.fromRGB(30, 30, 30),
		CardBorder = Color3.fromRGB(42, 42, 42),
		CardBorderHover = Color3.fromRGB(68, 68, 68),
		InsetBackground = Color3.fromRGB(14, 14, 14),
		InsetHover = Color3.fromRGB(20, 20, 20),
		InsetBorder = Color3.fromRGB(36, 36, 36),
		InputBackground = Color3.fromRGB(10, 10, 10),
		InputBorder = Color3.fromRGB(42, 42, 42),
		InputFocusBorder = Color3.fromRGB(52, 211, 105),
		ButtonBackground = Color3.fromRGB(255, 255, 255),
		ButtonHover = Color3.fromRGB(232, 232, 232),
		ButtonActive = Color3.fromRGB(212, 212, 212),
		ButtonText = Color3.fromRGB(10, 10, 10),
		ButtonBorder = Color3.fromRGB(255, 255, 255),
		BadgeBackground = Color3.fromRGB(255, 255, 255),
		BadgeText = Color3.fromRGB(10, 10, 10),
		TextPrimary = Color3.fromRGB(250, 250, 250),
		TextSecondary = Color3.fromRGB(163, 163, 163),
		TextMuted = Color3.fromRGB(115, 115, 115),
		Accent = Color3.fromRGB(52, 211, 105),
		AccentHover = Color3.fromRGB(68, 224, 120),
		AccentText = Color3.fromRGB(10, 10, 10),
		ToggleOff = Color3.fromRGB(38, 38, 38),
		ToggleKnobOn = Color3.fromRGB(255, 255, 255),
		ToggleKnobOff = Color3.fromRGB(163, 163, 163),
		ToggleKnob = Color3.fromRGB(255, 255, 255),
		TrafficRed = Color3.fromRGB(239, 68, 68),
		TrafficYellow = Color3.fromRGB(245, 158, 11),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(15, 15, 15),
		ChevronBorder = Color3.fromRGB(40, 40, 40),
		TooltipBackground = Color3.fromRGB(23, 23, 23),
		TooltipBorder = Color3.fromRGB(52, 52, 52),
		ScrollBar = Color3.fromRGB(56, 56, 56),
		Divider = Color3.fromRGB(34, 34, 34),
		Success = Color3.fromRGB(52, 211, 105),
		Warning = Color3.fromRGB(245, 158, 11),
		Danger = Color3.fromRGB(239, 68, 68),
		Info = Color3.fromRGB(96, 165, 250),
	},

	Midnight = {
		WindowBackground = Color3.fromRGB(11, 11, 17),
		WindowBorder = Color3.fromRGB(36, 36, 48),
		SidebarBackground = Color3.fromRGB(15, 15, 22),
		TopBarBackground = Color3.fromRGB(11, 11, 17),
		TabBarBackground = Color3.fromRGB(15, 15, 22),
		TabBarBorder = Color3.fromRGB(30, 30, 41),
		TabActiveBackground = Color3.fromRGB(26, 26, 36),
		TabActiveBorder = Color3.fromRGB(56, 56, 72),
		TabHoverBackground = Color3.fromRGB(21, 21, 30),
		Surface = Color3.fromRGB(20, 20, 29),
		SurfaceHover = Color3.fromRGB(27, 27, 38),
		SurfaceBorder = Color3.fromRGB(36, 36, 50),
		Card = Color3.fromRGB(24, 24, 34),
		CardHover = Color3.fromRGB(31, 31, 44),
		CardBorder = Color3.fromRGB(48, 48, 64),
		CardBorderHover = Color3.fromRGB(76, 76, 96),
		InsetBackground = Color3.fromRGB(14, 14, 21),
		InsetHover = Color3.fromRGB(20, 20, 29),
		InsetBorder = Color3.fromRGB(34, 34, 48),
		InputBackground = Color3.fromRGB(12, 12, 18),
		InputBorder = Color3.fromRGB(44, 44, 58),
		InputFocusBorder = Color3.fromRGB(245, 245, 250),
		ButtonBackground = Color3.fromRGB(255, 255, 255),
		ButtonHover = Color3.fromRGB(232, 232, 240),
		ButtonActive = Color3.fromRGB(212, 212, 224),
		ButtonText = Color3.fromRGB(11, 11, 17),
		ButtonBorder = Color3.fromRGB(255, 255, 255),
		BadgeBackground = Color3.fromRGB(245, 245, 250),
		BadgeText = Color3.fromRGB(11, 11, 17),
		TextPrimary = Color3.fromRGB(245, 245, 250),
		TextSecondary = Color3.fromRGB(148, 148, 166),
		TextMuted = Color3.fromRGB(108, 108, 126),
		Accent = Color3.fromRGB(52, 211, 105),
		AccentHover = Color3.fromRGB(68, 224, 120),
		AccentText = Color3.fromRGB(11, 11, 17),
		ToggleOff = Color3.fromRGB(38, 38, 52),
		ToggleKnobOn = Color3.fromRGB(255, 255, 255),
		ToggleKnobOff = Color3.fromRGB(156, 156, 174),
		ToggleKnob = Color3.fromRGB(250, 250, 252),
		TrafficRed = Color3.fromRGB(239, 83, 80),
		TrafficYellow = Color3.fromRGB(245, 184, 65),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(16, 16, 24),
		ChevronBorder = Color3.fromRGB(40, 40, 54),
		TooltipBackground = Color3.fromRGB(21, 21, 30),
		TooltipBorder = Color3.fromRGB(56, 56, 72),
		ScrollBar = Color3.fromRGB(56, 56, 72),
		Divider = Color3.fromRGB(34, 34, 48),
		Success = Color3.fromRGB(52, 211, 105),
		Warning = Color3.fromRGB(245, 184, 65),
		Danger = Color3.fromRGB(239, 83, 80),
		Info = Color3.fromRGB(96, 165, 250),
	},

	Ocean = {
		WindowBackground = Color3.fromRGB(9, 13, 22),
		WindowBorder = Color3.fromRGB(30, 44, 66),
		SidebarBackground = Color3.fromRGB(13, 19, 31),
		TopBarBackground = Color3.fromRGB(9, 13, 22),
		TabBarBackground = Color3.fromRGB(13, 19, 31),
		TabBarBorder = Color3.fromRGB(26, 38, 58),
		TabActiveBackground = Color3.fromRGB(22, 34, 54),
		TabActiveBorder = Color3.fromRGB(50, 76, 116),
		TabHoverBackground = Color3.fromRGB(18, 27, 43),
		Surface = Color3.fromRGB(17, 25, 40),
		SurfaceHover = Color3.fromRGB(23, 34, 54),
		SurfaceBorder = Color3.fromRGB(30, 44, 68),
		Card = Color3.fromRGB(19, 28, 45),
		CardHover = Color3.fromRGB(25, 37, 58),
		CardBorder = Color3.fromRGB(42, 62, 92),
		CardBorderHover = Color3.fromRGB(68, 98, 144),
		InsetBackground = Color3.fromRGB(12, 18, 30),
		InsetHover = Color3.fromRGB(18, 27, 44),
		InsetBorder = Color3.fromRGB(28, 42, 66),
		InputBackground = Color3.fromRGB(10, 15, 25),
		InputBorder = Color3.fromRGB(38, 56, 86),
		InputFocusBorder = Color3.fromRGB(255, 255, 255),
		ButtonBackground = Color3.fromRGB(255, 255, 255),
		ButtonHover = Color3.fromRGB(226, 238, 252),
		ButtonActive = Color3.fromRGB(203, 223, 245),
		ButtonText = Color3.fromRGB(9, 13, 22),
		ButtonBorder = Color3.fromRGB(255, 255, 255),
		BadgeBackground = Color3.fromRGB(240, 248, 255),
		BadgeText = Color3.fromRGB(9, 13, 22),
		TextPrimary = Color3.fromRGB(241, 245, 249),
		TextSecondary = Color3.fromRGB(148, 163, 184),
		TextMuted = Color3.fromRGB(100, 116, 139),
		Accent = Color3.fromRGB(56, 189, 248),
		AccentHover = Color3.fromRGB(86, 204, 252),
		AccentText = Color3.fromRGB(9, 13, 22),
		ToggleOff = Color3.fromRGB(30, 44, 66),
		ToggleKnobOn = Color3.fromRGB(255, 255, 255),
		ToggleKnobOff = Color3.fromRGB(148, 163, 184),
		ToggleKnob = Color3.fromRGB(248, 250, 252),
		TrafficRed = Color3.fromRGB(239, 83, 80),
		TrafficYellow = Color3.fromRGB(245, 184, 65),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(15, 22, 36),
		ChevronBorder = Color3.fromRGB(38, 55, 84),
		TooltipBackground = Color3.fromRGB(15, 23, 38),
		TooltipBorder = Color3.fromRGB(48, 70, 105),
		ScrollBar = Color3.fromRGB(51, 74, 110),
		Divider = Color3.fromRGB(28, 42, 66),
		Success = Color3.fromRGB(52, 211, 105),
		Warning = Color3.fromRGB(245, 184, 65),
		Danger = Color3.fromRGB(239, 83, 80),
		Info = Color3.fromRGB(56, 189, 248),
	},

	Crimson = {
		WindowBackground = Color3.fromRGB(12, 10, 11),
		WindowBorder = Color3.fromRGB(46, 34, 40),
		SidebarBackground = Color3.fromRGB(17, 13, 15),
		TopBarBackground = Color3.fromRGB(12, 10, 11),
		TabBarBackground = Color3.fromRGB(17, 13, 15),
		TabBarBorder = Color3.fromRGB(38, 28, 33),
		TabActiveBackground = Color3.fromRGB(30, 21, 25),
		TabActiveBorder = Color3.fromRGB(68, 44, 54),
		TabHoverBackground = Color3.fromRGB(24, 17, 20),
		Surface = Color3.fromRGB(23, 18, 20),
		SurfaceHover = Color3.fromRGB(31, 23, 27),
		SurfaceBorder = Color3.fromRGB(46, 33, 39),
		Card = Color3.fromRGB(26, 20, 23),
		CardHover = Color3.fromRGB(34, 25, 29),
		CardBorder = Color3.fromRGB(56, 40, 48),
		CardBorderHover = Color3.fromRGB(92, 62, 76),
		InsetBackground = Color3.fromRGB(15, 12, 13),
		InsetHover = Color3.fromRGB(22, 17, 19),
		InsetBorder = Color3.fromRGB(40, 29, 34),
		InputBackground = Color3.fromRGB(12, 10, 11),
		InputBorder = Color3.fromRGB(52, 37, 44),
		InputFocusBorder = Color3.fromRGB(255, 255, 255),
		ButtonBackground = Color3.fromRGB(255, 255, 255),
		ButtonHover = Color3.fromRGB(244, 232, 236),
		ButtonActive = Color3.fromRGB(230, 212, 218),
		ButtonText = Color3.fromRGB(12, 10, 11),
		ButtonBorder = Color3.fromRGB(255, 255, 255),
		BadgeBackground = Color3.fromRGB(255, 241, 242),
		BadgeText = Color3.fromRGB(18, 12, 14),
		TextPrimary = Color3.fromRGB(250, 245, 247),
		TextSecondary = Color3.fromRGB(168, 148, 156),
		TextMuted = Color3.fromRGB(120, 104, 112),
		Accent = Color3.fromRGB(244, 63, 94),
		AccentHover = Color3.fromRGB(251, 88, 114),
		AccentText = Color3.fromRGB(255, 255, 255),
		ToggleOff = Color3.fromRGB(46, 34, 40),
		ToggleKnobOn = Color3.fromRGB(255, 255, 255),
		ToggleKnobOff = Color3.fromRGB(168, 148, 156),
		ToggleKnob = Color3.fromRGB(252, 250, 251),
		TrafficRed = Color3.fromRGB(239, 83, 80),
		TrafficYellow = Color3.fromRGB(245, 184, 65),
		TrafficGreen = Color3.fromRGB(52, 211, 105),
		ChevronBackground = Color3.fromRGB(18, 14, 16),
		ChevronBorder = Color3.fromRGB(50, 36, 43),
		TooltipBackground = Color3.fromRGB(24, 18, 21),
		TooltipBorder = Color3.fromRGB(64, 46, 54),
		ScrollBar = Color3.fromRGB(70, 50, 60),
		Divider = Color3.fromRGB(42, 30, 36),
		Success = Color3.fromRGB(52, 211, 105),
		Warning = Color3.fromRGB(245, 184, 65),
		Danger = Color3.fromRGB(244, 63, 94),
		Info = Color3.fromRGB(96, 165, 250),
	},
}

-- Backwards compatibility alias
Theme.Presets.Obsidian = Theme.Presets.Noir

-- Resolve modern crisp native Roblox typography (BuilderSans + BuilderExtended + BuilderMono)
local function resolveFont(family: string, weight: Enum.FontWeight, fallbackEnum: Enum.Font): Font
	local ok, font = pcall(function()
		return Font.new(family, weight, Enum.FontStyle.Normal)
	end)
	if ok and font then
		return font
	end
	return Font.fromEnum(fallbackEnum)
end

local UI_FAMILY = "rbxasset://fonts/families/BuilderSans.json"
local DISPLAY_FAMILY = "rbxasset://fonts/families/BuilderExtended.json"
local MONO_FAMILY = "rbxasset://fonts/families/BuilderMono.json"

Theme.Fonts = {
	Regular = resolveFont(UI_FAMILY, Enum.FontWeight.Regular, Enum.Font.BuilderSans),
	Medium = resolveFont(UI_FAMILY, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium),
	SemiBold = resolveFont(UI_FAMILY, Enum.FontWeight.SemiBold, Enum.Font.BuilderSansBold),
	Bold = resolveFont(UI_FAMILY, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold),
	ExtraBold = resolveFont(UI_FAMILY, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold),
	Display = resolveFont(DISPLAY_FAMILY, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold),
	Mono = resolveFont(MONO_FAMILY, Enum.FontWeight.Medium, Enum.Font.RobotoMono),
}

-- Optional helper to override UI or Display font family (e.g. custom Creator Store rbxassetid://)
function Theme.SetFonts(uiFamily: string?, displayFamily: string?)
	if uiFamily and uiFamily ~= "" then
		Theme.Fonts.Regular = resolveFont(uiFamily, Enum.FontWeight.Regular, Enum.Font.BuilderSans)
		Theme.Fonts.Medium = resolveFont(uiFamily, Enum.FontWeight.Medium, Enum.Font.BuilderSansMedium)
		Theme.Fonts.SemiBold = resolveFont(uiFamily, Enum.FontWeight.SemiBold, Enum.Font.BuilderSansBold)
		Theme.Fonts.Bold = resolveFont(uiFamily, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
		Theme.Fonts.ExtraBold = resolveFont(uiFamily, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
	end
	if displayFamily and displayFamily ~= "" then
		Theme.Fonts.Display = resolveFont(displayFamily, Enum.FontWeight.Bold, Enum.Font.BuilderSansBold)
	end
end

-- Active theme table (Noir #0A0A0A + #171717 + #FFFFFF white buttons by default)
Theme.Current = table.clone(Theme.Presets.Noir) :: ThemePalette
Theme.CurrentName = "Noir"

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
	local merged = table.clone(Theme.Presets.Noir)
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

	for k, v in pairs(Theme.Presets.Noir) do
		(Theme.Current :: any)[k] = source[k] or v
	end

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
	local seen: { [string]: boolean } = {}
	local names = {}
	for name in pairs(Theme.Presets) do
		if name ~= "Obsidian" and not seen[name] then
			seen[name] = true
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

return Theme
