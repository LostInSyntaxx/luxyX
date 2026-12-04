--!strict
--[[
	luxyX - Layout/Window.luau
	Main draggable, resizable macOS-style dashboard Window with title, white pill badge,
	traffic light controls, scrollable horizontal tab bar, and toggle keybind.
]]

local UserInputService = game:GetService("UserInputService")

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)
local Tooltip = require(ROOT.Overlays.Tooltip)
local Notification = require(ROOT.Overlays.Notification)
local Tab = require(ROOT.Layout.Tab)

export type WindowOptions = {
	Title: string?,
	Badge: string?,
	Size: UDim2?,
	MinSize: Vector2?,
	MaxSize: Vector2?,
	Theme: (string | { [string]: Color3 })?,
	ToggleKey: Enum.KeyCode?,
	TabMaxWidth: number?,
	CloseBehavior: ("Hide" | "Destroy")?,
	Parent: Instance?,
	OnClose: (() -> ())?,
}

local HEADER_HEIGHT = 52
local TABBAR_HEIGHT = 40

local Window = {}
Window.__index = Window

function Window.new(options: WindowOptions, library: any)
	local opts = options or {}

	if opts.Theme then
		Theme.Set(opts.Theme)
	end

	local maid = Signal.newMaid()
	local guiParent = Utility.GetSafeGuiParent(opts.Parent)

	local screenGui = Utility.Create("ScreenGui", {
		Name = "luxyX_" .. (opts.Title or "Window"),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 100,
		Parent = guiParent,
	})
	maid:GiveTask(screenGui)

	local tooltipManager = Tooltip.new(screenGui, maid)
	local notificationManager = Notification.new(screenGui, maid)

	local defaultSize = opts.Size or UDim2.fromOffset(820, 620)
	local minSize = opts.MinSize or Vector2.new(580, 390)
	local maxSize = opts.MaxSize or Vector2.new(1400, 960)

	-- Main Window Container
	local mainFrame = Utility.Create("Frame", {
		Name = "MainWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = defaultSize,
		ClipsDescendants = true,
		ThemeBind = {
			BackgroundColor3 = "WindowBackground",
		},
		Parent = screenGui,
	})
	Utility.Corner(mainFrame, 12)
	Utility.Stroke(mainFrame, "WindowBorder", 1)

	-- Top Header Bar (Drag Handle)
	local topBar = Utility.Create("Frame", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
		BackgroundTransparency = 1,
		Parent = mainFrame,
	})

	-- Left: Brand Title + White Pill Badge
	local brandGroup = Utility.Create("Frame", {
		Name = "BrandGroup",
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		Parent = topBar,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = brandGroup,
	})

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(0, 0, 0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = opts.Title or "luxyX",
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.ExtraBold,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = brandGroup,
	})

	local badgeFrame = Utility.Create("Frame", {
		Name = "Badge",
		Size = UDim2.new(0, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = opts.Badge ~= nil and opts.Badge ~= "",
		LayoutOrder = 2,
		ThemeBind = {
			BackgroundColor3 = "BadgeBackground",
		},
		Parent = brandGroup,
	})
	Utility.Pill(badgeFrame)
	Utility.Padding(badgeFrame, 0, 10, 0, 10)

	local badgeLabel = Utility.Create("TextLabel", {
		Name = "Text",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = opts.Badge or "",
		TextSize = 11,
		FontFace = Theme.Fonts.Bold,
		ThemeBind = {
			TextColor3 = "BadgeText",
		},
		Parent = badgeFrame,
	})

	-- Right: macOS Traffic Light Controls (Red, Yellow, Green)
	local controlsGroup = Utility.Create("Frame", {
		Name = "TrafficLights",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.fromOffset(60, 20),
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
			Utility.Tween(dot, { Size = UDim2.fromOffset(13, 13) }, Utility.TweenFast)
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

	-- Body Wrapper (hidden when minimized to topbar)
	local bodyContainer = Utility.Create("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, HEADER_HEIGHT),
		Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT),
		BackgroundTransparency = 1,
		Parent = mainFrame,
	})

	-- Horizontal Tab Bar Container
	local tabBarOuter = Utility.Create("Frame", {
		Name = "TabBarOuter",
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -32, 0, TABBAR_HEIGHT),
		ThemeBind = {
			BackgroundColor3 = "TabBarBackground",
		},
		Parent = bodyContainer,
	})
	Utility.Corner(tabBarOuter, 10)
	Utility.Stroke(tabBarOuter, "TabBarBorder", 1)

	local tabScroll = Utility.Create("ScrollingFrame", {
		Name = "TabScroll",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 0,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Parent = tabBarOuter,
	})
	Utility.Padding(tabScroll, 4, 6, 4, 6)

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = tabScroll,
	})

	-- Horizontal mouse-wheel scrolling on tab bar
	maid:GiveTask(tabScroll.InputChanged:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			local nextX = math.max(0, tabScroll.CanvasPosition.X - input.Position.Z * 42)
			tabScroll.CanvasPosition = Vector2.new(nextX, 0)
		end
	end))

	-- Tab Content Viewport
	local contentHolder = Utility.Create("Frame", {
		Name = "ContentHolder",
		Position = UDim2.fromOffset(0, TABBAR_HEIGHT + 6),
		Size = UDim2.new(1, 0, 1, -(TABBAR_HEIGHT + 16)),
		BackgroundTransparency = 1,
		Parent = bodyContainer,
	})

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
	local gripIcon = Icons.Create("grip", 12, Theme.Current.TextMuted, resizeBtn)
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
	end))

	local self = setmetatable({
		ScreenGui = screenGui,
		MainFrame = mainFrame,
		ToggleKey = if opts.ToggleKey ~= nil then opts.ToggleKey else Enum.KeyCode.RightControl,
		CloseBehavior = opts.CloseBehavior or "Hide",
		OnClose = opts.OnClose,
		TabChanged = Signal.new(),
		_titleLabel = titleLabel,
		_badgeFrame = badgeFrame,
		_badgeLabel = badgeLabel,
		_bodyContainer = bodyContainer,
		_tabScroll = tabScroll,
		_contentHolder = contentHolder,
		_resizeBtn = resizeBtn,
		_tooltip = tooltipManager,
		_notifications = notificationManager,
		_maid = maid,
		_tabs = {},
		_activeTab = nil :: any,
		_minimized = false,
		_maximized = false,
		_visible = true,
		_destroyed = false,
		_savedSize = defaultSize,
		_savedPosition = UDim2.fromScale(0.5, 0.5),
		_tabMaxWidth = opts.TabMaxWidth,
		_library = library,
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

	-- Enable Dragging & Resizing
	Utility.MakeDraggable(topBar, mainFrame, maid, function()
		if self._maximized then
			self._maximized = false
		end
	end)

	Utility.MakeResizable(resizeBtn, mainFrame, minSize, maxSize, maid, function(newSize)
		self._savedSize = UDim2.fromOffset(newSize.X, newSize.Y)
		self._maximized = false
	end)

	-- Traffic light actions
	maid:GiveTask(closeBtn.MouseButton1Click:Connect(function()
		tooltipManager:Hide(closeBtn)
		if self.OnClose then
			Utility.SafeCall(self.OnClose)
		end
		if self.CloseBehavior == "Destroy" then
			self:Destroy()
		else
			self:SetVisible(false)
			local keyName = if self.ToggleKey then self.ToggleKey.Name else "Keybind"
			self:Notify({
				Title = opts.Title or "luxyX",
				Content = `Window hidden. Press {keyName} to reopen.`,
				Type = "Info",
				Duration = 3,
			})
		end
	end))

	maid:GiveTask(minimizeBtn.MouseButton1Click:Connect(function()
		tooltipManager:Hide(minimizeBtn)
		self:SetMinimized(not self._minimized)
	end))

	maid:GiveTask(maximizeBtn.MouseButton1Click:Connect(function()
		tooltipManager:Hide(maximizeBtn)
		self:SetMaximized(not self._maximized)
	end))

	-- Global Toggle Keybind
	maid:GiveTask(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or self._destroyed then
			return
		end
		if self.ToggleKey and input.KeyCode == self.ToggleKey then
			self:SetVisible(not self._visible)
		end
	end))

	-- Entrance pop-in animation
	mainFrame.Size = UDim2.fromOffset(
		math.max(minSize.X, math.round(defaultSize.X.Offset * 0.96)),
		math.max(minSize.Y, math.round(defaultSize.Y.Offset * 0.96))
	)
	Utility.Tween(mainFrame, { Size = defaultSize }, Utility.TweenBounce)

	return self
end

function Window:AddTab(options: Tab.TabOptions)
	local order = #self._tabs + 1
	local newTab = Tab.new(self._tabScroll, self._contentHolder, options, self._ctx, order, function(selected)
		self:SelectTab(selected)
	end)
	table.insert(self._tabs, newTab)

	if #self._tabs == 1 then
		self:SelectTab(newTab)
	end

	return newTab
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
	self.TabChanged:Fire(target)
end

function Window:SetTitle(title: string)
	self._titleLabel.Text = title
end

function Window:SetBadge(text: string?)
	if text and text ~= "" then
		self._badgeLabel.Text = text
		self._badgeFrame.Visible = true
	else
		self._badgeFrame.Visible = false
	end
end

function Window:SetMinimized(minimized: boolean)
	if self._minimized == minimized then
		return
	end
	self._minimized = minimized

	if minimized then
		if not self._maximized then
			self._savedSize = self.MainFrame.Size
		end
		self._bodyContainer.Visible = false
		self._resizeBtn.Visible = false
		Utility.Tween(self.MainFrame, {
			Size = UDim2.fromOffset(self.MainFrame.AbsoluteSize.X, HEADER_HEIGHT),
		}, Utility.TweenSmooth)
	else
		local restoreSize = self._savedSize
		if self._maximized then
			local camera = workspace.CurrentCamera
			local vp = if camera then camera.ViewportSize else Vector2.new(1280, 720)
			restoreSize = UDim2.fromOffset(math.round(vp.X * 0.9), math.round(vp.Y * 0.88))
		end
		local t = Utility.Tween(self.MainFrame, { Size = restoreSize }, Utility.TweenSmooth)
		t.Completed:Connect(function()
			if not self._minimized then
				self._bodyContainer.Visible = true
				self._resizeBtn.Visible = true
			end
		end)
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
			Size = UDim2.fromOffset(math.round(vp.X * 0.9), math.round(vp.Y * 0.88)),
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
	self.MainFrame.Visible = visible
	if not visible then
		self._tooltip:Hide()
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
