--!strict
--[[
	luxyX - Components/Toggle.luau
	v2.0 Monochrome shadcn-style toggle row inside #171717 section cards.
	ON: Pure crisp #FFFFFF pill with #0A0A0A thumb; OFF: #262626 pill with #A3A3A3 thumb.
]]

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type ToggleOptions = {
	Title: string,
	Description: string?,
	Default: boolean?,
	Tooltip: string?,
	Flag: string?,
	Callback: ((value: boolean) -> ())?,
}

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(parent: Instance, options: ToggleOptions, ctx: any, layoutOrder: number)
	local opts = options or {}
	local initialState = opts.Default == true
	local hasDesc = opts.Description ~= nil and opts.Description ~= ""

	local card = Utility.Create("TextButton", {
		Name = "Toggle_" .. (opts.Title or "Toggle"),
		Size = UDim2.new(1, 0, 0, if hasDesc then 54 else 42),
		Text = "",
		LayoutOrder = layoutOrder,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = parent,
	})
	Utility.Corner(card, 9)
	local cardStroke = Utility.Stroke(card, "InsetBorder", 1, 0.45)
	Utility.Padding(card, 0, 10, 0, 11)

	-- Left Text Stack
	local leftWrap = Utility.Create("Frame", {
		Name = "LeftWrap",
		Size = UDim2.new(1, -50, 1, 0),
		BackgroundTransparency = 1,
		Parent = card,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = leftWrap,
	})

	local titleRow = Utility.Create("Frame", {
		Name = "TitleRow",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = leftWrap,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = titleRow,
	})

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = opts.Title or "Toggle",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = titleRow,
	})

	local titleConstraint = Utility.Create("UISizeConstraint", {
		MaxSize = Vector2.new(260, 18),
		Parent = titleLabel,
	})

	local hasTip = opts.Tooltip ~= nil and opts.Tooltip ~= ""
	local function updateTitleMax()
		local avail = titleRow.AbsoluteSize.X - (if hasTip then 22 else 2)
		if avail > 40 then
			titleConstraint.MaxSize = Vector2.new(avail, 18)
		end
	end
	ctx.Maid:GiveTask(titleRow:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTitleMax))
	task.defer(updateTitleMax)

	if hasTip then
		ctx.Tooltip:AttachHelpBadge(titleRow, opts.Tooltip :: string, 2)
	end

	if hasDesc then
		Utility.Create("TextLabel", {
			Name = "Description",
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Text = opts.Description :: string,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			FontFace = Theme.Fonts.Regular,
			LayoutOrder = 2,
			ThemeBind = {
				TextColor3 = "TextMuted",
			},
			Parent = leftWrap,
		})
	end

	-- Right crisp shadcn-style pill switch (42x22)
	local track = Utility.Create("Frame", {
		Name = "SwitchTrack",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = if initialState then Theme.Current.Accent else Theme.Current.ToggleOff,
		Parent = card,
	})
	Utility.Pill(track)

	local knob = Utility.Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, if initialState then 22 else 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = if initialState then Theme.Current.ToggleKnobOn else Theme.Current.ToggleKnobOff,
		Parent = track,
	})
	Utility.Pill(knob)

	local self = setmetatable({
		Type = "Toggle",
		Value = initialState,
		Changed = Signal.new(),
		_card = card,
		_titleLabel = titleLabel,
		_track = track,
		_knob = knob,
		_callback = opts.Callback,
	}, Toggle)

	ctx.Maid:GiveTask(card.MouseEnter:Connect(function()
		Utility.Tween(card, { BackgroundColor3 = Theme.Current.InsetHover }, Utility.TweenFast)
		Utility.Tween(cardStroke, { Color = Theme.Current.CardBorderHover, Transparency = 0 }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(card.MouseLeave:Connect(function()
		Utility.Tween(card, { BackgroundColor3 = Theme.Current.InsetBackground }, Utility.TweenFast)
		Utility.Tween(cardStroke, { Color = Theme.Current.InsetBorder, Transparency = 0.45 }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(card.MouseButton1Click:Connect(function()
		self:SetValue(not self.Value)
	end))

	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		track.BackgroundColor3 = if self.Value then palette.Accent else palette.ToggleOff
		knob.BackgroundColor3 = if self.Value then palette.ToggleKnobOn else palette.ToggleKnobOff
	end))

	ctx.Maid:GiveTask(self.Changed)
	ctx.RegisterFlag(opts.Flag, self)

	return self
end

function Toggle:SetValue(state: boolean, silent: boolean?)
	local newVal = state == true
	self.Value = newVal

	Utility.Tween(self._track, {
		BackgroundColor3 = if newVal then Theme.Current.Accent else Theme.Current.ToggleOff,
	}, Utility.TweenFast)

	Utility.Tween(self._knob, {
		Position = UDim2.new(0, if newVal then 22 else 3, 0.5, 0),
		BackgroundColor3 = if newVal then Theme.Current.ToggleKnobOn else Theme.Current.ToggleKnobOff,
	}, Utility.TweenSmooth)

	if not silent then
		self.Changed:Fire(newVal)
		Utility.SafeCall(self._callback, newVal)
	end
end

function Toggle:GetValue(): boolean
	return self.Value
end

function Toggle:Toggle()
	self:SetValue(not self.Value)
end

return Toggle
