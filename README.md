# luxyX

A modern, seamless, open-source **Roblox Luau UI Library** (`v2.0`) licensed under **MIT**.

Crafted with a pure dark monochrome palette (**`#0A0A0A`** carbon canvas, **`#171717`** elevated card surfaces, razor-thin `#262626` borders, and high-contrast **`#FFFFFF`** white action buttons), collapsible sidebar navigation, live search, floating minimize dock, and zero external asset dependencies.

---

## Features

- **Seamless Sidebar + Workspace Shell** — Pure `#0A0A0A` canvas with collapsible `#0E0E0E` navigation rail (expandable `216px` ↔ compact `62px` icon rail), live global search across tabs & controls, breadcrumb header, minimalist monochrome window controls, floating restore dock, drag & resize, and `RightControl` toggle key.
- **Elevated `#171717` Card Sections** — Every section renders as a cohesive `#171717` elevated card with icon badge, hairline header divider, smooth expand/collapse animation, and full-width (`Side = "Full"`) or 2-column (`Side = "Left"` / `"Right"`) layout.
- **High-Contrast White Buttons (`buttonbg-white`)** — Primary buttons render in crisp pure `#FFFFFF` with `#0A0A0A` bold text (`Primary`, `Secondary`, `Danger`, `Ghost` variants + optional leading icons & captions).
- **Zero-Dependency Procedural Icons + Custom Assets** — 30+ crisp vector-drawn geometric icons plus full `rbxassetid://` & `luxyX.Icons.Register()` support.
- **Complete Component Suite**:
  - `AddOverview` / `Window:AddOverviewTab` — Live player profile (Roblox avatar headshot, DisplayName, `@Username`, uptime) + live FPS, Ping (ms), and Map Name telemetry cards
  - `AddStatGrid` — Recessed `#0E0E0E` 1–4 column metric cards with live `:SetValue()` / `:SetColor()` and status dot
  - `AddInfoCard` / `AddParagraph` — Recessed status banners with accent bar
  - `AddButton` — Crisp white primary buttons (`Primary` / `Secondary` / `Danger` / `Ghost`) with icon & caption
  - `AddInput` / `AddTextbox` — Recessed `#0A0A0A` text inputs with crisp `#FFFFFF` focus ring
  - `AddToggle` — Monochrome shadcn-style pill switches (`#FFFFFF` ON track with `#0A0A0A` thumb), optional description & `(?)` hover tooltips
  - `AddSlider` — Smooth mouse/touch slider with white active track & editable monospace value pill
  - `AddDropdown` — Inline single-select & multi-select searchable dropdowns
  - `AddKeybind` — Interactive key listener with `OnPress` trigger
  - `AddColorPicker` — Zero-asset 2D HSV gradient picker + Hue bar + Hex input + presets
  - `AddLabel` & `AddDivider`
  - `Window:Notify(...)` — Stacked bottom-right toast notifications with progress bar
- **Live Themes & Config System** — Built-in presets (`Noir` default `#0A0A0A`/`#171717`/`#FFFFFF`, `CarbonEmerald`, `Midnight`, `Ocean`, `Crimson`), custom theme registration, `luxyX.Flags`, and `ExportConfig()` / `ImportConfig()` JSON support.
- **Dual Distribution** — Use modular `src/` via **Rojo** / Roblox Studio, or load the single-file bundle `dist/main.lua` / `dist/luxyX.luau`.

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
	Size = UDim2.fromOffset(880, 610),
	Theme = "Noir",
	ToggleKey = Enum.KeyCode.RightControl,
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
- `Window:AddOverviewTab({ Title?, Description?, Icon?, Category?, MapName?, UpdateInterval?, ShowUptime?, ShowPlayers?, ShowUserId?, AvatarShape?, ThumbnailType? })`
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
- `Section:AddOverview({ MapName?, UpdateInterval?, ShowUptime?, ShowPlayers?, ShowUserId?, AvatarShape?, ThumbnailType? })`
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
