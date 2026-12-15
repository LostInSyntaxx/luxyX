--!strict
--[[
	luxyX - Layout/Tab.luau
	v2.0 Sidebar navigation tab + spacious #0A0A0A workspace page with smooth
	active indicator bar, compact rail mode support, live search, and split-row layout.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)
local Section = require(ROOT.Layout.Section)
local Overview = require(ROOT.Components.Overview)

export type TabOptions = {
	Title: string,
	Description: string?,
	Icon: (string | number)?,
	Category: string?,
	Badge: string?,
	MaxWidth: number?,
	HideHeader: boolean?,
}

local Tab = {}
Tab.__index = Tab

function Tab.new(
	navListParent: Instance,
	contentParent: Instance,
	options: TabOptions,
	ctx: any,
	order: number,
	onSelect: (tabObj: any) -> ()
)
	local title = options.Title or ("Tab " .. tostring(order))

	-- Sidebar Navigation Row Button
	local button = Utility.Create("TextButton", {
		Name = "Tab_" .. title,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "",
		ClipsDescendants = true,
		LayoutOrder = order,
		ThemeBind = {
			BackgroundColor3 = "TabActiveBackground",
		},
		Parent = navListParent,
	})
	Utility.Corner(button, 8)
	local buttonStroke = Utility.Stroke(button, "TabActiveBorder", 1, 1)

	-- Pure crisp left indicator pill (visible when active)
	local activePill = Utility.Create("Frame", {
		Name = "ActiveIndicator",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(3, 0),
		BackgroundTransparency = 1,
		ThemeBind = {
			BackgroundColor3 = "Accent",
		},
		Parent = button,
	})
	Utility.Pill(activePill)

	local btnContent = Utility.Create("Frame", {
		Name = "Content",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = button,
	})
	local contentPadding = Utility.Padding(btnContent, 0, 10, 0, 12)

	local contentLayout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = btnContent,
	})

	local tabIcon: Icons.IconHandle? = nil
	if options.Icon then
		tabIcon = Icons.Create(options.Icon, 15, Theme.Current.TextSecondary, btnContent)
		tabIcon.Container.LayoutOrder = 1
	end

	local buttonLabel = Utility.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(1, if options.Icon then -28 else 0, 1, 0),
		BackgroundTransparency = 1,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 2,
		TextColor3 = Theme.Current.TextSecondary,
		Parent = btnContent,
	})

	-- Optional subtle right micro-badge on sidebar tab
	local badgePill: Frame? = nil
	if options.Badge and options.Badge ~= "" then
		badgePill = Utility.Create("Frame", {
			Name = "TabBadge",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 0, 0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			ThemeBind = {
				BackgroundColor3 = "InsetBackground",
			},
			Parent = button,
		})
		Utility.Pill(badgePill :: Frame)
		Utility.Stroke(badgePill :: Frame, "InsetBorder", 1)
		Utility.Padding(badgePill :: Frame, 0, 6, 0, 6)

		Utility.Create("TextLabel", {
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Text = options.Badge,
			TextSize = 10,
			FontFace = Theme.Fonts.SemiBold,
			ThemeBind = {
				TextColor3 = "TextSecondary",
			},
			Parent = badgePill,
		})
	end

	-- Main Workspace Page ScrollingFrame
	local page = Utility.Create("ScrollingFrame", {
		Name = "Page_" .. title,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageTransparency = 0.25,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		Visible = false,
		ThemeBind = {
			ScrollBarImageColor3 = "ScrollBar",
		},
		Parent = contentParent,
	})
	local pagePadding = Utility.Padding(page, 16, 20, 22, 20)

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 14),
		Parent = page,
	})

	-- Page Header (Title + Description subtitle)
	local pageHeader = Utility.Create("Frame", {
		Name = "PageHeader",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = not options.HideHeader,
		LayoutOrder = 1,
		Parent = page,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = pageHeader,
	})

	local pageTitle = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Text = title,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = pageHeader,
	})

	local pageDesc = Utility.Create("TextLabel", {
		Name = "Description",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = options.Description or "",
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.Regular,
		Visible = options.Description ~= nil and options.Description ~= "",
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = pageHeader,
	})

	local self = setmetatable({
		Title = title,
		Description = options.Description or "",
		Category = options.Category,
		_button = button,
		_buttonStroke = buttonStroke,
		_activePill = activePill,
		_buttonLabel = buttonLabel,
		_badgePill = badgePill,
		_contentPadding = contentPadding,
		_contentLayout = contentLayout,
		_tabIcon = tabIcon,
		_page = page,
		_pagePadding = pagePadding,
		_stackedMobile = false,
		_pageTitle = pageTitle,
		_pageDesc = pageDesc,
		_selected = false,
		_hovered = false,
		_compact = false,
		_orderCounter = 1,
		_sections = {} :: { any },
		_splitRows = {} :: { { row: Frame, layout: UIListLayout, left: Frame, right: Frame, sections: { any } } },
		_activeSplitRow = nil :: { row: Frame, layout: UIListLayout, left: Frame, right: Frame, leftCount: number, rightCount: number, sections: { any } }?,
		_ctx = ctx,
		_onSelect = onSelect,
	}, Tab)

	-- Hover & Click Interactions
	ctx.Maid:GiveTask(button.MouseEnter:Connect(function()
		self._hovered = true
		if self._compact then
			ctx.Tooltip:Show(button, self.Title)
		end
		if not self._selected then
			Utility.Tween(button, {
				BackgroundColor3 = Theme.Current.TabHoverBackground,
				BackgroundTransparency = 0,
			}, Utility.TweenFast)
			Utility.Tween(buttonLabel, { TextColor3 = Theme.Current.TextPrimary }, Utility.TweenFast)
			if tabIcon then
				tabIcon:SetColor(Theme.Current.TextPrimary, true)
			end
		end
	end))

	ctx.Maid:GiveTask(button.MouseLeave:Connect(function()
		self._hovered = false
		if self._compact then
			ctx.Tooltip:Hide(button)
		end
		if not self._selected then
			Utility.Tween(button, { BackgroundTransparency = 1 }, Utility.TweenFast)
			Utility.Tween(buttonLabel, { TextColor3 = Theme.Current.TextSecondary }, Utility.TweenFast)
			if tabIcon then
				tabIcon:SetColor(Theme.Current.TextSecondary, true)
			end
		end
	end))

	ctx.Maid:GiveTask(button.MouseButton1Click:Connect(function()
		self:Select()
	end))

	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		if self._selected then
			button.BackgroundColor3 = palette.TabActiveBackground
			buttonStroke.Color = palette.TabActiveBorder
			buttonLabel.TextColor3 = palette.TextPrimary
			activePill.BackgroundColor3 = palette.Accent
			if tabIcon then
				tabIcon:SetColor(palette.TextPrimary, false)
			end
		else
			buttonLabel.TextColor3 = palette.TextSecondary
			if tabIcon then
				tabIcon:SetColor(palette.TextSecondary, false)
			end
		end
	end))

	local function updateResponsiveColumns()
		local pageW = page.AbsoluteSize.X
		if pageW <= 0 then
			return
		end
		local shouldStack = pageW < 520
		if shouldStack ~= self._stackedMobile then
			self._stackedMobile = shouldStack
			if shouldStack then
				self._pagePadding.PaddingTop = UDim.new(0, 12)
				self._pagePadding.PaddingRight = UDim.new(0, 12)
				self._pagePadding.PaddingBottom = UDim.new(0, 18)
				self._pagePadding.PaddingLeft = UDim.new(0, 12)
			else
				self._pagePadding.PaddingTop = UDim.new(0, 16)
				self._pagePadding.PaddingRight = UDim.new(0, 20)
				self._pagePadding.PaddingBottom = UDim.new(0, 22)
				self._pagePadding.PaddingLeft = UDim.new(0, 20)
			end
			for _, split in ipairs(self._splitRows) do
				if shouldStack then
					split.layout.FillDirection = Enum.FillDirection.Vertical
					split.left.Size = UDim2.new(1, 0, 0, 0)
					split.right.Size = UDim2.new(1, 0, 0, 0)
				else
					split.layout.FillDirection = Enum.FillDirection.Horizontal
					split.left.Size = UDim2.new(0.5, -8, 0, 0)
					split.right.Size = UDim2.new(0.5, -8, 0, 0)
				end
			end
		end
	end
	ctx.Maid:GiveTask(page:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateResponsiveColumns))
	task.defer(updateResponsiveColumns)

	return self
end

function Tab:Select()
	self._onSelect(self)
end

function Tab:_setCompact(compact: boolean)
	self._compact = compact
	self._buttonLabel.Visible = not compact
	if self._badgePill then
		self._badgePill.Visible = not compact
	end
	if compact then
		self._contentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		self._contentPadding.PaddingLeft = UDim.new(0, 0)
		self._contentPadding.PaddingRight = UDim.new(0, 0)
		self._activePill.Position = UDim2.new(0, 2, 0.5, 0)
	else
		self._contentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		self._contentPadding.PaddingLeft = UDim.new(0, 12)
		self._contentPadding.PaddingRight = UDim.new(0, 10)
		self._activePill.Position = UDim2.new(0, 4, 0.5, 0)
	end
end

function Tab:_setActive(active: boolean)
	self._selected = active
	self._page.Visible = active

	if active then
		-- Subtle seamless slide-in on page open
		self._page.Position = UDim2.fromOffset(0, 8)
		Utility.Tween(self._page, { Position = UDim2.fromOffset(0, 0) }, Utility.TweenSmooth)

		self._buttonLabel.FontFace = Theme.Fonts.SemiBold
		Utility.Tween(self._button, {
			BackgroundColor3 = Theme.Current.TabActiveBackground,
			BackgroundTransparency = 0,
		}, Utility.TweenFast)
		Utility.Tween(self._buttonStroke, {
			Color = Theme.Current.TabActiveBorder,
			Transparency = 0,
		}, Utility.TweenFast)
		Utility.Tween(self._activePill, {
			Size = UDim2.fromOffset(3, 16),
			BackgroundTransparency = 0,
		}, Utility.TweenSpring)
		Utility.Tween(self._buttonLabel, { TextColor3 = Theme.Current.TextPrimary }, Utility.TweenFast)
		if self._tabIcon then
			self._tabIcon:SetColor(Theme.Current.TextPrimary, true)
		end
	else
		self._buttonLabel.FontFace = Theme.Fonts.Medium
		Utility.Tween(self._button, { BackgroundTransparency = 1 }, Utility.TweenFast)
		Utility.Tween(self._buttonStroke, { Transparency = 1 }, Utility.TweenFast)
		Utility.Tween(self._activePill, {
			Size = UDim2.fromOffset(3, 0),
			BackgroundTransparency = 1,
		}, Utility.TweenFast)
		Utility.Tween(self._buttonLabel, { TextColor3 = Theme.Current.TextSecondary }, Utility.TweenFast)
		if self._tabIcon then
			self._tabIcon:SetColor(Theme.Current.TextSecondary, true)
		end
	end
end

function Tab:ApplySearch(query: string): boolean
	local q = string.lower(query or "")
	if q == "" then
		self._button.Visible = true
		for _, sec in ipairs(self._sections) do
			sec:ApplySearch("")
		end
		for _, sr in ipairs(self._splitRows) do
			sr.row.Visible = true
		end
		return true
	end

	local tabMatches = string.find(string.lower(self.Title), q, 1, true) ~= nil
		or string.find(string.lower(self.Description), q, 1, true) ~= nil

	local anySectionMatches = false
	for _, sec in ipairs(self._sections) do
		local m = sec:ApplySearch(if tabMatches then "" else q)
		if m then
			anySectionMatches = true
		end
	end

	for _, sr in ipairs(self._splitRows) do
		local anyVisible = false
		for _, sec in ipairs(sr.sections) do
			if sec._root.Visible then
				anyVisible = true
				break
			end
		end
		sr.row.Visible = anyVisible
	end

	local showTab = tabMatches or anySectionMatches
	self._button.Visible = showTab
	return showTab
end

function Tab:SetDescription(text: string)
	self.Description = text
	self._pageDesc.Text = text
	self._pageDesc.Visible = text ~= ""
end

function Tab:SetTitle(text: string)
	self.Title = text
	self._buttonLabel.Text = text
	self._pageTitle.Text = text
end

function Tab:NewSplitRow()
	self._orderCounter += 1
	local row = Utility.Create("Frame", {
		Name = "SplitRow_" .. tostring(self._orderCounter),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._orderCounter,
		Parent = self._page,
	})

	local rowLayout = Utility.Create("UIListLayout", {
		FillDirection = if self._stackedMobile then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 16),
		Parent = row,
	})

	local colSize = if self._stackedMobile then UDim2.new(1, 0, 0, 0) else UDim2.new(0.5, -8, 0, 0)

	local leftCol = Utility.Create("Frame", {
		Name = "LeftColumn",
		Size = colSize,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = row,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 16),
		Parent = leftCol,
	})

	local rightCol = Utility.Create("Frame", {
		Name = "RightColumn",
		Size = colSize,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = row,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 16),
		Parent = rightCol,
	})

	local splitObj = {
		row = row,
		layout = rowLayout,
		left = leftCol,
		right = rightCol,
		leftCount = 0,
		rightCount = 0,
		sections = {},
	}
	self._activeSplitRow = splitObj
	table.insert(self._splitRows, splitObj)

	return splitObj
end

function Tab:AddSection(options: Section.SectionOptions)
	local side = options.Side or "Full"
	if side == "Full" then
		self._activeSplitRow = nil
		self._orderCounter += 1
		local sec = Section.new(self._page, options, self._ctx, self._orderCounter)
		table.insert(self._sections, sec)
		return sec
	end

	local split = self._activeSplitRow
	if not split then
		split = self:NewSplitRow()
	end

	assert(split ~= nil, "[luxyX.Tab] Failed to create split row")

	local sec: any
	if side == "Left" then
		split.leftCount += 1
		sec = Section.new(split.left, options, self._ctx, split.leftCount)
	else
		split.rightCount += 1
		sec = Section.new(split.right, options, self._ctx, split.rightCount)
	end
	table.insert(self._sections, sec)
	table.insert(split.sections, sec)
	return sec
end

function Tab:AddOverview(options: Overview.OverviewOptions?)
	self._activeSplitRow = nil
	self._orderCounter += 1
	return Overview.new(self._page, options, self._ctx, self._orderCounter)
end

return Tab
