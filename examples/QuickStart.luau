--[[
	luxyX - Minimal QuickStart Example (examples/QuickStart.luau)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local luxyX = require(ReplicatedStorage:WaitForChild("luxyX"))

local Window = luxyX:CreateWindow({
	Title = "MyGame",
	Badge = "v1.0",
	Size = UDim2.fromOffset(780, 560),
	Theme = "Midnight",
	ToggleKey = Enum.KeyCode.RightControl,
})

local HomeTab = Window:AddTab({
	Title = "Dashboard",
	Description = "Overview of live player stats and quick toggles",
	Icon = "users",
})

local Overview = HomeTab:AddSection({
	Title = "Overview",
	Icon = "users",
	Side = "Full",
})

local Stats = Overview:AddStatGrid({
	Columns = 3,
	Cards = {
		{ Id = "Status", Title = "Status", Value = "Online" },
		{ Id = "Players", Title = "Players", Value = "1/6" },
		{ Id = "Ping", Title = "Ping", Value = "42 ms" },
	},
})

local Actions = HomeTab:AddSection({ Title = "Actions", Icon = "user", Side = "Left" })
Actions:AddButton({
	Title = "Say Hello",
	Caption = "Triggers a toast notification.",
	Callback = function()
		Stats:SetValue("Status", "Active")
		Window:Notify({
			Title = "Hello!",
			Content = "luxyX is up and running.",
			Type = "Success",
		})
	end,
})

local Options = HomeTab:AddSection({ Title = "Options", Icon = "settings", Side = "Right" })
Options:AddToggle({
	Title = "Enable Feature",
	Default = true,
	Flag = "EnableFeature",
	Tooltip = "Toggle this feature on or off.",
	Callback = function(enabled)
		print("Feature enabled:", enabled)
	end,
})
