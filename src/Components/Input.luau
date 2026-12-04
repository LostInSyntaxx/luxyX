--!strict
--[[
	luxyX - Components/Input.luau
	v2.0 Recessed #0E0E0E row with deep #0A0A0A input box and crisp #FFFFFF focus ring.
]]

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type InputOptions = {
	Title: string,
	Placeholder: string?,
	Default: string?,
	Numeric: boolean?,
	ClearTextOnFocus: boolean?,
	Tooltip: string?,
	Flag: string?,
	Callback: ((value: string, enterPressed: boolean) -> ())?,
}

local Input = {}
Input.__index = Input

function Input.new(parent: Instance, options: InputOptions, ctx: any, layoutOrder: number)
	local opts = options or {}

	local card = Utility.Create("Frame", {
		Name = "Input_" .. (opts.Title or "Input"),
		Size = UDim2.new(1, 0, 0, 46),
		LayoutOrder = layoutOrder,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = parent,
	})
	Utility.Corner(card, 9)
	Utility.Stroke(card, "InsetBorder", 1)
	Utility.Padding(card, 0, 8, 0, 13)

	-- Left label + optional (?) badge
	local leftGroup = Utility.Create("Frame", {
		Name = "Left",
		Size = UDim2.new(0.44, -6, 1, 0),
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
		Text = opts.Title or "Input",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Medium,
		LayoutOrder = 1,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = leftGroup,
	})

	local titleConstraint = Utility.Create("UISizeConstraint", {
		MaxSize = Vector2.new(140, 46),
		Parent = titleLabel,
	})

	local hasTip = opts.Tooltip ~= nil and opts.Tooltip ~= ""
	local function updateTitleMax()
		local avail = leftGroup.AbsoluteSize.X - (if hasTip then 24 else 4)
		if avail > 32 then
			titleConstraint.MaxSize = Vector2.new(avail, 46)
		end
	end
	ctx.Maid:GiveTask(leftGroup:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTitleMax))
	task.defer(updateTitleMax)

	if hasTip then
		ctx.Tooltip:AttachHelpBadge(leftGroup, opts.Tooltip :: string, 2)
	end

	-- Right inner #0A0A0A TextBox with crisp white focus ring
	local boxFrame = Utility.Create("Frame", {
		Name = "InputBox",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0.56, 0, 0, 30),
		ClipsDescendants = true,
		ThemeBind = {
			BackgroundColor3 = "InputBackground",
		},
		Parent = card,
	})
	Utility.Corner(boxFrame, 7)
	local boxStroke = Utility.Stroke(boxFrame, "InputBorder", 1)
	Utility.Padding(boxFrame, 0, 10, 0, 10)

	local textBox = Utility.Create("TextBox", {
		Name = "TextBox",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = opts.Default or "",
		PlaceholderText = opts.Placeholder or "Enter text...",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = opts.ClearTextOnFocus == true,
		FontFace = Theme.Fonts.Regular,
		ThemeBind = {
			TextColor3 = "TextPrimary",
			PlaceholderColor3 = "TextMuted",
		},
		Parent = boxFrame,
	})

	local self = setmetatable({
		Type = "Input",
		Value = opts.Default or "",
		Changed = Signal.new(),
		_card = card,
		_titleLabel = titleLabel,
		_textBox = textBox,
		_numeric = opts.Numeric == true,
		_callback = opts.Callback,
	}, Input)

	ctx.Maid:GiveTask(textBox.Focused:Connect(function()
		Utility.Tween(boxStroke, { Color = Theme.Current.InputFocusBorder }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(textBox.FocusLost:Connect(function(enterPressed: boolean)
		Utility.Tween(boxStroke, { Color = Theme.Current.InputBorder }, Utility.TweenFast)
		local val = textBox.Text
		if self._numeric then
			val = val:gsub("[^%d%.%-]", "")
			textBox.Text = val
		end
		self.Value = val
		self.Changed:Fire(val, enterPressed)
		Utility.SafeCall(self._callback, val, enterPressed)
	end))

	ctx.Maid:GiveTask(textBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.Value = textBox.Text
	end))

	ctx.Maid:GiveTask(self.Changed)
	ctx.RegisterFlag(opts.Flag, self)

	return self
end

function Input:SetValue(value: string, silent: boolean?)
	local str = tostring(value or "")
	self.Value = str
	self._textBox.Text = str
	if not silent then
		self.Changed:Fire(str, false)
		Utility.SafeCall(self._callback, str, false)
	end
end

function Input:GetValue(): string
	return self.Value
end

function Input:Clear()
	self:SetValue("", true)
end

return Input
