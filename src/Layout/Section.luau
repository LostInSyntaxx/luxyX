--!strict
--[[
	luxyX - Layout/Section.luau
	Collapsible section container supporting Full, Left, and Right column placement,
	smooth height animations, and all UI component factories.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)

local StatGrid = require(ROOT.Components.StatGrid)
local InfoCard = require(ROOT.Components.InfoCard)
local Button = require(ROOT.Components.Button)
local Input = require(ROOT.Components.Input)
local Toggle = require(ROOT.Components.Toggle)
local Slider = require(ROOT.Components.Slider)
local Dropdown = require(ROOT.Components.Dropdown)
local Keybind = require(ROOT.Components.Keybind)
local ColorPicker = require(ROOT.Components.ColorPicker)
local Misc = require(ROOT.Components.Misc)

export type SectionOptions = {
	Title: string,
	Icon: (string | number)?,
	Side: ("Full" | "Left" | "Right")?,
	Collapsible: boolean?,
	Collapsed: boolean?,
}

local Section = {}
Section.__index = Section

function Section.new(parent: Instance, options: SectionOptions, ctx: any, layoutOrder: number)
	local collapsible = if options.Collapsible == nil then true else options.Collapsible
	local startCollapsed = if collapsible and options.Collapsed then true else false

	local root = Utility.Create("Frame", {
		Name = "Section_" .. (options.Title or "Section"),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Parent = parent,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = root,
	})

	-- Section Header Row
	local headerBtn = Utility.Create("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = 1,
		Parent = root,
	})

	local leftGroup = Utility.Create("Frame", {
		Name = "Left",
		Size = UDim2.new(1, -34, 1, 0),
		BackgroundTransparency = 1,
		Parent = headerBtn,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = leftGroup,
	})

	local sectionIcon: Icons.IconHandle? = nil
	if options.Icon then
		sectionIcon = Icons.Create(options.Icon, 16, Theme.Current.TextSecondary, leftGroup)
		sectionIcon.Container.LayoutOrder = 1
	end

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, if options.Icon then -24 else 0, 1, 0),
		BackgroundTransparency = 1,
		Text = options.Title or "Section",
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 2,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = leftGroup,
	})

	local chevronBtn: Frame? = nil
	local chevronStroke: UIStroke? = nil
	local chevronIcon: Icons.IconHandle? = nil

	if collapsible then
		chevronBtn = Utility.Create("Frame", {
			Name = "ChevronButton",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -1, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			ThemeBind = {
				BackgroundColor3 = "ChevronBackground",
			},
			Parent = headerBtn,
		})
		Utility.Corner(chevronBtn :: Frame, 6)
		chevronStroke = Utility.Stroke(chevronBtn :: Frame, "ChevronBorder", 1)

		chevronIcon = Icons.Create("chevron-down", 10, Theme.Current.TextSecondary, chevronBtn)
		chevronIcon.Container.AnchorPoint = Vector2.new(0.5, 0.5)
		chevronIcon.Container.Position = UDim2.fromScale(0.5, 0.5)
		if startCollapsed then
			chevronIcon:SetRotation(-90, false)
		end
	end

	-- Body clip container for silky expand/collapse
	local bodyClip = Utility.Create("Frame", {
		Name = "BodyClip",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = if startCollapsed then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClipsDescendants = startCollapsed,
		Visible = not startCollapsed,
		LayoutOrder = 2,
		Parent = root,
	})

	local itemsContainer = Utility.Create("Frame", {
		Name = "Items",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = bodyClip,
	})
	Utility.Padding(itemsContainer, 2, 1, 2, 1)

	local itemsLayout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = itemsContainer,
	})

	local self = setmetatable({
		_root = root,
		_titleLabel = titleLabel,
		_sectionIcon = sectionIcon,
		_chevronBtn = chevronBtn,
		_chevronStroke = chevronStroke,
		_chevronIcon = chevronIcon,
		_bodyClip = bodyClip,
		_itemsContainer = itemsContainer,
		_itemsLayout = itemsLayout,
		_collapsible = collapsible,
		_collapsed = startCollapsed,
		_itemCount = 0,
		_ctx = ctx,
		_animToken = 0,
	}, Section)

	-- Keep procedural icons synced when theme changes
	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		if self._sectionIcon then
			self._sectionIcon:SetColor(palette.TextSecondary, false)
		end
		if self._chevronIcon then
			self._chevronIcon:SetColor(palette.TextSecondary, false)
		end
	end))

	if collapsible then
		ctx.Maid:GiveTask(headerBtn.MouseEnter:Connect(function()
			if chevronBtn then
				Utility.Tween(chevronBtn, { BackgroundColor3 = Theme.Current.CardHover }, Utility.TweenFast)
			end
			if chevronStroke then
				Utility.Tween(chevronStroke, { Color = Theme.Current.CardBorder }, Utility.TweenFast)
			end
			if chevronIcon then
				chevronIcon:SetColor(Theme.Current.TextPrimary, true)
			end
		end))

		ctx.Maid:GiveTask(headerBtn.MouseLeave:Connect(function()
			if chevronBtn then
				Utility.Tween(chevronBtn, { BackgroundColor3 = Theme.Current.ChevronBackground }, Utility.TweenFast)
			end
			if chevronStroke then
				Utility.Tween(chevronStroke, { Color = Theme.Current.ChevronBorder }, Utility.TweenFast)
			end
			if chevronIcon then
				chevronIcon:SetColor(Theme.Current.TextSecondary, true)
			end
		end))

		ctx.Maid:GiveTask(headerBtn.MouseButton1Click:Connect(function()
			self:SetCollapsed(not self._collapsed)
		end))
	end

	return self
end

function Section:_nextOrder(): number
	self._itemCount += 1
	return self._itemCount
end

function Section:SetTitle(newTitle: string)
	self._titleLabel.Text = newTitle
end

function Section:SetCollapsed(collapsed: boolean, instant: boolean?)
	if not self._collapsible then
		return
	end
	if self._collapsed == collapsed and not instant then
		return
	end

	self._collapsed = collapsed
	self._animToken += 1
	local token = self._animToken

	if self._chevronIcon then
		self._chevronIcon:SetRotation(if collapsed then -90 else 0, not instant)
	end

	if instant then
		if collapsed then
			self._bodyClip.AutomaticSize = Enum.AutomaticSize.None
			self._bodyClip.Size = UDim2.new(1, 0, 0, 0)
			self._bodyClip.ClipsDescendants = true
			self._bodyClip.Visible = false
		else
			self._bodyClip.Visible = true
			self._bodyClip.ClipsDescendants = false
			self._bodyClip.Size = UDim2.new(1, 0, 0, 0)
			self._bodyClip.AutomaticSize = Enum.AutomaticSize.Y
		end
		return
	end

	if collapsed then
		local currentHeight = math.max(self._itemsContainer.AbsoluteSize.Y, self._itemsLayout.AbsoluteContentSize.Y + 4)
		self._bodyClip.AutomaticSize = Enum.AutomaticSize.None
		self._bodyClip.Size = UDim2.new(1, 0, 0, currentHeight)
		self._bodyClip.ClipsDescendants = true

		local t = Utility.Tween(self._bodyClip, { Size = UDim2.new(1, 0, 0, 0) }, Utility.TweenSmooth)
		t.Completed:Connect(function()
			if self._animToken == token and self._collapsed then
				self._bodyClip.Visible = false
			end
		end)
	else
		self._bodyClip.Visible = true
		self._bodyClip.ClipsDescendants = true
		self._bodyClip.AutomaticSize = Enum.AutomaticSize.None

		local targetHeight = math.max(self._itemsContainer.AbsoluteSize.Y, self._itemsLayout.AbsoluteContentSize.Y + 4)
		local t = Utility.Tween(self._bodyClip, { Size = UDim2.new(1, 0, 0, targetHeight) }, Utility.TweenSmooth)
		t.Completed:Connect(function()
			if self._animToken == token and not self._collapsed then
				self._bodyClip.Size = UDim2.new(1, 0, 0, 0)
				self._bodyClip.AutomaticSize = Enum.AutomaticSize.Y
				self._bodyClip.ClipsDescendants = false
			end
		end)
	end
end

function Section:IsCollapsed(): boolean
	return self._collapsed
end

-- Component Factories

function Section:AddStatGrid(options: any)
	return StatGrid.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddInfoCard(options: any)
	return InfoCard.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddParagraph(options: any)
	return self:AddInfoCard(options)
end

function Section:AddButton(options: any)
	return Button.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddInput(options: any)
	return Input.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddTextbox(options: any)
	return self:AddInput(options)
end

function Section:AddToggle(options: any)
	return Toggle.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddSlider(options: any)
	return Slider.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddDropdown(options: any)
	return Dropdown.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddKeybind(options: any)
	return Keybind.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddColorPicker(options: any)
	return ColorPicker.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddLabel(options: any)
	return Misc.Label(self._itemsContainer, options, self._ctx, self:_nextOrder())
end

function Section:AddDivider()
	return Misc.Divider(self._itemsContainer, self._ctx, self:_nextOrder())
end

return Section
