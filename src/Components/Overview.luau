--!strict
--[[
	luxyX - Components/Overview.luau
	v2.0 Bento Dashboard Overview component:
	- Row 1: Hero Welcome Banner ("<BRAND> / OVERVIEW", "Welcome back, <Player>", watermark emblem)
	- Row 2 (2-Col):
	    Left  -> Player Profile (Roblox Avatar headshot, DisplayName, @Username, live character status bar)
	    Right -> Current Experience (16:9 Roblox Place thumbnail banner, floating status badge, Map Name & subtitle)
	- Row 3 (2-Col):
	    Left  -> This Session (live Session Time MM:SS & Server Players count)
	    Right -> Live Performance (live FPS & Ping in ms with 20-bar rolling sparkline graphs)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StatsService = game:GetService("Stats")
local MarketplaceService = game:GetService("MarketplaceService")

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type OverviewOptions = {
	BrandText: string?,
	Greeting: string?,
	BannerLogo: (string | number | boolean)?,
	MapName: string?,
	ExperienceBadge: string?,
	ExperienceSubtitle: string?,
	BannerImage: string?,
	StatusText: string?,
	UpdateInterval: number?,
	ThumbnailType: Enum.ThumbnailType?,
	NestedInSection: boolean?,
}

local DEFAULT_BANNER_LOGO = "rbxassetid://126529369233577"
local SPARKLINE_BARS = 18

local Overview = {}
Overview.__index = Overview

local function formatSessionTime(seconds: number): string
	local total = math.max(0, math.floor(seconds))
	local h = math.floor(total / 3600)
	local m = math.floor((total % 3600) / 60)
	local s = total % 60
	if h > 0 then
		return string.format("%02d:%02d:%02d", h, m, s)
	end
	return string.format("%02d:%02d", m, s)
end

local function readPingMs(localPlayer: Player?): number
	local okStats, statsPing = pcall(function()
		local network = StatsService:FindFirstChild("Network")
		if network then
			local serverStats = network:FindFirstChild("ServerStatsItem")
			if serverStats then
				local dataPing = serverStats:FindFirstChild("Data Ping")
				if dataPing and (dataPing :: any).GetValue then
					return (dataPing :: any):GetValue()
				end
			end
		end
		return nil
	end)
	if okStats and type(statsPing) == "number" and statsPing == statsPing and statsPing >= 0 then
		return math.round(statsPing)
	end

	if localPlayer then
		local okPlayer, netPing = pcall(function()
			return localPlayer:GetNetworkPing() * 1000
		end)
		if okPlayer and type(netPing) == "number" and netPing == netPing and netPing >= 0 then
			return math.round(netPing)
		end
	end

	return 0
end

local function getFpsColor(fps: number, palette: Theme.ThemePalette): Color3
	if fps >= 55 then
		return palette.Success
	elseif fps >= 30 then
		return palette.Warning
	end
	return palette.Danger
end

local function getPingColor(pingMs: number, palette: Theme.ThemePalette): Color3
	if pingMs <= 80 then
		return palette.Success
	elseif pingMs <= 160 then
		return palette.Warning
	end
	return palette.Danger
end

local function thumbnailTypeToRbxThumb(thumbType: Enum.ThumbnailType): string
	if thumbType == Enum.ThumbnailType.AvatarBust then
		return "AvatarBust"
	elseif thumbType == Enum.ThumbnailType.AvatarThumbnail then
		return "Avatar"
	end
	return "AvatarHeadShot"
end

local function resolveAsset(val: (string | number | boolean)?): string?
	if val == false then
		return nil
	end
	if type(val) == "number" then
		return "rbxassetid://" .. tostring(val)
	end
	if type(val) == "string" and val ~= "" then
		if val:match("^rbxassetid://") or val:match("^rbxthumb://") or val:match("^rbxasset://") then
			return val
		end
		if val:match("^%d+$") then
			return "rbxassetid://" .. val
		end
	end
	return DEFAULT_BANNER_LOGO
end

local function buildSparkline(parent: Instance, barCount: number): { Frame }
	local holder = Utility.Create("Frame", {
		Name = "Sparkline",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Parent = parent,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = holder,
	})

	local bars: { Frame } = {}
	local barScaleW = 1 / barCount
	local barOffsetW = -2

	for i = 1, barCount do
		local bar = Utility.Create("Frame", {
			Name = "Bar_" .. tostring(i),
			Size = UDim2.new(barScaleW, barOffsetW, 0, 2),
			BackgroundTransparency = 0.55,
			LayoutOrder = i,
			ThemeBind = {
				BackgroundColor3 = "CardBorderHover",
			},
			Parent = holder,
		})
		Utility.Corner(bar, 2)
		pcall(function()
			local flex = Instance.new("UIFlexItem")
			flex.FlexMode = Enum.UIFlexMode.Fill
			flex.Parent = bar
		end)
		table.insert(bars, bar)
	end

	return bars
end

function Overview.new(parent: Instance, options: OverviewOptions?, ctx: any, layoutOrder: number)
	local opts = options or {}
	local updateInterval = math.max(0.25, opts.UpdateInterval or 0.5)
	local thumbType = opts.ThumbnailType or Enum.ThumbnailType.HeadShot
	local nested = opts.NestedInSection == true

	local cardBgKey = if nested then "InsetBackground" else "Surface"
	local cardHoverKey = if nested then "InsetHover" else "SurfaceHover"
	local cardBorderKey = if nested then "InsetBorder" else "SurfaceBorder"
	local innerBgKey = if nested then "WindowBackground" else "InsetBackground"
	local innerBorderKey = if nested then "SurfaceBorder" else "InsetBorder"

	local localPlayer = Players.LocalPlayer
	local userId = if localPlayer then localPlayer.UserId else 0
	local displayName = if localPlayer then localPlayer.DisplayName else "Player"
	local username = if localPlayer then localPlayer.Name else "Player"
	local initialMapName = opts.MapName or (if game.PlaceId == 0 then game.Name else "Loading...")
	local defaultSubtitle = if game.PlaceId > 0
		then string.format("PlaceId %d  ·  Active", game.PlaceId)
		else "Local Studio Session"

	local brandText = opts.BrandText
	if not brandText or brandText == "" then
		local winTitle = if ctx and ctx.Window and ctx.Window._titleLabel
			then ctx.Window._titleLabel.Text
			else "luxyX"
		brandText = string.upper(winTitle) .. " / OVERVIEW"
	end

	local container = Utility.Create("Frame", {
		Name = "OverviewDashboard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Parent = parent,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
		Parent = container,
	})

	local function attachHover(card: Frame, stroke: UIStroke)
		ctx.Maid:GiveTask(card.MouseEnter:Connect(function()
			Utility.Tween(card, { BackgroundColor3 = (Theme.Current :: any)[cardHoverKey] }, Utility.TweenFast)
			Utility.Tween(stroke, { Color = Theme.Current.CardBorderHover }, Utility.TweenFast)
		end))
		ctx.Maid:GiveTask(card.MouseLeave:Connect(function()
			Utility.Tween(card, { BackgroundColor3 = (Theme.Current :: any)[cardBgKey] }, Utility.TweenFast)
			Utility.Tween(stroke, { Color = (Theme.Current :: any)[cardBorderKey] }, Utility.TweenFast)
		end))
	end

	-- ========================================================================
	-- ROW 1: HERO WELCOME BANNER
	-- ========================================================================
	local heroCard = Utility.Create("Frame", {
		Name = "HeroBanner",
		Size = UDim2.new(1, 0, 0, 108),
		ClipsDescendants = true,
		LayoutOrder = 1,
		ThemeBind = {
			BackgroundColor3 = cardBgKey,
		},
		Parent = container,
	})
	Utility.Corner(heroCard, 12)
	local heroStroke = Utility.Stroke(heroCard, cardBorderKey, 1)

	-- Subtle accent sheen gradient across the hero card
	local heroSheen = Utility.Create("Frame", {
		Name = "AccentSheen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Current.Accent,
		BackgroundTransparency = 0.90,
		ZIndex = 1,
		Parent = heroCard,
	})
	Utility.Corner(heroSheen, 12)
	Utility.Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.55, 0.65),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 12,
		Parent = heroSheen,
	})

	-- Decorative watermark emblem on the right side
	local bannerLogoAsset = resolveAsset(opts.BannerLogo)
	local heroWatermark: ImageLabel? = nil
	if bannerLogoAsset then
		heroWatermark = Utility.Create("ImageLabel", {
			Name = "Watermark",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -6, 0.5, 2),
			Size = UDim2.fromOffset(118, 118),
			BackgroundTransparency = 1,
			Image = bannerLogoAsset,
			ImageColor3 = Theme.Current.Accent,
			ImageTransparency = 0.65,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2,
			Parent = heroCard,
		})
	end

	local heroContent = Utility.Create("Frame", {
		Name = "HeroContent",
		Size = UDim2.new(1, -130, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = heroCard,
	})
	Utility.Padding(heroContent, 16, 18, 16, 20)
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = heroContent,
	})

	Utility.Create("TextLabel", {
		Name = "BrandEyebrow",
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = brandText,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.SemiBold,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = heroContent,
	})

	Utility.Create("TextLabel", {
		Name = "Greeting",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = opts.Greeting or "Welcome back,",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = heroContent,
	})

	local heroPlayerName = Utility.Create("TextLabel", {
		Name = "HeroPlayerName",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		Text = displayName,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.ExtraBold,
		LayoutOrder = 3,
		ThemeBind = {
			TextColor3 = "Accent",
		},
		Parent = heroContent,
	})

	-- ========================================================================
	-- ROW 2: PLAYER PROFILE (LEFT) + CURRENT EXPERIENCE / MAP (RIGHT)
	-- ========================================================================
	local gap = 12
	local halfOffset = -math.ceil(gap / 2)

	local row2 = Utility.Create("Frame", {
		Name = "Row2_ProfileAndMap",
		Size = UDim2.new(1, 0, 0, 180),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = container,
	})
	local row2Layout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
		Parent = row2,
	})

	-- --- LEFT CARD: PLAYER PROFILE ---
	local profileCard = Utility.Create("Frame", {
		Name = "PlayerProfileCard",
		Size = UDim2.new(0.5, halfOffset, 1, 0),
		LayoutOrder = 1,
		ThemeBind = {
			BackgroundColor3 = cardBgKey,
		},
		Parent = row2,
	})
	Utility.Corner(profileCard, 12)
	local profileStroke = Utility.Stroke(profileCard, cardBorderKey, 1)
	Utility.Padding(profileCard, 14, 16, 14, 16)
	pcall(function()
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = profileCard
	end)
	attachHover(profileCard, profileStroke)

	Utility.Create("TextLabel", {
		Name = "CardHeader",
		Size = UDim2.new(1, 0, 0, 15),
		BackgroundTransparency = 1,
		Text = "PLAYER PROFILE",
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.SemiBold,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = profileCard,
	})

	-- Avatar + Names Row
	local profileMiddle = Utility.Create("Frame", {
		Name = "ProfileMiddle",
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, 62),
		BackgroundTransparency = 1,
		Parent = profileCard,
	})

	local avatarFrame = Utility.Create("Frame", {
		Name = "AvatarFrame",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(58, 58),
		ThemeBind = {
			BackgroundColor3 = innerBgKey,
		},
		Parent = profileMiddle,
	})
	Utility.Corner(avatarFrame, 10)
	Utility.Stroke(avatarFrame, innerBorderKey, 1)

	local avatarImage = Utility.Create("ImageLabel", {
		Name = "AvatarImage",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = if userId > 0
			then string.format("rbxthumb://type=%s&id=%d&w=150&h=150", thumbnailTypeToRbxThumb(thumbType), userId)
			else "",
		ScaleType = Enum.ScaleType.Crop,
		Parent = avatarFrame,
	})
	Utility.Corner(avatarImage, 10)

	local profileTextStack = Utility.Create("Frame", {
		Name = "ProfileText",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 72, 0.5, 0),
		Size = UDim2.new(1, -72, 0, 44),
		BackgroundTransparency = 1,
		Parent = profileMiddle,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = profileTextStack,
	})

	local profileDisplayLabel = Utility.Create("TextLabel", {
		Name = "DisplayName",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = displayName,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "Accent",
		},
		Parent = profileTextStack,
	})

	local profileUserLabel = Utility.Create("TextLabel", {
		Name = "Username",
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = "@" .. username,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = profileTextStack,
	})

	-- Bottom Character Ready Status Bar
	local statusBar = Utility.Create("Frame", {
		Name = "StatusBar",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 34),
		ThemeBind = {
			BackgroundColor3 = innerBgKey,
		},
		Parent = profileCard,
	})
	Utility.Corner(statusBar, 8)
	Utility.Stroke(statusBar, innerBorderKey, 1)
	Utility.Padding(statusBar, 0, 12, 0, 12)

	local statusDot = Utility.Create("Frame", {
		Name = "StatusDot",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme.Current.Success,
		Parent = statusBar,
	})
	Utility.Pill(statusDot)

	local statusLabel = Utility.Create("TextLabel", {
		Name = "StatusText",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.new(1, -14, 1, 0),
		BackgroundTransparency = 1,
		Text = opts.StatusText or "Character ready",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = statusBar,
	})

	-- --- RIGHT CARD: CURRENT EXPERIENCE / MAP ---
	local expCard = Utility.Create("Frame", {
		Name = "ExperienceCard",
		Size = UDim2.new(0.5, halfOffset, 1, 0),
		LayoutOrder = 2,
		ThemeBind = {
			BackgroundColor3 = cardBgKey,
		},
		Parent = row2,
	})
	Utility.Corner(expCard, 12)
	local expStroke = Utility.Stroke(expCard, cardBorderKey, 1)
	Utility.Padding(expCard, 12, 14, 14, 14)
	pcall(function()
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = expCard
	end)
	attachHover(expCard, expStroke)

	local bannerBox = Utility.Create("Frame", {
		Name = "MapThumbnail",
		Size = UDim2.new(1, 0, 0, 86),
		ClipsDescendants = true,
		ThemeBind = {
			BackgroundColor3 = innerBgKey,
		},
		Parent = expCard,
	})
	Utility.Corner(bannerBox, 8)
	Utility.Stroke(bannerBox, innerBorderKey, 1)

	local defaultBannerUrl = if game.PlaceId > 0
		then string.format("rbxthumb://type=Asset&id=%d&w=768&h=432", game.PlaceId)
		else ""

	local bannerImage = Utility.Create("ImageLabel", {
		Name = "BannerImage",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = opts.BannerImage or defaultBannerUrl,
		ScaleType = Enum.ScaleType.Crop,
		Parent = bannerBox,
	})
	Utility.Corner(bannerImage, 8)

	-- Subtle dark vignette over the banner image so the pill badge is always crisp
	local bannerShade = Utility.Create("Frame", {
		Name = "Shade",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.55,
		ZIndex = 2,
		Parent = bannerBox,
	})
	Utility.Create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.5, 0.75),
			NumberSequenceKeypoint.new(1, 0.15),
		}),
		Parent = bannerShade,
	})

	local expBadge = Utility.Create("Frame", {
		Name = "ExperienceBadge",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(0, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(10, 10, 10),
		BackgroundTransparency = 0.22,
		ZIndex = 3,
		Parent = bannerBox,
	})
	Utility.Corner(expBadge, 6)
	Utility.Stroke(expBadge, "CardBorder", 1, 0.35)
	Utility.Padding(expBadge, 0, 8, 0, 8)

	local expBadgeLabel = Utility.Create("TextLabel", {
		Name = "BadgeText",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = string.upper(opts.ExperienceBadge or "IN GAME"),
		TextSize = 10,
		FontFace = Theme.Fonts.Bold,
		TextColor3 = Color3.fromRGB(245, 245, 245),
		ZIndex = 4,
		Parent = expBadge,
	})

	local expTextStack = Utility.Create("Frame", {
		Name = "ExperienceText",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		Parent = expCard,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = expTextStack,
	})

	local mapNameLabel = Utility.Create("TextLabel", {
		Name = "MapName",
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = initialMapName,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "Accent",
		},
		Parent = expTextStack,
	})

	local expSubtitleLabel = Utility.Create("TextLabel", {
		Name = "Subtitle",
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = opts.ExperienceSubtitle or defaultSubtitle,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = expTextStack,
	})

	-- ========================================================================
	-- ROW 3: THIS SESSION (LEFT) + LIVE PERFORMANCE (RIGHT)
	-- ========================================================================
	local row3 = Utility.Create("Frame", {
		Name = "Row3_SessionAndPerf",
		Size = UDim2.new(1, 0, 0, 126),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Parent = container,
	})
	local row3Layout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
		Parent = row3,
	})

	-- --- LEFT CARD: THIS SESSION ---
	local sessionCard = Utility.Create("Frame", {
		Name = "SessionCard",
		Size = UDim2.new(0.5, halfOffset, 1, 0),
		LayoutOrder = 1,
		ThemeBind = {
			BackgroundColor3 = cardBgKey,
		},
		Parent = row3,
	})
	Utility.Corner(sessionCard, 12)
	local sessionStroke = Utility.Stroke(sessionCard, cardBorderKey, 1)
	Utility.Padding(sessionCard, 14, 16, 14, 16)
	pcall(function()
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = sessionCard
	end)
	attachHover(sessionCard, sessionStroke)

	Utility.Create("TextLabel", {
		Name = "CardHeader",
		Size = UDim2.new(1, 0, 0, 15),
		BackgroundTransparency = 1,
		Text = "THIS SESSION",
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.SemiBold,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = sessionCard,
	})

	local sessionCols = Utility.Create("Frame", {
		Name = "SessionCols",
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -28),
		BackgroundTransparency = 1,
		Parent = sessionCard,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 14),
		Parent = sessionCols,
	})

	local function createSessionCol(title: string, initialVal: string, order: number): TextLabel
		local col = Utility.Create("Frame", {
			Name = "Col_" .. title,
			Size = UDim2.new(0.5, -7, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Parent = sessionCols,
		})
		pcall(function()
			local flex = Instance.new("UIFlexItem")
			flex.FlexMode = Enum.UIFlexMode.Fill
			flex.Parent = col
		end)

		Utility.Create("TextLabel", {
			Name = "Label",
			Position = UDim2.fromOffset(0, 4),
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = title,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = Theme.Fonts.Medium,
			ThemeBind = {
				TextColor3 = "TextMuted",
			},
			Parent = col,
		})

		return Utility.Create("TextLabel", {
			Name = "Value",
			Position = UDim2.fromOffset(0, 24),
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			Text = initialVal,
			TextSize = 23,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			FontFace = Theme.Fonts.ExtraBold,
			ThemeBind = {
				TextColor3 = "TextPrimary",
			},
			Parent = col,
		})
	end

	local sessionTimeLabel = createSessionCol("SESSION TIME", "00:00", 1)
	local playersCountLabel = createSessionCol(
		"PLAYERS",
		string.format("%d / %d", #Players:GetPlayers(), Players.MaxPlayers),
		2
	)

	-- --- RIGHT CARD: LIVE PERFORMANCE ---
	local perfCard = Utility.Create("Frame", {
		Name = "PerformanceCard",
		Size = UDim2.new(0.5, halfOffset, 1, 0),
		LayoutOrder = 2,
		ThemeBind = {
			BackgroundColor3 = cardBgKey,
		},
		Parent = row3,
	})
	Utility.Corner(perfCard, 12)
	local perfStroke = Utility.Stroke(perfCard, cardBorderKey, 1)
	Utility.Padding(perfCard, 14, 16, 12, 16)
	pcall(function()
		local flex = Instance.new("UIFlexItem")
		flex.FlexMode = Enum.UIFlexMode.Fill
		flex.Parent = perfCard
	end)
	attachHover(perfCard, perfStroke)

	Utility.Create("TextLabel", {
		Name = "CardHeader",
		Size = UDim2.new(1, -16, 0, 15),
		BackgroundTransparency = 1,
		Text = "LIVE PERFORMANCE",
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.SemiBold,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = perfCard,
	})

	local perfDot = Utility.Create("Frame", {
		Name = "LiveDot",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 4),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme.Current.Success,
		Parent = perfCard,
	})
	Utility.Pill(perfDot)

	local perfCols = Utility.Create("Frame", {
		Name = "PerfCols",
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 1, -22),
		BackgroundTransparency = 1,
		Parent = perfCard,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 14),
		Parent = perfCols,
	})

	local function createPerfCol(title: string, initialVal: string, order: number)
		local col = Utility.Create("Frame", {
			Name = "Perf_" .. title,
			Size = UDim2.new(0.5, -7, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Parent = perfCols,
		})
		pcall(function()
			local flex = Instance.new("UIFlexItem")
			flex.FlexMode = Enum.UIFlexMode.Fill
			flex.Parent = col
		end)

		Utility.Create("TextLabel", {
			Name = "Label",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 13),
			BackgroundTransparency = 1,
			Text = title,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = Theme.Fonts.Medium,
			ThemeBind = {
				TextColor3 = "TextMuted",
			},
			Parent = col,
		})

		local valLbl = Utility.Create("TextLabel", {
			Name = "Value",
			Position = UDim2.fromOffset(0, 16),
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			Text = initialVal,
			TextSize = 22,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			FontFace = Theme.Fonts.ExtraBold,
			ThemeBind = {
				TextColor3 = "TextPrimary",
			},
			Parent = col,
		})

		local bars = buildSparkline(col, SPARKLINE_BARS)
		return col, valLbl, bars
	end

	local fpsCol, fpsValueLabel, fpsBars = createPerfCol("FPS", "—", 1)
	local pingCol, pingValueLabel, pingBars = createPerfCol("PING", "— ms", 2)

	ctx.Tooltip:Attach(fpsCol, "Frames per second (live rolling history)")
	ctx.Tooltip:Attach(pingCol, "Network latency in milliseconds (live rolling history)")

	local self = setmetatable({
		_container = container,
		_heroPlayerName = heroPlayerName,
		_profileDisplayLabel = profileDisplayLabel,
		_profileUserLabel = profileUserLabel,
		_avatarImage = avatarImage,
		_statusDot = statusDot,
		_statusLabel = statusLabel,
		_customStatus = opts.StatusText,
		_bannerImage = bannerImage,
		_expBadgeLabel = expBadgeLabel,
		_mapNameLabel = mapNameLabel,
		_expSubtitleLabel = expSubtitleLabel,
		_sessionTimeLabel = sessionTimeLabel,
		_playersCountLabel = playersCountLabel,
		_perfDot = perfDot,
		_fpsValueLabel = fpsValueLabel,
		_pingValueLabel = pingValueLabel,
		_fpsBars = fpsBars,
		_pingBars = pingBars,
		_fpsHistory = {} :: { number },
		_pingHistory = {} :: { number },
		_ctx = ctx,
		_updateInterval = updateInterval,
		_startTime = os.clock(),
		_currentFps = 0,
		_currentPing = 0,
		_mapName = initialMapName,
		_destroyed = false,
		_connections = {} :: { RBXScriptConnection },
	}, Overview)

	-- Dynamic tooltip for Experience card so SetMapName() always shows full name
	ctx.Maid:GiveTask(expCard.MouseEnter:Connect(function()
		ctx.Tooltip:Show(expCard, string.format("%s (PlaceId: %d)", self._mapName, game.PlaceId))
	end))
	ctx.Maid:GiveTask(expCard.MouseLeave:Connect(function()
		ctx.Tooltip:Hide(expCard)
	end))

	local function refreshSparklines(palette: Theme.ThemePalette)
		local fpsCount = #self._fpsHistory
		local fpsOffset = SPARKLINE_BARS - fpsCount
		for i = 1, SPARKLINE_BARS do
			local bar = fpsBars[i]
			if i <= fpsOffset then
				bar.Size = UDim2.new(1 / SPARKLINE_BARS, -2, 0, 2)
				bar.BackgroundColor3 = palette.CardBorderHover
				bar.BackgroundTransparency = 0.55
			else
				local sample = self._fpsHistory[i - fpsOffset]
				local ratio = math.clamp(sample / 60, 0.2, 1)
				local h = math.max(3, math.round(ratio * 16))
				bar.Size = UDim2.new(1 / SPARKLINE_BARS, -2, 0, h)
				bar.BackgroundColor3 = getFpsColor(sample, palette)
				bar.BackgroundTransparency = 0.15
			end
		end

		local pingCount = #self._pingHistory
		local pingOffset = SPARKLINE_BARS - pingCount
		for i = 1, SPARKLINE_BARS do
			local bar = pingBars[i]
			if i <= pingOffset then
				bar.Size = UDim2.new(1 / SPARKLINE_BARS, -2, 0, 2)
				bar.BackgroundColor3 = palette.CardBorderHover
				bar.BackgroundTransparency = 0.55
			else
				local sample = self._pingHistory[i - pingOffset]
				local ratio = math.clamp(sample / 200, 0.2, 1)
				local h = math.max(3, math.round(ratio * 16))
				bar.Size = UDim2.new(1 / SPARKLINE_BARS, -2, 0, h)
				bar.BackgroundColor3 = getPingColor(sample, palette)
				bar.BackgroundTransparency = 0.15
			end
		end
	end

	-- Fetch verified Roblox avatar thumbnail asynchronously
	if userId > 0 then
		task.spawn(function()
			local ok, content = pcall(function()
				return Players:GetUserThumbnailAsync(userId, thumbType, Enum.ThumbnailSize.Size150x150)
			end)
			if not self._destroyed and ok and type(content) == "string" and content ~= "" then
				avatarImage.Image = content
			end
		end)
	end

	-- Fetch live Map / Place name asynchronously unless custom override was provided
	if not opts.MapName and game.PlaceId > 0 then
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfo(game.PlaceId)
			end)
			if self._destroyed then
				return
			end
			if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
				self:SetMapName(info.Name)
			else
				local fallback = if game.Name ~= "" and game.Name ~= "Game"
					then game.Name
					else ("Place #" .. tostring(game.PlaceId))
				self:SetMapName(fallback)
			end
		end)
	end

	-- Live theme updates
	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		if self._destroyed then
			return
		end
		heroSheen.BackgroundColor3 = palette.Accent
		if heroWatermark then
			heroWatermark.ImageColor3 = palette.Accent
		end
		refreshSparklines(palette)
	end))

	-- Live sampling loop (FPS, Ping, Session Time, Players, Character status)
	local frameCount = 0
	local lastSample = os.clock()

	local renderConn = RunService.RenderStepped:Connect(function()
		if self._destroyed then
			return
		end
		frameCount += 1
		local now = os.clock()
		local elapsed = now - lastSample
		if elapsed < self._updateInterval then
			return
		end

		local fps = math.max(0, math.round(frameCount / elapsed))
		frameCount = 0
		lastSample = now

		local pingMs = readPingMs(localPlayer)
		self._currentFps = fps
		self._currentPing = pingMs

		table.insert(self._fpsHistory, fps)
		if #self._fpsHistory > SPARKLINE_BARS then
			table.remove(self._fpsHistory, 1)
		end

		table.insert(self._pingHistory, pingMs)
		if #self._pingHistory > SPARKLINE_BARS then
			table.remove(self._pingHistory, 1)
		end

		local palette = Theme.Current
		fpsValueLabel.Text = tostring(fps)
		pingValueLabel.Text = tostring(pingMs) .. " ms"
		sessionTimeLabel.Text = formatSessionTime(now - self._startTime)
		playersCountLabel.Text = string.format("%d / %d", #Players:GetPlayers(), Players.MaxPlayers)

		-- Overall health dot on Live Performance card
		if fps < 30 or pingMs > 160 then
			perfDot.BackgroundColor3 = palette.Danger
		elseif fps < 55 or pingMs > 80 then
			perfDot.BackgroundColor3 = palette.Warning
		else
			perfDot.BackgroundColor3 = palette.Success
		end

		-- Live character status when no custom override is set
		if not self._customStatus and localPlayer then
			local char = localPlayer.Character
			local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
			if char and hum and hum.Health > 0 then
				statusLabel.Text = "Character ready"
				statusDot.BackgroundColor3 = palette.Success
			else
				statusLabel.Text = "Spawning character..."
				statusDot.BackgroundColor3 = palette.Warning
			end
		end

		refreshSparklines(palette)
	end)
	table.insert(self._connections, renderConn)
	ctx.Maid:GiveTask(renderConn)

	-- Responsive Bento stacking for narrow/mobile viewports
	local stackedOverview: boolean? = nil
	local function updateOverviewLayout()
		local w = container.AbsoluteSize.X
		if w <= 0 then
			return
		end
		local shouldStack = w < 480
		if stackedOverview == shouldStack then
			return
		end
		stackedOverview = shouldStack

		if shouldStack then
			if heroWatermark then
				heroWatermark.Visible = false
			end
			heroContent.Size = UDim2.new(1, 0, 1, 0)
			heroPlayerName.TextSize = 21

			row2.AutomaticSize = Enum.AutomaticSize.Y
			row2.Size = UDim2.new(1, 0, 0, 0)
			row2Layout.FillDirection = Enum.FillDirection.Vertical
			profileCard.Size = UDim2.new(1, 0, 0, 174)
			expCard.Size = UDim2.new(1, 0, 0, 174)

			row3.AutomaticSize = Enum.AutomaticSize.Y
			row3.Size = UDim2.new(1, 0, 0, 0)
			row3Layout.FillDirection = Enum.FillDirection.Vertical
			sessionCard.Size = UDim2.new(1, 0, 0, 118)
			perfCard.Size = UDim2.new(1, 0, 0, 126)
		else
			if heroWatermark then
				heroWatermark.Visible = true
			end
			heroContent.Size = UDim2.new(1, -130, 1, 0)
			heroPlayerName.TextSize = 26

			row2.AutomaticSize = Enum.AutomaticSize.None
			row2.Size = UDim2.new(1, 0, 0, 180)
			row2Layout.FillDirection = Enum.FillDirection.Horizontal
			profileCard.Size = UDim2.new(0.5, halfOffset, 1, 0)
			expCard.Size = UDim2.new(0.5, halfOffset, 1, 0)

			row3.AutomaticSize = Enum.AutomaticSize.None
			row3.Size = UDim2.new(1, 0, 0, 126)
			row3Layout.FillDirection = Enum.FillDirection.Horizontal
			sessionCard.Size = UDim2.new(0.5, halfOffset, 1, 0)
			perfCard.Size = UDim2.new(0.5, halfOffset, 1, 0)
		end
	end
	local resizeConn = container:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateOverviewLayout)
	table.insert(self._connections, resizeConn)
	ctx.Maid:GiveTask(resizeConn)
	task.defer(updateOverviewLayout)

	return self
end

function Overview:SetMapName(name: string)
	self._mapName = name
	self._mapNameLabel.Text = name
end

function Overview:SetExperienceBadge(text: string)
	self._expBadgeLabel.Text = string.upper(text)
end

function Overview:SetExperienceSubtitle(text: string)
	self._expSubtitleLabel.Text = text
end

function Overview:SetBannerImage(assetId: string)
	self._bannerImage.Image = assetId
end

function Overview:SetStatus(text: string?, dotColor: Color3?)
	self._customStatus = text
	if text then
		self._statusLabel.Text = text
	end
	if dotColor then
		self._statusDot.BackgroundColor3 = dotColor
	end
end

function Overview:GetMapName(): string
	return self._mapName
end

function Overview:GetFPS(): number
	return self._currentFps
end

function Overview:GetPing(): number
	return self._currentPing
end

function Overview:SetUpdateInterval(seconds: number)
	self._updateInterval = math.max(0.25, seconds)
end

function Overview:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	for _, conn in ipairs(self._connections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(self._connections)
	if self._container and self._container.Parent then
		self._container:Destroy()
	end
end

return Overview
