--!strict
--[[
	luxyX - Layout/Tab.luau
	Individual Tab page with title/subtitle header, smooth vertical scrolling,
	and flexible Full-width + 2-Column Split Row section management.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)
local Section = require(ROOT.Layout.Section)

export type TabOptions = {
	Title: string,
	Description: string?,
	Icon: (string | number)?,
	MaxWidth: number?,
}

local Tab = {}
Tab.__index = Tab

function Tab.new(
	tabBarParent: Instance,
	contentParent: Instance,
	options: TabOptions,
	ctx: any,
	order: number,
	onSelect: (tabObj: any) -> ()
)
	local title = options.Title or ("Tab " .. tostring(order))
	local maxWidth = options.MaxWidth or ctx.Window._tabMaxWidth

	-- Tab Navigation Button inside Top Horizontal Tab Bar
	local button = Utility.Create("TextButton", {
		Name = "Tab_" .. title,
		Size = UDim2.new(0, 0, 0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = order,
		ThemeBind = {
			BackgroundColor3 = "TabActiveBackground",
		},
		Parent = tabBarParent,
	})
	Utility.Corner(button, 7)
	local buttonStroke = Utility.Stroke(button, "TabActiveBorder", 1, 1)
	Utility.Padding(button, 0, 10, 0, 10)

	if maxWidth then
		Utility.Create("UISizeConstraint", {
			MaxSize = Vector2.new(maxWidth, 30),
			MinSize = Vector2.new(54, 30),
			Parent = button,
		})
	end

	local btnContent = Utility.Create("Frame", {
		Name = "Content",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Parent = button,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = btnContent,
	})

	local tabIcon: Icons.IconHandle? = nil
	if options.Icon then
		tabIcon = Icons.Create(options.Icon, 14, Theme.Current.TextSecondary, btnContent)
		tabIcon.Container.LayoutOrder = 1
	end

	local buttonLabel = Utility.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = title,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 2,
		TextColor3 = Theme.Current.TextSecondary,
		Parent = btnContent,
	})

	if maxWidth then
		Utility.Create("UISizeConstraint", {
			MaxSize = Vector2.new(math.max(24, maxWidth - (if options.Icon then 40 else 20)), 30),
			Parent = buttonLabel,
		})
	end

	-- Tab Page ScrollingFrame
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
	Utility.Padding(page, 12, 18, 22, 18)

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
		Size = UDim2.new(1, 0, 0, 26),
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
		_button = button,
		_buttonStroke = buttonStroke,
		_buttonLabel = buttonLabel,
		_tabIcon = tabIcon,
		_page = page,
		_pageTitle = pageTitle,
		_pageDesc = pageDesc,
		_selected = false,
		_hovered = false,
		_orderCounter = 1,
		_activeSplitRow = nil :: { row: Frame, left: Frame, right: Frame, leftCount: number, rightCount: number }?,
		_ctx = ctx,
		_onSelect = onSelect,
	}, Tab)

	-- Hover & Click Interactions
	ctx.Maid:GiveTask(button.MouseEnter:Connect(function()
		self._hovered = true
		if not self._selected then
			Utility.Tween(button, {
				BackgroundColor3 = Theme.Current.TabHoverBackground,
				BackgroundTransparency = 0.25,
			}, Utility.TweenFast)
			Utility.Tween(buttonLabel, { TextColor3 = Theme.Current.TextPrimary }, Utility.TweenFast)
			if tabIcon then
				tabIcon:SetColor(Theme.Current.TextPrimary, true)
			end
		end
	end))

	ctx.Maid:GiveTask(button.MouseLeave:Connect(function()
		self._hovered = false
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

	-- Sync active/inactive colors on theme switch
	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		if self._selected then
			button.BackgroundColor3 = palette.TabActiveBackground
			buttonStroke.Color = palette.TabActiveBorder
			buttonLabel.TextColor3 = palette.TextPrimary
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

	return self
end

function Tab:Select()
	self._onSelect(self)
end

function Tab:_setActive(active: boolean)
	self._selected = active
	self._page.Visible = active

	if active then
		self._buttonLabel.FontFace = Theme.Fonts.SemiBold
		Utility.Tween(self._button, {
			BackgroundColor3 = Theme.Current.TabActiveBackground,
			BackgroundTransparency = 0,
		}, Utility.TweenFast)
		Utility.Tween(self._buttonStroke, {
			Color = Theme.Current.TabActiveBorder,
			Transparency = 0,
		}, Utility.TweenFast)
		Utility.Tween(self._buttonLabel, { TextColor3 = Theme.Current.TextPrimary }, Utility.TweenFast)
		if self._tabIcon then
			self._tabIcon:SetColor(Theme.Current.TextPrimary, true)
		end
	else
		self._buttonLabel.FontFace = Theme.Fonts.Medium
		Utility.Tween(self._button, { BackgroundTransparency = 1 }, Utility.TweenFast)
		Utility.Tween(self._buttonStroke, { Transparency = 1 }, Utility.TweenFast)
		Utility.Tween(self._buttonLabel, { TextColor3 = Theme.Current.TextSecondary }, Utility.TweenFast)
		if self._tabIcon then
			self._tabIcon:SetColor(Theme.Current.TextSecondary, true)
		end
	end
end

function Tab:SetDescription(text: string)
	self._pageDesc.Text = text
	self._pageDesc.Visible = text ~= ""
end

function Tab:SetTitle(text: string)
	self.Title = text
	self._buttonLabel.Text = text
	self._pageTitle.Text = text
end

-- Explicitly begins a fresh Left/Right two-column row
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

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 16),
		Parent = row,
	})

	local leftCol = Utility.Create("Frame", {
		Name = "LeftColumn",
		Size = UDim2.new(0.5, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = row,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 14),
		Parent = leftCol,
	})

	local rightCol = Utility.Create("Frame", {
		Name = "RightColumn",
		Size = UDim2.new(0.5, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = row,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 14),
		Parent = rightCol,
	})

	self._activeSplitRow = {
		row = row,
		left = leftCol,
		right = rightCol,
		leftCount = 0,
		rightCount = 0,
	}

	return self._activeSplitRow
end

function Tab:AddSection(options: Section.SectionOptions)
	local side = options.Side or "Full"
	if side == "Full" then
		self._activeSplitRow = nil
		self._orderCounter += 1
		return Section.new(self._page, options, self._ctx, self._orderCounter)
	end

	local split = self._activeSplitRow
	if not split then
		split = self:NewSplitRow()
	end

	assert(split ~= nil, "[luxyX.Tab] Failed to create split row")

	if side == "Left" then
		split.leftCount += 1
		return Section.new(split.left, options, self._ctx, split.leftCount)
	else
		split.rightCount += 1
		return Section.new(split.right, options, self._ctx, split.rightCount)
	end
end

return Tab
