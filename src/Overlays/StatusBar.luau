--!strict
-- Compact top-of-screen status HUD.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ROOT = script.Parent.Parent
local Signal = require(ROOT.Core.Signal)
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)

export type StatusBarOptions = {
	Title: string?,
	Logo: string?,
	ShowPerformance: boolean?,
	Position: UDim2?,
	Size: UDim2?,
	Parent: Instance?,
	DisplayOrder: number?,
}

local StatusBar = {}
StatusBar.__index = StatusBar

function StatusBar.new(options: StatusBarOptions?)
	local opts = options or {}
	local playerGui = Utility.GetSafeGuiParent(opts.Parent)
	local guiName = "luxyX_StatusBar"
	for _, child in ipairs(playerGui:GetChildren()) do
		if child.Name == guiName and child:IsA("ScreenGui") then
			child:Destroy()
		end
	end

	local maid = Signal.newMaid()
	local screenGui = Utility.Create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = opts.DisplayOrder or 200,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
	})
	maid:GiveTask(screenGui)

	local size = opts.Size or UDim2.fromOffset(500, 60)
	local shadow = Utility.Create("Frame", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = opts.Position or UDim2.new(0.5, 0, 0, 8),
		Size = size,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		ZIndex = 1,
		Parent = screenGui,
	})
	Utility.Corner(shadow, 18)

	local bar = Utility.Create("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -3),
		Size = UDim2.new(1, 0, 1, -3),
		BackgroundColor3 = Color3.fromRGB(5, 6, 8),
		ZIndex = 2,
		Parent = shadow,
	})
	Utility.Corner(bar, 18)
	Utility.Stroke(bar, Color3.fromRGB(72, 75, 83), 1, 0.22)

	local logo = Utility.Create("TextLabel", {
		Name = "Logo",
		Position = UDim2.new(0, 20, 0, 0),
		Size = UDim2.new(0, 32, 1, 0),
		BackgroundTransparency = 1,
		Text = opts.Logo or "NC",
		TextSize = 18,
		FontFace = Theme.Fonts.ExtraBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(73, 190, 197),
		ZIndex = 3,
		Parent = bar,
	})
	local title = Utility.Create("TextLabel", {
		Name = "Title",
		Position = UDim2.new(0, 70, 0, 0),
		Size = UDim2.new(0.48, -70, 1, 0),
		BackgroundTransparency = 1,
		Text = opts.Title or "Status",
		TextSize = 18,
		FontFace = Theme.Fonts.Bold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = Color3.fromRGB(238, 239, 242),
		ZIndex = 3,
		Parent = bar,
	})

	local perfDot = Utility.Create("Frame", {
		Name = "PerformanceDot",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.59, 0, 0.5, 0),
		Size = UDim2.fromOffset(15, 15),
		BackgroundColor3 = Color3.fromRGB(42, 147, 218),
		Visible = opts.ShowPerformance ~= false,
		ZIndex = 3,
		Parent = bar,
	})
	Utility.Pill(perfDot)
	local performance = Utility.Create("TextLabel", {
		Name = "Performance",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 0),
		Size = UDim2.new(0.39, -26, 1, 0),
		BackgroundTransparency = 1,
		Text = "-- FPS · --ms",
		TextSize = 16,
		FontFace = Theme.Fonts.Medium,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(177, 180, 187),
		Visible = opts.ShowPerformance ~= false,
		ZIndex = 3,
		Parent = bar,
	})

	local self = setmetatable({
		ScreenGui = screenGui,
		Frame = shadow,
		_maid = maid,
		_title = title,
		_logo = logo,
		_performance = performance,
		_dot = perfDot,
		_showPerformance = opts.ShowPerformance ~= false,
		_destroyed = false,
	}, StatusBar)

	local frames = 0
	local elapsed = 0
	maid:GiveTask(RunService.RenderStepped:Connect(function(dt)
		if not self._showPerformance then
			return
		end
		frames += 1
		elapsed += dt
		if elapsed >= 1 then
			local fps = math.floor(frames / elapsed + 0.5)
			local pingMs = 0
			local localPlayer = Players.LocalPlayer
			if localPlayer then
				local ok, ping = pcall(function()
					return localPlayer:GetNetworkPing()
				end)
				if ok and type(ping) == "number" then
					pingMs = math.floor(ping * 1000 + 0.5)
				end
			end
			performance.Text = string.format("%d FPS · %dms", fps, pingMs)
			frames = 0
			elapsed = 0
		end
	end))

	return self
end

function StatusBar:SetTitle(value: string)
	self._title.Text = value
end

function StatusBar:SetLogo(value: string)
	self._logo.Text = value
end

function StatusBar:SetPerformanceVisible(visible: boolean)
	self._showPerformance = visible
	self._performance.Visible = visible
	self._dot.Visible = visible
end

function StatusBar:SetVisible(visible: boolean)
	self.ScreenGui.Enabled = visible
end

function StatusBar:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._maid:DoCleaning()
end

return StatusBar
