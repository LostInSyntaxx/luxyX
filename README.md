<p align="center">
  <a href="https://luxyx-docs.pages.dev/">
    <img src="assets/banner.jpg" alt="luxyX — Monochrome Roblox UI Library" width="100%" />
  </a>
</p>

A modern, monochrome open-source **Roblox Luau UI Library** with zero external asset dependencies.

> [!NOTE]
> **luxyX** is under active development. Report bugs or suggest features via GitHub Issues.

## Links

- [Documentation](https://luxyx-docs.pages.dev/docs)
- [Installation](https://luxyx-docs.pages.dev/docs/installation)
- [Library](dist/main.lua)
  ```lua
  local luxyX = loadstring(game:HttpGet('https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/dist/main.lua'))()
  ```
- [Example](main_example.lua)
  ```lua
  loadstring(game:HttpGet('https://raw.githubusercontent.com/LostInSyntaxx/luxyX/refs/heads/main/main_example.lua'))()
  ```

### Floating status bar

The minimized window restore bar reuses the window's existing logo and title, with live FPS/ping values:

```lua
local Window = luxyX:CreateWindow()
```

Minimize the window to show the bar; click anywhere on it to restore the window. The FPS and ping values update while it is minimized.

## License

Released under the [MIT License](LICENSE).
