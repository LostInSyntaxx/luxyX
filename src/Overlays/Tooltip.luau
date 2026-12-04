--!strict
--[[
	luxyX - Overlays/Tooltip.luau
	Viewport-clamped floating tooltip overlay and (?) help badge builder.
]]

local TextService = game:GetService("TextService")

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

local Tooltip = {}
Tooltip.__index = Tooltip

export type TooltipManager = typeof(setmetatable(
	{} :: {
		_layer: Frame,
		_box: Frame,
		_label: TextLabel,
		_stroke: UIStroke,
		_activeOwner: GuiObject?,
		_maid: any,
	},
	Tooltip
))

function Tooltip.new(screenGui: ScreenGui, maid: any): TooltipManager
	local layer = Utility.Create("Frame", {
		Name = "TooltipLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = screenGui,
	})

	local box = Utility.Create("Frame", {
		Name = "TooltipBox",
		AutomaticSize = Enum.AutomaticSize.None,
		Size = UDim2.fromOffset(180, 32),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 201,
		ThemeBind = {
			BackgroundColor3 = "TooltipBackground",
		},
		Parent = layer,
	})
	Utility.Corner(box, 8)
	local stroke = Utility.Stroke(box, "TooltipBorder", 1, 1)
	Utility.Padding(box, 8, 10, 8, 10)

	local label = Utility.Create("TextLabel", {
		Name = "Text",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTransparency = 1,
		FontFace = Theme.Fonts.Regular,
		ZIndex = 202,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = box,
	})

	local self = setmetatable({
		_layer = layer,
		_box = box,
		_label = label,
		_stroke = stroke,
		_activeOwner = nil :: GuiObject?,
		_maid = maid,
	}, Tooltip)

	maid:GiveTask(layer)
	return self
end

function Tooltip:Show(owner: GuiObject, text: string)
	if not text or text == "" then
		return
	end
	self._activeOwner = owner
	self._label.Text = text

	local maxWidth = 240
	local bounds = TextService:GetTextSize(text, 12, Enum.Font.Gotham, Vector2.new(maxWidth, 600))
	local width = math.clamp(math.ceil(bounds.X) + 24, 96, maxWidth + 24)
	local height = math.max(30, math.ceil(bounds.Y) + 18)

	self._box.Size = UDim2.fromOffset(width, height)

	local absPos = owner.AbsolutePosition
	local absSize = owner.AbsoluteSize
	local camera = workspace.CurrentCamera
	local viewport = if camera then camera.ViewportSize else Vector2.new(1280, 720)

	local x = math.round(absPos.X + absSize.X * 0.5 - width * 0.5)
	local y = math.round(absPos.Y - height - 8)

	-- Flip below if too close to top of viewport
	if y < 12 then
		y = math.round(absPos.Y + absSize.Y + 8)
	end

	-- Clamp horizontally inside viewport
	x = math.clamp(x, 12, math.max(12, viewport.X - width - 12))
	y = math.clamp(y, 12, math.max(12, viewport.Y - height - 12))

	self._box.Position = UDim2.fromOffset(x, y + 4)
	self._box.Visible = true

	Utility.Tween(self._box, {
		BackgroundTransparency = 0.04,
		Position = UDim2.fromOffset(x, y),
	}, Utility.TweenFast)
	Utility.Tween(self._stroke, { Transparency = 0 }, Utility.TweenFast)
	Utility.Tween(self._label, { TextTransparency = 0 }, Utility.TweenFast)
end

function Tooltip:Hide(owner: GuiObject?)
	if owner and self._activeOwner ~= owner then
		return
	end
	self._activeOwner = nil
	Utility.Tween(self._box, { BackgroundTransparency = 1 }, Utility.TweenFast)
	Utility.Tween(self._stroke, { Transparency = 1 }, Utility.TweenFast)
	local t = Utility.Tween(self._label, { TextTransparency = 1 }, Utility.TweenFast)
	t.Completed:Connect(function()
		if self._activeOwner == nil then
			self._box.Visible = false
		end
	end)
end

function Tooltip:Attach(target: GuiObject, text: string)
	if not text or text == "" then
		return
	end
	self._maid:GiveTask(target.MouseEnter:Connect(function()
		self:Show(target, text)
	end))
	self._maid:GiveTask(target.MouseLeave:Connect(function()
		self:Hide(target)
	end))
end

-- Builds the compact circular (?) tooltip icon seen beside option labels
function Tooltip:AttachHelpBadge(parent: Instance, text: string, layoutOrder: number?): TextButton
	local badge = Utility.Create("TextButton", {
		Name = "HelpBadge",
		Size = UDim2.fromOffset(15, 15),
		BackgroundTransparency = 1,
		Text = "?",
		TextSize = 10,
		FontFace = Theme.Fonts.SemiBold,
		LayoutOrder = layoutOrder or 2,
		ThemeBind = {
			TextColor3 = "TextMuted",
		},
		Parent = parent,
	})
	Utility.Pill(badge)
	local stroke = Utility.Stroke(badge, "TextMuted", 1, 0.35)

	self._maid:GiveTask(badge.MouseEnter:Connect(function()
		Utility.Tween(badge, { TextColor3 = Theme.Current.TextPrimary }, Utility.TweenFast)
		Utility.Tween(stroke, { Color = Theme.Current.TextSecondary, Transparency = 0 }, Utility.TweenFast)
		self:Show(badge, text)
	end))

	self._maid:GiveTask(badge.MouseLeave:Connect(function()
		Utility.Tween(badge, { TextColor3 = Theme.Current.TextMuted }, Utility.TweenFast)
		Utility.Tween(stroke, { Color = Theme.Current.TextMuted, Transparency = 0.35 }, Utility.TweenFast)
		self:Hide(badge)
	end))

	return badge
end

return Tooltip
