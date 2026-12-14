--!strict
--[[
	luxyX - Components/Overview.luau
	v2.0 Live Player & Session Overview dashboard component:
	- LocalPlayer Roblox Avatar headshot with online status dot, DisplayName & @Username
	- Live FPS counter (RunService.RenderStepped) with color-coded health status
	- Live Ping counter (Stats / GetNetworkPing) in ms with color-coded health status
	- Live Map / Place Name resolved via MarketplaceService:GetProductInfo(game.PlaceId)
	- Optional live session uptime badge and server player count card
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StatsService = game:GetService("Stats")
local MarketplaceService = game:GetService("MarketplaceService")

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)

export type OverviewOptions = {
	MapName: string?,
	UpdateInterval: number?,
	ShowUptime: boolean?,
	ShowPlayers: boolean?,
	ShowUserId: boolean?,
	AvatarShape: ("Circle" | "Rounded")?,
	ThumbnailType: Enum.ThumbnailType?,
}

local Overview = {}
Overview.__index = Overview

local function formatUptime(seconds: number): string
	local total = math.max(0, math.floor(seconds))
	local h = math.floor(total / 3600)
	local m = math.floor((total % 3600) / 60)
	local s = total % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

local function readPingMs(localPlayer: Player?): number
	-- Primary: Stats.Network.ServerStatsItem["Data Ping"] (returns ms directly)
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

	-- Fallback: Player:GetNetworkPing() (returns seconds)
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

function Overview.new(parent: Instance, options: OverviewOptions?, ctx: any, layoutOrder: number)
	local opts = options or {}
	local updateInterval = math.max(0.2, opts.UpdateInterval or 0.5)
	local showUptime = if opts.ShowUptime == nil then true else opts.ShowUptime
	local showPlayers = if opts.ShowPlayers == nil then false else opts.ShowPlayers
	local showUserId = if opts.ShowUserId == nil then true else opts.ShowUserId
	local avatarCircle = (opts.AvatarShape or "Circle") == "Circle"
	local thumbType = opts.ThumbnailType or Enum.ThumbnailType.HeadShot

	local localPlayer = Players.LocalPlayer
	local userId = if localPlayer then localPlayer.UserId else 0
	local displayName = if localPlayer then localPlayer.DisplayName else "Player"
	local username = if localPlayer then localPlayer.Name else "Unknown"
	local initialMapName = opts.MapName or (if game.PlaceId == 0 then game.Name else "Loading...")

	local container = Utility.Create("Frame", {
		Name = "Overview",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Parent = parent,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = container,
	})

	-- ========================================================================
	-- 1. PROFILE BANNER CARD (Roblox Avatar + DisplayName + @Username + Uptime)
	-- ========================================================================
	local profileCard = Utility.Create("Frame", {
		Name = "ProfileCard",
		Size = UDim2.new(1, 0, 0, 82),
		LayoutOrder = 1,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = container,
	})
	Utility.Corner(profileCard, 10)
	local profileStroke = Utility.Stroke(profileCard, "InsetBorder", 1)
	Utility.Padding(profileCard, 12, 14, 12, 14)

	-- Avatar Wrapper
	local avatarWrap = Utility.Create("Frame", {
		Name = "AvatarWrap",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(56, 56),
		ThemeBind = {
			BackgroundColor3 = "Surface",
		},
		Parent = profileCard,
	})
	if avatarCircle then
		Utility.Pill(avatarWrap)
	else
		Utility.Corner(avatarWrap, 12)
	end
	Utility.Stroke(avatarWrap, "CardBorder", 1.5)

	local avatarImage = Utility.Create("ImageLabel", {
		Name = "AvatarImage",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = if userId > 0
			then string.format("rbxthumb://type=%s&id=%d&w=150&h=150", thumbnailTypeToRbxThumb(thumbType), userId)
			else "",
		ScaleType = Enum.ScaleType.Crop,
		Parent = avatarWrap,
	})
	if avatarCircle then
		Utility.Pill(avatarImage)
	else
		Utility.Corner(avatarImage, 12)
	end

	-- Online status indicator dot on Avatar bottom-right
	local onlineRing = Utility.Create("Frame", {
		Name = "OnlineRing",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 2, 1, 2),
		Size = UDim2.fromOffset(14, 14),
		ZIndex = 3,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = avatarWrap,
	})
	Utility.Pill(onlineRing)

	local onlineDot = Utility.Create("Frame", {
		Name = "Dot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(8, 8),
		ZIndex = 4,
		ThemeBind = {
			BackgroundColor3 = "Success",
		},
		Parent = onlineRing,
	})
	Utility.Pill(onlineDot)

	-- Profile Text Info Stack (middle)
	local rightReserve = if showUptime then 116 else 0
	local infoStack = Utility.Create("Frame", {
		Name = "InfoStack",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 70, 0.5, 0),
		Size = UDim2.new(1, -(70 + rightReserve), 0, 52),
		BackgroundTransparency = 1,
		Parent = profileCard,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = infoStack,
	})

	local displayNameLabel = Utility.Create("TextLabel", {
		Name = "DisplayName",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = displayName,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = infoStack,
	})

	local handleText = "@" .. username
	if showUserId and userId > 0 then
		handleText = string.format("@%s  •  ID %d", username, userId)
	end

	local usernameLabel = Utility.Create("TextLabel", {
		Name = "Username",
		Size = UDim2.new(1, 0, 0, 15),
		BackgroundTransparency = 1,
		Text = handleText,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = infoStack,
	})

	-- Live Uptime Pill (right)
	local uptimeLabel: TextLabel? = nil
	if showUptime then
		local uptimePill = Utility.Create("Frame", {
			Name = "UptimePill",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(102, 28),
			ThemeBind = {
				BackgroundColor3 = "Surface",
			},
			Parent = profileCard,
		})
		Utility.Corner(uptimePill, 7)
		Utility.Stroke(uptimePill, "CardBorder", 1)
		Utility.Padding(uptimePill, 0, 10, 0, 10)

		local pillDot = Utility.Create("Frame", {
			Name = "LiveDot",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			ThemeBind = {
				BackgroundColor3 = "Success",
			},
			Parent = uptimePill,
		})
		Utility.Pill(pillDot)

		uptimeLabel = Utility.Create("TextLabel", {
			Name = "UptimeValue",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.new(1, -12, 1, 0),
			BackgroundTransparency = 1,
			Text = "00:00:00",
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			FontFace = Theme.Fonts.Mono,
			ThemeBind = {
				TextColor3 = "TextPrimary",
			},
			Parent = uptimePill,
		})

		ctx.Tooltip:Attach(uptimePill, "Session uptime since UI loaded.")
	end

	ctx.Maid:GiveTask(profileCard.MouseEnter:Connect(function()
		Utility.Tween(profileCard, { BackgroundColor3 = Theme.Current.InsetHover }, Utility.TweenFast)
		Utility.Tween(profileStroke, { Color = Theme.Current.CardBorderHover }, Utility.TweenFast)
	end))
	ctx.Maid:GiveTask(profileCard.MouseLeave:Connect(function()
		Utility.Tween(profileCard, { BackgroundColor3 = Theme.Current.InsetBackground }, Utility.TweenFast)
		Utility.Tween(profileStroke, { Color = Theme.Current.InsetBorder }, Utility.TweenFast)
	end))

	-- ========================================================================
	-- 2. TELEMETRY METRIC CARDS ROW (FPS, Ping, Map Name, optional Players)
	-- ========================================================================
	local gap = 10
	local cardCount = if showPlayers then 4 else 3
	local scaleW = 1 / cardCount
	local offsetW = -math.ceil((gap * (cardCount - 1)) / cardCount)

	local metricsRow = Utility.Create("Frame", {
		Name = "MetricsRow",
		Size = UDim2.new(1, 0, 0, 84),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = container,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
		Parent = metricsRow,
	})

	local iconHandles: { Icons.IconHandle } = {}

	local function createMetricCard(
		name: string,
		title: string,
		initialValue: string,
		iconName: string,
		order: number,
		valueTextSize: number,
		showDot: boolean,
		tooltipText: string?
	)
		local card = Utility.Create("Frame", {
			Name = "Metric_" .. name,
			Size = UDim2.new(scaleW, offsetW, 1, 0),
			LayoutOrder = order,
			ThemeBind = {
				BackgroundColor3 = "InsetBackground",
			},
			Parent = metricsRow,
		})
		Utility.Corner(card, 10)
		local stroke = Utility.Stroke(card, "InsetBorder", 1)
		Utility.Padding(card, 12, 13, 12, 13)

		pcall(function()
			local flex = Instance.new("UIFlexItem")
			flex.FlexMode = Enum.UIFlexMode.Fill
			flex.Parent = card
		end)

		local headerRow = Utility.Create("Frame", {
			Name = "HeaderRow",
			Size = UDim2.new(1, -12, 0, 16),
			BackgroundTransparency = 1,
			Parent = card,
		})
		Utility.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
			Parent = headerRow,
		})

		local iconHandle = Icons.Create(iconName, 12, Theme.Current.TextSecondary, headerRow)
		iconHandle.Container.LayoutOrder = 1
		table.insert(iconHandles, iconHandle)

		local titleLbl = Utility.Create("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, -18, 1, 0),
			BackgroundTransparency = 1,
			Text = title,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			FontFace = Theme.Fonts.Medium,
			LayoutOrder = 2,
			ThemeBind = {
				TextColor3 = "TextSecondary",
			},
			Parent = headerRow,
		})

		local dot = Utility.Create("Frame", {
			Name = "Dot",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 4),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = Theme.Current.Success,
			Visible = showDot,
			Parent = card,
		})
		Utility.Pill(dot)

		local valueLbl = Utility.Create("TextLabel", {
			Name = "Value",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			Text = initialValue,
			TextSize = valueTextSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextTruncate = Enum.TextTruncate.AtEnd,
			FontFace = Theme.Fonts.Bold,
			TextColor3 = Theme.Current.TextPrimary,
			Parent = card,
		})

		ctx.Maid:GiveTask(card.MouseEnter:Connect(function()
			Utility.Tween(card, { BackgroundColor3 = Theme.Current.InsetHover }, Utility.TweenFast)
			Utility.Tween(stroke, { Color = Theme.Current.CardBorderHover }, Utility.TweenFast)
		end))
		ctx.Maid:GiveTask(card.MouseLeave:Connect(function()
			Utility.Tween(card, { BackgroundColor3 = Theme.Current.InsetBackground }, Utility.TweenFast)
			Utility.Tween(stroke, { Color = Theme.Current.InsetBorder }, Utility.TweenFast)
		end))

		if tooltipText and tooltipText ~= "" then
			ctx.Tooltip:Attach(card, tooltipText)
		end

		return {
			frame = card,
			titleLabel = titleLbl,
			valueLabel = valueLbl,
			dot = dot,
		}
	end

	local fpsCard = createMetricCard("FPS", "FPS", "—", "zap", 1, 20, true, "Frames per second (live)")
	local pingCard = createMetricCard("Ping", "Ping", "— ms", "activity", 2, 20, true, "Network latency in milliseconds (live)")
	local mapCard = createMetricCard("Map", "Map", initialMapName, "map", 3, 15, false, nil)

	local playersCard: { frame: Frame, titleLabel: TextLabel, valueLabel: TextLabel, dot: Frame }? = nil
	if showPlayers then
		local countStr = string.format("%d/%d", #Players:GetPlayers(), Players.MaxPlayers)
		playersCard = createMetricCard("Players", "Players", countStr, "users", 4, 20, false, "Players currently in this server")
	end

	local self = setmetatable({
		_container = container,
		_profileCard = profileCard,
		_avatarImage = avatarImage,
		_displayNameLabel = displayNameLabel,
		_usernameLabel = usernameLabel,
		_uptimeLabel = uptimeLabel,
		_fpsCard = fpsCard,
		_pingCard = pingCard,
		_mapCard = mapCard,
		_playersCard = playersCard,
		_ctx = ctx,
		_updateInterval = updateInterval,
		_startTime = os.clock(),
		_currentFps = 0,
		_currentPing = 0,
		_mapName = initialMapName,
		_destroyed = false,
		_connections = {} :: { RBXScriptConnection },
	}, Overview)

	-- Dynamic tooltip for Map card so SetMapName() always reflects the latest name
	ctx.Maid:GiveTask(mapCard.frame.MouseEnter:Connect(function()
		ctx.Tooltip:Show(mapCard.frame, string.format("%s (PlaceId: %d)", self._mapName, game.PlaceId))
	end))
	ctx.Maid:GiveTask(mapCard.frame.MouseLeave:Connect(function()
		ctx.Tooltip:Hide(mapCard.frame)
	end))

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

	-- Apply live colors on theme changes
	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		if self._destroyed then
			return
		end
		for _, handle in ipairs(iconHandles) do
			handle:SetColor(palette.TextSecondary, false)
		end
		mapCard.valueLabel.TextColor3 = palette.TextPrimary
		if playersCard then
			playersCard.valueLabel.TextColor3 = palette.TextPrimary
		end
		local fpsCol = getFpsColor(self._currentFps, palette)
		fpsCard.valueLabel.TextColor3 = fpsCol
		fpsCard.dot.BackgroundColor3 = fpsCol
		local pingCol = getPingColor(self._currentPing, palette)
		pingCard.valueLabel.TextColor3 = pingCol
		pingCard.dot.BackgroundColor3 = pingCol
	end))

	-- Live FPS, Ping, Uptime, and Player count sampling loop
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

		local palette = Theme.Current
		local fpsColor = getFpsColor(fps, palette)
		fpsCard.valueLabel.Text = tostring(fps) .. " FPS"
		fpsCard.valueLabel.TextColor3 = fpsColor
		fpsCard.dot.BackgroundColor3 = fpsColor

		local pingColor = getPingColor(pingMs, palette)
		pingCard.valueLabel.Text = tostring(pingMs) .. " ms"
		pingCard.valueLabel.TextColor3 = pingColor
		pingCard.dot.BackgroundColor3 = pingColor

		if uptimeLabel then
			uptimeLabel.Text = formatUptime(now - self._startTime)
		end

		if playersCard then
			playersCard.valueLabel.Text = string.format("%d/%d", #Players:GetPlayers(), Players.MaxPlayers)
		end
	end)
	table.insert(self._connections, renderConn)
	ctx.Maid:GiveTask(renderConn)

	return self
end

function Overview:SetMapName(name: string)
	self._mapName = name
	self._mapCard.valueLabel.Text = name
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
	self._updateInterval = math.max(0.2, seconds)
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
