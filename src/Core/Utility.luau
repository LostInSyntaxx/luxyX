--!strict
--[[
	luxyX - Core/Utility.luau
	Instance builder, Tween helpers, Drag/Resize controllers, and UI sugar.
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local ROOT = script.Parent.Parent
local Theme = require(ROOT.Core.Theme)

local Utility = {}

Utility.TweenFast = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Utility.TweenSmooth = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Utility.TweenBounce = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Utility.TweenSpring = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Utility.TweenExit = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

function Utility.Create(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className)

	-- Sensible Roblox defaults
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
	end
	if inst:IsA("TextButton") or inst:IsA("ImageButton") then
		inst.AutoButtonColor = false
	end

	local parentTarget: Instance? = nil
	if props then
		for k, v in pairs(props) do
			if k == "Parent" then
				parentTarget = v
			elseif k == "ThemeBind" and type(v) == "table" then
				for propName, themeKey in pairs(v) do
					Theme.Bind(inst, propName, themeKey)
				end
			else
				(inst :: any)[k] = v
			end
		end
	end

	if children then
		for _, child in ipairs(children) do
			child.Parent = inst
		end
	end

	if parentTarget then
		inst.Parent = parentTarget
	end

	return inst
end

function Utility.Corner(parent: Instance, radius: number): UICorner
	return Utility.Create("UICorner", {
		CornerRadius = UDim.new(0, radius),
		Parent = parent,
	})
end

function Utility.Pill(parent: Instance): UICorner
	return Utility.Create("UICorner", {
		CornerRadius = UDim.new(1, 0),
		Parent = parent,
	})
end

function Utility.Stroke(parent: Instance, themeKeyOrColor: string | Color3, thickness: number?, transparency: number?): UIStroke
	local stroke = Utility.Create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		Parent = parent,
	})
	if type(themeKeyOrColor) == "string" then
		Theme.Bind(stroke, "Color", themeKeyOrColor)
	else
		stroke.Color = themeKeyOrColor
	end
	return stroke
end

function Utility.Padding(parent: Instance, top: number, right: number?, bottom: number?, left: number?): UIPadding
	local r = right or top
	local b = bottom or top
	local l = left or r
	return Utility.Create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, r),
		PaddingBottom = UDim.new(0, b),
		PaddingLeft = UDim.new(0, l),
		Parent = parent,
	})
end

function Utility.Tween(instance: Instance, props: { [string]: any }, info: TweenInfo?): Tween
	local tween = TweenService:Create(instance, info or Utility.TweenFast, props)
	tween:Play()
	return tween
end

function Utility.GetSafeGuiParent(customParent: Instance?): Instance
	if customParent then
		return customParent
	end
	local localPlayer = Players.LocalPlayer
	if localPlayer then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui", 5)
		if playerGui then
			return playerGui
		end
	end
	return game:GetService("CoreGui")
end

-- Smooth mouse & touch window dragging
function Utility.MakeDraggable(handle: GuiObject, target: GuiObject, maid: any, onDragStart: (() -> ())?): ()
	local dragging = false
	local dragInput: InputObject? = nil
	local dragStart: Vector3 = Vector3.zero
	local startPos: UDim2 = target.Position

	maid:GiveTask(handle.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			if onDragStart then
				onDragStart()
			end

			local conn: RBXScriptConnection
			conn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					conn:Disconnect()
				end
			end)
		end
	end))

	maid:GiveTask(handle.InputChanged:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragInput = input
		end
	end))

	maid:GiveTask(UserInputService.InputChanged:Connect(function(input: InputObject)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale,
				math.round(startPos.X.Offset + delta.X),
				startPos.Y.Scale,
				math.round(startPos.Y.Offset + delta.Y)
			)
		end
	end))
end

-- Smooth bottom-right corner resize handle
function Utility.MakeResizable(
	handle: GuiObject,
	target: GuiObject,
	minSize: Vector2,
	maxSize: Vector2,
	maid: any,
	onResize: ((newSize: Vector2) -> ())?
)
	local resizing = false
	local dragStart = Vector3.zero
	local startSize = Vector2.zero

	maid:GiveTask(handle.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			resizing = true
			dragStart = input.Position
			startSize = target.AbsoluteSize

			local conn: RBXScriptConnection
			conn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					resizing = false
					conn:Disconnect()
				end
			end)
		end
	end))

	maid:GiveTask(UserInputService.InputChanged:Connect(function(input: InputObject)
		if not resizing then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local delta = input.Position - dragStart
			local camera = workspace.CurrentCamera
			local viewport = if camera then camera.ViewportSize else Vector2.new(1920, 1080)
			local maxW = math.min(maxSize.X, viewport.X - 32)
			local maxH = math.min(maxSize.Y, viewport.Y - 32)
			local newW = math.clamp(math.round(startSize.X + delta.X), minSize.X, maxW)
			local newH = math.clamp(math.round(startSize.Y + delta.Y), minSize.Y, maxH)
			target.Size = UDim2.fromOffset(newW, newH)
			if onResize then
				onResize(Vector2.new(newW, newH))
			end
		end
	end))
end

function Utility.SafeCall(fn: ((...any) -> ...any)?, ...: any)
	if type(fn) ~= "function" then
		return
	end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[luxyX] Callback error:", err)
	end
end

function Utility.Round(num: number, decimals: number?): number
	local mult = 10 ^ (decimals or 0)
	return math.floor(num * mult + 0.5) / mult
end

function Utility.ColorToHex(color: Color3): string
	return string.format(
		"#%02X%02X%02X",
		math.clamp(math.round(color.R * 255), 0, 255),
		math.clamp(math.round(color.G * 255), 0, 255),
		math.clamp(math.round(color.B * 255), 0, 255)
	)
end

function Utility.HexToColor(hex: string): Color3?
	local clean = hex:gsub("#", ""):gsub("%s+", "")
	if #clean ~= 6 then
		return nil
	end
	local r = tonumber(clean:sub(1, 2), 16)
	local g = tonumber(clean:sub(3, 4), 16)
	local b = tonumber(clean:sub(5, 6), 16)
	if r and g and b then
		return Color3.fromRGB(r, g, b)
	end
	return nil
end

return Utility
