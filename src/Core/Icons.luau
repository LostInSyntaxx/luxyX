--!strict
--[[
	luxyX - Core/Icons.luau
	Crisp zero-dependency geometric vector icons + custom rbxassetid support.
	Guarantees icons never fail to load in Roblox Studio or offline environments,
	while allowing full custom asset overrides via Icons.Register().
]]

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type IconHandle = {
	Container: Frame,
	SetColor: (self: IconHandle, color: Color3, animated: boolean?) -> (),
	SetRotation: (self: IconHandle, angle: number, animated: boolean?) -> (),
}

local Icons = {}

-- Custom asset registry: name -> "rbxassetid://..."
local customRegistry: { [string]: string } = {}

function Icons.Register(name: string, assetId: string | number)
	local normalized = if type(assetId) == "number" then "rbxassetid://" .. tostring(assetId) else assetId
	customRegistry[string.lower(name)] = normalized
end

function Icons.RegisterBatch(map: { [string]: string | number })
	for name, assetId in pairs(map) do
		Icons.Register(name, assetId)
	end
end

-- Helper builders for procedural vector strokes & fills
local function addLine(
	parent: Instance,
	xScale: number,
	yScale: number,
	lenScale: number,
	thickness: number,
	rot: number,
	color: Color3,
	tintList: { { inst: Instance, prop: string } }
)
	local bar = Utility.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(xScale, yScale),
		Size = UDim2.new(lenScale, 0, 0, thickness),
		Rotation = rot,
		BackgroundColor3 = color,
		Parent = parent,
	})
	Utility.Pill(bar)
	table.insert(tintList, { inst = bar, prop = "BackgroundColor3" })
	return bar
end

local function addRing(
	parent: Instance,
	xScale: number,
	yScale: number,
	sizeScale: number,
	thickness: number,
	color: Color3,
	tintList: { { inst: Instance, prop: string } }
)
	local ring = Utility.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(xScale, yScale),
		Size = UDim2.fromScale(sizeScale, sizeScale),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	Utility.Pill(ring)
	local stroke = Utility.Stroke(ring, color, thickness)
	table.insert(tintList, { inst = stroke, prop = "Color" })
	return ring
end

local function addBox(
	parent: Instance,
	xScale: number,
	yScale: number,
	wScale: number,
	hScale: number,
	radius: number,
	thickness: number,
	color: Color3,
	tintList: { { inst: Instance, prop: string } }
)
	local box = Utility.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(xScale, yScale),
		Size = UDim2.fromScale(wScale, hScale),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	Utility.Corner(box, radius)
	local stroke = Utility.Stroke(box, color, thickness)
	table.insert(tintList, { inst = stroke, prop = "Color" })
	return box
end

local function addDot(
	parent: Instance,
	xScale: number,
	yScale: number,
	px: number,
	color: Color3,
	tintList: { { inst: Instance, prop: string } }
)
	local dot = Utility.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(xScale, yScale),
		Size = UDim2.fromOffset(px, px),
		BackgroundColor3 = color,
		Parent = parent,
	})
	Utility.Pill(dot)
	table.insert(tintList, { inst = dot, prop = "BackgroundColor3" })
	return dot
end

-- Built-in crisp procedural icon drawers
local proceduralDrawers: { [string]: (parent: Frame, color: Color3, tintList: { { inst: Instance, prop: string } }) -> () } =
	{
		["chevron-down"] = function(parent, color, tintList)
			addLine(parent, 0.36, 0.52, 0.42, 1.6, 45, color, tintList)
			addLine(parent, 0.64, 0.52, 0.42, 1.6, -45, color, tintList)
		end,

		["chevron-right"] = function(parent, color, tintList)
			addLine(parent, 0.52, 0.36, 0.42, 1.6, 45, color, tintList)
			addLine(parent, 0.52, 0.64, 0.42, 1.6, -45, color, tintList)
		end,

		["x"] = function(parent, color, tintList)
			addLine(parent, 0.5, 0.5, 0.68, 1.6, 45, color, tintList)
			addLine(parent, 0.5, 0.5, 0.68, 1.6, -45, color, tintList)
		end,

		["plus"] = function(parent, color, tintList)
			addLine(parent, 0.5, 0.5, 0.68, 1.6, 0, color, tintList)
			addLine(parent, 0.5, 0.5, 0.68, 1.6, 90, color, tintList)
		end,

		["minus"] = function(parent, color, tintList)
			addLine(parent, 0.5, 0.5, 0.68, 1.6, 0, color, tintList)
		end,

		["check"] = function(parent, color, tintList)
			addLine(parent, 0.34, 0.58, 0.34, 1.8, 45, color, tintList)
			addLine(parent, 0.62, 0.48, 0.56, 1.8, -45, color, tintList)
		end,

		["user"] = function(parent, color, tintList)
			addRing(parent, 0.5, 0.3, 0.36, 1.4, color, tintList)
			local clip = Utility.Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 0.92),
				Size = UDim2.fromScale(0.76, 0.34),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Parent = parent,
			})
			local arc = Utility.Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0.14),
				Size = UDim2.fromScale(0.9, 1.6),
				BackgroundTransparency = 1,
				Parent = clip,
			})
			Utility.Pill(arc)
			local stroke = Utility.Stroke(arc, color, 1.4)
			table.insert(tintList, { inst = stroke, prop = "Color" })
		end,

		["users"] = function(parent, color, tintList)
			-- Primary user (left)
			addRing(parent, 0.38, 0.32, 0.30, 1.35, color, tintList)
			local clip1 = Utility.Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.38, 0.9),
				Size = UDim2.fromScale(0.60, 0.30),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Parent = parent,
			})
			local arc1 = Utility.Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0.15),
				Size = UDim2.fromScale(0.88, 1.65),
				BackgroundTransparency = 1,
				Parent = clip1,
			})
			Utility.Pill(arc1)
			local stroke1 = Utility.Stroke(arc1, color, 1.35)
			table.insert(tintList, { inst = stroke1, prop = "Color" })

			-- Secondary user (right)
			addRing(parent, 0.72, 0.36, 0.24, 1.25, color, tintList)
			local clip2 = Utility.Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.76, 0.88),
				Size = UDim2.fromScale(0.42, 0.26),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Parent = parent,
			})
			local arc2 = Utility.Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0.18),
				Size = UDim2.fromScale(0.9, 1.6),
				BackgroundTransparency = 1,
				Parent = clip2,
			})
			Utility.Pill(arc2)
			local stroke2 = Utility.Stroke(arc2, color, 1.25)
			table.insert(tintList, { inst = stroke2, prop = "Color" })
		end,

		["settings"] = function(parent, color, tintList)
			addRing(parent, 0.5, 0.5, 0.44, 1.4, color, tintList)
			addDot(parent, 0.5, 0.5, 2.5, color, tintList)
			for i = 0, 7 do
				local angle = math.rad(i * 45)
				local x = 0.5 + math.cos(angle) * 0.34
				local y = 0.5 + math.sin(angle) * 0.34
				addLine(parent, x, y, 0.18, 1.6, i * 45, color, tintList)
			end
		end,

		["sun"] = function(parent, color, tintList)
			addRing(parent, 0.5, 0.5, 0.36, 1.35, color, tintList)
			for i = 0, 7 do
				local angle = math.rad(i * 45)
				local x = 0.5 + math.cos(angle) * 0.37
				local y = 0.5 + math.sin(angle) * 0.37
				addLine(parent, x, y, 0.16, 1.35, i * 45, color, tintList)
			end
		end,

		["sparkles"] = function(parent, color, tintList)
			addLine(parent, 0.44, 0.52, 0.56, 1.4, 0, color, tintList)
			addLine(parent, 0.44, 0.52, 0.56, 1.4, 90, color, tintList)
			addLine(parent, 0.78, 0.24, 0.26, 1.2, 0, color, tintList)
			addLine(parent, 0.78, 0.24, 0.26, 1.2, 90, color, tintList)
		end,

		["map"] = function(parent, color, tintList)
			addBox(parent, 0.5, 0.5, 0.78, 0.64, 2, 1.3, color, tintList)
			addLine(parent, 0.38, 0.5, 0.56, 1.2, 90, color, tintList)
			addLine(parent, 0.62, 0.5, 0.56, 1.2, 90, color, tintList)
		end,

		["save"] = function(parent, color, tintList)
			addBox(parent, 0.5, 0.5, 0.72, 0.72, 2, 1.35, color, tintList)
			addBox(parent, 0.46, 0.28, 0.36, 0.22, 1, 1.2, color, tintList)
			addBox(parent, 0.5, 0.7, 0.44, 0.24, 1, 1.2, color, tintList)
		end,

		["gamepad"] = function(parent, color, tintList)
			addBox(parent, 0.5, 0.52, 0.84, 0.52, 4, 1.35, color, tintList)
			addLine(parent, 0.32, 0.52, 0.20, 1.3, 0, color, tintList)
			addLine(parent, 0.32, 0.52, 0.20, 1.3, 90, color, tintList)
			addDot(parent, 0.67, 0.46, 2, color, tintList)
			addDot(parent, 0.75, 0.56, 2, color, tintList)
		end,

		["target"] = function(parent, color, tintList)
			addRing(parent, 0.5, 0.5, 0.70, 1.3, color, tintList)
			addRing(parent, 0.5, 0.5, 0.34, 1.3, color, tintList)
			addLine(parent, 0.5, 0.12, 0.16, 1.2, 90, color, tintList)
			addLine(parent, 0.5, 0.88, 0.16, 1.2, 90, color, tintList)
			addLine(parent, 0.12, 0.5, 0.16, 1.2, 0, color, tintList)
			addLine(parent, 0.88, 0.5, 0.16, 1.2, 0, color, tintList)
		end,

		["swords"] = function(parent, color, tintList)
			addLine(parent, 0.5, 0.5, 0.78, 1.4, 45, color, tintList)
			addLine(parent, 0.5, 0.5, 0.78, 1.4, -45, color, tintList)
			addLine(parent, 0.30, 0.70, 0.22, 1.4, 45, color, tintList)
			addLine(parent, 0.70, 0.70, 0.22, 1.4, -45, color, tintList)
		end,

		["star"] = function(parent, color, tintList)
			local lbl = Utility.Create("TextLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "☆",
				TextColor3 = color,
				FontFace = Theme.Fonts.Medium,
				TextScaled = true,
				Parent = parent,
			})
			table.insert(tintList, { inst = lbl, prop = "TextColor3" })
		end,

		["box"] = function(parent, color, tintList)
			addBox(parent, 0.5, 0.5, 0.72, 0.72, 2, 1.35, color, tintList)
			addLine(parent, 0.5, 0.36, 0.68, 1.2, 0, color, tintList)
			addLine(parent, 0.5, 0.6, 0.38, 1.2, 90, color, tintList)
		end,

		["search"] = function(parent, color, tintList)
			addRing(parent, 0.44, 0.44, 0.52, 1.4, color, tintList)
			addLine(parent, 0.74, 0.74, 0.32, 1.5, 45, color, tintList)
		end,

		["sliders"] = function(parent, color, tintList)
			addLine(parent, 0.5, 0.28, 0.76, 1.3, 0, color, tintList)
			addDot(parent, 0.35, 0.28, 4, color, tintList)
			addLine(parent, 0.5, 0.52, 0.76, 1.3, 0, color, tintList)
			addDot(parent, 0.68, 0.52, 4, color, tintList)
			addLine(parent, 0.5, 0.76, 0.76, 1.3, 0, color, tintList)
			addDot(parent, 0.46, 0.76, 4, color, tintList)
		end,

		["bell"] = function(parent, color, tintList)
			addBox(parent, 0.5, 0.46, 0.54, 0.54, 4, 1.35, color, tintList)
			addLine(parent, 0.5, 0.74, 0.72, 1.4, 0, color, tintList)
			addDot(parent, 0.5, 0.86, 3, color, tintList)
		end,

		["info"] = function(parent, color, tintList)
			addRing(parent, 0.5, 0.5, 0.80, 1.35, color, tintList)
			addDot(parent, 0.5, 0.32, 2, color, tintList)
			addLine(parent, 0.5, 0.60, 0.28, 1.5, 90, color, tintList)
		end,

		["alert"] = function(parent, color, tintList)
			addRing(parent, 0.5, 0.5, 0.80, 1.35, color, tintList)
			addLine(parent, 0.5, 0.40, 0.26, 1.5, 90, color, tintList)
			addDot(parent, 0.5, 0.68, 2.2, color, tintList)
		end,

		["help"] = function(parent, color, tintList)
			addRing(parent, 0.5, 0.5, 0.84, 1.2, color, tintList)
			local lbl = Utility.Create("TextLabel", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				Text = "?",
				TextColor3 = color,
				FontFace = Theme.Fonts.SemiBold,
				TextSize = 10,
				Parent = parent,
			})
			table.insert(tintList, { inst = lbl, prop = "TextColor3" })
		end,

		["key"] = function(parent, color, tintList)
			addRing(parent, 0.34, 0.5, 0.36, 1.35, color, tintList)
			addLine(parent, 0.68, 0.5, 0.38, 1.4, 0, color, tintList)
			addLine(parent, 0.78, 0.60, 0.16, 1.3, 90, color, tintList)
		end,

		["palette"] = function(parent, color, tintList)
			addRing(parent, 0.5, 0.5, 0.78, 1.35, color, tintList)
			addDot(parent, 0.36, 0.40, 2.5, color, tintList)
			addDot(parent, 0.56, 0.34, 2.5, color, tintList)
			addDot(parent, 0.64, 0.54, 2.5, color, tintList)
		end,

		["copy"] = function(parent, color, tintList)
			addBox(parent, 0.58, 0.58, 0.54, 0.54, 2, 1.3, color, tintList)
			addLine(parent, 0.24, 0.40, 0.44, 1.3, 90, color, tintList)
			addLine(parent, 0.40, 0.22, 0.36, 1.3, 0, color, tintList)
		end,

		["grip"] = function(parent, color, tintList)
			addLine(parent, 0.56, 0.56, 0.76, 1.4, -45, color, tintList)
			addLine(parent, 0.72, 0.72, 0.42, 1.4, -45, color, tintList)
		end,

		["panel-left"] = function(parent, color, tintList)
			addBox(parent, 0.5, 0.5, 0.78, 0.68, 2, 1.35, color, tintList)
			addLine(parent, 0.36, 0.5, 0.64, 1.3, 90, color, tintList)
		end,

		["maximize"] = function(parent, color, tintList)
			addBox(parent, 0.5, 0.5, 0.62, 0.62, 2, 1.4, color, tintList)
		end,

		["minimize"] = function(parent, color, tintList)
			addLine(parent, 0.5, 0.58, 0.62, 1.5, 0, color, tintList)
		end,

		["layers"] = function(parent, color, tintList)
			addBox(parent, 0.5, 0.36, 0.72, 0.32, 2, 1.3, color, tintList)
			addLine(parent, 0.5, 0.62, 0.66, 1.3, 0, color, tintList)
			addLine(parent, 0.5, 0.78, 0.66, 1.3, 0, color, tintList)
		end,

		["zap"] = function(parent, color, tintList)
			addLine(parent, 0.46, 0.34, 0.42, 1.5, -55, color, tintList)
			addLine(parent, 0.50, 0.50, 0.42, 1.5, 0, color, tintList)
			addLine(parent, 0.54, 0.66, 0.42, 1.5, -55, color, tintList)
		end,

		["terminal"] = function(parent, color, tintList)
			addLine(parent, 0.30, 0.40, 0.28, 1.5, 42, color, tintList)
			addLine(parent, 0.30, 0.56, 0.28, 1.5, -42, color, tintList)
			addLine(parent, 0.64, 0.68, 0.34, 1.5, 0, color, tintList)
		end,

		["dashboard"] = function(parent, color, tintList)
			addBox(parent, 0.30, 0.30, 0.32, 0.32, 2, 1.3, color, tintList)
			addBox(parent, 0.70, 0.30, 0.32, 0.32, 2, 1.3, color, tintList)
			addBox(parent, 0.30, 0.70, 0.32, 0.32, 2, 1.3, color, tintList)
			addBox(parent, 0.70, 0.70, 0.32, 0.32, 2, 1.3, color, tintList)
		end,

		["activity"] = function(parent, color, tintList)
			addLine(parent, 0.20, 0.54, 0.22, 1.4, 0, color, tintList)
			addLine(parent, 0.38, 0.36, 0.34, 1.4, -62, color, tintList)
			addLine(parent, 0.56, 0.54, 0.44, 1.4, 68, color, tintList)
			addLine(parent, 0.74, 0.46, 0.28, 1.4, -55, color, tintList)
			addLine(parent, 0.86, 0.54, 0.16, 1.4, 0, color, tintList)
		end,
	}

-- Aliases for convenience
local aliases: { [string]: string } = {
	overview = "dashboard",
	home = "dashboard",
	stats = "activity",
	monitor = "activity",
	party = "users",
	people = "users",
	member = "user",
	gear = "settings",
	cog = "settings",
	summon = "sun",
	auto = "star",
	dungeon = "swords",
	combat = "swords",
	game = "gamepad",
	macro = "save",
	misc = "box",
	skills = "target",
	question = "help",
	warning = "alert",
	close = "x",
	dropdown = "chevron-down",
	sidebar = "panel-left",
	lightning = "zap",
	console = "terminal",
	stack = "layers",
}

local function isAssetId(icon: string | number): string?
	if type(icon) == "number" then
		return "rbxassetid://" .. tostring(icon)
	end
	if type(icon) == "string" then
		if icon:match("^rbxassetid://") or icon:match("^rbxthumb://") or icon:match("^rbxasset://") then
			return icon
		end
		if icon:match("^%d+$") then
			return "rbxassetid://" .. icon
		end
		local reg = customRegistry[string.lower(icon)]
		if reg then
			return reg
		end
	end
	return nil
end

function Icons.Create(icon: string | number, size: number?, color: Color3?, parent: Instance?): IconHandle
	local px = size or 16
	local initColor = color or Theme.Current.TextSecondary
	local tintList: { { inst: Instance, prop: string } } = {}

	local container = Utility.Create("Frame", {
		Name = "Icon",
		Size = UDim2.fromOffset(px, px),
		BackgroundTransparency = 1,
		Parent = parent,
	})

	local asset = isAssetId(icon)
	if asset then
		local img = Utility.Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = asset,
			ImageColor3 = initColor,
			ScaleType = Enum.ScaleType.Fit,
			Parent = container,
		})
		table.insert(tintList, { inst = img, prop = "ImageColor3" })
	else
		local key = string.lower(tostring(icon))
		key = aliases[key] or key
		local drawer = proceduralDrawers[key]
		if drawer then
			drawer(container, initColor, tintList)
		else
			-- Fallback subtle dot ring if unknown icon name
			addRing(container, 0.5, 0.5, 0.65, 1.3, initColor, tintList)
		end
	end

	local handle: IconHandle = {
		Container = container,
		SetColor = function(_self, newColor: Color3, animated: boolean?)
			for _, item in ipairs(tintList) do
				if animated then
					Utility.Tween(item.inst, { [item.prop] = newColor }, Utility.TweenFast)
				else
					(item.inst :: any)[item.prop] = newColor
				end
			end
		end,
		SetRotation = function(_self, angle: number, animated: boolean?)
			if animated then
				Utility.Tween(container, { Rotation = angle }, Utility.TweenFast)
			else
				container.Rotation = angle
			end
		end,
	}

	return handle
end

return Icons
