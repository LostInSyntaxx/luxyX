--!strict
--[[
	luxyX - Components/Misc.luau
	Lightweight Label and Divider utility elements.
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

local Misc = {}

function Misc.Label(parent: Instance, options: { Text: string, Color: Color3?, Bold: boolean? } | string, ctx: any, layoutOrder: number)
	local text = if type(options) == "string" then options else (options.Text or "")
	local customColor = if type(options) == "table" then options.Color else nil
	local isBold = if type(options) == "table" and options.Bold then true else false

	local lbl = Utility.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = text,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = if isBold then Theme.Fonts.SemiBold else Theme.Fonts.Regular,
		TextColor3 = customColor or Theme.Current.TextSecondary,
		LayoutOrder = layoutOrder,
		Parent = parent,
	})

	local state = {
		_customColor = customColor,
	}

	ctx.Maid:GiveTask(Theme.Changed:Connect(function(palette)
		if state._customColor == nil then
			lbl.TextColor3 = palette.TextSecondary
		end
	end))

	return {
		Instance = lbl,
		SetText = function(_self, newText: string)
			lbl.Text = newText
		end,
		SetColor = function(_self, newColor: Color3?)
			state._customColor = newColor
			lbl.TextColor3 = newColor or Theme.Current.TextSecondary
		end,
	}
end

function Misc.Divider(parent: Instance, _ctx: any, layoutOrder: number)
	local wrap = Utility.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 9),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Parent = parent,
	})

	Utility.Create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		ThemeBind = {
			BackgroundColor3 = "Divider",
		},
		Parent = wrap,
	})

	return {
		Instance = wrap,
	}
end

return Misc
