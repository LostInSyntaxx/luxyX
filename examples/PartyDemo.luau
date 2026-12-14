--[[
	luxyX - Party Manager Showcase (examples/PartyDemo.luau)
	Place this as a LocalScript inside StarterPlayerScripts (or StarterGui)
	with luxyX placed in ReplicatedStorage.luxyX.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local luxyX = require(ReplicatedStorage:WaitForChild("luxyX"))

local Window = luxyX:CreateWindow({
	Title = "luxyX",
	Badge = "Anime Adventures",
	Subtitle = "v2.0 Noir",
	Size = UDim2.fromOffset(920, 620),
	Theme = "Noir",
	ToggleKey = Enum.KeyCode.RightControl,
	ShowSearch = true,
	CloseBehavior = "Hide",
})

-- Top Navigation Tabs
local OverviewTab, OverviewPanel = Window:AddOverviewTab({
	Title = "Overview",
	Description = "Live FPS, ping, map info, and your Roblox avatar profile",
	Icon = "dashboard",
	BrandText = "LUXYX / OVERVIEW",
	Greeting = "Welcome back,",
	ExperienceBadge = "IN THE LOBBY",
})

local SummonTab = Window:AddTab({
	Title = "Summon",
	Description = "Banner controls and summon filters",
	Icon = "sun",
})

local AutoJoinTab = Window:AddTab({
	Title = "Auto Join",
	Description = "Automatic stage, portal, and raid join configuration",
	Icon = "map",
})

local PartyTab = Window:AddTab({
	Title = "Party",
	Description = "Party Manager: one owner, up to 6 players, same server and same game party",
	Icon = "users",
})

local MacroTab = Window:AddTab({
	Title = "Macro",
	Description = "Record, save, and replay placement timelines",
	Icon = "save",
})

local GameTab = Window:AddTab({
	Title = "Game",
	Description = "Match utilities and performance controls",
	Icon = "gamepad",
})

local SkillsTab = Window:AddTab({
	Title = "AI & Skills",
	Description = "Automated unit targeting and active skill triggers",
	Icon = "target",
})

local DungeonTab = Window:AddTab({
	Title = "Dungeons",
	Description = "Dungeon difficulty and room modifier preferences",
	Icon = "swords",
})

local AutoTab = Window:AddTab({
	Title = "Auto Farm",
	Description = "Wave automation and reward collection rules",
	Icon = "star",
})

local MiscTab = Window:AddTab({
	Title = "Misc",
	Description = "Extra tools and component showcase",
	Icon = "box",
})

local SettingsTab = Window:AddTab({
	Title = "Settings",
	Description = "Theme presets, keybinds, and configuration export/import",
	Icon = "settings",
})

-- ============================================================================
-- PARTY TAB (Exact Dashboard Layout)
-- ============================================================================

local ManagerSection = PartyTab:AddSection({
	Title = "Party Manager",
	Icon = "users",
	Side = "Full",
	Collapsible = true,
})

local Stats = ManagerSection:AddStatGrid({
	Columns = 4,
	Cards = {
		{ Id = "Role", Title = "Role", Value = "—", Tooltip = "Your current role in the active party." },
		{ Id = "Members", Title = "Members", Value = "0/6", Tooltip = "Current connected party members." },
		{ Id = "SameServer", Title = "Same Server", Value = "-", Tooltip = "Whether all members are in the same server." },
		{ Id = "InGameParty", Title = "In Game Party", Value = "-", Tooltip = "Whether the in-game party is synchronized." },
	},
})

local StatusCard = ManagerSection:AddInfoCard({
	Title = "Status",
	Content = "Create a party or paste a Party ID to join one.",
})

-- Two-Column Split Row: Left = Party Actions, Right = Party Options
local PartyActions = PartyTab:AddSection({
	Title = "Party",
	Icon = "user",
	Side = "Left",
	Collapsible = true,
})

local PartyIdCard = PartyActions:AddInfoCard({
	Title = "Party ID",
	Content = "Not in a party",
})

local inParty = false
local activePartyId: string? = nil

local CreatePartyBtn
CreatePartyBtn = PartyActions:AddButton({
	Title = "Create Party",
	Caption = "You become the owner. Up to 6 players.",
	Callback = function()
		if not inParty then
			inParty = true
			activePartyId = string.format("LUX-%05d", math.random(10000, 99999))
			Stats:SetValue("Role", "Owner")
			Stats:SetValue("Members", "1/6")
			Stats:SetValue("SameServer", "Yes")
			Stats:SetColor("SameServer", luxyX.Theme.Current.Success)
			Stats:SetValue("InGameParty", "Ready")
			Stats:SetColor("InGameParty", luxyX.Theme.Current.Success)
			PartyIdCard:SetContent(activePartyId :: string)
			StatusCard:SetContent("Party created. Share your Party ID with up to 5 teammates.")
			CreatePartyBtn:SetText("Disband Party")
			Window:Notify({
				Title = "Party Created",
				Content = "Active Party ID: " .. (activePartyId :: string),
				Type = "Success",
				Duration = 4,
			})
		else
			inParty = false
			activePartyId = nil
			Stats:SetValue("Role", "—")
			Stats:SetValue("Members", "0/6")
			Stats:SetValue("SameServer", "-")
			Stats:SetColor("SameServer", nil)
			Stats:SetValue("InGameParty", "-")
			Stats:SetColor("InGameParty", nil)
			PartyIdCard:SetContent("Not in a party")
			StatusCard:SetContent("Create a party or paste a Party ID to join one.")
			CreatePartyBtn:SetText("Create Party")
			Window:Notify({
				Title = "Party Closed",
				Content = "You left the current party.",
				Type = "Info",
				Duration = 3,
			})
		end
	end,
})

local JoinIdInput = PartyActions:AddInput({
	Title = "Join Party ID",
	Placeholder = "Paste a Party ID",
	Flag = "JoinPartyId",
})

PartyActions:AddButton({
	Title = "Join Party",
	Callback = function()
		local targetId = JoinIdInput:GetValue()
		if targetId == "" then
			Window:Notify({
				Title = "Missing Party ID",
				Content = "Please paste a valid Party ID first.",
				Type = "Warning",
				Duration = 3,
			})
			return
		end
		inParty = true
		activePartyId = targetId
		Stats:SetValue("Role", "Member")
		Stats:SetValue("Members", "2/6")
		Stats:SetValue("SameServer", "Yes")
		Stats:SetColor("SameServer", luxyX.Theme.Current.Success)
		Stats:SetValue("InGameParty", "Synced")
		Stats:SetColor("InGameParty", luxyX.Theme.Current.Success)
		PartyIdCard:SetContent(targetId)
		StatusCard:SetContent("Connected to party " .. targetId .. " as Member.")
		CreatePartyBtn:SetText("Leave Party")
		Window:Notify({
			Title = "Joined Party",
			Content = "Connected to " .. targetId,
			Type = "Success",
			Duration = 4,
		})
	end,
})

local PartyOptions = PartyTab:AddSection({
	Title = "Party Options",
	Icon = "settings",
	Side = "Right",
	Collapsible = true,
})

PartyOptions:AddToggle({
	Title = "Auto Follow Owner",
	Default = true,
	Flag = "AutoFollowOwner",
	Tooltip = "Automatically follow the party owner between lobby and stages.",
})

PartyOptions:AddToggle({
	Title = "Auto Invite Members",
	Default = true,
	Flag = "AutoInviteMembers",
	Tooltip = "Automatically send in-game party invites to everyone in your luxyX party.",
})

PartyOptions:AddToggle({
	Title = "Auto Accept Owner Invite",
	Default = true,
	Flag = "AutoAcceptOwnerInvite",
	Tooltip = "Automatically accept party invites originating from the party owner.",
})

PartyOptions:AddToggle({
	Title = "Wait For Full Party",
	Default = true,
	Flag = "WaitForFullParty",
	Tooltip = "Wait until all expected party members load in before starting.",
})

PartyOptions:AddToggle({
	Title = "Return To Lobby For Missing Members",
	Default = true,
	Flag = "ReturnMissingMembers",
	Tooltip = "Return to the lobby automatically if a party member disconnects or fails to load.",
})

-- ============================================================================
-- MISC TAB (Component Showcase: Sliders, Dropdowns, Keybinds, ColorPicker)
-- ============================================================================

local ShowcaseLeft = MiscTab:AddSection({
	Title = "Interactive Controls",
	Icon = "sliders",
	Side = "Left",
})

ShowcaseLeft:AddSlider({
	Title = "Action Delay",
	Min = 0,
	Max = 5,
	Default = 0.5,
	Rounding = 1,
	Suffix = "s",
	Flag = "ActionDelay",
	Tooltip = "Delay between automated UI actions.",
})

ShowcaseLeft:AddDropdown({
	Title = "Target Difficulty",
	Values = { "Normal", "Hard", "Nightmare", "Infinite", "Legend" },
	Default = "Nightmare",
	Flag = "TargetDifficulty",
	Tooltip = "Select preferred run difficulty.",
})

ShowcaseLeft:AddDropdown({
	Title = "Reward Filters",
	Values = { "Gems", "Gold", "Relics", "Trait Tokens", "Capsules", "XP Books", "Portals" },
	Default = { "Gems", "Trait Tokens" },
	Multi = true,
	Searchable = true,
	Flag = "RewardFilters",
	Tooltip = "Multi-select searchable dropdown example.",
})

local ShowcaseRight = MiscTab:AddSection({
	Title = "Notifications & Styling",
	Icon = "bell",
	Side = "Right",
})

ShowcaseRight:AddColorPicker({
	Title = "Highlight Color",
	Default = Color3.fromRGB(52, 211, 105),
	Flag = "HighlightColor",
	Tooltip = "Pick any HSV color or enter a hex code.",
})

ShowcaseRight:AddKeybind({
	Title = "Quick Action Key",
	Default = Enum.KeyCode.F,
	Flag = "QuickActionKey",
	Tooltip = "Press this key in-game to fire a test notification.",
	OnPress = function(key)
		Window:Notify({
			Title = "Keybind Triggered",
			Content = "Pressed " .. key.Name,
			Type = "Info",
			Duration = 2.5,
		})
	end,
})

ShowcaseRight:AddDivider()

ShowcaseRight:AddButton({
	Title = "Test Toast Notification",
	Caption = "Fires a bottom-right stacked toast with progress bar.",
	Callback = function()
		Window:Notify({
			Title = "luxyX Toast",
			Content = "Notifications stack cleanly and dismiss on click.",
			Type = "Success",
			Duration = 4,
		})
	end,
})

-- ============================================================================
-- SETTINGS TAB (Live Themes & JSON Config Export/Import)
-- ============================================================================

local AppearanceSection = SettingsTab:AddSection({
	Title = "Appearance",
	Icon = "palette",
	Side = "Left",
})

AppearanceSection:AddDropdown({
	Title = "Theme Preset",
	Values = luxyX:GetThemes(),
	Default = "Noir",
	Flag = "SelectedTheme",
	Tooltip = "Switch the entire UI palette live.",
	Callback = function(themeName)
		luxyX:SetTheme(themeName)
	end,
})

AppearanceSection:AddKeybind({
	Title = "Toggle Window Key",
	Default = Enum.KeyCode.RightControl,
	Flag = "WindowToggleKey",
	Tooltip = "Show or hide the window with this key.",
	Callback = function(key)
		Window.ToggleKey = key
	end,
})

local ConfigSection = SettingsTab:AddSection({
	Title = "Configuration",
	Icon = "save",
	Side = "Right",
})

local savedJson = ""

local ConfigPreview = ConfigSection:AddInfoCard({
	Title = "Config Snapshot",
	Content = "Click Export Config to serialize all Flags to JSON.",
})

ConfigSection:AddButton({
	Title = "Export Config (JSON)",
	Callback = function()
		savedJson = luxyX:ExportConfig()
		ConfigPreview:SetContent(savedJson)
		Window:Notify({
			Title = "Config Exported",
			Content = "Serialized all registered flags to JSON.",
			Type = "Success",
			Duration = 3,
		})
	end,
})

ConfigSection:AddButton({
	Title = "Restore Last Snapshot",
	Callback = function()
		if savedJson == "" then
			Window:Notify({
				Title = "No Snapshot",
				Content = "Export a config snapshot first.",
				Type = "Warning",
				Duration = 3,
			})
			return
		end
		local ok, err = luxyX:ImportConfig(savedJson)
		Window:Notify({
			Title = if ok then "Config Restored" else "Import Failed",
			Content = if ok then "All flags restored from JSON." else tostring(err),
			Type = if ok then "Success" else "Danger",
			Duration = 3,
		})
	end,
})

-- Placeholder sections on secondary tabs so every tab feels populated
SummonTab:AddSection({ Title = "Banner Settings", Icon = "sun", Side = "Full" }):AddInfoCard({
	Title = "Ready",
	Content = "Add your summon controls, dropdowns, and toggles here.",
})
AutoJoinTab:AddSection({ Title = "Join Rules", Icon = "map", Side = "Full" }):AddInfoCard({
	Title = "Auto Join",
	Content = "Configure preferred stages, acts, and retry behavior here.",
})
MacroTab:AddSection({ Title = "Macro Recorder", Icon = "save", Side = "Full" }):AddInfoCard({
	Title = "Macros",
	Content = "Manage recorded placement timelines and playback speed.",
})
GameTab:AddSection({ Title = "Performance", Icon = "gamepad", Side = "Full" }):AddToggle({
	Title = "Low Graphics Mode",
	Default = false,
	Tooltip = "Reduce visual effects for smoother frame rates.",
})
SkillsTab:AddSection({ Title = "Skill Automation", Icon = "target", Side = "Full" }):AddToggle({
	Title = "Auto Trigger Active Skills",
	Default = true,
	Tooltip = "Automatically activate ready unit abilities.",
})
DungeonTab:AddSection({ Title = "Dungeon Options", Icon = "swords", Side = "Full" }):AddInfoCard({
	Title = "Dungeons",
	Content = "Select dungeon stages and modifier cards.",
})
AutoTab:AddSection({ Title = "Auto Farm", Icon = "star", Side = "Full" }):AddToggle({
	Title = "Auto Replay Stage",
	Default = false,
	Tooltip = "Automatically replay after match completion.",
})

-- Open directly on the Party tab (matches the reference screenshot)
Window:SelectTab(PartyTab)
