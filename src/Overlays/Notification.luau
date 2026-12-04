--!strict
--[[
	luxyX - Overlays/Notification.luau
	Bottom-right stacked toast notification system with icons and animated progress bar.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)

export type NotifyOptions = {
	Title: string?,
	Content: string?,
	Duration: number?,
	Type: ("Info" | "Success" | "Warning" | "Danger")?,
	Icon: (string | number)?,
}

local Notification = {}
Notification.__index = Notification

local TYPE_COLORS = {
	Info = "Info",
	Success = "Success",
	Warning = "Warning",
	Danger = "Danger",
}

local TYPE_ICONS = {
	Info = "info",
	Success = "check",
	Warning = "alert",
	Danger = "x",
}

function Notification.new(screenGui: ScreenGui, maid: any)
	local container = Utility.Create("Frame", {
		Name = "NotificationContainer",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		Size = UDim2.new(0, 320, 1, -40),
		BackgroundTransparency = 1,
		ZIndex = 180,
		Parent = screenGui,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = container,
	})

	maid:GiveTask(container)

	return setmetatable({
		_container = container,
		_counter = 0,
	}, Notification)
end

function Notification:Push(options: NotifyOptions)
	self._counter += 1
	local kind = options.Type or "Info"
	local accentKey = TYPE_COLORS[kind] or "Info"
	local accentColor: Color3 = (Theme.Current :: any)[accentKey] or Theme.Current.Info
	local duration = options.Duration or 4
	local title = options.Title or "Notification"
	local content = options.Content or ""
	local iconName = options.Icon or TYPE_ICONS[kind] or "info"

	-- Outer wrapper enables smooth slide-in while UIListLayout handles stacking
	local wrapper = Utility.Create("Frame", {
		Name = "Toast_" .. tostring(self._counter),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = self._counter,
		Parent = self._container,
	})

	local card = Utility.Create("TextButton", {
		Name = "Card",
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 181,
		ThemeBind = {
			BackgroundColor3 = "TooltipBackground",
		},
		Parent = wrapper,
	})
	Utility.Corner(card, 10)
	local stroke = Utility.Stroke(card, "CardBorder", 1, 1)

	-- Subtle colored left indicator strip
	local accentBar = Utility.Create("Frame", {
		Name = "AccentBar",
		Size = UDim2.new(0, 3, 1, -16),
		Position = UDim2.fromOffset(6, 8),
		BackgroundColor3 = accentColor,
		BackgroundTransparency = 1,
		ZIndex = 182,
		Parent = card,
	})
	Utility.Pill(accentBar)

	local body = Utility.Create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 182,
		Parent = card,
	})
	Utility.Padding(body, 11, 12, 14, 18)
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = body,
	})

	local header = Utility.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 182,
		Parent = body,
	})

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 7),
		Parent = header,
	})

	local iconHandle = Icons.Create(iconName, 14, accentColor, header)
	iconHandle.Container.LayoutOrder = 1

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, -24, 0, 18),
		BackgroundTransparency = 1,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextTransparency = 1,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 2,
		ZIndex = 182,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = header,
	})

	local contentLabel: TextLabel? = nil
	if content ~= "" then
		contentLabel = Utility.Create("TextLabel", {
			Name = "Content",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = content,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = 1,
			FontFace = Theme.Fonts.Regular,
			LayoutOrder = 2,
			ZIndex = 182,
			ThemeBind = {
				TextColor3 = "TextSecondary",
			},
			Parent = body,
		})
	end

	-- Bottom progress bar
	local progressBg = Utility.Create("Frame", {
		Name = "ProgressBg",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundTransparency = 0.75,
		BackgroundColor3 = accentColor,
		ZIndex = 183,
		Parent = card,
	})

	local progressFill = Utility.Create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = accentColor,
		ZIndex = 184,
		Parent = progressBg,
	})

	-- Animate in
	Utility.Tween(card, {
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 0.04,
	}, Utility.TweenSmooth)
	Utility.Tween(stroke, { Transparency = 0 }, Utility.TweenSmooth)
	Utility.Tween(accentBar, { BackgroundTransparency = 0 }, Utility.TweenSmooth)
	Utility.Tween(titleLabel, { TextTransparency = 0 }, Utility.TweenSmooth)
	if contentLabel then
		Utility.Tween(contentLabel, { TextTransparency = 0 }, Utility.TweenSmooth)
	end

	local dismissed = false
	local function dismiss()
		if dismissed then
			return
		end
		dismissed = true
		Utility.Tween(card, {
			Position = UDim2.fromOffset(36, 0),
			BackgroundTransparency = 1,
		}, Utility.TweenFast)
		Utility.Tween(stroke, { Transparency = 1 }, Utility.TweenFast)
		Utility.Tween(accentBar, { BackgroundTransparency = 1 }, Utility.TweenFast)
		Utility.Tween(titleLabel, { TextTransparency = 1 }, Utility.TweenFast)
		if contentLabel then
			Utility.Tween(contentLabel, { TextTransparency = 1 }, Utility.TweenFast)
		end
		task.delay(0.18, function()
			if wrapper.Parent then
				wrapper:Destroy()
			end
		end)
	end

	card.MouseButton1Click:Connect(dismiss)

	if duration > 0 then
		Utility.Tween(
			progressFill,
			{ Size = UDim2.fromScale(0, 1) },
			TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
		)
		task.delay(duration, dismiss)
	end

	return {
		Dismiss = dismiss,
	}
end

return Notification
