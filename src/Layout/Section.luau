--!strict
--[[
	luxyX - Layout/Section.luau
	v2.0 Elevated #171717 card section container with icon badge, hairline divider,
	smooth collapse/expand animation, live search filtering, and component factories.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)

local StatGrid = require(ROOT.Components.StatGrid)
local Overview = require(ROOT.Components.Overview)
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
	Description: string?,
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

	-- Elevated #171717 card surface sitting on #0A0A0A window canvas
	local root = Utility.Create("Frame", {
		Name = "Section_" .. (options.Title or "Section"),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = layoutOrder,
		ThemeBind = {
			BackgroundColor3 = "Surface",
		},
		Parent = parent,
	})
	Utility.Corner(root, 12)
	Utility.Stroke(root, "SurfaceBorder", 1)

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = root,
	})

	-- Section Header Row
	local headerBtn = Utility.Create("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = 1,
		Parent = root,
	})
	Utility.Padding(headerBtn, 0, 14, 0, 14)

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
		Padding = UDim.new(0, 10),
		Parent = leftGroup,
	})

	local sectionIcon: Icons.IconHandle? = nil
	if options.Icon then
		local iconBadge = Utility.Create("Frame", {
			Name = "IconBadge",
			Size = UDim2.fromOffset(26, 26),
			LayoutOrder = 1,
			ThemeBind = {
				BackgroundColor3 = "InsetBackground",
			},
			Parent = leftGroup,
		})
		Utility.Corner(iconBadge, 7)
		Utility.Stroke(iconBadge, "InsetBorder", 1)

		sectionIcon = Icons.Create(options.Icon, 14, Theme.Current.TextPrimary, iconBadge)
		sectionIcon.Container.AnchorPoint = Vector2.new(0.5, 0.5)
		sectionIcon.Container.Position = UDim2.fromScale(0.5, 0.5)
	end

	local titleStack = Utility.Create("Frame", {
		Name = "TitleStack",
		Size = UDim2.new(1, if options.Icon then -38 else 0, 1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = leftGroup,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 1),
		Parent = titleStack,
	})

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 17),
		BackgroundTransparency = 1,
		Text = options.Title or "Section",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = titleStack,
	})

	if options.Description and options.Description ~= "" then
		Utility.Create("TextLabel", {
			Name = "Description",
			Size = UDim2.new(1, 0, 0, 13),
			BackgroundTransparency = 1,
			Text = options.Description,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			FontFace = Theme.Fonts.Regular,
			LayoutOrder = 2,
			ThemeBind = {
				TextColor3 = "TextMuted",
			},
			Parent = titleStack,
		})
	end

	local chevronBtn: Frame? = nil
	local chevronStroke: UIStroke? = nil
	local chevronIcon: Icons.IconHandle? = nil

	if collapsible then
		chevronBtn = Utility.Create("Frame", {
			Name = "ChevronButton",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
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

	-- Hairline Divider separating Header and Body
	local headerDivider = Utility.Create("Frame", {
		Name = "HeaderDivider",
		Size = UDim2.new(1, 0, 0, 1),
		Visible = not startCollapsed,
		LayoutOrder = 2,
		ThemeBind = {
			BackgroundColor3 = "Divider",
		},
		Parent = root,
	})

	-- Body clip container for silky expand/collapse
	local bodyClip = Utility.Create("Frame", {
		Name = "BodyClip",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = if startCollapsed then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClipsDescendants = startCollapsed,
		Visible = not startCollapsed,
		LayoutOrder = 3,
		Parent = root,
	})

	local itemsContainer = Utility.Create("Frame", {
		Name = "Items",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = bodyClip,
	})
	Utility.Padding(itemsContainer, 12, 14, 14, 14)

	local itemsLayout = Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = itemsContainer,
	})

	local self = setmetatable({
		Title = options.Title or "Section",
		_root = root,
		_titleLabel = titleLabel,
		_sectionIcon = sectionIcon,
		_chevronBtn = chevronBtn,
		_chevronStroke = chevronStroke,
		_chevronIcon = chevronIcon,
		_headerDivider = headerDivider,
		_bodyClip = bodyClip,
		_itemsContainer = itemsContainer,
		_itemsLayout = itemsLayout,
		_collapsible = collapsible,
		_collapsed = startCollapsed,
		_itemCount = 0,
		_ctx = ctx,
		_animToken = 0,
		_searchableItems = {} :: { { keywords: string, frame: GuiObject } },
	}, Section)

	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		if self._sectionIcon then
			self._sectionIcon:SetColor(palette.TextPrimary, false)
		end
		if self._chevronIcon then
			self._chevronIcon:SetColor(palette.TextSecondary, false)
		end
	end))

	if collapsible then
		ctx.Maid:GiveTask(headerBtn.MouseEnter:Connect(function()
			if chevronBtn then
				Utility.Tween(chevronBtn, { BackgroundColor3 = Theme.Current.SurfaceHover }, Utility.TweenFast)
			end
			if chevronStroke then
				Utility.Tween(chevronStroke, { Color = Theme.Current.CardBorderHover }, Utility.TweenFast)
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

function Section:_registerSearchable(keywords: string, itemObj: any)
	if not itemObj then
		return
	end
	local frame: GuiObject? = itemObj._card or itemObj._wrapper or itemObj._frame or itemObj._container or itemObj.Instance
	if frame and frame:IsA("GuiObject") then
		table.insert(self._searchableItems, {
			keywords = string.lower(keywords or ""),
			frame = frame,
		})
	end
end

function Section:ApplySearch(query: string): boolean
	local q = string.lower(query or "")
	if q == "" then
		self._root.Visible = true
		for _, item in ipairs(self._searchableItems) do
			item.frame.Visible = true
		end
		return true
	end

	local titleMatches = string.find(string.lower(self.Title), q, 1, true) ~= nil
	local anyChildMatch = false
	for _, item in ipairs(self._searchableItems) do
		local matched = titleMatches or (string.find(item.keywords, q, 1, true) ~= nil)
		item.frame.Visible = matched
		if matched then
			anyChildMatch = true
		end
	end

	local visible = titleMatches or anyChildMatch
	self._root.Visible = visible
	if visible and self._collapsed then
		self:SetCollapsed(false, true)
	end
	return visible
end

function Section:SetTitle(newTitle: string)
	self.Title = newTitle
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
		self._headerDivider.Visible = not collapsed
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
		local currentHeight = math.max(self._itemsContainer.AbsoluteSize.Y, self._itemsLayout.AbsoluteContentSize.Y + 26)
		self._bodyClip.AutomaticSize = Enum.AutomaticSize.None
		self._bodyClip.Size = UDim2.new(1, 0, 0, currentHeight)
		self._bodyClip.ClipsDescendants = true

		local t = Utility.Tween(self._bodyClip, { Size = UDim2.new(1, 0, 0, 0) }, Utility.TweenSmooth)
		t.Completed:Connect(function()
			if self._animToken == token and self._collapsed then
				self._bodyClip.Visible = false
				self._headerDivider.Visible = false
			end
		end)
	else
		self._headerDivider.Visible = true
		self._bodyClip.Visible = true
		self._bodyClip.ClipsDescendants = true
		self._bodyClip.AutomaticSize = Enum.AutomaticSize.None

		local targetHeight = math.max(self._itemsContainer.AbsoluteSize.Y, self._itemsLayout.AbsoluteContentSize.Y + 26)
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
	local obj = StatGrid.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	local kw = {}
	if options and options.Cards then
		for _, c in ipairs(options.Cards) do
			table.insert(kw, tostring(c.Title or ""))
		end
	end
	self:_registerSearchable(table.concat(kw, " "), obj)
	return obj
end

function Section:AddOverview(options: any)
	local opts = if type(options) == "table" then table.clone(options) else {}
	if opts.NestedInSection == nil then
		opts.NestedInSection = true
	end
	local obj = Overview.new(self._itemsContainer, opts, self._ctx, self:_nextOrder())
	self:_registerSearchable("overview fps ping map avatar profile player uptime session experience", obj)
	return obj
end

function Section:AddInfoCard(options: any)
	local obj = InfoCard.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	self:_registerSearchable(tostring(options and options.Title or "") .. " " .. tostring(options and options.Content or ""), obj)
	return obj
end

function Section:AddParagraph(options: any)
	return self:AddInfoCard(options)
end

function Section:AddButton(options: any)
	local obj = Button.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	self:_registerSearchable(tostring(options and options.Title or "") .. " " .. tostring(options and options.Caption or ""), obj)
	return obj
end

function Section:AddInput(options: any)
	local obj = Input.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	self:_registerSearchable(tostring(options and options.Title or "") .. " " .. tostring(options and options.Placeholder or ""), obj)
	return obj
end

function Section:AddTextbox(options: any)
	return self:AddInput(options)
end

function Section:AddToggle(options: any)
	local obj = Toggle.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	self:_registerSearchable(tostring(options and options.Title or "") .. " " .. tostring(options and options.Description or ""), obj)
	return obj
end

function Section:AddSlider(options: any)
	local obj = Slider.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	self:_registerSearchable(tostring(options and options.Title or ""), obj)
	return obj
end

function Section:AddDropdown(options: any)
	local obj = Dropdown.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	self:_registerSearchable(tostring(options and options.Title or ""), obj)
	return obj
end

function Section:AddKeybind(options: any)
	local obj = Keybind.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	self:_registerSearchable(tostring(options and options.Title or ""), obj)
	return obj
end

function Section:AddColorPicker(options: any)
	local obj = ColorPicker.new(self._itemsContainer, options, self._ctx, self:_nextOrder())
	self:_registerSearchable(tostring(options and options.Title or ""), obj)
	return obj
end

function Section:AddLabel(options: any)
	local obj = Misc.Label(self._itemsContainer, options, self._ctx, self:_nextOrder())
	local text = if type(options) == "string" then options else tostring(options and options.Text or "")
	self:_registerSearchable(text, obj)
	return obj
end

function Section:AddDivider()
	return Misc.Divider(self._itemsContainer, self._ctx, self:_nextOrder())
end

return Section
