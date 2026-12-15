--!strict
--[[
	luxyX - Components/Slider.luau
	Card slider with editable value pill, optional (?) tooltip, and mouse/touch dragging.
]]

local UserInputService = game:GetService("UserInputService")

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type SliderOptions = {
	Title: string,
	Min: number?,
	Max: number?,
	Default: number?,
	Rounding: number?,
	Suffix: string?,
	Tooltip: string?,
	Flag: string?,
	Callback: ((value: number) -> ())?,
}

local Slider = {}
Slider.__index = Slider

function Slider.new(parent: Instance, options: SliderOptions, ctx: any, layoutOrder: number)
	local opts = options or {}
	local minVal = opts.Min or 0
	local maxVal = opts.Max or 100
	if maxVal <= minVal then
		maxVal = minVal + 1
	end
	local rounding = opts.Rounding or 0
	local suffix = opts.Suffix or ""
	local startVal = math.clamp(Utility.Round(opts.Default or minVal, rounding), minVal, maxVal)

	local card = Utility.Create("Frame", {
		Name = "Slider_" .. (opts.Title or "Slider"),
		Size = UDim2.new(1, 0, 0, 60),
		LayoutOrder = layoutOrder,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = parent,
	})
	Utility.Corner(card, 9)
	local cardStroke = Utility.Stroke(card, "InsetBorder", 1, 0.45)
	Utility.Padding(card, 10, 12, 10, 12)

	ctx.Maid:GiveTask(card.MouseEnter:Connect(function()
		Utility.Tween(card, { BackgroundColor3 = Theme.Current.InsetHover }, Utility.TweenFast)
		Utility.Tween(cardStroke, { Color = Theme.Current.CardBorderHover, Transparency = 0 }, Utility.TweenFast)
	end))
	ctx.Maid:GiveTask(card.MouseLeave:Connect(function()
		Utility.Tween(card, { BackgroundColor3 = Theme.Current.InsetBackground }, Utility.TweenFast)
		Utility.Tween(cardStroke, { Color = Theme.Current.InsetBorder, Transparency = 0.45 }, Utility.TweenFast)
	end))

	-- Top Header Row
	local headerRow = Utility.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Parent = card,
	})

	local leftGroup = Utility.Create("Frame", {
		Name = "Left",
		Size = UDim2.new(1, -80, 1, 0),
		BackgroundTransparency = 1,
		Parent = headerRow,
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
		Text = opts.Title or "Slider",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = leftGroup,
	})

	if opts.Tooltip and opts.Tooltip ~= "" then
		ctx.Tooltip:AttachHelpBadge(leftGroup, opts.Tooltip, 2)
	end

	-- Right editable value pill
	local valueBox = Utility.Create("TextBox", {
		Name = "ValueBox",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(64, 20),
		Text = tostring(startVal) .. suffix,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		ClearTextOnFocus = false,
		FontFace = Theme.Fonts.Mono,
		ThemeBind = {
			BackgroundColor3 = "InputBackground",
			TextColor3 = "TextPrimary",
		},
		Parent = headerRow,
	})
	Utility.Corner(valueBox, 5)
	local valStroke = Utility.Stroke(valueBox, "InputBorder", 1)

	-- Track hit target
	local trackHit = Utility.Create("TextButton", {
		Name = "TrackHit",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = "",
		Parent = card,
	})

	local trackBg = Utility.Create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 5),
		ThemeBind = {
			BackgroundColor3 = "ToggleOff",
		},
		Parent = trackHit,
	})
	Utility.Pill(trackBg)

	local initAlpha = (startVal - minVal) / (maxVal - minVal)

	local fill = Utility.Create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(initAlpha, 1),
		ThemeBind = {
			BackgroundColor3 = "Accent",
		},
		Parent = trackBg,
	})
	Utility.Pill(fill)

	local knob = Utility.Create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(initAlpha, 0.5),
		Size = UDim2.fromOffset(14, 14),
		ThemeBind = {
			BackgroundColor3 = "ToggleKnob",
		},
		Parent = trackBg,
	})
	Utility.Pill(knob)
	Utility.Stroke(knob, "WindowBackground", 2)

	local self = setmetatable({
		Type = "Slider",
		Value = startVal,
		Min = minVal,
		Max = maxVal,
		Changed = Signal.new(),
		_rounding = rounding,
		_suffix = suffix,
		_valueBox = valueBox,
		_fill = fill,
		_knob = knob,
		_trackBg = trackBg,
		_callback = opts.Callback,
	}, Slider)

	local dragging = false

	local function updateFromX(inputX: number)
		local trackPos = trackBg.AbsolutePosition.X
		local trackWidth = math.max(1, trackBg.AbsoluteSize.X)
		local alpha = math.clamp((inputX - trackPos) / trackWidth, 0, 1)
		local rawVal = self.Min + (self.Max - self.Min) * alpha
		local rounded = math.clamp(Utility.Round(rawVal, self._rounding), self.Min, self.Max)
		if rounded ~= self.Value then
			self:SetValue(rounded)
		end
	end

	ctx.Maid:GiveTask(trackHit.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			Utility.Tween(knob, { Size = UDim2.fromOffset(17, 17) }, Utility.TweenSpring)
			updateFromX(input.Position.X)
		end
	end))

	ctx.Maid:GiveTask(UserInputService.InputChanged:Connect(function(input: InputObject)
		if not dragging then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			updateFromX(input.Position.X)
		end
	end))

	ctx.Maid:GiveTask(UserInputService.InputEnded:Connect(function(input: InputObject)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			dragging = false
			Utility.Tween(knob, { Size = UDim2.fromOffset(14, 14) }, Utility.TweenFast)
		end
	end))

	ctx.Maid:GiveTask(valueBox.Focused:Connect(function()
		Utility.Tween(valStroke, { Color = Theme.Current.InputFocusBorder }, Utility.TweenFast)
		valueBox.Text = tostring(self.Value)
	end))

	ctx.Maid:GiveTask(valueBox.FocusLost:Connect(function()
		Utility.Tween(valStroke, { Color = Theme.Current.InputBorder }, Utility.TweenFast)
		local parsed = tonumber(valueBox.Text)
		if parsed then
			self:SetValue(parsed)
		else
			valueBox.Text = tostring(self.Value) .. self._suffix
		end
	end))

	ctx.Maid:GiveTask(self.Changed)
	ctx.RegisterFlag(opts.Flag, self)

	return self
end

function Slider:SetValue(val: number, silent: boolean?)
	local clamped = math.clamp(Utility.Round(val, self._rounding), self.Min, self.Max)
	self.Value = clamped
	local alpha = (clamped - self.Min) / math.max(1e-6, self.Max - self.Min)

	self._valueBox.Text = tostring(clamped) .. self._suffix
	Utility.Tween(self._fill, { Size = UDim2.fromScale(alpha, 1) }, Utility.TweenFast)
	Utility.Tween(self._knob, { Position = UDim2.fromScale(alpha, 0.5) }, Utility.TweenFast)

	if not silent then
		self.Changed:Fire(clamped)
		Utility.SafeCall(self._callback, clamped)
	end
end

function Slider:GetValue(): number
	return self.Value
end

return Slider
