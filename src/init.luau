--!strict
--[[
	luxyX - Open Source Roblox UI Library
	License: MIT

	A modern, dark dashboard-style Roblox UI Library featuring:
	- macOS-inspired window with title, pill badge, traffic lights, drag & resize
	- Scrollable horizontal icon tab bar
	- Collapsible Full-width and 2-Column split sections
	- Stat Cards Grid, Status/Info Cards, Action Buttons, Inputs, Toggles with (?) Tooltips,
	  Sliders, Searchable Single/Multi Dropdowns, Keybinds, HSV Color Pickers, and Toasts
	- Live theme presets + JSON Flag/Config Export & Import
]]

local HttpService = game:GetService("HttpService")

local ROOT = script
local Signal = require(ROOT.Core.Signal)
local Theme = require(ROOT.Core.Theme)
local Utility = require(ROOT.Core.Utility)
local Icons = require(ROOT.Core.Icons)
local KeySystem = require(ROOT.Overlays.KeySystem)
local Window = require(ROOT.Layout.Window)
local StatusBar = require(ROOT.Overlays.StatusBar)

local luxyX = {}
luxyX.Version = "2.0.0"
luxyX.Flags = {} :: { [string]: any }
luxyX.Theme = Theme
luxyX.Icons = Icons
luxyX.Signal = Signal
luxyX.Utility = Utility
luxyX.KeySystem = KeySystem
luxyX._windows = {} :: { any }

function luxyX:CreateWindow(options: Window.WindowOptions?)
	local win = Window.new(options or {}, self)
	table.insert(self._windows, win)
	return win
end

function luxyX:CreateStatusBar(options: StatusBar.StatusBarOptions?)
	return StatusBar.new(options)
end

function luxyX:SetTheme(themeOrName: string | { [string]: Color3 })
	Theme.Set(themeOrName)
end

function luxyX:RegisterTheme(name: string, palette: { [string]: Color3 })
	Theme.Register(name, palette)
end

function luxyX:GetThemes(): { string }
	return Theme.GetNames()
end

function luxyX:GetFlag(flagName: string): any
	local entry = self.Flags[flagName]
	return if entry then entry.Value else nil
end

function luxyX:SetFlag(flagName: string, value: any, silent: boolean?)
	local entry = self.Flags[flagName]
	if entry and type(entry.SetValue) == "function" then
		entry:SetValue(value, silent)
	end
end

-- Serialize all registered flags to JSON string (safe for DataStore or file saving)
function luxyX:ExportConfig(): string
	local payload: { [string]: any } = {}
	for flagName, entry in pairs(self.Flags) do
		local kind = entry.Type
		local val = entry.Value
		if kind == "ColorPicker" and typeof(val) == "Color3" then
			payload[flagName] = Utility.ColorToHex(val)
		elseif kind == "Keybind" then
			payload[flagName] = if typeof(val) == "EnumItem" then (val :: Enum.KeyCode).Name else "None"
		else
			payload[flagName] = val
		end
	end
	return HttpService:JSONEncode(payload)
end

-- Restore registered flags from a JSON config string
function luxyX:ImportConfig(jsonString: string, silent: boolean?): (boolean, string?)
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(jsonString)
	end)
	if not ok or type(decoded) ~= "table" then
		return false, "Invalid JSON config"
	end

	for flagName, value in pairs(decoded) do
		local entry = self.Flags[flagName]
		if entry and type(entry.SetValue) == "function" then
			pcall(function()
				entry:SetValue(value, silent)
			end)
		end
	end

	return true, nil
end

function luxyX:DestroyAll()
	for i = #self._windows, 1, -1 do
		local win = self._windows[i]
		self._windows[i] = nil
		if win and type(win.Destroy) == "function" then
			win:Destroy()
		end
	end
	table.clear(self.Flags)
end

return luxyX
