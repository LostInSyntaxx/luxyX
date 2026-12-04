# Contributing to luxyX

Thank you for considering contributing to **luxyX**!

## Project Structure

- `src/` — Modular Luau source files (compatible with Rojo & Roblox Studio)
  - `src/Core/` — Theme registry, Signals/Maid, UI helpers, and Procedural Icons
  - `src/Layout/` — Window, Tab, and Collapsible Section layout engine
  - `src/Components/` — Individual UI components
  - `src/Overlays/` — Floating Tooltip and Toast Notification layers
- `scripts/bundle.ps1` — Zero-dependency bundler that compiles `src/` into `dist/luxyX.luau`
- `dist/luxyX.luau` — Auto-generated single-file distribution (do not edit directly)
- `examples/` — Showcase scripts (`PartyDemo.luau`, `QuickStart.luau`)

## Making Changes

1. Edit source modules inside `src/`.
2. Keep `require(...)` statements using the `ROOT` convention (`local ROOT = script.Parent.Parent`, `require(ROOT.Core.Theme)`).
3. Run the bundler before opening a Pull Request so `dist/luxyX.luau` stays in sync:
   ```powershell
   .\scripts\bundle.ps1
   ```
4. Test both the modular Rojo build and the single-file bundle inside Roblox Studio.
5. Follow the MIT License terms and keep all UI components free of broken third-party asset dependencies.
