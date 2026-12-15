--!strict
--[[
	luxyX - Layout/Window.luau
	v2.0 Seamless Monochrome Sidebar + Workspace Shell (#0A0A0A + #171717 + #FFFFFF).
	Features: Collapsible sidebar rail, live global search, breadcrumb header,
	minimalist monochrome window controls, floating restore dock, drag & resize.
]]

local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)
local Tooltip = require(ROOT.Overlays.Tooltip)
local Notification = require(ROOT.Overlays.Notification)
local KeySystem = require(ROOT.Overlays.KeySystem)
local Tab = require(ROOT.Layout.Tab)

export type WindowOptions = {
	Title: string?,
	Badge: string?,
	Subtitle: string?,
	FooterText: string?,
	Logo: (string | number | boolean)?,
	LogoIcon: (string | number | boolean)?,
	Size: UDim2?,
	MinSize: Vector2?,
	MaxSize: Vector2?,
	SidebarWidth: number?,
	ShowSearch: boolean?,
	Theme: (string | { [string]: Color3 })?,
	ToggleKey: Enum.KeyCode?,
	TabMaxWidth: number?,
	CloseBehavior: ("Hide" | "Destroy")?,
	DestroyExisting: boolean?,
	Folder: string?,
	Parent: Instance?,
	OnClose: (() -> ())?,
	KeySystem: KeySystem.KeySystemOptions?,
}

local TOPBAR_HEIGHT = 56
local FOOTER_HEIGHT = 46
local SIDEBAR_COLLAPSED_WIDTH = 62
local DEFAULT_LOGO_ASSET = "rbxassetid://126529369233577"

local function resolveLogoAsset(logo: (string | number | boolean)?): string?
	if type(logo) == "number" then
		return "rbxassetid://" .. tostring(logo)
	end
	if type(logo) == "string" then
		if logo:match("^rbxassetid://") or logo:match("^rbxthumb://") or logo:match("^rbxasset://") then
			return logo
		end
		if logo:match("^%d+$") then
			return "rbxassetid://" .. logo
		end
	end
	return nil
end

local Window = {}
Window.__index = Window

function Window.new(options: WindowOptions, library: any)
	local opts = options or {}

	if opts.Theme then
		Theme.Set(opts.Theme)
	end

	local maid = Signal.newMaid()
	local guiParent = Utility.GetSafeGuiParent(opts.Parent)
	local guiName = "luxyX_" .. (opts.Title or "Window")

	-- Automatically remove previous instance of the same window when re-executing
	if opts.DestroyExisting ~= false then
		for _, child in ipairs(guiParent:GetChildren()) do
			if child.Name == guiName and child:IsA("ScreenGui") then
				child:Destroy()
			end
		end
	end

	local screenGui = Utility.Create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 100,
		Parent = guiParent,
	})
	maid:GiveTask(screenGui)

	local tooltipManager = Tooltip.new(screenGui, maid)
	local notificationManager = Notification.new(screenGui, maid)

	local defaultSize = opts.Size or UDim2.fromOffset(920, 620)
	local minSize = opts.MinSize or Vector2.new(660, 440)
	local maxSize = opts.MaxSize or Vector2.new(1460, 960)
	local sidebarExpandedWidth = opts.SidebarWidth or 216
	local showSearch = if opts.ShowSearch == nil then true else opts.ShowSearch
	local titleText = opts.Title or "luxyX"

	local function getViewportSize(): Vector2
		local cam = workspace.CurrentCamera
		if cam and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then
			return cam.ViewportSize
		end
		return Vector2.new(1280, 720)
	end

	local isTouchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

	local function computeResponsiveSize(targetSize: UDim2): UDim2
		local vp = getViewportSize()
		local padX = if vp.X < 640 then 16 else 28
		local padY = if vp.Y < 500 then 20 else 36
		local maxFitW = math.max(300, math.round(vp.X - padX))
		local maxFitH = math.max(260, math.round(vp.Y - padY))
		local w = math.min(targetSize.X.Offset, maxFitW)
		local h = math.min(targetSize.Y.Offset, maxFitH)
		return UDim2.fromOffset(w, h)
	end

	local function getDockTopY(): number
		local vp = getViewportSize()
		return if isTouchOnly or vp.Y < 500 then 48 else 16
	end

	local initialSize = computeResponsiveSize(defaultSize)

	-- Main Window Container (#0A0A0A pure carbon shell)
	local mainFrame = Utility.Create("Frame", {
		Name = "MainWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = initialSize,
		ClipsDescendants = true,
		ThemeBind = {
			BackgroundColor3 = "WindowBackground",
		},
		Parent = screenGui,
	})
	Utility.Corner(mainFrame, 14)

	local mainScale = Utility.Create("UIScale", {
		Name = "WindowScale",
		Scale = 1,
		Parent = mainFrame,
	})

	-- Crisp top-layer 360-degree rounded border overlay (prevents any child from overlapping outer stroke)
	local borderOverlay = Utility.Create("Frame", {
		Name = "BorderOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Parent = mainFrame,
	})
	Utility.Corner(borderOverlay, 14)
	Utility.Stroke(borderOverlay, "WindowBorder", 1)

	-- ========================================================================
	-- LEFT SIDEBAR RAIL (#0E0E0E, rounded left corners + flush straight right edge)
	-- ========================================================================
	local sidebar = Utility.Create("Frame", {
		Name = "Sidebar",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, sidebarExpandedWidth, 1, 0),
		ClipsDescendants = true,
		ThemeBind = {
			BackgroundColor3 = "SidebarBackground",
		},
		Parent = mainFrame,
	})
	Utility.Corner(sidebar, 14)

	-- Squares off only the inner right edge of the rounded Sidebar so it meets Workspace flush
	Utility.Create("Frame", {
		Name = "RightEdgeMask",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 14, 1, 0),
		ZIndex = 0,
		ThemeBind = {
			BackgroundColor3 = "SidebarBackground",
		},
		Parent = sidebar,
	})

	-- Vertical Hairline Separator between Sidebar and Workspace
	Utility.Create("Frame", {
		Name = "SidebarDivider",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 1, 1, 0),
		ZIndex = 3,
		ThemeBind = {
			BackgroundColor3 = "Divider",
		},
		Parent = sidebar,
	})

	-- Sidebar Brand Header (Height = 56px, aligned seamlessly with TopBar)
	local sidebarHeader = Utility.Create("Frame", {
		Name = "SidebarHeader",
		Size = UDim2.new(1, -1, 0, TOPBAR_HEIGHT),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = sidebar,
	})
	local brandPadding = Utility.Padding(sidebarHeader, 0, 12, 0, 14)

	local brandLayout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = sidebarHeader,
	})

	-- Brand Logo Mark (defaults to luxyX emblem image, supports custom assetId, procedural icon, or `Logo = false` letter badge)
	local logoOption: (string | number | boolean)? = if opts.Logo ~= nil then opts.Logo else opts.LogoIcon
	if logoOption == nil then
		logoOption = DEFAULT_LOGO_ASSET
	end
	local logoAsset = resolveLogoAsset(logoOption)

	local logoMark: Frame
	local logoIconHandle: Icons.IconHandle? = nil
	local logoLetter: TextLabel? = nil

	if logoAsset then
		logoMark = Utility.Create("Frame", {
			Name = "LogoMark",
			Size = UDim2.fromOffset(32, 32),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = sidebarHeader,
		})
		Utility.Create("ImageLabel", {
			Name = "LogoImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = logoAsset,
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ScaleType = Enum.ScaleType.Fit,
			Parent = logoMark,
		})
	else
		logoMark = Utility.Create("Frame", {
			Name = "LogoMark",
			Size = UDim2.fromOffset(28, 28),
			LayoutOrder = 1,
			ThemeBind = {
				BackgroundColor3 = "ButtonBackground",
			},
			Parent = sidebarHeader,
		})
		Utility.Corner(logoMark, 8)

		if type(logoOption) == "string" and logoOption ~= "" then
			logoIconHandle = Icons.Create(logoOption, 15, Theme.Current.ButtonText, logoMark)
			logoIconHandle.Container.AnchorPoint = Vector2.new(0.5, 0.5)
			logoIconHandle.Container.Position = UDim2.fromScale(0.5, 0.5)
		else
			local firstChar = string.upper(string.sub(titleText, 1, 1))
			logoLetter = Utility.Create("TextLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = if firstChar ~= "" then firstChar else "L",
				TextSize = 14,
				FontFace = Theme.Fonts.ExtraBold,
				ThemeBind = {
					TextColor3 = "ButtonText",
				},
				Parent = logoMark,
			})
		end
	end

	local brandTextStack = Utility.Create("Frame", {
		Name = "BrandText",
		Size = UDim2.new(1, if logoAsset then -44 else -40, 1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = sidebarHeader,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 1),
		Parent = brandTextStack,
	})

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = titleText,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Display,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = brandTextStack,
	})

	local subtitleText = opts.Subtitle or opts.Badge or "UI Library"
	local subtitleLabel = Utility.Create("TextLabel", {
		Name = "Subtitle",
		Size = UDim2.new(1, 0, 0, 13),
		BackgroundTransparency = 1,
		Text = subtitleText,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "TextMuted",
		},
		Parent = brandTextStack,
	})

	-- Hairline below Sidebar Header
	Utility.Create("Frame", {
		Name = "BrandDivider",
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT),
		Size = UDim2.new(1, -1, 0, 1),
		ZIndex = 2,
		ThemeBind = {
			BackgroundColor3 = "Divider",
		},
		Parent = sidebar,
	})

	-- Live Search Box inside Sidebar
	local searchTopOffset = TOPBAR_HEIGHT + 1
	local searchSectionHeight = if showSearch then 44 else 0
	local searchContainer: Frame? = nil
	local searchInput: TextBox? = nil

	if showSearch then
		searchContainer = Utility.Create("Frame", {
			Name = "SearchSection",
			Position = UDim2.fromOffset(0, searchTopOffset),
			Size = UDim2.new(1, -1, 0, searchSectionHeight),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = sidebar,
		})
		Utility.Padding(searchContainer :: Frame, 8, 10, 4, 10)

		local searchBoxFrame = Utility.Create("Frame", {
			Name = "SearchBox",
			Size = UDim2.fromScale(1, 1),
			ThemeBind = {
				BackgroundColor3 = "InputBackground",
			},
			Parent = searchContainer,
		})
		Utility.Corner(searchBoxFrame, 8)
		local searchStroke = Utility.Stroke(searchBoxFrame, "InputBorder", 1)
		Utility.Padding(searchBoxFrame, 0, 8, 0, 9)

		local searchIcon = Icons.Create("search", 12, Theme.Current.TextMuted, searchBoxFrame)
		searchIcon.Container.AnchorPoint = Vector2.new(0, 0.5)
		searchIcon.Container.Position = UDim2.new(0, 0, 0.5, 0)

		searchInput = Utility.Create("TextBox", {
			Name = "Input",
			Position = UDim2.fromOffset(19, 0),
			Size = UDim2.new(1, -36, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Search...",
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			FontFace = Theme.Fonts.Regular,
			ThemeBind = {
				TextColor3 = "TextPrimary",
				PlaceholderColor3 = "TextMuted",
			},
			Parent = searchBoxFrame,
		})

		local clearBtn = Utility.Create("TextButton", {
			Name = "ClearSearch",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Text = "",
			Visible = false,
			Parent = searchBoxFrame,
		})
		local clearIcon = Icons.Create("x", 9, Theme.Current.TextMuted, clearBtn)
		clearIcon.Container.AnchorPoint = Vector2.new(0.5, 0.5)
		clearIcon.Container.Position = UDim2.fromScale(0.5, 0.5)

		maid:GiveTask((searchInput :: TextBox).Focused:Connect(function()
			Utility.Tween(searchStroke, { Color = Theme.Current.InputFocusBorder }, Utility.TweenFast)
			searchIcon:SetColor(Theme.Current.TextPrimary, true)
		end))
		maid:GiveTask((searchInput :: TextBox).FocusLost:Connect(function()
			Utility.Tween(searchStroke, { Color = Theme.Current.InputBorder }, Utility.TweenFast)
			searchIcon:SetColor(Theme.Current.TextMuted, true)
		end))
		maid:GiveTask(clearBtn.MouseButton1Click:Connect(function()
			if searchInput then
				searchInput.Text = ""
			end
		end))
		maid:GiveTask(Theme.Changed:Connect(function(palette)
			searchIcon:SetColor(palette.TextMuted, false)
			clearIcon:SetColor(palette.TextMuted, false)
		end))
		maid:GiveTask((searchInput :: TextBox):GetPropertyChangedSignal("Text"):Connect(function()
			clearBtn.Visible = (searchInput :: TextBox).Text ~= ""
		end))
	end

	-- Sidebar Vertical Navigation Scroll
	local navTopY = searchTopOffset + searchSectionHeight
	local navScroll = Utility.Create("ScrollingFrame", {
		Name = "NavScroll",
		Position = UDim2.fromOffset(0, navTopY),
		Size = UDim2.new(1, -1, 1, -(navTopY + FOOTER_HEIGHT + 1)),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		ScrollBarImageTransparency = 0.4,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		ZIndex = 2,
		ThemeBind = {
			ScrollBarImageColor3 = "ScrollBar",
		},
		Parent = sidebar,
	})
	Utility.Padding(navScroll, 4, 10, 10, 10)

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = navScroll,
	})

	-- Sidebar Footer Bar
	Utility.Create("Frame", {
		Name = "FooterDivider",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -FOOTER_HEIGHT),
		Size = UDim2.new(1, -1, 0, 1),
		ZIndex = 2,
		ThemeBind = {
			BackgroundColor3 = "Divider",
		},
		Parent = sidebar,
	})

	local sidebarFooter = Utility.Create("Frame", {
		Name = "SidebarFooter",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, -1, 0, FOOTER_HEIGHT),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = sidebar,
	})
	Utility.Padding(sidebarFooter, 0, 10, 0, 14)

	local footerLeft = Utility.Create("Frame", {
		Name = "FooterStatus",
		Size = UDim2.new(1, -36, 1, 0),
		BackgroundTransparency = 1,
		Parent = sidebarFooter,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = footerLeft,
	})

	local statusDot = Utility.Create("Frame", {
		Name = "StatusDot",
		Size = UDim2.fromOffset(7, 7),
		LayoutOrder = 1,
		ThemeBind = {
			BackgroundColor3 = "Success",
		},
		Parent = footerLeft,
	})
	Utility.Pill(statusDot)

	local localPlayer = Players.LocalPlayer
	local defaultFooter = opts.FooterText or (if localPlayer then localPlayer.DisplayName else "Online")
	local footerLabel = Utility.Create("TextLabel", {
		Name = "FooterText",
		Size = UDim2.new(1, -16, 1, 0),
		BackgroundTransparency = 1,
		Text = defaultFooter,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = footerLeft,
	})

	local collapseSidebarBtn = Utility.Create("TextButton", {
		Name = "ToggleSidebar",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1,
		Text = "",
		ThemeBind = {
			BackgroundColor3 = "Surface",
		},
		Parent = sidebarFooter,
	})
	Utility.Corner(collapseSidebarBtn, 7)
	local collapseSidebarStroke = Utility.Stroke(collapseSidebarBtn, "SurfaceBorder", 1, 1)
	local collapseSidebarIcon = Icons.Create("panel-left", 14, Theme.Current.TextSecondary, collapseSidebarBtn)
	collapseSidebarIcon.Container.AnchorPoint = Vector2.new(0.5, 0.5)
	collapseSidebarIcon.Container.Position = UDim2.fromScale(0.5, 0.5)

	maid:GiveTask(collapseSidebarBtn.MouseEnter:Connect(function()
		Utility.Tween(collapseSidebarBtn, { BackgroundTransparency = 0 }, Utility.TweenFast)
		Utility.Tween(collapseSidebarStroke, { Transparency = 0 }, Utility.TweenFast)
		collapseSidebarIcon:SetColor(Theme.Current.TextPrimary, true)
		tooltipManager:Show(collapseSidebarBtn, "Toggle Sidebar")
	end))
	maid:GiveTask(collapseSidebarBtn.MouseLeave:Connect(function()
		Utility.Tween(collapseSidebarBtn, { BackgroundTransparency = 1 }, Utility.TweenFast)
		Utility.Tween(collapseSidebarStroke, { Transparency = 1 }, Utility.TweenFast)
		collapseSidebarIcon:SetColor(Theme.Current.TextSecondary, true)
		tooltipManager:Hide(collapseSidebarBtn)
	end))

	-- ========================================================================
	-- RIGHT MAIN WORKSPACE (#0A0A0A)
	-- ========================================================================
	local workspaceArea = Utility.Create("Frame", {
		Name = "Workspace",
		Position = UDim2.fromOffset(sidebarExpandedWidth, 0),
		Size = UDim2.new(1, -sidebarExpandedWidth, 1, 0),
		BackgroundTransparency = 1,
		Parent = mainFrame,
	})

	-- Top Command Header Bar (Height = 56px, Transparent so MainFrame's 14px corner is 100% flush!)
	local topBar = Utility.Create("Frame", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
		BackgroundTransparency = 1,
		Parent = workspaceArea,
	})
	Utility.Padding(topBar, 0, 14, 0, 22)

	-- Left Breadcrumb + White Pill Badge
	local breadcrumbGroup = Utility.Create("Frame", {
		Name = "Breadcrumb",
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		Parent = topBar,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = breadcrumbGroup,
	})

	local crumbBrand = Utility.Create("TextLabel", {
		Name = "CrumbBrand",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = titleText,
		TextSize = 12,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextMuted",
		},
		Parent = breadcrumbGroup,
	})

	Utility.Create("TextLabel", {
		Name = "CrumbSep",
		Size = UDim2.fromOffset(8, 20),
		BackgroundTransparency = 1,
		Text = "/",
		TextSize = 12,
		FontFace = Theme.Fonts.Regular,
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "CardBorderHover",
		},
		Parent = breadcrumbGroup,
	})

	local crumbPage = Utility.Create("TextLabel", {
		Name = "CrumbPage",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = "Overview",
		TextSize = 13,
		FontFace = Theme.Fonts.SemiBold,
		LayoutOrder = 3,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = breadcrumbGroup,
	})

	local badgeFrame = Utility.Create("Frame", {
		Name = "Badge",
		Size = UDim2.new(0, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = opts.Badge ~= nil and opts.Badge ~= "",
		LayoutOrder = 4,
		ThemeBind = {
			BackgroundColor3 = "Surface",
		},
		Parent = breadcrumbGroup,
	})
	Utility.Pill(badgeFrame)
	Utility.Stroke(badgeFrame, "SurfaceBorder", 1)
	Utility.Padding(badgeFrame, 0, 9, 0, 9)

	local badgeLabel = Utility.Create("TextLabel", {
		Name = "Text",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = opts.Badge or "",
		TextSize = 10,
		FontFace = Theme.Fonts.SemiBold,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = badgeFrame,
	})

	-- Right macOS-style Traffic Light Controls (Red = Close, Yellow = Minimize, Green = Maximize)
	local controlsGroup = Utility.Create("Frame", {
		Name = "TrafficLights",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -2, 0.5, 0),
		Size = UDim2.fromOffset(64, 24),
		BackgroundTransparency = 1,
		Parent = topBar,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = controlsGroup,
	})

	local function createTrafficDot(name: string, themeKey: string, order: number, tipText: string): TextButton
		local dot = Utility.Create("TextButton", {
			Name = name,
			Size = UDim2.fromOffset(12, 12),
			Text = "",
			LayoutOrder = order,
			ThemeBind = {
				BackgroundColor3 = themeKey,
			},
			Parent = controlsGroup,
		})
		Utility.Pill(dot)

		maid:GiveTask(dot.MouseEnter:Connect(function()
			Utility.Tween(dot, { Size = UDim2.fromOffset(14, 14) }, Utility.TweenFast)
			tooltipManager:Show(dot, tipText)
		end))

		maid:GiveTask(dot.MouseLeave:Connect(function()
			Utility.Tween(dot, { Size = UDim2.fromOffset(12, 12) }, Utility.TweenFast)
			tooltipManager:Hide(dot)
		end))

		return dot
	end

	local closeBtn = createTrafficDot("Close", "TrafficRed", 1, "Close")
	local minimizeBtn = createTrafficDot("Minimize", "TrafficYellow", 2, "Minimize")
	local maximizeBtn = createTrafficDot("Maximize", "TrafficGreen", 3, "Maximize")

	-- Hairline Divider below TopBar
	Utility.Create("Frame", {
		Name = "TopBarDivider",
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT),
		Size = UDim2.new(1, 0, 0, 1),
		ThemeBind = {
			BackgroundColor3 = "Divider",
		},
		Parent = workspaceArea,
	})

	-- Tab Content Viewport
	local contentHolder = Utility.Create("Frame", {
		Name = "ContentHolder",
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT + 1),
		Size = UDim2.new(1, 0, 1, -(TOPBAR_HEIGHT + 7)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = workspaceArea,
	})

	-- ========================================================================
	-- FLOATING RESTORE DOCK (shown cleanly when window is minimized)
	-- ========================================================================
	local restoreDock = Utility.Create("Frame", {
		Name = "RestoreDock",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(312, 46),
		Visible = false,
		ZIndex = 120,
		ThemeBind = {
			BackgroundColor3 = "Surface",
		},
		Parent = screenGui,
	})
	Utility.Corner(restoreDock, 14)
	local dockStroke = Utility.Stroke(restoreDock, "CardBorder", 1)
	Utility.Padding(restoreDock, 0, 9, 0, 12)

	local dockScale = Utility.Create("UIScale", {
		Name = "DockScale",
		Scale = 1,
		Parent = restoreDock,
	})

	maid:GiveTask(restoreDock.MouseEnter:Connect(function()
		Utility.Tween(dockStroke, { Color = Theme.Current.CardBorderHover }, Utility.TweenFast)
	end))
	maid:GiveTask(restoreDock.MouseLeave:Connect(function()
		Utility.Tween(dockStroke, { Color = Theme.Current.CardBorder }, Utility.TweenFast)
	end))

	local dockLeft = Utility.Create("Frame", {
		Size = UDim2.new(0, 104, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 121,
		Parent = restoreDock,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		Parent = dockLeft,
	})

	local dockIconHandle: Icons.IconHandle? = nil
	local dockLogoLetter: TextLabel? = nil
	if logoAsset then
		local dockBadge = Utility.Create("Frame", {
			Name = "DockLogo",
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			ZIndex = 121,
			Parent = dockLeft,
		})
		Utility.Create("ImageLabel", {
			Name = "LogoImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = logoAsset,
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 122,
			Parent = dockBadge,
		})
	else
		local dockBadge = Utility.Create("Frame", {
			Size = UDim2.fromOffset(22, 22),
			LayoutOrder = 1,
			ZIndex = 121,
			ThemeBind = { BackgroundColor3 = "ButtonBackground" },
			Parent = dockLeft,
		})
		Utility.Corner(dockBadge, 6)
		if type(logoOption) == "string" and logoOption ~= "" then
			dockIconHandle = Icons.Create(logoOption, 12, Theme.Current.ButtonText, dockBadge)
			dockIconHandle.Container.AnchorPoint = Vector2.new(0.5, 0.5)
			dockIconHandle.Container.Position = UDim2.fromScale(0.5, 0.5)
			dockIconHandle.Container.ZIndex = 122
		else
			local firstChar = string.upper(string.sub(titleText, 1, 1))
			dockLogoLetter = Utility.Create("TextLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = if firstChar ~= "" then firstChar else "L",
				TextSize = 11,
				FontFace = Theme.Fonts.ExtraBold,
				ZIndex = 122,
				ThemeBind = { TextColor3 = "ButtonText" },
				Parent = dockBadge,
			})
		end
	end

	local dockTitle = Utility.Create("TextLabel", {
		Size = UDim2.new(1, if logoAsset then -34 else -30, 1, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Display,
		LayoutOrder = 2,
		ZIndex = 121,
		ThemeBind = { TextColor3 = "TextPrimary" },
		Parent = dockLeft,
	})

	-- Subtle hairline separator between brand and live telemetry
	Utility.Create("Frame", {
		Name = "DockDivider",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 106, 0.5, 0),
		Size = UDim2.fromOffset(1, 18),
		ZIndex = 121,
		ThemeBind = { BackgroundColor3 = "Divider" },
		Parent = restoreDock,
	})

	local dockPerformanceDot = Utility.Create("Frame", {
		Name = "PerformanceDot",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 118, 0.5, 0),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = Theme.Current.Success,
		ZIndex = 121,
		Parent = restoreDock,
	})
	Utility.Pill(dockPerformanceDot)
	local dockPerformance = Utility.Create("TextLabel", {
		Name = "Performance",
		Position = UDim2.new(0, 131, 0, 0),
		Size = UDim2.fromOffset(90, 46),
		BackgroundTransparency = 1,
		Text = "-- FPS · --ms",
		TextSize = 11,
		FontFace = Theme.Fonts.Mono,
		TextXAlignment = Enum.TextXAlignment.Left,
		ThemeBind = { TextColor3 = "TextSecondary" },
		ZIndex = 121,
		Parent = restoreDock,
	})

	local restoreBtn = Utility.Create("TextButton", {
		Name = "RestoreBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(68, 30),
		Text = "Open",
		TextSize = 12,
		FontFace = Theme.Fonts.Bold,
		ZIndex = 122,
		ThemeBind = {
			BackgroundColor3 = "ButtonBackground",
			TextColor3 = "ButtonText",
		},
		Parent = restoreDock,
	})
	Utility.Corner(restoreBtn, 9)

	maid:GiveTask(restoreBtn.MouseEnter:Connect(function()
		Utility.Tween(restoreBtn, { BackgroundColor3 = Theme.Current.ButtonHover }, Utility.TweenFast)
	end))
	maid:GiveTask(restoreBtn.MouseLeave:Connect(function()
		Utility.Tween(restoreBtn, { BackgroundColor3 = Theme.Current.ButtonBackground }, Utility.TweenFast)
	end))
	maid:GiveTask(restoreBtn.MouseButton1Down:Connect(function()
		Utility.Tween(restoreBtn, { BackgroundColor3 = Theme.Current.ButtonActive }, Utility.TweenFast)
	end))
	maid:GiveTask(restoreBtn.MouseButton1Up:Connect(function()
		Utility.Tween(restoreBtn, { BackgroundColor3 = Theme.Current.ButtonHover }, Utility.TweenFast)
	end))

	Utility.MakeDraggable(restoreDock, restoreDock, maid)

	-- Bottom-Right Resize Grip (//)
	local resizeBtn = Utility.Create("TextButton", {
		Name = "ResizeHandle",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 20,
		Parent = mainFrame,
	})
	local gripIcon = Icons.Create("grip", 11, Theme.Current.TextMuted, resizeBtn)
	gripIcon.Container.AnchorPoint = Vector2.new(0.5, 0.5)
	gripIcon.Container.Position = UDim2.fromScale(0.5, 0.5)

	maid:GiveTask(resizeBtn.MouseEnter:Connect(function()
		gripIcon:SetColor(Theme.Current.TextPrimary, true)
	end))
	maid:GiveTask(resizeBtn.MouseLeave:Connect(function()
		gripIcon:SetColor(Theme.Current.TextMuted, true)
	end))

	maid:GiveTask(Theme.Changed:Connect(function(palette)
		gripIcon:SetColor(palette.TextMuted, false)
		collapseSidebarIcon:SetColor(palette.TextSecondary, false)
		if logoIconHandle then
			logoIconHandle:SetColor(palette.ButtonText, false)
		end
		if dockIconHandle then
			dockIconHandle:SetColor(palette.ButtonText, false)
		end
	end))

	local self = setmetatable({
		ScreenGui = screenGui,
		MainFrame = mainFrame,
		ToggleKey = if opts.ToggleKey ~= nil then opts.ToggleKey else Enum.KeyCode.RightControl,
		CloseBehavior = opts.CloseBehavior or "Hide",
		OnClose = opts.OnClose,
		TabChanged = Signal.new(),
		_titleLabel = titleLabel,
		_subtitleLabel = subtitleLabel,
		_crumbBrand = crumbBrand,
		_crumbPage = crumbPage,
		_badgeFrame = badgeFrame,
		_badgeLabel = badgeLabel,
		_dockTitle = dockTitle,
		_restoreDock = restoreDock,
		_dockScale = dockScale,
		_mainScale = mainScale,
		_sidebar = sidebar,
		_sidebarExpandedWidth = sidebarExpandedWidth,
		_sidebarCollapsed = false,
		_brandLayout = brandLayout,
		_brandPadding = brandPadding,
		_brandTextStack = brandTextStack,
		_searchContainer = searchContainer,
		_searchInput = searchInput,
		_navScroll = navScroll,
		_navTopY = navTopY,
		_searchTopOffset = searchTopOffset,
		_footerLeft = footerLeft,
		_collapseSidebarBtn = collapseSidebarBtn,
		_workspaceArea = workspaceArea,
		_contentHolder = contentHolder,
		_resizeBtn = resizeBtn,
		_tooltip = tooltipManager,
		_notifications = notificationManager,
		_maid = maid,
		_tabs = {} :: { any },
		_categoryLabels = {} :: { TextLabel },
		_lastCategory = nil :: string?,
		_navOrder = 0,
		_activeTab = nil :: any,
		_minimized = false,
		_maximized = false,
		_visible = true,
		_unlocked = true,
		_destroyed = false,
		_savedSize = initialSize,
		_desiredSize = defaultSize,
		_savedPosition = UDim2.fromScale(0.5, 0.5),
		_isTouchOnly = isTouchOnly,
		_getDockTopY = getDockTopY,
		_computeResponsiveSize = computeResponsiveSize,
		_tabMaxWidth = opts.TabMaxWidth,
		_library = library,
		_logoLetter = logoLetter,
		_dockLogoLetter = dockLogoLetter,
		_footerLabel = footerLabel,
	}, Window)

	self._ctx = {
		Window = self,
		ScreenGui = screenGui,
		Tooltip = tooltipManager,
		Notifications = notificationManager,
		Flags = library.Flags,
		Maid = maid,
		RegisterFlag = function(flagName: string?, controller: any)
			if flagName and flagName ~= "" then
				library.Flags[flagName] = controller
			end
		end,
	}

	local sampledFrames = 0
	local sampleElapsed = 0
	maid:GiveTask(RunService.RenderStepped:Connect(function(dt)
		if not self._minimized then
			return
		end
		sampledFrames += 1
		sampleElapsed += dt
		if sampleElapsed < 1 then
			return
		end

		local fps = math.floor(sampledFrames / sampleElapsed + 0.5)
		local pingMs = 0
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			local ok, ping = pcall(function()
				return localPlayer:GetNetworkPing()
			end)
			if ok and type(ping) == "number" then
				pingMs = math.floor(ping * 1000 + 0.5)
			end
		end
		dockPerformance.Text = string.format("%d FPS · %dms", fps, pingMs)
		local dotColor = if fps >= 50 and pingMs <= 100
			then Theme.Current.Success
			elseif fps >= 30 and pingMs <= 180 then Theme.Current.Warning
			else Theme.Current.Danger
		Utility.Tween(dockPerformanceDot, { BackgroundColor3 = dotColor }, Utility.TweenSmooth)
		sampledFrames = 0
		sampleElapsed = 0
	end))

	-- Wire live search across tabs & sections
	if searchInput then
		maid:GiveTask(searchInput:GetPropertyChangedSignal("Text"):Connect(function()
			self:_applySearch(searchInput.Text)
		end))
	end

	-- Sidebar collapse toggle
	maid:GiveTask(collapseSidebarBtn.MouseButton1Click:Connect(function()
		self:SetSidebarCollapsed(not self._sidebarCollapsed)
	end))

	-- Dragging from both TopBar and Sidebar Header
	local function onDragStart()
		if self._maximized then
			self._maximized = false
		end
	end
	Utility.MakeDraggable(topBar, mainFrame, maid, onDragStart)
	Utility.MakeDraggable(sidebarHeader, mainFrame, maid, onDragStart)

	-- Resizing (adapts minimum size for compact screens)
	local effectiveMinSize = Vector2.new(math.min(minSize.X, 340), math.min(minSize.Y, 280))
	Utility.MakeResizable(resizeBtn, mainFrame, effectiveMinSize, maxSize, maid, function(newSize)
		self._savedSize = UDim2.fromOffset(newSize.X, newSize.Y)
		self._desiredSize = self._savedSize
		self._maximized = false
	end)

	-- Live responsive viewport listener (handles mobile portrait/landscape rotation & small windows)
	local function applyResponsiveViewport()
		if self._destroyed then
			return
		end
		local vp = getViewportSize()
		local compactViewport = vp.X < 700 or vp.Y < 480

		if self._maximized then
			mainFrame.Size = UDim2.fromOffset(
				math.round(vp.X * (if compactViewport then 0.96 else 0.92)),
				math.round(vp.Y * (if compactViewport then 0.92 else 0.9))
			)
			mainFrame.Position = UDim2.fromScale(0.5, 0.5)
		else
			local fitted = computeResponsiveSize(self._desiredSize)
			mainFrame.Size = fitted
			self._savedSize = fitted
			if compactViewport then
				mainFrame.Position = UDim2.fromScale(0.5, 0.5)
			end
		end

		-- Fit Restore Dock width & safe top offset for mobile topbar
		local dockW = math.min(312, math.max(240, math.round(vp.X - 24)))
		restoreDock.Size = UDim2.fromOffset(dockW, 46)
		if self._minimized then
			restoreDock.Position = UDim2.new(0.5, 0, 0, getDockTopY())
		end

		-- Hide resize corner on touch-only compact phones to avoid accidental drags
		resizeBtn.Visible = not (isTouchOnly and compactViewport)

		-- Auto-collapse sidebar on narrow screens so content has full room
		if mainFrame.Size.X.Offset < 620 and not self._sidebarCollapsed then
			self:SetSidebarCollapsed(true)
		end
	end

	local vpConn: RBXScriptConnection? = nil
	local function bindCameraViewport()
		if vpConn then
			vpConn:Disconnect()
			vpConn = nil
		end
		local cam = workspace.CurrentCamera
		if cam then
			vpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveViewport)
			maid:GiveTask(function()
				if vpConn then
					vpConn:Disconnect()
					vpConn = nil
				end
			end)
		end
		applyResponsiveViewport()
	end
	maid:GiveTask(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport))
	bindCameraViewport()

	-- Window controls
	maid:GiveTask(closeBtn.MouseButton1Click:Connect(function()
		tooltipManager:Hide(closeBtn)
		if self.OnClose then
			Utility.SafeCall(self.OnClose)
		end
		if self.CloseBehavior == "Destroy" then
			self:Destroy()
		elseif isTouchOnly then
			-- On mobile (no hardware ToggleKey), minimize to floating Restore Dock so user can always reopen
			self:SetMinimized(true)
		else
			self:SetVisible(false)
			local keyName = if self.ToggleKey then self.ToggleKey.Name else "Keybind"
			self:Notify({
				Title = titleText,
				Content = `Window hidden. Press {keyName} to reopen.`,
				Type = "Info",
				Duration = 3,
			})
		end
	end))

	maid:GiveTask(minimizeBtn.MouseButton1Click:Connect(function()
		tooltipManager:Hide(minimizeBtn)
		self:SetMinimized(true)
	end))

	maid:GiveTask(restoreBtn.MouseButton1Click:Connect(function()
		self:SetMinimized(false)
	end))

	maid:GiveTask(maximizeBtn.MouseButton1Click:Connect(function()
		tooltipManager:Hide(maximizeBtn)
		self:SetMaximized(not self._maximized)
	end))

	-- Global Toggle Keybind
	maid:GiveTask(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or self._destroyed or not self._unlocked then
			return
		end
		if self.ToggleKey and input.KeyCode == self.ToggleKey then
			if self._minimized then
				self:SetMinimized(false)
			else
				self:SetVisible(not self._visible)
			end
		end
	end))

	local function playEntrance()
		mainScale.Scale = 0.94
		Utility.Tween(mainScale, { Scale = 1 }, Utility.TweenSpring)
	end

	-- Optional Key System Gate
	local keyOpts = opts.KeySystem
	local keyEnabled = keyOpts ~= nil and (keyOpts.Enabled ~= false)
	if keyEnabled and keyOpts then
		local autoOk, savedKey = KeySystem.TryAutoUnlock(keyOpts, opts.Folder)
		if autoOk then
			if keyOpts.OnSuccess then
				Utility.SafeCall(keyOpts.OnSuccess, savedKey or "")
			end
			playEntrance()
		else
			self._unlocked = false
			self._visible = false
			mainFrame.Visible = false
			KeySystem.Show(
				screenGui,
				keyOpts,
				maid,
				titleText,
				opts.Folder,
				function(_verifiedKey: string)
					if self._destroyed then
						return
					end
					self._unlocked = true
					self._visible = true
					mainFrame.Visible = true
					playEntrance()
					self:Notify({
						Title = titleText,
						Content = "Key verified. Welcome!",
						Type = "Success",
						Duration = 3,
					})
				end,
				function()
					self:Destroy()
				end
			)
		end
	else
		playEntrance()
	end

	return self
end

function Window:IsUnlocked(): boolean
	return self._unlocked
end

function Window:_applySearch(query: string)
	local q = query or ""
	for _, catLbl in ipairs(self._categoryLabels) do
		catLbl.Visible = (q == "") and not self._sidebarCollapsed
	end

	local firstVisible: any = nil
	for _, t in ipairs(self._tabs) do
		local visible = t:ApplySearch(q)
		if visible and not firstVisible then
			firstVisible = t
		end
	end

	if q ~= "" and self._activeTab and not self._activeTab._button.Visible and firstVisible then
		self:SelectTab(firstVisible)
	end
end

function Window:AddTab(options: Tab.TabOptions)
	-- Insert sleek category heading when specified
	if options.Category and options.Category ~= "" and options.Category ~= self._lastCategory then
		self._lastCategory = options.Category
		self._navOrder += 1
		local catLbl = Utility.Create("TextLabel", {
			Name = "Category_" .. options.Category,
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Text = string.upper(options.Category),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			FontFace = Theme.Fonts.Bold,
			LayoutOrder = self._navOrder,
			Visible = not self._sidebarCollapsed,
			ThemeBind = {
				TextColor3 = "TextMuted",
			},
			Parent = self._navScroll,
		})
		Utility.Padding(catLbl, 3, 8, 1, 10)
		table.insert(self._categoryLabels, catLbl)
	end

	self._navOrder += 1
	local newTab = Tab.new(self._navScroll, self._contentHolder, options, self._ctx, self._navOrder, function(selected)
		self:SelectTab(selected)
	end)
	if self._sidebarCollapsed then
		newTab:_setCompact(true)
	end
	table.insert(self._tabs, newTab)

	if #self._tabs == 1 then
		self:SelectTab(newTab)
	end

	return newTab
end

function Window:AddOverviewTab(options: { [string]: any }?)
	local opts = options or {}
	local overviewTab = self:AddTab({
		Title = opts.Title or "Overview",
		Description = opts.Description or "Live FPS, ping, map info, and Roblox player profile",
		Icon = opts.Icon or "dashboard",
		Category = opts.Category,
		Badge = opts.Badge,
		MaxWidth = opts.MaxWidth,
		HideHeader = if opts.HideHeader == nil then true else opts.HideHeader,
	})

	local overview = overviewTab:AddOverview({
		BrandText = opts.BrandText,
		Greeting = opts.Greeting,
		BannerLogo = opts.BannerLogo,
		MapName = opts.MapName,
		ExperienceBadge = opts.ExperienceBadge,
		ExperienceSubtitle = opts.ExperienceSubtitle,
		BannerImage = opts.BannerImage,
		StatusText = opts.StatusText,
		UpdateInterval = opts.UpdateInterval,
		ThumbnailType = opts.ThumbnailType,
		NestedInSection = false,
	})

	return overviewTab, overview
end

function Window:SelectTab(tabOrTitle: any)
	local target = tabOrTitle
	if type(tabOrTitle) == "string" then
		for _, t in ipairs(self._tabs) do
			if t.Title == tabOrTitle then
				target = t
				break
			end
		end
	end

	if not target or target == self._activeTab then
		return
	end

	for _, t in ipairs(self._tabs) do
		t:_setActive(t == target)
	end
	self._activeTab = target
	self._crumbPage.Text = target.Title
	self.TabChanged:Fire(target)
end

function Window:SetSidebarCollapsed(collapsed: boolean)
	if self._sidebarCollapsed == collapsed then
		return
	end
	self._sidebarCollapsed = collapsed

	local targetW = if collapsed then SIDEBAR_COLLAPSED_WIDTH else self._sidebarExpandedWidth

	self._brandTextStack.Visible = not collapsed
	self._footerLeft.Visible = not collapsed
	if self._searchContainer then
		self._searchContainer.Visible = not collapsed
	end

	for _, catLbl in ipairs(self._categoryLabels) do
		catLbl.Visible = not collapsed
	end
	for _, t in ipairs(self._tabs) do
		t:_setCompact(collapsed)
	end

	if collapsed then
		self._brandLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		self._brandPadding.PaddingLeft = UDim.new(0, 0)
		self._brandPadding.PaddingRight = UDim.new(0, 0)
		self._collapseSidebarBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		self._collapseSidebarBtn.Position = UDim2.fromScale(0.5, 0.5)
		self._navScroll.Position = UDim2.fromOffset(0, self._searchTopOffset + 4)
		self._navScroll.Size = UDim2.new(1, -1, 1, -(self._searchTopOffset + FOOTER_HEIGHT + 6))
	else
		self._brandLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		self._brandPadding.PaddingLeft = UDim.new(0, 14)
		self._brandPadding.PaddingRight = UDim.new(0, 12)
		self._collapseSidebarBtn.AnchorPoint = Vector2.new(1, 0.5)
		self._collapseSidebarBtn.Position = UDim2.new(1, 0, 0.5, 0)
		self._navScroll.Position = UDim2.fromOffset(0, self._navTopY)
		self._navScroll.Size = UDim2.new(1, -1, 1, -(self._navTopY + FOOTER_HEIGHT + 1))
	end

	Utility.Tween(self._sidebar, { Size = UDim2.new(0, targetW, 1, 0) }, Utility.TweenSmooth)
	Utility.Tween(self._workspaceArea, {
		Position = UDim2.fromOffset(targetW, 0),
		Size = UDim2.new(1, -targetW, 1, 0),
	}, Utility.TweenSmooth)
end

function Window:SetTitle(title: string)
	self._titleLabel.Text = title
	self._crumbBrand.Text = title
	self._dockTitle.Text = title
	local firstChar = string.upper(string.sub(title, 1, 1))
	local letter = if firstChar ~= "" then firstChar else "L"
	if self._logoLetter then
		self._logoLetter.Text = letter
	end
	if self._dockLogoLetter then
		self._dockLogoLetter.Text = letter
	end
end

function Window:SetBadge(text: string?)
	if text and text ~= "" then
		self._badgeLabel.Text = text
		self._badgeFrame.Visible = true
		self._subtitleLabel.Text = text
	else
		self._badgeFrame.Visible = false
	end
end

function Window:SetFooterText(text: string)
	self._footerLabel.Text = text
end

function Window:SetMinimized(minimized: boolean)
	if self._minimized == minimized then
		return
	end
	self._minimized = minimized

	if minimized then
		self._tooltip:Hide()
		Utility.Tween(self._mainScale, { Scale = 0.93 }, Utility.TweenExit)
		task.delay(0.14, function()
			if self._minimized and not self._destroyed then
				self.MainFrame.Visible = false
				self._mainScale.Scale = 1
			end
		end)
		self._restoreDock.Visible = true
		local targetDockY = self._getDockTopY()
		self._restoreDock.Position = UDim2.new(0.5, 0, 0, targetDockY - 18)
		self._dockScale.Scale = 0.92
		Utility.Tween(self._restoreDock, { Position = UDim2.new(0.5, 0, 0, targetDockY) }, Utility.TweenSpring)
		Utility.Tween(self._dockScale, { Scale = 1 }, Utility.TweenSpring)
	else
		self._restoreDock.Visible = false
		self.MainFrame.Visible = true
		self._visible = true
		self._mainScale.Scale = 0.94
		Utility.Tween(self._mainScale, { Scale = 1 }, Utility.TweenSpring)
	end
end

function Window:SetMaximized(maximized: boolean)
	if self._minimized then
		self:SetMinimized(false)
	end
	if self._maximized == maximized then
		return
	end
	self._maximized = maximized

	if maximized then
		self._savedSize = self.MainFrame.Size
		self._savedPosition = self.MainFrame.Position
		local camera = workspace.CurrentCamera
		local vp = if camera then camera.ViewportSize else Vector2.new(1280, 720)
		Utility.Tween(self.MainFrame, {
			Size = UDim2.fromOffset(math.round(vp.X * 0.92), math.round(vp.Y * 0.9)),
			Position = UDim2.fromScale(0.5, 0.5),
		}, Utility.TweenSmooth)
	else
		Utility.Tween(self.MainFrame, {
			Size = self._savedSize,
			Position = self._savedPosition,
		}, Utility.TweenSmooth)
	end
end

function Window:SetVisible(visible: boolean)
	self._visible = visible
	if visible then
		self.MainFrame.Visible = true
		self._mainScale.Scale = 0.94
		Utility.Tween(self._mainScale, { Scale = 1 }, Utility.TweenSpring)
	else
		self._restoreDock.Visible = false
		self._minimized = false
		self._tooltip:Hide()
		Utility.Tween(self._mainScale, { Scale = 0.94 }, Utility.TweenExit)
		task.delay(0.15, function()
			if not self._visible and not self._destroyed then
				self.MainFrame.Visible = false
				self._mainScale.Scale = 1
			end
		end)
	end
end

function Window:Notify(options: Notification.NotifyOptions)
	return self._notifications:Push(options)
end

function Window:SetTheme(themeOrName: string | { [string]: Color3 })
	Theme.Set(themeOrName)
end

function Window:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self.TabChanged:Destroy()
	self._maid:DoCleaning()
end

return Window
