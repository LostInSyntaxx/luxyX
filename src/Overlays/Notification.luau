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

	local function updateContainerBounds()
		local cam = workspace.CurrentCamera
		local vp = if cam and cam.ViewportSize.X > 0 then cam.ViewportSize else Vector2.new(1280, 720)
		local margin = if vp.X < 540 or vp.Y < 480 then 12 else 20
		local width = math.min(320, math.max(220, math.round(vp.X - margin * 2)))
		container.Position = UDim2.new(1, -margin, 1, -margin)
		container.Size = UDim2.new(0, width, 1, -margin * 2)
	end
	updateContainerBounds()
	local cam = workspace.CurrentCamera
	if cam then
		maid:GiveTask(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateContainerBounds))
	end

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
			BackgroundColor3 = "Surface",
		},
		Parent = wrapper,
	})
	Utility.Corner(card, 12)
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
	Utility.Padding(body, 11, 12, 16, 18)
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

	-- Inset pill bottom progress bar (fits cleanly inside rounded card corners)
	local progressBg = Utility.Create("Frame", {
		Name = "ProgressBg",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -5),
		Size = UDim2.new(1, -24, 0, 3),
		BackgroundTransparency = 0.82,
		BackgroundColor3 = accentColor,
		ZIndex = 183,
		Parent = card,
	})
	Utility.Pill(progressBg)

	local progressFill = Utility.Create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = accentColor,
		ZIndex = 184,
		Parent = progressBg,
	})
	Utility.Pill(progressFill)

	local cardScale = Utility.Create("UIScale", {
		Name = "ToastScale",
		Scale = 0.94,
		Parent = card,
	})

	-- Animate in with crisp spring slide + scale
	Utility.Tween(card, {
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 0.04,
	}, Utility.TweenSpring)
	Utility.Tween(cardScale, { Scale = 1 }, Utility.TweenSpring)
	Utility.Tween(stroke, { Transparency = 0 }, Utility.TweenSmooth)
	Utility.Tween(accentBar, { BackgroundTransparency = 0 }, Utility.TweenSmooth)
	Utility.Tween(titleLabel, { TextTransparency = 0 }, Utility.TweenSmooth)
	if contentLabel then
		Utility.Tween(contentLabel, { TextTransparency = 0 }, Utility.TweenSmooth)
	end

	local dismissed = false
	card.MouseEnter:Connect(function()
		if not dismissed then
			Utility.Tween(stroke, { Color = Theme.Current.CardBorderHover }, Utility.TweenFast)
			Utility.Tween(card, { BackgroundColor3 = Theme.Current.SurfaceHover }, Utility.TweenFast)
		end
	end)
	card.MouseLeave:Connect(function()
		if not dismissed then
			Utility.Tween(stroke, { Color = Theme.Current.CardBorder }, Utility.TweenFast)
			Utility.Tween(card, { BackgroundColor3 = Theme.Current.Surface }, Utility.TweenFast)
		end
	end)

	local function dismiss()
		if dismissed then
			return
		end
		dismissed = true
		Utility.Tween(card, {
			Position = UDim2.fromOffset(36, 0),
			BackgroundTransparency = 1,
		}, Utility.TweenExit)
		Utility.Tween(cardScale, { Scale = 0.94 }, Utility.TweenExit)
		Utility.Tween(stroke, { Transparency = 1 }, Utility.TweenExit)
		Utility.Tween(accentBar, { BackgroundTransparency = 1 }, Utility.TweenExit)
		Utility.Tween(progressBg, { BackgroundTransparency = 1 }, Utility.TweenExit)
		Utility.Tween(progressFill, { BackgroundTransparency = 1 }, Utility.TweenExit)
		Utility.Tween(titleLabel, { TextTransparency = 1 }, Utility.TweenExit)
		if contentLabel then
			Utility.Tween(contentLabel, { TextTransparency = 1 }, Utility.TweenExit)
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
