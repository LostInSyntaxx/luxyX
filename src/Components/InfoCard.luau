--!strict
--[[
	luxyX - Components/InfoCard.luau
	v2.0 Recessed #0E0E0E info/status card inside #171717 sections with subtle left bar.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type InfoCardOptions = {
	Title: string,
	Content: string?,
	TitleColor: Color3?,
	ContentColor: Color3?,
	AccentColor: Color3?,
	MinHeight: number?,
}

local InfoCard = {}
InfoCard.__index = InfoCard

function InfoCard.new(parent: Instance, options: InfoCardOptions, ctx: any, layoutOrder: number)
	local opts = options or {}

	local card = Utility.Create("Frame", {
		Name = "InfoCard_" .. (opts.Title or "Info"),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = layoutOrder,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = parent,
	})
	Utility.Corner(card, 9)
	Utility.Stroke(card, "InsetBorder", 1)

	-- Optional left accent bar (shown only when an explicit AccentColor is provided)
	local accentBar = Utility.Create("Frame", {
		Name = "AccentBar",
		Position = UDim2.fromOffset(7, 10),
		Size = UDim2.new(0, 3, 1, -20),
		BackgroundColor3 = opts.AccentColor or Theme.Current.Accent,
		Visible = opts.AccentColor ~= nil,
		Parent = card,
	})
	Utility.Pill(accentBar)

	local body = Utility.Create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = card,
	})
	local bodyPad = Utility.Padding(body, 11, 13, 12, if opts.AccentColor then 18 else 13)

	if opts.MinHeight then
		Utility.Create("UISizeConstraint", {
			MinSize = Vector2.new(0, opts.MinHeight),
			Parent = card,
		})
	end

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
		Parent = body,
	})

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = opts.Title or "Status",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.SemiBold,
		LayoutOrder = 1,
		TextColor3 = opts.TitleColor or Theme.Current.TextPrimary,
		Parent = body,
	})

	local contentLabel = Utility.Create("TextLabel", {
		Name = "Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = opts.Content or "",
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.Regular,
		LayoutOrder = 2,
		TextColor3 = opts.ContentColor or Theme.Current.TextSecondary,
		Parent = body,
	})

	local self = setmetatable({
		_frame = card,
		_accentBar = accentBar,
		_bodyPad = bodyPad,
		_titleLabel = titleLabel,
		_contentLabel = contentLabel,
		_customTitleColor = opts.TitleColor,
		_customContentColor = opts.ContentColor,
		_customAccentColor = opts.AccentColor,
	}, InfoCard)

	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		if self._customTitleColor == nil then
			titleLabel.TextColor3 = palette.TextPrimary
		end
		if self._customContentColor == nil then
			contentLabel.TextColor3 = palette.TextSecondary
		end
	end))

	return self
end

function InfoCard:SetTitle(text: string)
	self._titleLabel.Text = text
end

function InfoCard:SetContent(text: string)
	self._contentLabel.Text = text
end

function InfoCard:SetTitleColor(color: Color3?)
	self._customTitleColor = color
	self._titleLabel.TextColor3 = color or Theme.Current.TextPrimary
end

function InfoCard:SetContentColor(color: Color3?)
	self._customContentColor = color
	self._contentLabel.TextColor3 = color or Theme.Current.TextSecondary
end

function InfoCard:SetAccentColor(color: Color3?)
	self._customAccentColor = color
	self._accentBar.Visible = color ~= nil
	self._bodyPad.PaddingLeft = UDim.new(0, if color ~= nil then 18 else 13)
	if color then
		self._accentBar.BackgroundColor3 = color
	end
end

return InfoCard
