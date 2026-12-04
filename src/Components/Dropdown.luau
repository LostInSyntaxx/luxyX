--!strict
--[[
	luxyX - Components/Dropdown.luau
	Inline accordion single-select and multi-select Dropdown with optional search filter.
]]

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)

export type DropdownOptions = {
	Title: string,
	Values: { string },
	Default: (string | { string })?,
	Multi: boolean?,
	Searchable: boolean?,
	Placeholder: string?,
	Tooltip: string?,
	Flag: string?,
	Callback: ((value: any) -> ())?,
}

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(parent: Instance, options: DropdownOptions, ctx: any, layoutOrder: number)
	local opts = options or {}
	local multi = opts.Multi == true
	local values = table.clone(opts.Values or {})
	local searchable = if opts.Searchable ~= nil then opts.Searchable else (#values > 5)
	local placeholder = opts.Placeholder or "Select..."

	local selectedSet: { [string]: boolean } = {}
	if multi then
		if type(opts.Default) == "table" then
			for _, v in ipairs(opts.Default :: { string }) do
				selectedSet[v] = true
			end
		end
	else
		if type(opts.Default) == "string" then
			selectedSet[opts.Default] = true
		end
	end

	local card = Utility.Create("Frame", {
		Name = "Dropdown_" .. (opts.Title or "Dropdown"),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ClipsDescendants = true,
		LayoutOrder = layoutOrder,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = parent,
	})
	Utility.Corner(card, 9)
	local cardStroke = Utility.Stroke(card, "InsetBorder", 1)

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = card,
	})

	-- Header Button
	local header = Utility.Create("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		Text = "",
		LayoutOrder = 1,
		Parent = card,
	})
	Utility.Padding(header, 0, 12, 0, 14)

	local leftGroup = Utility.Create("Frame", {
		Name = "Left",
		Size = UDim2.new(0.48, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = header,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = leftGroup,
	})

	Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = opts.Title or "Dropdown",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.SemiBold,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = leftGroup,
	})

	if opts.Tooltip and opts.Tooltip ~= "" then
		ctx.Tooltip:AttachHelpBadge(leftGroup, opts.Tooltip, 2)
	end

	-- Right summary badge + chevron
	local rightGroup = Utility.Create("Frame", {
		Name = "Right",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0.5, 0, 0, 28),
		ThemeBind = {
			BackgroundColor3 = "InputBackground",
		},
		Parent = header,
	})
	Utility.Corner(rightGroup, 6)
	Utility.Stroke(rightGroup, "InputBorder", 1)
	Utility.Padding(rightGroup, 0, 8, 0, 10)

	local summaryLabel = Utility.Create("TextLabel", {
		Name = "Summary",
		Size = UDim2.new(1, -18, 1, 0),
		BackgroundTransparency = 1,
		Text = placeholder,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Regular,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = rightGroup,
	})

	local chevron = Icons.Create("chevron-down", 10, Theme.Current.TextSecondary, rightGroup)
	chevron.Container.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Container.Position = UDim2.new(1, 0, 0.5, 0)

	-- Expandable Drawer
	local drawer = Utility.Create("Frame", {
		Name = "Drawer",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		LayoutOrder = 2,
		Parent = card,
	})
	Utility.Padding(drawer, 0, 10, 10, 10)

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = drawer,
	})

	-- Divider inside drawer
	Utility.Create("Frame", {
		Name = "TopLine",
		Size = UDim2.new(1, 0, 0, 1),
		LayoutOrder = 1,
		ThemeBind = {
			BackgroundColor3 = "Divider",
		},
		Parent = drawer,
	})

	local searchBox: TextBox? = nil
	if searchable then
		local searchWrap = Utility.Create("Frame", {
			Name = "SearchWrap",
			Size = UDim2.new(1, 0, 0, 30),
			LayoutOrder = 2,
			ThemeBind = {
				BackgroundColor3 = "InputBackground",
			},
			Parent = drawer,
		})
		Utility.Corner(searchWrap, 6)
		Utility.Stroke(searchWrap, "InputBorder", 1)
		Utility.Padding(searchWrap, 0, 8, 0, 8)

		local searchIcon = Icons.Create("search", 12, Theme.Current.TextMuted, searchWrap)
		searchIcon.Container.AnchorPoint = Vector2.new(0, 0.5)
		searchIcon.Container.Position = UDim2.new(0, 0, 0.5, 0)

		searchBox = Utility.Create("TextBox", {
			Name = "SearchInput",
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -18, 1, 0),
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
			Parent = searchWrap,
		})
	end

	local listScroll = Utility.Create("ScrollingFrame", {
		Name = "OptionsList",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageTransparency = 0.3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		LayoutOrder = 3,
		ThemeBind = {
			ScrollBarImageColor3 = "ScrollBar",
		},
		Parent = drawer,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = listScroll,
	})

	local self = setmetatable({
		Type = "Dropdown",
		Multi = multi,
		Value = if multi then {} else nil :: any,
		Changed = Signal.new(),
		_card = card,
		_drawer = drawer,
		_listScroll = listScroll,
		_summaryLabel = summaryLabel,
		_chevron = chevron,
		_searchBox = searchBox,
		_placeholder = placeholder,
		_values = values,
		_selectedSet = selectedSet,
		_optionRows = {} :: { { value: string, button: TextButton, label: TextLabel, check: Icons.IconHandle } },
		_open = false,
		_ctx = ctx,
		_callback = opts.Callback,
	}, Dropdown)

	self:_syncValueField()
	self:_rebuildOptions()
	self:_updateSummary()

	ctx.Maid:GiveTask(header.MouseEnter:Connect(function()
		Utility.Tween(card, { BackgroundColor3 = Theme.Current.InsetHover }, Utility.TweenFast)
		Utility.Tween(cardStroke, { Color = Theme.Current.CardBorderHover }, Utility.TweenFast)
	end))
	ctx.Maid:GiveTask(header.MouseLeave:Connect(function()
		Utility.Tween(card, { BackgroundColor3 = Theme.Current.InsetBackground }, Utility.TweenFast)
		Utility.Tween(cardStroke, { Color = Theme.Current.InsetBorder }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(header.MouseButton1Click:Connect(function()
		self:SetOpen(not self._open)
	end))

	if searchBox then
		ctx.Maid:GiveTask(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			self:_filterOptions(searchBox.Text)
		end))
	end

	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		chevron:SetColor(palette.TextSecondary, false)
		self:_refreshRowVisuals()
	end))

	ctx.Maid:GiveTask(self.Changed)
	ctx.RegisterFlag(opts.Flag, self)

	return self
end

function Dropdown:_syncValueField()
	if self.Multi then
		local out = {}
		for _, v in ipairs(self._values) do
			if self._selectedSet[v] then
				table.insert(out, v)
			end
		end
		self.Value = out
	else
		local chosen: string? = nil
		for _, v in ipairs(self._values) do
			if self._selectedSet[v] then
				chosen = v
				break
			end
		end
		self.Value = chosen
	end
end

function Dropdown:_updateSummary()
	if self.Multi then
		local list = self.Value :: { string }
		if #list == 0 then
			self._summaryLabel.Text = self._placeholder
			self._summaryLabel.TextColor3 = Theme.Current.TextMuted
		else
			self._summaryLabel.Text = table.concat(list, ", ")
			self._summaryLabel.TextColor3 = Theme.Current.TextPrimary
		end
	else
		if self.Value and self.Value ~= "" then
			self._summaryLabel.Text = tostring(self.Value)
			self._summaryLabel.TextColor3 = Theme.Current.TextPrimary
		else
			self._summaryLabel.Text = self._placeholder
			self._summaryLabel.TextColor3 = Theme.Current.TextMuted
		end
	end
end

function Dropdown:_refreshRowVisuals()
	for _, row in ipairs(self._optionRows) do
		local isSelected = self._selectedSet[row.value] == true
		row.button.BackgroundTransparency = if isSelected then 0 else 1
		row.button.BackgroundColor3 = Theme.Current.Surface
		row.label.TextColor3 = if isSelected then Theme.Current.TextPrimary else Theme.Current.TextSecondary
		row.label.FontFace = if isSelected then Theme.Fonts.SemiBold else Theme.Fonts.Regular
		row.check.Container.Visible = isSelected
		row.check:SetColor(Theme.Current.Accent, false)
	end
end

function Dropdown:_updateListHeight(visibleCount: number)
	local clamped = math.min(visibleCount, 5)
	local h = if clamped == 0 then 28 else clamped * 32 + math.max(0, clamped - 1) * 3
	self._listScroll.Size = UDim2.new(1, 0, 0, h)
end

function Dropdown:_filterOptions(query: string)
	local q = string.lower(query or "")
	local count = 0
	for _, row in ipairs(self._optionRows) do
		local match = q == "" or string.find(string.lower(row.value), q, 1, true) ~= nil
		row.button.Visible = match
		if match then
			count += 1
		end
	end
	self:_updateListHeight(count)
end

function Dropdown:_rebuildOptions()
	for _, child in ipairs(self._listScroll:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	table.clear(self._optionRows)

	for idx, val in ipairs(self._values) do
		local rowBtn = Utility.Create("TextButton", {
			Name = "Option_" .. tostring(idx),
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			Text = "",
			LayoutOrder = idx,
			Parent = self._listScroll,
		})
		Utility.Corner(rowBtn, 6)
		Utility.Padding(rowBtn, 0, 10, 0, 10)

		local lbl = Utility.Create("TextLabel", {
			Name = "Text",
			Size = UDim2.new(1, -22, 1, 0),
			BackgroundTransparency = 1,
			Text = val,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			FontFace = Theme.Fonts.Regular,
			Parent = rowBtn,
		})

		local check = Icons.Create("check", 12, Theme.Current.Accent, rowBtn)
		check.Container.AnchorPoint = Vector2.new(1, 0.5)
		check.Container.Position = UDim2.new(1, 0, 0.5, 0)
		check.Container.Visible = false

		rowBtn.MouseEnter:Connect(function()
			if not self._selectedSet[val] then
				Utility.Tween(rowBtn, {
					BackgroundColor3 = Theme.Current.TabHoverBackground,
					BackgroundTransparency = 0,
				}, Utility.TweenFast)
			end
		end)
		rowBtn.MouseLeave:Connect(function()
			if not self._selectedSet[val] then
				Utility.Tween(rowBtn, { BackgroundTransparency = 1 }, Utility.TweenFast)
			end
		end)

		rowBtn.MouseButton1Click:Connect(function()
			if self.Multi then
				self._selectedSet[val] = not self._selectedSet[val]
				self:_syncValueField()
				self:_updateSummary()
				self:_refreshRowVisuals()
				self.Changed:Fire(self.Value)
				Utility.SafeCall(self._callback, self.Value)
			else
				table.clear(self._selectedSet)
				self._selectedSet[val] = true
				self:_syncValueField()
				self:_updateSummary()
				self:_refreshRowVisuals()
				self:SetOpen(false)
				self.Changed:Fire(self.Value)
				Utility.SafeCall(self._callback, self.Value)
			end
		end)

		table.insert(self._optionRows, {
			value = val,
			button = rowBtn,
			label = lbl,
			check = check,
		})
	end

	self:_refreshRowVisuals()
	self:_updateListHeight(#self._values)
end

function Dropdown:SetOpen(open: boolean)
	self._open = open
	self._drawer.Visible = open
	self._chevron:SetRotation(if open then 180 else 0, true)
	if not open and self._searchBox then
		self._searchBox.Text = ""
		self:_filterOptions("")
	end
end

function Dropdown:SetValues(newValues: { string })
	self._values = table.clone(newValues or {})
	self:_syncValueField()
	self:_rebuildOptions()
	self:_updateSummary()
end

function Dropdown:SetValue(value: any, silent: boolean?)
	table.clear(self._selectedSet)
	if self.Multi and type(value) == "table" then
		for _, v in ipairs(value) do
			self._selectedSet[tostring(v)] = true
		end
	elseif not self.Multi and value ~= nil then
		self._selectedSet[tostring(value)] = true
	end
	self:_syncValueField()
	self:_updateSummary()
	self:_refreshRowVisuals()
	if not silent then
		self.Changed:Fire(self.Value)
		Utility.SafeCall(self._callback, self.Value)
	end
end

function Dropdown:GetValue(): any
	return self.Value
end

return Dropdown
