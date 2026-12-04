--!strict
--[[
	luxyX - Components/Toggle.luau
	Card toggle row with optional (?) tooltip badge and smooth emerald pill switch.
]]

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type ToggleOptions = {
	Title: string,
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

	local card = Utility.Create("TextButton", {
		Name = "Toggle_" .. (opts.Title or "Toggle"),
		Size = UDim2.new(1, 0, 0, 44),
		Text = "",
		LayoutOrder = layoutOrder,
		ThemeBind = {
			BackgroundColor3 = "Surface",
		},
		Parent = parent,
	})
	Utility.Corner(card, 10)
	Utility.Stroke(card, "SurfaceBorder", 1)
	Utility.Padding(card, 0, 12, 0, 14)

	-- Left label + optional (?) tooltip badge
	local leftGroup = Utility.Create("Frame", {
		Name = "Left",
		Size = UDim2.new(1, -54, 1, 0),
		BackgroundTransparency = 1,
		Parent = card,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = leftGroup,
	})

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = opts.Title or "Toggle",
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

	-- Clamp title width dynamically so (?) badge never collides with the switch
	local titleConstraint = Utility.Create("UISizeConstraint", {
		MaxSize = Vector2.new(260, 44),
		Parent = titleLabel,
	})

	local hasTip = opts.Tooltip ~= nil and opts.Tooltip ~= ""
	local function updateTitleMax()
		local avail = leftGroup.AbsoluteSize.X - (if hasTip then 24 else 4)
		if avail > 40 then
			titleConstraint.MaxSize = Vector2.new(avail, 44)
		end
	end
	ctx.Maid:GiveTask(leftGroup:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTitleMax))
	task.defer(updateTitleMax)

	if hasTip then
		ctx.Tooltip:AttachHelpBadge(leftGroup, opts.Tooltip :: string, 2)
	end

	-- Right iOS/macOS style pill toggle track
	local track = Utility.Create("Frame", {
		Name = "SwitchTrack",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BackgroundColor3 = if initialState then Theme.Current.Accent else Theme.Current.ToggleOff,
		Parent = card,
	})
	Utility.Pill(track)

	local knob = Utility.Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, if initialState then 20 else 2, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		ThemeBind = {
			BackgroundColor3 = "ToggleKnob",
		},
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
		Utility.Tween(card, { BackgroundColor3 = Theme.Current.SurfaceHover }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(card.MouseLeave:Connect(function()
		Utility.Tween(card, { BackgroundColor3 = Theme.Current.Surface }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(card.MouseButton1Click:Connect(function()
		self:SetValue(not self.Value)
	end))

	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		track.BackgroundColor3 = if self.Value then palette.Accent else palette.ToggleOff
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
		Position = UDim2.new(0, if newVal then 20 else 2, 0.5, 0),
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
