--!strict
--[[
	luxyX - Components/Keybind.luau
	Card keybind selector with listening state, Escape/Backspace clear, and trigger callback.
]]

local UserInputService = game:GetService("UserInputService")

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type KeybindOptions = {
	Title: string,
	Default: Enum.KeyCode?,
	Tooltip: string?,
	Flag: string?,
	Callback: ((key: Enum.KeyCode?) -> ())?,
	OnPress: ((key: Enum.KeyCode) -> ())?,
}

local Keybind = {}
Keybind.__index = Keybind

local function formatKey(key: Enum.KeyCode?): string
	if not key or key == Enum.KeyCode.Unknown then
		return "None"
	end
	return key.Name
end

function Keybind.new(parent: Instance, options: KeybindOptions, ctx: any, layoutOrder: number)
	local opts = options or {}

	local card = Utility.Create("Frame", {
		Name = "Keybind_" .. (opts.Title or "Keybind"),
		Size = UDim2.new(1, 0, 0, 44),
		LayoutOrder = layoutOrder,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = parent,
	})
	Utility.Corner(card, 9)
	Utility.Stroke(card, "InsetBorder", 1)
	Utility.Padding(card, 0, 12, 0, 13)

	local leftGroup = Utility.Create("Frame", {
		Name = "Left",
		Size = UDim2.new(1, -110, 1, 0),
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

	Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = opts.Title or "Keybind",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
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

	local keyBtn = Utility.Create("TextButton", {
		Name = "KeyButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 0, 0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = formatKey(opts.Default),
		TextSize = 11,
		FontFace = Theme.Fonts.Mono,
		ThemeBind = {
			BackgroundColor3 = "InputBackground",
			TextColor3 = "TextPrimary",
		},
		Parent = card,
	})
	Utility.Corner(keyBtn, 6)
	local keyStroke = Utility.Stroke(keyBtn, "InputBorder", 1)
	Utility.Padding(keyBtn, 0, 10, 0, 10)
	Utility.Create("UISizeConstraint", {
		MinSize = Vector2.new(52, 26),
		Parent = keyBtn,
	})

	local self = setmetatable({
		Type = "Keybind",
		Value = opts.Default,
		Changed = Signal.new(),
		Pressed = Signal.new(),
		_keyBtn = keyBtn,
		_keyStroke = keyStroke,
		_listening = false,
		_callback = opts.Callback,
		_onPress = opts.OnPress,
	}, Keybind)

	ctx.Maid:GiveTask(keyBtn.MouseButton1Click:Connect(function()
		self._listening = true
		keyBtn.Text = "..."
		Utility.Tween(keyStroke, { Color = Theme.Current.Accent }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if self._listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				self._listening = false
				Utility.Tween(keyStroke, { Color = Theme.Current.InputBorder }, Utility.TweenFast)
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					self:SetValue(nil)
				else
					self:SetValue(input.KeyCode)
				end
			end
			return
		end

		if not gameProcessed and self.Value and input.KeyCode == self.Value then
			self.Pressed:Fire(self.Value)
			Utility.SafeCall(self._onPress, self.Value)
		end
	end))

	ctx.Maid:GiveTask(self.Changed)
	ctx.Maid:GiveTask(self.Pressed)
	ctx.RegisterFlag(opts.Flag, self)

	return self
end

function Keybind:SetValue(key: (Enum.KeyCode | string)?, silent: boolean?)
	local resolved: Enum.KeyCode? = nil
	if typeof(key) == "EnumItem" then
		resolved = key :: Enum.KeyCode
	elseif type(key) == "string" and key ~= "" and key ~= "None" then
		local ok, item = pcall(function()
			return (Enum.KeyCode :: any)[key]
		end)
		if ok and item then
			resolved = item
		end
	end

	self.Value = resolved
	self._keyBtn.Text = formatKey(resolved)

	if not silent then
		self.Changed:Fire(resolved)
		Utility.SafeCall(self._callback, resolved)
	end
end

function Keybind:GetValue(): Enum.KeyCode?
	return self.Value
end

return Keybind
