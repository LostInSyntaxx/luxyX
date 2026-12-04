--!strict
--[[
	luxyX - Components/Button.luau
	v2.0 High-contrast pure white (#FFFFFF) primary action button with #0A0A0A text,
	plus Secondary, Danger, and Ghost variants, optional leading icon, and caption.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)

export type ButtonOptions = {
	Title: string,
	Caption: string?,
	Description: string?,
	Icon: (string | number)?,
	Variant: ("Primary" | "Default" | "Secondary" | "Danger" | "Ghost")?,
	Disabled: boolean?,
	Tooltip: string?,
	Callback: (() -> ())?,
}

local Button = {}
Button.__index = Button

function Button.new(parent: Instance, options: ButtonOptions, ctx: any, layoutOrder: number)
	local opts = options or {}
	local rawVariant = opts.Variant or "Primary"
	local variant = if rawVariant == "Default" then "Primary" else rawVariant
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

	local function resolveColors(palette: Theme.ThemePalette)
		if variant == "Secondary" then
			return {
				bg = palette.InsetBackground,
				hover = palette.SurfaceHover,
				press = palette.WindowBackground,
				border = palette.CardBorder,
				hoverBorder = palette.CardBorderHover,
				text = palette.TextPrimary,
				bgTrans = 0,
				strokeTrans = 0,
			}
		elseif variant == "Danger" then
			return {
				bg = palette.Danger,
				hover = palette.Danger:Lerp(Color3.new(1, 1, 1), 0.1),
				press = palette.Danger:Lerp(Color3.new(0, 0, 0), 0.16),
				border = palette.Danger,
				hoverBorder = palette.Danger:Lerp(Color3.new(1, 1, 1), 0.15),
				text = Color3.new(1, 1, 1),
				bgTrans = 0,
				strokeTrans = 0,
			}
		elseif variant == "Ghost" then
			return {
				bg = palette.SurfaceHover,
				hover = palette.SurfaceHover,
				press = palette.InsetBackground,
				border = palette.SurfaceBorder,
				hoverBorder = palette.CardBorder,
				text = palette.TextSecondary,
				bgTrans = 1,
				strokeTrans = 1,
			}
		end
		-- Primary (Default): Pure crisp white #FFFFFF background + #0A0A0A bold text
		return {
			bg = palette.ButtonBackground,
			hover = palette.ButtonHover,
			press = palette.ButtonActive,
			border = palette.ButtonBorder,
			hoverBorder = palette.ButtonHover,
			text = palette.ButtonText,
			bgTrans = 0,
			strokeTrans = 0,
		}
	end

	local colors = resolveColors(Theme.Current)

	local btn = Utility.Create("TextButton", {
		Name = "Button",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = colors.bg,
		BackgroundTransparency = colors.bgTrans,
		Text = "",
		LayoutOrder = 1,
		Parent = wrapper,
	})
	Utility.Corner(btn, 9)
	local stroke = Utility.Stroke(btn, colors.border, 1, colors.strokeTrans)

	local inner = Utility.Create("Frame", {
		Name = "Inner",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = btn,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
		Parent = inner,
	})

	local iconHandle: Icons.IconHandle? = nil
	if opts.Icon then
		iconHandle = Icons.Create(opts.Icon, 14, colors.text, inner)
		iconHandle.Container.LayoutOrder = 1
	end

	local label = Utility.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = opts.Title or "Button",
		TextSize = 13,
		FontFace = if variant == "Primary" then Theme.Fonts.Bold else Theme.Fonts.SemiBold,
		TextColor3 = colors.text,
		LayoutOrder = 2,
		Parent = inner,
	})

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
				TextColor3 = "TextMuted",
			},
			Parent = wrapper,
		})
	end

	local self = setmetatable({
		_wrapper = wrapper,
		_btn = btn,
		_label = label,
		_stroke = stroke,
		_icon = iconHandle,
		_caption = captionLabel,
		_variant = variant,
		_disabled = opts.Disabled == true,
		_callback = opts.Callback,
	}, Button)

	if self._disabled then
		btn.BackgroundTransparency = math.max(colors.bgTrans, 0.55)
		label.TextTransparency = 0.5
	end

	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		local c = resolveColors(palette)
		btn.BackgroundColor3 = c.bg
		stroke.Color = c.border
		label.TextColor3 = c.text
		if iconHandle then
			iconHandle:SetColor(c.text, false)
		end
	end))

	ctx.Maid:GiveTask(btn.MouseEnter:Connect(function()
		if self._disabled then
			return
		end
		local c = resolveColors(Theme.Current)
		Utility.Tween(btn, {
			BackgroundColor3 = c.hover,
			BackgroundTransparency = 0,
		}, Utility.TweenFast)
		Utility.Tween(stroke, {
			Color = c.hoverBorder,
			Transparency = if variant == "Ghost" then 0.5 else 0,
		}, Utility.TweenFast)
		if variant == "Ghost" then
			Utility.Tween(label, { TextColor3 = Theme.Current.TextPrimary }, Utility.TweenFast)
			if iconHandle then
				iconHandle:SetColor(Theme.Current.TextPrimary, true)
			end
		end
	end))

	ctx.Maid:GiveTask(btn.MouseLeave:Connect(function()
		if self._disabled then
			return
		end
		local c = resolveColors(Theme.Current)
		Utility.Tween(btn, {
			BackgroundColor3 = c.bg,
			BackgroundTransparency = c.bgTrans,
		}, Utility.TweenFast)
		Utility.Tween(stroke, {
			Color = c.border,
			Transparency = c.strokeTrans,
		}, Utility.TweenFast)
		if variant == "Ghost" then
			Utility.Tween(label, { TextColor3 = c.text }, Utility.TweenFast)
			if iconHandle then
				iconHandle:SetColor(c.text, true)
			end
		end
	end))

	ctx.Maid:GiveTask(btn.MouseButton1Down:Connect(function()
		if self._disabled then
			return
		end
		local c = resolveColors(Theme.Current)
		Utility.Tween(btn, { BackgroundColor3 = c.press }, Utility.TweenFast)
	end))

	ctx.Maid:GiveTask(btn.MouseButton1Up:Connect(function()
		if self._disabled then
			return
		end
		local c = resolveColors(Theme.Current)
		Utility.Tween(btn, { BackgroundColor3 = c.hover }, Utility.TweenFast)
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
	self._label.Text = text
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
				TextColor3 = "TextMuted",
			},
			Parent = self._wrapper,
		})
	end
end

function Button:SetDisabled(disabled: boolean)
	self._disabled = disabled
	Utility.Tween(self._btn, {
		BackgroundTransparency = if disabled then 0.55 else (if self._variant == "Ghost" then 1 else 0),
	}, Utility.TweenFast)
	Utility.Tween(self._label, {
		TextTransparency = if disabled then 0.5 else 0,
	}, Utility.TweenFast)
end

return Button
