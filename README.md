<div align="center">

<img src="docs/public/logo.png" alt="luxyX Logo" width="110" />

# luxyX

**A modern, monochrome Roblox Luau UI Library — engineered for speed.**

[![License: MIT](https://img.shields.io/badge/License-MIT-ffffff?style=flat-square&labelColor=0a0a0a)](LICENSE)
[![Roblox Luau](https://img.shields.io/badge/Roblox-Luau-38bdf8?style=flat-square&labelColor=0a0a0a)](src/init.luau)
[![Docs](https://img.shields.io/badge/Docs-Next.js-fafafa?style=flat-square&labelColor=0a0a0a)](docs)

[Documentation](docs) · [Installation](#installation) · [Quick Start](#quick-start) · [Examples](examples)

</div>

---

## Documentation Website

Full interactive documentation, live UI preview, component API tables, icon gallery, and Luau code snippets are available in the **luxyX Docs** website (`docs/`):

> **Tip:** Replace the link below with your deployed URL (Vercel / GitHub Pages / Cloudflare Pages):
> `https://your-luxyx-docs-url.com`

Run the documentation site locally with [Bun](https://bun.sh):

```bash
cd docs
bun install
bun run dev
```

Build static export (`docs/out/`):

```bash
cd docs
bun run build
```

---

## Highlights

- **Bento Overview Dashboard** — Built-in `Window:AddOverviewTab()` & `Section:AddOverview()` featuring a Hero Welcome Banner, Roblox Avatar profile with live character status, 16:9 Map Thumbnail banner, Session Timer & Server Players, and Live FPS / Ping with 18-bar sparkline graphs.
- **Noir Workspace Shell** — Collapsible sidebar rail (`216px` ↔ `62px` icon rail), live global search, breadcrumb header, floating restore dock, drag & resize, and `RightControl` toggle key.
- **12+ Production Elements** — `Overview`, `StatGrid`, `InfoCard`, `Button`, `Input`, `Toggle`, `Slider`, `Dropdown` (single & searchable multi-select), `Keybind`, `ColorPicker`, `Label`, `Divider`, and stacked `Notification` toasts.
- **5 Live Themes** — Switch instantly between `Noir`, `CarbonEmerald`, `Midnight`, `Ocean`, and `Crimson`, or register custom palettes with `luxyX:RegisterTheme()`.
- **35+ Procedural Vector Icons** — Zero-dependency geometric icons built with native Roblox Frames + custom `rbxassetid://` registration.
- **JSON Flag Configs** — Serialize and restore all flagged components in one line via `luxyX:ExportConfig()` and `luxyX:ImportConfig()`.

---

## Installation

### 1. Load via `loadstring`

Load the bundled library directly into your script:

```lua
local luxyX = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/dist/main.lua"
))()
```

Or run the live showcase demo directly:

```lua
loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/main_example.lua"
))()
```

### 2. Roblox Studio (`ModuleScript`)

1. Copy the contents of [`dist/luxyX.luau`](dist/luxyX.luau).
2. Create a `ModuleScript` named `luxyX` inside `ReplicatedStorage`.
3. Require it from any `LocalScript`:
   ```lua
   local ReplicatedStorage = game:GetService("ReplicatedStorage")
   local luxyX = require(ReplicatedStorage:WaitForChild("luxyX"))
   ```

### 3. Rojo (Modular Development)

```bash
rojo serve default.project.json
```

After editing files in `src/`, rebuild `dist/luxyX.luau` and `dist/main.lua` with the zero-dependency PowerShell bundler:

```powershell
.\scripts\bundle.ps1
```

---

## Quick Start

```lua
local luxyX = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/dist/main.lua"
))()

local Window = luxyX:CreateWindow({
	Title = "luxyX",
	Badge = "Noir",
	Subtitle = "UI Library",
	Size = UDim2.fromOffset(920, 620),
	Theme = "Noir",
	ToggleKey = Enum.KeyCode.RightControl,
})

-- Built-in Bento Overview Tab (Avatar, FPS, Ping, Map Banner)
local OverviewTab = Window:AddOverviewTab({
	Title = "Overview",
	Category = "Workspace",
	BrandText = "LUXYX / OVERVIEW",
	ExperienceBadge = "IN GAME",
})

local MainTab = Window:AddTab({
	Title = "Main",
	Description = "Controls and automation",
	Icon = "sliders",
	Category = "Workspace",
})

local Section = MainTab:AddSection({
	Title = "Controls",
	Icon = "zap",
	Side = "Full",
})

Section:AddToggle({
	Title = "Auto Farm",
	Default = false,
	Flag = "AutoFarm",
	Callback = function(enabled)
		print("Auto Farm:", enabled)
	end,
})

Window:SelectTab(OverviewTab)
```

For full API options and examples for every component, check the **[Documentation Website](docs)** or [`main_example.lua`](main_example.lua).

---

## Project Structure

```text
luxyX/
├── src/            # Modular Luau library source (Core, Components, Layout, Overlays)
├── dist/           # Single-file bundles (luxyX.luau & main.lua)
├── docs/           # Next.js 16 + Tailwind CSS documentation website
├── examples/       # Roblox Studio demo scripts (PartyDemo & QuickStart)
├── scripts/        # Zero-dependency PowerShell bundler (bundle.ps1)
└── main_example.lua
```

---

## License

Released under the [MIT License](LICENSE). Free for personal, commercial, and open-source Roblox projects.
