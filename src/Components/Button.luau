--!strict
--[[
	luxyX - Components/Button.luau
	Full-width crisp outlined action button with optional helper caption below.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type ButtonOptions = {
	Title: string,
	Caption: string?,
	Description: string?,
	Variant: ("Default" | "Accent" | "Danger")?,
	Disabled: boolean?,
	Tooltip: string?,
	Callback: (() -> ())?,
}

local Button = {}
Button.__index = Button

function Button.new(parent: Instance, options: ButtonOptions, ctx: any, layoutOrder: number)
	local opts = options or {}
	local variant = opts.Variant or "Default"
	local captionText = opts.Caption or opts.Description

	local wrapper = Utility.Create("Frame", {
		Name = "ButtonWrap_" .. (opts.Title or "Button"),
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
		Parent = wrapper,
	})

	local bgKey = if variant == "Accent"
		then "Accent"
		elseif variant == "Danger" then "Danger"
		else "Surface"
	local borderKey = if variant == "Accent"
		then "Accent"
		elseif variant == "Danger" then "Danger"
		else "CardBorder"

	local btn = Utility.Create("TextButton", {
		Name = "Button",
		Size = UDim2.new(1, 0, 0, 38),
		Text = opts.Title or "Button",
		TextSize = 13,
		FontFace = Theme.Fonts.SemiBold,
		LayoutOrder = 1,
		ThemeBind = {
			BackgroundColor3 = bgKey,
			TextColor3 = if variant == "Accent" then "BadgeText" else "TextPrimary",
		},
		Parent = wrapper,
	})
	Utility.Corner(btn, 8)
	local stroke = Utility.Stroke(btn, borderKey, 1)

	local captionLabel: TextLabel? = nil
	if captionText and captionText ~= "" then
		captionLabel = Utility.Create("TextLabel", {
			Name = "Caption",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = captionText,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = Theme.Fonts.Regular,
			LayoutOrder = 2,
			ThemeBind = {
				TextColor3 = "TextSecondary",
			},
			Parent = wrapper,
		})
	end

	local self = setmetatable({
		_wrapper = wrapper,
		_btn = btn,
		_stroke = stroke,
		_caption = captionLabel,
		_variant = variant,
		_disabled = opts.Disabled == true,
		_callback = opts.Callback,
	}, Button)

	local function getBaseBg(): Color3
		if self._variant == "Accent" then
			return Theme.Current.Accent
		elseif self._variant == "Danger" then
			return Theme.Current.Danger
		end
		return Theme.Current.Surface
	end

	local function getHoverBg(): Color3
		if self._variant == "Accent" then
			return Theme.Current.AccentHover
		elseif self._variant == "Danger" then
			return Theme.Current.Danger:Lerp(Color3.new(1, 1, 1), 0.1)
		end
		return Theme.Current.CardHover
	end

	local function getBaseBorder(): Color3
		if self._variant == "Accent" then
			return Theme.Current.Accent
		elseif self._variant == "Danger" then
			return Theme.Current.Danger
		end
		return Theme.Current.CardBorder
	end

	local function getHoverBorder(): Color3
		if self._variant == "Default" then
			return Theme.Current.CardBorderHover
		end
		return getHoverBg()
	end

	if self._disabled then
		btn.BackgroundTransparency = 0.45
		btn.TextTransparency = 0.45
	end

	ctx.Maid:GiveTask(btn.MouseEnter:Connect(function()
		if self._disabled then
			return
		end
		Utility.Tween(btn, { BackgroundColor3 = getHoverBg() }, Utility.TweenFast)
		Utility.Tween(stroke, { Color = getHoverBorder() }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(btn.MouseLeave:Connect(function()
		if self._disabled then
			return
		end
		Utility.Tween(btn, { BackgroundColor3 = getBaseBg() }, Utility.TweenFast)
		Utility.Tween(stroke, { Color = getBaseBorder() }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(btn.MouseButton1Down:Connect(function()
		if self._disabled then
			return
		end
		Utility.Tween(btn, { BackgroundColor3 = getBaseBg():Lerp(Color3.new(0, 0, 0), 0.15) }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(btn.MouseButton1Up:Connect(function()
		if self._disabled then
			return
		end
		Utility.Tween(btn, { BackgroundColor3 = getHoverBg() }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(btn.MouseButton1Click:Connect(function()
		if self._disabled then
			return
		end
		Utility.SafeCall(self._callback)
	end))

	if opts.Tooltip and opts.Tooltip ~= "" then
		ctx.Tooltip:Attach(btn, opts.Tooltip)
	end

	return self
end

function Button:SetText(text: string)
	self._btn.Text = text
end

function Button:SetCaption(text: string)
	if self._caption then
		self._caption.Text = text
		self._caption.Visible = text ~= ""
	elseif text ~= "" then
		self._caption = Utility.Create("TextLabel", {
			Name = "Caption",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = text,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = Theme.Fonts.Regular,
			LayoutOrder = 2,
			ThemeBind = {
				TextColor3 = "TextSecondary",
			},
			Parent = self._wrapper,
		})
	end
end

function Button:SetDisabled(disabled: boolean)
	self._disabled = disabled
	Utility.Tween(self._btn, {
		BackgroundTransparency = if disabled then 0.45 else 0,
		TextTransparency = if disabled then 0.45 else 0,
	}, Utility.TweenFast)
end

return Button
