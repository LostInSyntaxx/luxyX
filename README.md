<p align="center">
  <a href="https://luxyx-docs.pages.dev/">
    <img src="assets/banner.jpg" alt="luxyX — Monochrome Roblox UI Library" width="100%" />
  </a>
</p>

A modern, monochrome open-source **Roblox Luau UI Library** engineered for speed, clarity, and zero external asset dependencies.

> [!NOTE]
> **luxyX** is under active development. New components, themes, and telemetry improvements are added regularly — feel free to open an issue or PR if you spot a bug or have an idea.

> [!TIP]
> Includes a built-in **Bento Overview Dashboard** (`Window:AddOverviewTab()`), 5 live themes (`Noir`, `CarbonEmerald`, `Midnight`, `Ocean`, `Crimson`), 35+ procedural vector icons, and JSON Flag config serialization.

---

## Links

- [Documentation](https://luxyx-docs.pages.dev/docs) — Official **luxyX** documentation website ([luxyx-docs.pages.dev](https://luxyx-docs.pages.dev/))
- [Installation](https://luxyx-docs.pages.dev/docs/installation) — Load via `loadstring`, Roblox Studio `ModuleScript`, or Rojo
- [Overview Dashboard](https://luxyx-docs.pages.dev/docs/overview) — Live FPS, Ping sparklines, Map banner & Roblox Avatar
- [Library](dist/main.lua)
  ```lua
  local luxyX = loadstring(game:HttpGet('https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/dist/main.lua'))()
  ```
- [Example](main_example.lua)
  ```lua
  loadstring(game:HttpGet('https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/main_example.lua'))()
  ```

---

## Development

- **Rojo**: Run `rojo serve default.project.json` to sync modular `src/` into Roblox Studio.
- **Bundler**: Run `.\scripts\bundle.ps1` to compile `src/` into single-file `dist/luxyX.luau` & `dist/main.lua`.
- **Docs Site**: Run `cd docs && bun run dev` to preview the documentation website locally.

---

## Credits

Built with open-source tools and inspiration from modern developer interfaces:

- [Roblox Luau](https://luau.org/) — Core UI library & procedural vector icon engine
- [Next.js](https://nextjs.org/) & [Bun](https://bun.sh/) — Documentation website (`docs/`)
- [Lucide Icons](https://lucide.dev/) — Documentation UI icons

---

## License

Released under the [MIT License](LICENSE).
