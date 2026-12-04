--!strict
--[[
	luxyX - Components/InfoCard.luau
	Status banner / info card with crisp Title + muted wrapped Content text.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type InfoCardOptions = {
	Title: string,
	Content: string?,
	TitleColor: Color3?,
	ContentColor: Color3?,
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
			BackgroundColor3 = "Surface",
		},
		Parent = parent,
	})
	Utility.Corner(card, 10)
	Utility.Stroke(card, "SurfaceBorder", 1)
	Utility.Padding(card, 13, 14, 15, 14)

	if opts.MinHeight then
		Utility.Create("UISizeConstraint", {
			MinSize = Vector2.new(0, opts.MinHeight),
			Parent = card,
		})
	end

	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = card,
	})

	local titleLabel = Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = opts.Title or "Status",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.SemiBold,
		LayoutOrder = 1,
		TextColor3 = opts.TitleColor or Theme.Current.TextPrimary,
		Parent = card,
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
		Parent = card,
	})

	local self = setmetatable({
		_frame = card,
		_titleLabel = titleLabel,
		_contentLabel = contentLabel,
		_customTitleColor = opts.TitleColor,
		_customContentColor = opts.ContentColor,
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

return InfoCard
