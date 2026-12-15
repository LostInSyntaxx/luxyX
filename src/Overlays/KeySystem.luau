--!strict
--[[
	luxyX - Overlays/KeySystem.luau
	v2.0 Monochrome Noir Key System verification modal.
	Supports:
	- KeyValidator(key) -> (boolean, string?) function (plus Verify / Key string or table)
	- Thumbnail = { Image = "rbxassetid://...", Title = "VIP Member", Width = 200 } side panel
	- URL / KeyUrl "Get Key" clipboard button
	- SaveKey with Window.Folder -> "[Folder]/[LocalPlayer.Name].key" (via makefolder/readfile/writefile)
	- Optional API table for external verification services
	- Draggable Noir modal, invalid-key shake animation, and live theme bindings
]]

local Players = game:GetService("Players")

local ROOT = script.Parent.Parent
local Utility = require(ROOT.Core.Utility)
local Theme = require(ROOT.Core.Theme)
local Icons = require(ROOT.Core.Icons)

export type KeyValidator = (inputKey: string) -> (boolean, string?)

export type KeyThumbnailOptions = {
	Image: string | number,
	Title: string?,
	Width: number?,
}

export type KeySystemOptions = {
	Enabled: boolean?,
	Title: string?,
	Subtitle: string?,
	Note: string?,
	Placeholder: string?,
	KeyValidator: KeyValidator?,
	Verify: KeyValidator?,
	Key: (string | { string } | KeyValidator)?,
	Keys: { string }?,
	URL: string?,
	KeyUrl: string?,
	GetKeyText: string?,
	VerifyText: string?,
	SaveKey: boolean?,
	Folder: string?,
	FileName: string?,
	Thumbnail: KeyThumbnailOptions?,
	API: { any }?,
	OnSuccess: ((key: string) -> ())?,
	OnFail: ((inputKey: string, reason: string?) -> ())?,
	OnClose: (() -> ())?,
}

local KeySystem = {}
KeySystem.__index = KeySystem

local function getEnvFunc(name: string): ((...any) -> ...any)?
	local env = (getfenv :: any)()
	if type(env) == "table" and type(env[name]) == "function" then
		return env[name]
	end
	if type(_G) == "table" and type((_G :: any)[name]) == "function" then
		return (_G :: any)[name]
	end
	return nil
end

local function resolveImageAsset(img: (string | number)?): string
	if type(img) == "number" then
		return "rbxassetid://" .. tostring(img)
	end
	if type(img) == "string" then
		if img:match("^rbxassetid://") or img:match("^rbxthumb://") or img:match("^rbxasset://") then
			return img
		end
		if img:match("^%d+$") then
			return "rbxassetid://" .. img
		end
		return img
	end
	return ""
end

local function resolveKeyFilePath(options: KeySystemOptions, windowFolder: string?): (string, string?)
	if options.FileName and options.FileName ~= "" then
		return options.FileName, nil
	end
	local folder = options.Folder or windowFolder
	local playerName = if Players.LocalPlayer then Players.LocalPlayer.Name else "Player"
	if folder and folder ~= "" then
		return string.format("%s/%s.key", folder, playerName), folder
	end
	return string.format("luxyX_%s.key", playerName), nil
end

local function tryReadSavedKey(filePath: string): string?
	local isfileFn = getEnvFunc("isfile")
	local readfileFn = getEnvFunc("readfile")
	if not isfileFn or not readfileFn then
		return nil
	end
	local okExists, exists = pcall(isfileFn, filePath)
	if not okExists or not exists then
		return nil
	end
	local okRead, content = pcall(readfileFn, filePath)
	if okRead and type(content) == "string" then
		local trimmed = content:match("^%s*(.-)%s*$")
		if trimmed and trimmed ~= "" then
			return trimmed
		end
	end
	return nil
end

local function tryWriteSavedKey(filePath: string, folder: string?, keyValue: string): boolean
	local writefileFn = getEnvFunc("writefile")
	if not writefileFn then
		return false
	end
	if folder and folder ~= "" then
		local isfolderFn = getEnvFunc("isfolder")
		local makefolderFn = getEnvFunc("makefolder")
		if makefolderFn then
			local exists = false
			if isfolderFn then
				local okCheck, res = pcall(isfolderFn, folder)
				exists = okCheck and res == true
			end
			if not exists then
				pcall(makefolderFn, folder)
			end
		end
	end
	local ok = pcall(writefileFn, filePath, keyValue)
	return ok
end

local function tryCopyClipboard(text: string): boolean
	local copyFn = getEnvFunc("setclipboard") or getEnvFunc("toclipboard") or getEnvFunc("set_clipboard")
	if not copyFn then
		return false
	end
	local ok = pcall(copyFn, text)
	return ok
end

local function runValidatorFn(fn: KeyValidator, trimmed: string): (boolean, string?)
	local ok, valid, customMsg = pcall(fn, trimmed)
	if not ok then
		return false, "Verification error: " .. tostring(valid)
	end
	if valid then
		return true, customMsg
	end
	return false, (if type(customMsg) == "string" and customMsg ~= "" then customMsg else "Invalid key. Please try again.")
end

function KeySystem.Validate(options: KeySystemOptions, inputKey: string): (boolean, string?)
	local trimmed = (inputKey or ""):match("^%s*(.-)%s*$") or ""
	if trimmed == "" then
		return false, "Please enter a key first."
	end

	-- 1. KeyValidator (primary recommended API) or Verify alias
	local validatorFn = options.KeyValidator or options.Verify
	if type(validatorFn) == "function" then
		return runValidatorFn(validatorFn, trimmed)
	end

	-- 2. External API services array (if provided with Verify / KeyValidator callbacks)
	if type(options.API) == "table" and #options.API > 0 then
		local lastErr: string? = nil
		for _, service in ipairs(options.API) do
			if type(service) == "table" then
				local svcFn = service.KeyValidator or service.Verify or service.Validate
				if type(svcFn) == "function" then
					local ok, msg = runValidatorFn(svcFn, trimmed)
					if ok then
						return true, msg
					end
					lastErr = msg
				end
			elseif type(service) == "function" then
				local ok, msg = runValidatorFn(service, trimmed)
				if ok then
					return true, msg
				end
				lastErr = msg
			end
		end
		return false, lastErr or "Invalid key. Please try again."
	end

	-- 3. Key (function, string, or table) / Keys fallback
	local keySpec = options.Key
	if type(keySpec) == "function" then
		return runValidatorFn(keySpec, trimmed)
	end

	if type(keySpec) == "string" then
		if trimmed == keySpec then
			return true, nil
		end
		return false, "Invalid key. Please try again."
	end

	local list: { string }? = if type(keySpec) == "table" then keySpec :: { string } else options.Keys
	if type(list) == "table" then
		for _, validKey in ipairs(list) do
			if trimmed == tostring(validKey) then
				return true, nil
			end
		end
		return false, "Invalid key. Please try again."
	end

	return true, nil
end

function KeySystem.TryAutoUnlock(options: KeySystemOptions, windowFolder: string?): (boolean, string?)
	if options.SaveKey ~= true then
		return false, nil
	end
	local filePath = resolveKeyFilePath(options, windowFolder)
	local saved = tryReadSavedKey(filePath)
	if not saved then
		return false, nil
	end
	local ok = KeySystem.Validate(options, saved)
	if ok then
		return true, saved
	end
	return false, nil
end

function KeySystem.Show(
	screenGui: ScreenGui,
	options: KeySystemOptions,
	maid: any,
	windowTitle: string,
	windowFolder: string?,
	onUnlocked: (key: string) -> (),
	onCancelled: (() -> ())?
)
	local opts = options or {}
	local saveKey = opts.SaveKey == true
	local filePath, folderToEnsure = resolveKeyFilePath(opts, windowFolder)
	local keyUrl = opts.URL or opts.KeyUrl
	local hasKeyUrl = type(keyUrl) == "string" and keyUrl ~= ""

	local thumbOpts = opts.Thumbnail
	local hasThumbnail = type(thumbOpts) == "table" and thumbOpts.Image ~= nil and tostring(thumbOpts.Image) ~= ""
	local thumbWidth = if hasThumbnail and thumbOpts and thumbOpts.Width
		then math.clamp(thumbOpts.Width, 140, 280)
		else 200
	local formWidth = 400
	local modalWidth = if hasThumbnail then (thumbWidth + formWidth) else 420

	-- Dimmed backdrop overlay
	local overlay = Utility.Create("Frame", {
		Name = "KeySystemOverlay",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		ZIndex = 140,
		Parent = screenGui,
	})

	-- Elevated #171717 Key Modal Card
	local modal = Utility.Create("Frame", {
		Name = "KeySystemModal",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(modalWidth, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ClipsDescendants = true,
		ZIndex = 141,
		ThemeBind = {
			BackgroundColor3 = "Surface",
		},
		Parent = overlay,
	})
	Utility.Corner(modal, 14)
	Utility.Stroke(modal, "WindowBorder", 1)

	-- Responsive scaling for narrow/short mobile screens
	local modalScale = Utility.Create("UIScale", {
		Name = "ResponsiveScale",
		Scale = 1,
		Parent = modal,
	})
	local function updateModalScale()
		local cam = workspace.CurrentCamera
		local vp = if cam and cam.ViewportSize.X > 0 then cam.ViewportSize else Vector2.new(1280, 720)
		local scaleX = math.min(1, (vp.X - 24) / math.max(1, modalWidth))
		local scaleY = math.min(1, (vp.Y - 24) / 380)
		modalScale.Scale = math.clamp(math.min(scaleX, scaleY), 0.55, 1)
	end
	updateModalScale()
	local cam = workspace.CurrentCamera
	if cam then
		maid:GiveTask(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateModalScale))
	end

	-- Optional Left Thumbnail Panel (matches Thumbnail = { Image, Title, Width })
	if hasThumbnail and thumbOpts then
		local thumbPanel = Utility.Create("Frame", {
			Name = "ThumbnailPanel",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(0, thumbWidth, 1, 0),
			ClipsDescendants = true,
			ZIndex = 142,
			ThemeBind = {
				BackgroundColor3 = "InsetBackground",
			},
			Parent = modal,
		})

		Utility.Create("ImageLabel", {
			Name = "ThumbnailImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = resolveImageAsset(thumbOpts.Image),
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 142,
			Parent = thumbPanel,
		})

		-- Subtle dark gradient at bottom so Thumbnail.Title is always readable
		local shade = Utility.Create("Frame", {
			Name = "ThumbnailShade",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.35,
			ZIndex = 143,
			Parent = thumbPanel,
		})
		Utility.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.85),
				NumberSequenceKeypoint.new(0.55, 0.65),
				NumberSequenceKeypoint.new(1, 0.10),
			}),
			Parent = shade,
		})

		if thumbOpts.Title and thumbOpts.Title ~= "" then
			Utility.Create("TextLabel", {
				Name = "ThumbnailTitle",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 14, 1, -14),
				Size = UDim2.new(1, -28, 0, 22),
				BackgroundTransparency = 1,
				Text = thumbOpts.Title,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				FontFace = Theme.Fonts.Bold,
				TextColor3 = Color3.fromRGB(250, 250, 250),
				ZIndex = 144,
				Parent = thumbPanel,
			})
		end

		-- Vertical divider between Thumbnail and Form
		Utility.Create("Frame", {
			Name = "ThumbnailDivider",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, 1, 1, 0),
			ZIndex = 145,
			ThemeBind = {
				BackgroundColor3 = "Divider",
			},
			Parent = thumbPanel,
		})
	end

	-- Right (or Full) Form Column
	local formPanel = Utility.Create("Frame", {
		Name = "FormPanel",
		Position = UDim2.fromOffset(if hasThumbnail then thumbWidth else 0, 0),
		Size = UDim2.new(1, if hasThumbnail then -thumbWidth else 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 142,
		Parent = modal,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		Parent = formPanel,
	})

	-- Header Bar (draggable)
	local header = Utility.Create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 56),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 142,
		Parent = formPanel,
	})
	Utility.Padding(header, 0, 14, 0, 16)

	local iconBadge = Utility.Create("Frame", {
		Name = "KeyIconBadge",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		ZIndex = 143,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = header,
	})
	Utility.Corner(iconBadge, 8)
	Utility.Stroke(iconBadge, "InsetBorder", 1)

	local keyIcon = Icons.Create("key", 15, Theme.Current.TextPrimary, iconBadge)
	keyIcon.Container.AnchorPoint = Vector2.new(0.5, 0.5)
	keyIcon.Container.Position = UDim2.fromScale(0.5, 0.5)
	keyIcon.Container.ZIndex = 144

	local titleStack = Utility.Create("Frame", {
		Name = "TitleStack",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 44, 0.5, 0),
		Size = UDim2.new(1, -80, 0, 34),
		BackgroundTransparency = 1,
		ZIndex = 143,
		Parent = header,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 1),
		Parent = titleStack,
	})

	Utility.Create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = opts.Title or windowTitle or "Key System",
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 1,
		ZIndex = 143,
		ThemeBind = {
			TextColor3 = "TextPrimary",
		},
		Parent = titleStack,
	})

	Utility.Create("TextLabel", {
		Name = "Subtitle",
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = opts.Subtitle or "Key System",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		FontFace = Theme.Fonts.Regular,
		LayoutOrder = 2,
		ZIndex = 143,
		ThemeBind = {
			TextColor3 = "TextSecondary",
		},
		Parent = titleStack,
	})

	local closeBtn = Utility.Create("TextButton", {
		Name = "CloseButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		Text = "",
		ZIndex = 143,
		ThemeBind = {
			BackgroundColor3 = "InsetBackground",
		},
		Parent = header,
	})
	Utility.Corner(closeBtn, 7)
	Utility.Stroke(closeBtn, "InsetBorder", 1)

	local closeIcon = Icons.Create("x", 11, Theme.Current.TextSecondary, closeBtn)
	closeIcon.Container.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Container.Position = UDim2.fromScale(0.5, 0.5)
	closeIcon.Container.ZIndex = 144

	-- Header Divider
	Utility.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 1),
		LayoutOrder = 2,
		ZIndex = 142,
		ThemeBind = {
			BackgroundColor3 = "Divider",
		},
		Parent = formPanel,
	})

	-- Body
	local body = Utility.Create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		ZIndex = 142,
		Parent = formPanel,
	})
	Utility.Padding(body, 16, 16, 16, 16)
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
		Parent = body,
	})

	-- Optional Note Card
	if opts.Note and opts.Note ~= "" then
		local noteCard = Utility.Create("Frame", {
			Name = "NoteCard",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
			ZIndex = 143,
			ThemeBind = {
				BackgroundColor3 = "InsetBackground",
			},
			Parent = body,
		})
		Utility.Corner(noteCard, 8)
		Utility.Stroke(noteCard, "InsetBorder", 1)
		Utility.Padding(noteCard, 10, 12, 10, 12)

		Utility.Create("TextLabel", {
			Name = "NoteText",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = opts.Note,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			FontFace = Theme.Fonts.Regular,
			ZIndex = 144,
			ThemeBind = {
				TextColor3 = "TextSecondary",
			},
			Parent = noteCard,
		})
	end

	-- Key Input Field
	local inputGroup = Utility.Create("Frame", {
		Name = "InputGroup",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ZIndex = 143,
		Parent = body,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = inputGroup,
	})

	Utility.Create("TextLabel", {
		Name = "InputLabel",
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = "ACCESS KEY",
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.SemiBold,
		LayoutOrder = 1,
		ZIndex = 143,
		ThemeBind = {
			TextColor3 = "TextMuted",
		},
		Parent = inputGroup,
	})

	local inputBoxWrap = Utility.Create("Frame", {
		Name = "InputWrap",
		Size = UDim2.new(1, 0, 0, 38),
		LayoutOrder = 2,
		ZIndex = 143,
		ThemeBind = {
			BackgroundColor3 = "InputBackground",
		},
		Parent = inputGroup,
	})
	Utility.Corner(inputBoxWrap, 9)
	local inputStroke = Utility.Stroke(inputBoxWrap, "InputBorder", 1)
	Utility.Padding(inputBoxWrap, 0, 12, 0, 12)

	local textBox = Utility.Create("TextBox", {
		Name = "KeyTextBox",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = opts.Placeholder or "Enter your key...",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		FontFace = Theme.Fonts.Mono,
		ZIndex = 144,
		ThemeBind = {
			TextColor3 = "TextPrimary",
			PlaceholderColor3 = "TextMuted",
		},
		Parent = inputBoxWrap,
	})

	-- Live Status Message
	local statusLabel = Utility.Create("TextLabel", {
		Name = "StatusMessage",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = "",
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = Theme.Fonts.Medium,
		Visible = false,
		LayoutOrder = 3,
		ZIndex = 143,
		TextColor3 = Theme.Current.TextSecondary,
		Parent = body,
	})

	-- Action Buttons Row
	local actionsRow = Utility.Create("Frame", {
		Name = "ActionsRow",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
		ZIndex = 143,
		Parent = body,
	})
	Utility.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = actionsRow,
	})

	local getKeyBtn: TextButton? = nil
	if hasKeyUrl then
		getKeyBtn = Utility.Create("TextButton", {
			Name = "GetKeyButton",
			Size = UDim2.new(0.42, -5, 1, 0),
			Text = opts.GetKeyText or "Get Key",
			TextSize = 13,
			FontFace = Theme.Fonts.SemiBold,
			LayoutOrder = 1,
			ZIndex = 144,
			ThemeBind = {
				BackgroundColor3 = "InsetBackground",
				TextColor3 = "TextPrimary",
			},
			Parent = actionsRow,
		})
		Utility.Corner(getKeyBtn :: TextButton, 9)
		local getKeyStroke = Utility.Stroke(getKeyBtn :: TextButton, "CardBorder", 1)

		maid:GiveTask((getKeyBtn :: TextButton).MouseEnter:Connect(function()
			Utility.Tween(getKeyBtn :: TextButton, { BackgroundColor3 = Theme.Current.InsetHover }, Utility.TweenFast)
			Utility.Tween(getKeyStroke, { Color = Theme.Current.CardBorderHover }, Utility.TweenFast)
		end))
		maid:GiveTask((getKeyBtn :: TextButton).MouseLeave:Connect(function()
			Utility.Tween(getKeyBtn :: TextButton, { BackgroundColor3 = Theme.Current.InsetBackground }, Utility.TweenFast)
			Utility.Tween(getKeyStroke, { Color = Theme.Current.CardBorder }, Utility.TweenFast)
		end))
	end

	local verifyBtn = Utility.Create("TextButton", {
		Name = "VerifyButton",
		Size = if hasKeyUrl then UDim2.new(0.58, -5, 1, 0) else UDim2.fromScale(1, 1),
		Text = opts.VerifyText or "Submit",
		TextSize = 13,
		FontFace = Theme.Fonts.Bold,
		LayoutOrder = 2,
		ZIndex = 144,
		ThemeBind = {
			BackgroundColor3 = "ButtonBackground",
			TextColor3 = "ButtonText",
		},
		Parent = actionsRow,
	})
	Utility.Corner(verifyBtn, 9)

	Utility.MakeDraggable(header, modal, maid)

	local busy = false
	local closed = false

	local function setStatus(msg: string, color: Color3)
		statusLabel.Text = msg
		statusLabel.TextColor3 = color
		statusLabel.Visible = msg ~= ""
	end

	local function shakeModal()
		local basePos = modal.Position
		task.spawn(function()
			local offsets = { -8, 8, -5, 5, -2, 0 }
			for _, dx in ipairs(offsets) do
				if closed or not modal.Parent then
					return
				end
				modal.Position = UDim2.new(basePos.X.Scale, basePos.X.Offset + dx, basePos.Y.Scale, basePos.Y.Offset)
				task.wait(0.03)
			end
			if not closed and modal.Parent then
				modal.Position = basePos
			end
		end)
	end

	local function submitKey()
		if busy or closed then
			return
		end
		busy = true
		verifyBtn.Text = "Checking..."
		setStatus("Validating key...", Theme.Current.TextSecondary)

		local rawInput = textBox.Text
		task.spawn(function()
			local valid, msg = KeySystem.Validate(opts, rawInput)
			if closed then
				return
			end
			if valid then
				local trimmed = rawInput:match("^%s*(.-)%s*$") or rawInput
				if saveKey then
					tryWriteSavedKey(filePath, folderToEnsure, trimmed)
				end
				setStatus(msg or "Key verified! Unlocking...", Theme.Current.Success)
				Utility.Tween(inputStroke, { Color = Theme.Current.Success }, Utility.TweenFast)
				task.wait(0.28)
				if closed then
					return
				end
				closed = true
				overlay:Destroy()
				if opts.OnSuccess then
					Utility.SafeCall(opts.OnSuccess, trimmed)
				end
				onUnlocked(trimmed)
			else
				busy = false
				verifyBtn.Text = opts.VerifyText or "Submit"
				setStatus(msg or "Invalid key. Please try again.", Theme.Current.Danger)
				Utility.Tween(inputStroke, { Color = Theme.Current.Danger }, Utility.TweenFast)
				shakeModal()
				if opts.OnFail then
					Utility.SafeCall(opts.OnFail, rawInput, msg)
				end
			end
		end)
	end

	maid:GiveTask(textBox.Focused:Connect(function()
		Utility.Tween(inputStroke, { Color = Theme.Current.InputFocusBorder }, Utility.TweenFast)
	end))
	maid:GiveTask(textBox.FocusLost:Connect(function(enterPressed: boolean)
		Utility.Tween(inputStroke, { Color = Theme.Current.InputBorder }, Utility.TweenFast)
		if enterPressed then
			submitKey()
		end
	end))

	maid:GiveTask(verifyBtn.MouseEnter:Connect(function()
		Utility.Tween(verifyBtn, { BackgroundColor3 = Theme.Current.ButtonHover }, Utility.TweenFast)
	end))
	maid:GiveTask(verifyBtn.MouseLeave:Connect(function()
		Utility.Tween(verifyBtn, { BackgroundColor3 = Theme.Current.ButtonBackground }, Utility.TweenFast)
	end))
	maid:GiveTask(verifyBtn.MouseButton1Click:Connect(submitKey))

	if getKeyBtn and hasKeyUrl then
		maid:GiveTask(getKeyBtn.MouseButton1Click:Connect(function()
			local copied = tryCopyClipboard(keyUrl :: string)
			if copied then
				setStatus("Key link copied to clipboard!", Theme.Current.Success)
			else
				setStatus("Key link: " .. (keyUrl :: string), Theme.Current.Info)
			end
		end))
	end

	maid:GiveTask(closeBtn.MouseEnter:Connect(function()
		Utility.Tween(closeBtn, { BackgroundColor3 = Theme.Current.SurfaceHover }, Utility.TweenFast)
		closeIcon:SetColor(Theme.Current.TextPrimary, true)
	end))
	maid:GiveTask(closeBtn.MouseLeave:Connect(function()
		Utility.Tween(closeBtn, { BackgroundColor3 = Theme.Current.InsetBackground }, Utility.TweenFast)
		closeIcon:SetColor(Theme.Current.TextSecondary, true)
	end))
	maid:GiveTask(closeBtn.MouseButton1Click:Connect(function()
		if closed then
			return
		end
		closed = true
		overlay:Destroy()
		if opts.OnClose then
			Utility.SafeCall(opts.OnClose)
		end
		if onCancelled then
			onCancelled()
		end
	end))

	maid:GiveTask(Theme.Changed:Connect(function(palette)
		keyIcon:SetColor(palette.TextPrimary, false)
		closeIcon:SetColor(palette.TextSecondary, false)
	end))

	maid:GiveTask(overlay)

	modal.Position = UDim2.new(0.5, 0, 0.5, 16)
	Utility.Tween(modal, { Position = UDim2.fromScale(0.5, 0.5) }, Utility.TweenBounce)

	return overlay
end

return KeySystem
