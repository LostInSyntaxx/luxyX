# luxyX

A modern, open-source, dark dashboard-style **Roblox Luau UI Library** licensed under **MIT**.

Built with zero external asset dependencies, smooth macOS-inspired window controls, collapsible full-width & two-column sections, stat card grids, hover `(?)` tooltips, live themes, and JSON flag serialization.

---

## Features

- **Sleek Window Shell** — Draggable header with title + pill badge, macOS traffic light buttons (Close / Minimize-to-Header / Maximize), bottom-right resize grip, and configurable toggle keybind (`RightControl`).
- **Scrollable Horizontal Icon Tab Bar** — Active card highlight, smooth mouse-wheel horizontal scroll, and optional `TabMaxWidth` truncation.
- **Flexible Dashboard Layout** — Mix `Side = "Full"` sections with automatic `Side = "Left"` / `Side = "Right"` two-column split rows, each smoothly collapsible.
- **Zero-Dependency Procedural Icons + Custom Assets** — 25+ crisp vector-drawn geometric icons (`users`, `user`, `settings`, `sun`, `map`, `save`, `gamepad`, `target`, `swords`, `star`, `box`, `sliders`, `palette`, `bell`, etc.) that never break or fail to load, plus full `rbxassetid://` & `luxyX.Icons.Register()` support.
- **Complete Component Suite**:
  - `AddStatGrid` — Responsive 1–4 column Stat Cards with live `:SetValue()` / `:SetColor()`
  - `AddInfoCard` / `AddParagraph` — Status banners & key/value info cards
  - `AddButton` — Crisp outlined buttons (`Default`, `Accent`, `Danger`) with optional helper caption
  - `AddInput` / `AddTextbox` — Inline label + focus-highlighted text input
  - `AddToggle` — Emerald pill switch cards with optional `(?)` hover tooltips
  - `AddSlider` — Smooth mouse/touch slider with editable numeric pill
  - `AddDropdown` — Inline single-select & multi-select searchable dropdowns
  - `AddKeybind` — Interactive key listener with `OnPress` trigger
  - `AddColorPicker` — Zero-asset 2D HSV gradient picker + Hue bar + Hex input + presets
  - `AddLabel` & `AddDivider`
  - `Window:Notify(...)` — Stacked bottom-right toast notifications with progress bar
- **Live Themes & Config System** — Built-in presets (`Midnight`, `Obsidian`, `Ocean`, `Crimson`), custom theme registration, `luxyX.Flags`, and `ExportConfig()` / `ImportConfig()` JSON support.
- **Dual Distribution** — Use modular `src/` via **Rojo** / Roblox Studio, or drop in the single-file bundle `dist/luxyX.luau`.

---

## Installation / วิธีติดตั้ง

### Option 1: Raw GitHub Link (`loadstring`)
Run the live Party Manager demo directly:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/main_example.lua"))()
```

Or load the **luxyX** library into your own script:
```lua
local luxyX = loadstring(game:HttpGet("https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/dist/main.lua"))()
```

### Option 2: Single-File ModuleScript (Roblox Studio)
1. Copy the contents of [`dist/luxyX.luau`](dist/luxyX.luau) (or [`dist/main.lua`](dist/main.lua)).
2. Create a `ModuleScript` named `luxyX` inside `ReplicatedStorage` and paste the code.
3. Require it from any `LocalScript` (for example [`examples/PartyDemo.luau`](examples/PartyDemo.luau)):
   ```lua
   local ReplicatedStorage = game:GetService("ReplicatedStorage")
   local luxyX = require(ReplicatedStorage:WaitForChild("luxyX"))
   ```

### Option 3: Rojo (Modular Development)
This repository includes a ready-to-use `default.project.json`:
```bash
rojo serve default.project.json
```
Rojo mounts `src/` as `ReplicatedStorage.luxyX` and `examples/PartyDemo.luau` inside `StarterPlayerScripts`.

### Rebuilding the Single-File Bundle
After editing files in `src/`, run the zero-dependency PowerShell bundler:
```powershell
.\scripts\bundle.ps1
```

---

## Quick Start

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local luxyX = require(ReplicatedStorage:WaitForChild("luxyX"))

local Window = luxyX:CreateWindow({
	Title = "luxyX",
	Badge = "Anime Adventures",
	Size = UDim2.fromOffset(820, 620),
	Theme = "Midnight",
	ToggleKey = Enum.KeyCode.RightControl,
	TabMaxWidth = 102,
})

local PartyTab = Window:AddTab({
	Title = "Party",
	Description = "Party Manager: one owner, up to 6 players, same server and same game party",
	Icon = "users",
})

-- Full-width top section
local Manager = PartyTab:AddSection({
	Title = "Party Manager",
	Icon = "users",
	Side = "Full",
})

local Stats = Manager:AddStatGrid({
	Columns = 4,
	Cards = {
		{ Id = "Role", Title = "Role", Value = "—" },
		{ Id = "Members", Title = "Members", Value = "0/6" },
		{ Id = "SameServer", Title = "Same Server", Value = "-" },
		{ Id = "InGameParty", Title = "In Game Party", Value = "-" },
	},
})

local Status = Manager:AddInfoCard({
	Title = "Status",
	Content = "Create a party or paste a Party ID to join one.",
})

-- Two-column split sections below
local Left = PartyTab:AddSection({ Title = "Party", Icon = "user", Side = "Left" })
Left:AddButton({
	Title = "Create Party",
	Caption = "You become the owner. Up to 6 players.",
	Callback = function()
		Stats:SetValue("Role", "Owner")
		Stats:SetValue("Members", "1/6")
		Status:SetContent("Party created!")
	end,
})

local Right = PartyTab:AddSection({ Title = "Party Options", Icon = "settings", Side = "Right" })
Right:AddToggle({
	Title = "Auto Follow Owner",
	Default = true,
	Flag = "AutoFollowOwner",
	Tooltip = "Automatically follow the party owner into lobbies and stages.",
	Callback = function(enabled)
		print("Auto Follow:", enabled)
	end,
})
```

See [`examples/PartyDemo.luau`](examples/PartyDemo.luau) for the full interactive demo and [`examples/QuickStart.luau`](examples/QuickStart.luau) for a minimal template.

---

## API Reference

### `luxyX`
| Method / Property | Description |
|---|---|
| `luxyX:CreateWindow(opts)` | Creates a new Window (`Title`, `Badge`, `Size`, `MinSize`, `MaxSize`, `Theme`, `ToggleKey`, `TabMaxWidth`, `CloseBehavior`, `Parent`, `OnClose`) |
| `luxyX:SetTheme(nameOrTable)` | Switches live theme (`"Midnight"`, `"Obsidian"`, `"Ocean"`, `"Crimson"`, or custom palette) |
| `luxyX:RegisterTheme(name, palette)` | Registers a reusable custom color theme |
| `luxyX.Icons.Register(name, assetId)` | Registers or overrides a named icon with a Roblox `rbxassetid://...` |
| `luxyX:GetFlag(flag)` / `SetFlag(flag, val)` | Read or programmatically update any flagged component |
| `luxyX:ExportConfig()` / `ImportConfig(json)` | Serialize/restore all flagged components as JSON |
| `luxyX:DestroyAll()` | Cleanly destroys all windows and disconnects every event |

### `Window`
- `Window:AddTab({ Title, Description?, Icon?, MaxWidth? })`
- `Window:SelectTab(tabOrTitle)`
- `Window:SetTitle(text)` / `Window:SetBadge(text?)`
- `Window:SetMinimized(bool)` / `Window:SetMaximized(bool)` / `Window:SetVisible(bool)`
- `Window:Notify({ Title, Content, Type = "Info" | "Success" | "Warning" | "Danger", Duration? })`
- `Window:Destroy()`

### `Tab`
- `Tab:AddSection({ Title, Icon?, Side = "Full" | "Left" | "Right", Collapsible?, Collapsed? })`
- `Tab:NewSplitRow()` — Starts a new independent Left/Right column pair
- `Tab:Select()` / `Tab:SetTitle(text)` / `Tab:SetDescription(text)`

### `Section`
- `Section:AddStatGrid({ Columns?, CardHeight?, Gap?, Cards = { { Id?, Title, Value?, ValueColor?, Tooltip? } } })`
- `Section:AddInfoCard({ Title, Content?, TitleColor?, ContentColor?, MinHeight? })`
- `Section:AddButton({ Title, Caption?, Variant?, Disabled?, Tooltip?, Callback? })`
- `Section:AddInput({ Title, Placeholder?, Default?, Numeric?, ClearTextOnFocus?, Tooltip?, Flag?, Callback? })`
- `Section:AddToggle({ Title, Default?, Tooltip?, Flag?, Callback? })`
- `Section:AddSlider({ Title, Min?, Max?, Default?, Rounding?, Suffix?, Tooltip?, Flag?, Callback? })`
- `Section:AddDropdown({ Title, Values, Default?, Multi?, Searchable?, Placeholder?, Tooltip?, Flag?, Callback? })`
- `Section:AddKeybind({ Title, Default?, Tooltip?, Flag?, Callback?, OnPress? })`
- `Section:AddColorPicker({ Title, Default?, Tooltip?, Flag?, Callback? })`
- `Section:AddLabel(textOrOpts)` / `Section:AddDivider()`
- `Section:SetCollapsed(bool, instant?)` / `Section:SetTitle(text)`

---

## License

Released under the [MIT License](LICENSE). Free for personal, commercial, and open-source Roblox projects.
