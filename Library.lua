local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local LP = Players.LocalPlayer
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local StatsService = game:GetService("Stats")
local isMobile = UIS.TouchEnabled

local T_FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_MED = TweenInfo.new(0.22, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local T_SMOOTH = TweenInfo.new(0.28, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local T_BACK = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local T_SLIDER = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_EDIT = TweenInfo.new(0.32, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

local SEARCH_ICON_ID = "rbxassetid://72296609649861"
local SETTINGS_ICON_ID = "rbxassetid://106205298246017"
local CHEVRON_DOWN_ICON_ID = "rbxassetid://71457658246709"
local CHECK_ICON_ID = "rbxassetid://86817768619372"

local VALID_CHAR_PARTS = {
	HumanoidRootPart = true, Head = true, Torso = true,
	["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
	UpperTorso = true, LowerTorso = true,
	LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
	RightUpperArm = true, RightLowerArm = true, RightHand = true,
	LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
	RightUpperLeg = true, RightLowerLeg = true, RightFoot = true
}

local FIXED_KEYBIND_WIDTH = 38
local FIXED_TOGGLE_KB_WIDTH = 38

local shortKeys = {
	LeftControl = "LC", RightControl = "RC", LeftShift = "LS", RightShift = "RS",
	LeftAlt = "LA", RightAlt = "RA", LeftSuper = "LW", RightSuper = "RW",
	LeftMeta = "LM", RightMeta = "RM",
	Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
	Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
	LeftBracket = "[", RightBracket = "]", Semicolon = ";", Quote = "'",
	Comma = ",", Period = ".", Slash = "/", BackSlash = "\\",
	Minus = "-", Equals = "=", Backquote = "`", Tilde = "~",
	Space = "Spc", Tab = "Tab", CapsLock = "Caps", Escape = "Esc",
	Return = "Ent", Backspace = "Bck", Delete = "Del", Insert = "Ins",
	Home = "Hom", End = "End", PageUp = "PgU", PageDown = "PgD",
	Print = "Prt", ScrollLock = "Scr", Pause = "Pau", NumLock = "Num",
	SysReq = "Sys", Break = "Brk", Clear = "Clr", Menu = "Menu",
	Up = "Up", Down = "Dn", Left = "Lft", Right = "Rgt",
	KeypadZero = "N0", KeypadOne = "N1", KeypadTwo = "N2", KeypadThree = "N3",
	KeypadFour = "N4", KeypadFive = "N5", KeypadSix = "N6", KeypadSeven = "N7",
	KeypadEight = "N8", KeypadNine = "N9", KeypadPeriod = "N.",
	KeypadDivide = "N/", KeypadMultiply = "N*", KeypadMinus = "N-",
	KeypadPlus = "N+", KeypadEnter = "NEnt", KeypadEquals = "N="
}

local FontsList = {}
for _, font in pairs(Enum.Font:GetEnumItems()) do
	if font.Name ~= "Unknown" then
		table.insert(FontsList, font.Name)
	end
end
table.sort(FontsList)

local THEME_DEFAULTS = {
	Accent = Color3.fromRGB(110, 100, 255),
	Background = Color3.fromRGB(24, 23, 35),
	Sidebar = Color3.fromRGB(20, 19, 30),
	Card = Color3.fromRGB(34, 32, 48),
	CardHover = Color3.fromRGB(42, 40, 58),
	Element = Color3.fromRGB(24, 23, 35),
	ElementHover = Color3.fromRGB(32, 31, 45),
	Outlines = Color3.fromRGB(50, 48, 68),
	Input = Color3.fromRGB(16, 15, 23),
	Text = Color3.fromRGB(245, 245, 250),
	TextMuted = Color3.fromRGB(145, 142, 165),
	CloseBtn = Color3.fromRGB(255, 87, 87),
	BackgroundTrans = 0,
	HUDTransparency = 0,
	BgImageTrans = 1,
	CardTrans = 0,
	ElementTrans = 0,
	InputTrans = 0,
	TextFont = "Gotham",
	SubtextFont = "Gotham",
	BackgroundImage = "",
	TogglePosition = "Right",
	InternalOutlines = "Off",
	TopbarAlign = "Right",
	MainOutlineEnabled = false,
	DoubleOutline = false,
	CloseAnimation = 1,
	OpenCloseAnimation = true
}

local function safeClamp(val, minV, maxV)
	if minV > maxV then
		return (minV + maxV) * 0.5
	end
	return math.clamp(val, minV, maxV)
end

local function getFS()
	local g = (getgenv and getgenv()) or _G or {}
	local env = (getfenv and getfenv()) or {}
	return {
		isfolder = isfolder or env.isfolder or g.isfolder,
		makefolder = makefolder or env.makefolder or g.makefolder,
		listfiles = listfiles or listdir or env.listfiles or env.listdir or g.listfiles or g.listdir,
		readfile = readfile or env.readfile or g.readfile,
		writefile = writefile or env.writefile or g.writefile,
		delfile = delfile or deletefile or env.delfile or env.deletefile or g.delfile or g.deletefile
	}
end

local function safeIsFolder(path)
	local fs = getFS()
	if fs.isfolder then
		local s, res = pcall(fs.isfolder, path)
		return s and res
	end
	return false
end

local function safeMakeFolder(path)
	local fs = getFS()
	if fs.makefolder and not safeIsFolder(path) then
		pcall(fs.makefolder, path)
	end
end

local function safeWriteFile(path, content)
	local fs = getFS()
	if fs.writefile then
		return pcall(fs.writefile, path, content)
	end
	return false, "writefile not supported"
end

local function safeReadFile(path)
	local fs = getFS()
	if fs.readfile then
		local s, content = pcall(fs.readfile, path)
		if s then return content end
	end
	return nil
end

local function safeDelFile(path)
	local fs = getFS()
	if fs.delfile then
		return pcall(fs.delfile, path)
	end
	return false
end

local function safeListFiles(folder)
	local fs = getFS()
	if not fs.listfiles then return {} end
	local s, files = pcall(fs.listfiles, folder)
	if s and type(files) == "table" and next(files) ~= nil then return files end
	local s2, files2 = pcall(fs.listfiles, folder .. "/")
	if s2 and type(files2) == "table" and next(files2) ~= nil then return files2 end
	local s3, files3 = pcall(fs.listfiles, "./" .. folder)
	if s3 and type(files3) == "table" and next(files3) ~= nil then return files3 end
	local s4, files4 = pcall(fs.listfiles, "")
	if not s4 or type(files4) ~= "table" then
		s4, files4 = pcall(fs.listfiles)
	end
	if s4 and type(files4) == "table" then
		local matched = {}
		local targetFolder = folder:lower():gsub("[/\\]+$", "")
		for _, f in pairs(files4) do
			local fStr = tostring(f):lower():gsub("\\", "/")
			if fStr:find(targetFolder .. "/", 1, true) then
				table.insert(matched, f)
			end
		end
		if #matched > 0 then return matched end
	end
	if s and type(files) == "table" then return files end
	return {}
end

local function parseAsset(input)
	if input == nil or input == "" then return "" end
	if type(input) == "number" then
		return "rbxthumb://type=Asset&id=" .. tostring(math.floor(input)) .. "&w=420&h=420"
	end
	local str = tostring(input):match("^%s*(.-)%s*$")
	if str == "" then return "" end

	if str:match("^rbxthumb://") or str:match("^rbxasset://") or str:match("^rbxhttp://") then
		return str
	end

	local rbxAssetId = str:match("^rbxassetid://(%d+)")
	if rbxAssetId then
		return "rbxassetid://" .. rbxAssetId
	end

	local webTextureId = str:match("^https?://[%w%.]*roblox%.com/asset/?%?id=(%d+)")
	if webTextureId then
		return "rbxassetid://" .. webTextureId
	end

	if str:match("^[%w_]+://") then
		return str
	end

	local id = str:match("(%d+)")
	if id then
		return "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420"
	end
	return str
end

local function getFirstChar(str)
	if not str or str == "" then return "" end
	for _, code in utf8.codes(str) do
		return string.upper(utf8.char(code))
	end
	return string.upper(string.sub(str, 1, 1))
end

local function formatCleanNumber(val, decimals)
	if math.abs(val) < 10 ^ (-(decimals + 2)) then
		val = 0
	end
	local s = string.format("%." .. decimals .. "f", val)
	if decimals > 0 then
		s = s:gsub("(%..-)0+$", "%1")
		s = s:gsub("%.$", "")
	end
	if s == "-0" then
		s = "0"
	end
	return s
end

local function truncateTwoDots(text, font, size, maxW)
	if not text or text == "" then return "" end
	if maxW <= 10 then return ".." end
	local full = TextService:GetTextSize(text, size, font, Vector2.new(10000, 100))
	if full.X <= maxW then return text end
	local dotsW = TextService:GetTextSize("..", size, font, Vector2.new(10000, 100)).X
	local avail = maxW - dotsW
	if avail <= 0 then return ".." end
	local len = utf8.len(text) or #text
	local lo, hi, bestSub = 1, len, ""
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		local offset = utf8.offset(text, mid + 1)
		local sub = string.sub(text, 1, offset and (offset - 1) or #text)
		local s = TextService:GetTextSize(sub, size, font, Vector2.new(10000, 100))
		if s.X <= avail then
			bestSub = sub
			lo = mid + 1
		else
			hi = mid - 1
		end
	end
	return bestSub .. ".."
end

local function resolveKeycode(value)
	if value == false then return Enum.KeyCode.Unknown end
	if typeof(value) == "EnumItem" and value.EnumType == Enum.KeyCode then return value end
	if type(value) == "string" then
		local name = value:match("^Enum%.KeyCode%.(.+)$") or value
		return Enum.KeyCode[name]
	end
	return nil
end

local function getShortKey(keyObj)
	if not keyObj or keyObj == Enum.KeyCode.Unknown or keyObj == "Unknown" or keyObj == "None" then
		return "None"
	end
	local name = (type(keyObj) == "string") and keyObj or keyObj.Name
	local s = shortKeys[name] or name
	if #s > 4 then
		s = string.sub(s, 1, 3)
	end
	return s
end

local function syncKeyBoxWidth(box, btn, height)
	box.Size = UDim2.new(0, FIXED_TOGGLE_KB_WIDTH, 0, height)
	return FIXED_TOGGLE_KB_WIDTH
end

local function parseDropdownOption(opt, iconMap)
	local name, rawIcon
	if type(opt) == "table" then
		name = tostring(opt.Name or opt.Text or opt.Title or opt[1] or "")
		rawIcon = opt.Icon or opt.Image or opt.Texture or opt.Asset or opt[2]
	else
		name = tostring(opt)
	end
	if (not rawIcon or rawIcon == "") and type(iconMap) == "table" then
		rawIcon = iconMap[name]
	end
	local icon = rawIcon and parseAsset(rawIcon) or ""
	return name, icon
end

local function copyThemeDefaults()
	local t = {}
	for k, v in pairs(THEME_DEFAULTS) do
		t[k] = v
	end
	return t
end

local Library = {}
Library.__index = Library

local function createThemeSystem(ctx)
	local THEME = ctx.THEME
	local themeBindings = {}
	local activeProps = setmetatable({}, { __mode = "k" })
	local activeTweens = setmetatable({}, { __mode = "k" })
	local cornerRegistry = { Main = {}, Element = {}, HUD = {} }
	local strokeRegistry = { Block = {}, Element = {}, MainOutline = {} }
	local doubleOutlines = {}
	local layoutBindings = {
		ToggleBox = {}, ToggleLabel = {}, ComboToggle = {},
		TopbarLayout = {}, TopbarPadding = {}, SearchContainer = {},
		ProfileBlock = {}, CloseBtn = {}, TopbarDesc = {}
	}

	function ctx.PlayTween(obj, tweenInfo, props)
		local map = activeTweens[obj]
		if not map then
			map = {}
			activeTweens[obj] = map
		end
		for prop in pairs(props) do
			local oldTween = map[prop]
			if oldTween then
				oldTween:Cancel()
				map[prop] = nil
			end
		end
		local tween = TS:Create(obj, tweenInfo or T_FAST, props)
		for prop in pairs(props) do
			map[prop] = tween
		end
		tween.Completed:Once(function()
			local curMap = activeTweens[obj]
			if curMap then
				for prop in pairs(props) do
					if curMap[prop] == tween then
						curMap[prop] = nil
					end
				end
			end
		end)
		tween:Play()
		return tween
	end

	local function setProp(obj, themeKey, prop)
		if prop == "Font" then
			pcall(function() obj[prop] = Enum.Font[THEME[themeKey]] end)
		elseif prop == "Image" and themeKey == "BackgroundImage" then
			obj[prop] = parseAsset(THEME[themeKey])
		else
			obj[prop] = THEME[themeKey]
		end
	end

	local function registerOnly(obj, themeKey, prop)
		prop = prop or "BackgroundColor3"
		local map = activeProps[obj]
		if not map then
			map = {}
			activeProps[obj] = map
		end
		if map[prop] == themeKey then return end
		map[prop] = themeKey

		local list = themeBindings[themeKey]
		if not list then
			list = {}
			themeBindings[themeKey] = list
		end
		table.insert(list, { obj = obj, prop = prop })
	end

	function ctx.ApplyTheme(obj, themeKey, prop)
		prop = prop or "BackgroundColor3"
		registerOnly(obj, themeKey, prop)
		setProp(obj, themeKey, prop)
	end

	function ctx.TweenTheme(obj, themeKey, prop, tweenInfo)
		prop = prop or "BackgroundColor3"
		registerOnly(obj, themeKey, prop)
		local targetVal
		if prop == "Font" then
			pcall(function() obj[prop] = Enum.Font[THEME[themeKey]] end)
			return
		elseif prop == "Image" and themeKey == "BackgroundImage" then
			targetVal = parseAsset(THEME[themeKey])
		else
			targetVal = THEME[themeKey]
		end
		if obj[prop] == targetVal then
			local map = activeTweens[obj]
			if map and map[prop] then
				map[prop]:Cancel()
				map[prop] = nil
			end
			return
		end
		ctx.PlayTween(obj, tweenInfo or T_FAST, { [prop] = targetVal })
	end

	local function deriveHoverColor(c, amount)
		local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
		if lum > 0.65 then
			return c:Lerp(Color3.new(0, 0, 0), amount or 0.08)
		else
			return c:Lerp(Color3.new(1, 1, 1), amount or 0.05)
		end
	end

	function ctx.UpdateTheme(themeKey, value)
		THEME[themeKey] = value
		local list = themeBindings[themeKey]
		if list then
			for i = #list, 1, -1 do
				local entry = list[i]
				local obj = entry.obj
				local prop = entry.prop
				local map = obj and activeProps[obj]
				if not obj or not map or map[prop] ~= themeKey then
					table.remove(list, i)
				else
					setProp(obj, themeKey, prop)
				end
			end
		end
		if themeKey == "Element" then
			ctx.UpdateTheme("ElementHover", deriveHoverColor(value, 0.05))
		elseif themeKey == "Card" then
			ctx.UpdateTheme("CardHover", deriveHoverColor(value, 0.05))
		end
	end

	function ctx.RegisterCorner(corner, kind, offset)
		local list = cornerRegistry[kind]
		if not list then return end
		table.insert(list, { corner = corner, offset = offset or 0 })
		local base = kind == "Main" and ctx.MainRadius or (kind == "HUD" and ctx.HUDRadius or ctx.ElementRadius)
		local r = (base == 0 and offset and offset > 0) and 0 or math.max(0, base + (offset or 0))
		corner.CornerRadius = UDim.new(0, r)
	end

	function ctx.UpdateCorners(kind, radius)
		if kind == "Main" then ctx.MainRadius = radius
		elseif kind == "HUD" then ctx.HUDRadius = radius
		else ctx.ElementRadius = radius end
		local list = cornerRegistry[kind]
		if not list then return end
		for i = #list, 1, -1 do
			local item = list[i]
			if not item.corner or not item.corner.Parent then
				table.remove(list, i)
			else
				local off = item.offset
				local r = (radius == 0 and off > 0) and 0 or math.max(0, radius + off)
				item.corner.CornerRadius = UDim.new(0, r)
			end
		end
		if kind == "Main" and ctx.OnMainRadiusChanged then
			ctx.OnMainRadiusChanged(radius)
		end
	end

	local function isDoubleItemActive(item)
		return (THEME.DoubleOutline == true) and item.primary.Enabled and ((not item.condition) or item.condition())
	end

	local function buildDoubleOutlineEntry(item)
		if item.built then return end
		if not item.host or not item.host.Parent or not item.primary or not item.primary.Parent then return end
		local parentTarget = item.containerOverride or item.host
		if not parentTarget or not parentTarget.Parent then return end

		item.built = true
		local df = Instance.new("Frame")
		df.Name = "DoubleOutlineFrame"
		df.Size = UDim2.new(1, 2, 1, 2)
		df.AnchorPoint = Vector2.new(0.5, 0.5)
		df.Position = UDim2.new(0.5, 0, 0.5, 0)
		df.BackgroundTransparency = 1
		df.BorderSizePixel = 0
		df.ZIndex = math.max(0, item.host.ZIndex)
		df.Parent = parentTarget

		local dc = Instance.new("UICorner")
		dc.Parent = df
		if item.cornerKind == "Pill" then
			dc.CornerRadius = UDim.new(1, 0)
		elseif item.cornerKind then
			ctx.RegisterCorner(dc, item.cornerKind, 1)
		else
			local r = item.fixedRadius or 0
			dc.CornerRadius = UDim.new(0, r == 0 and 0 or (r + 1))
		end

		local ds = Instance.new("UIStroke")
		ds.Name = "DoubleOutlineStroke"
		ds.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ds.Thickness = 1
		ds.Enabled = isDoubleItemActive(item)
		ds.Parent = df
		ctx.ApplyTheme(ds, "Background", "Color")

		item.frame = df
		item.stroke = ds

		ctx.TrackConnection(item.primary:GetPropertyChangedSignal("Enabled"):Connect(function()
			if ds and ds.Parent then
				ds.Enabled = isDoubleItemActive(item)
			end
		end))
	end

	function ctx.SyncDoubleOutline(item)
		if not item then return end
		if not item.host or not item.host.Parent or not item.primary or not item.primary.Parent then return end
		if THEME.DoubleOutline and not item.built then
			buildDoubleOutlineEntry(item)
		elseif item.stroke and item.stroke.Parent then
			item.stroke.Enabled = isDoubleItemActive(item)
		end
	end

	function ctx.AttachDoubleOutline(host, primaryStroke, cornerKind, fixedRadius, containerOverride, conditionFn)
		local item = {
			host = host,
			primary = primaryStroke,
			cornerKind = cornerKind,
			fixedRadius = fixedRadius,
			containerOverride = containerOverride,
			condition = conditionFn,
			built = false,
			frame = nil,
			stroke = nil
		}
		table.insert(doubleOutlines, item)
		if THEME.DoubleOutline == true then
			buildDoubleOutlineEntry(item)
		end
		return item.stroke, item.frame, item
	end

	function ctx.UpdateDoubleOutlineMode(enabled)
		THEME.DoubleOutline = (enabled == true)
		for i = #doubleOutlines, 1, -1 do
			local item = doubleOutlines[i]
			if not item.host or not item.host.Parent or not item.primary or not item.primary.Parent then
				table.remove(doubleOutlines, i)
			else
				ctx.SyncDoubleOutline(item)
			end
		end
	end

	function ctx.AttachStroke(obj, kind, cornerKind, withDouble, doubleCond)
		local s = Instance.new("UIStroke")
		s.Name = obj.Name .. "Stroke"
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Thickness = 1
		if kind == "Block" then
			s.Enabled = (THEME.InternalOutlines == "Only Blocks" or THEME.InternalOutlines == "All")
			table.insert(strokeRegistry.Block, s)
		elseif kind == "MainOutline" then
			s.Enabled = THEME.MainOutlineEnabled
			table.insert(strokeRegistry.MainOutline, s)
		elseif kind == "Always" then
			s.Enabled = true
		else
			s.Enabled = (THEME.InternalOutlines == "Only Elements" or THEME.InternalOutlines == "All")
			table.insert(strokeRegistry.Element, s)
		end
		s.Parent = obj
		ctx.ApplyTheme(s, "Outlines", "Color")
		local doubleItem = nil
		if withDouble == true or kind == "MainOutline" then
			_, _, doubleItem = ctx.AttachDoubleOutline(obj, s, cornerKind or "Element", nil, nil, doubleCond)
		end
		return s, doubleItem
	end

	function ctx.UpdateInternalOutlines(opt)
		THEME.InternalOutlines = opt
		local showBlocks = (opt == "Only Blocks" or opt == "All")
		local showElems = (opt == "Only Elements" or opt == "All")
		for i = #strokeRegistry.Block, 1, -1 do
			local s = strokeRegistry.Block[i]
			if not s or not s.Parent then
				table.remove(strokeRegistry.Block, i)
			else
				local blockFrame = s.Parent
				if not (blockFrame and (blockFrame:GetAttribute("IsDetached") or blockFrame:GetAttribute("IsInRadial"))) then
					s.Enabled = showBlocks
				end
			end
		end
		for i = #strokeRegistry.Element, 1, -1 do
			local s = strokeRegistry.Element[i]
			if not s or not s.Parent then
				table.remove(strokeRegistry.Element, i)
			else
				s.Enabled = showElems
			end
		end
		if ctx.Window and ctx.Window._detachedBlocks then
			for _, b in pairs(ctx.Window._detachedBlocks) do
				if b.SyncStroke then b.SyncStroke() end
			end
		end
	end

	function ctx.UpdateMainOutline(enabled)
		THEME.MainOutlineEnabled = enabled
		for i = #strokeRegistry.MainOutline, 1, -1 do
			local s = strokeRegistry.MainOutline[i]
			if not s or not s.Parent then
				table.remove(strokeRegistry.MainOutline, i)
			else
				s.Enabled = enabled
			end
		end
		if ctx.OnMainOutlineChanged then
			ctx.OnMainOutlineChanged(enabled)
		end
	end

	function ctx.BindLayout(group, obj)
		if layoutBindings[group] then
			table.insert(layoutBindings[group], obj)
		end
	end

	function ctx.UpdateTogglePosition(posMode)
		THEME.TogglePosition = posMode
		local edge = 4
		local boxSize = 16
		for i = #layoutBindings.ToggleBox, 1, -1 do
			local tb = layoutBindings.ToggleBox[i]
			if not tb or not tb.Parent then
				table.remove(layoutBindings.ToggleBox, i)
			elseif posMode == "Left" then
				tb.AnchorPoint = Vector2.new(0, 0.5)
				tb.Position = UDim2.new(0, edge, 0.5, 0)
			else
				tb.AnchorPoint = Vector2.new(1, 0.5)
				tb.Position = UDim2.new(1, -edge, 0.5, 0)
			end
		end
		for i = #layoutBindings.ToggleLabel, 1, -1 do
			local lbl = layoutBindings.ToggleLabel[i]
			if not lbl or not lbl.Parent then
				table.remove(layoutBindings.ToggleLabel, i)
			elseif posMode == "Left" then
				lbl.Position = UDim2.new(0, edge + boxSize + 7, 0, 0)
				lbl.Size = UDim2.new(1, -(edge + boxSize + 15), 1, 0)
			else
				lbl.Position = UDim2.new(0, 12, 0, 0)
				lbl.Size = UDim2.new(1, -(edge + boxSize + 18), 1, 0)
			end
		end
		for i = #layoutBindings.ComboToggle, 1, -1 do
			local c = layoutBindings.ComboToggle[i]
			if not c or not c.Parent then
				table.remove(layoutBindings.ComboToggle, i)
			else
				c:SetAttribute("TogglePos", posMode)
			end
		end
	end

	function ctx.UpdateTopbarAlign(align)
		THEME.TopbarAlign = align
		for _, l in ipairs(layoutBindings.TopbarLayout) do
			l.HorizontalAlignment = (align == "Left") and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right
		end
		for _, p in ipairs(layoutBindings.TopbarPadding) do
			p.PaddingLeft = UDim.new(0, align == "Left" and 14 or 0)
			p.PaddingRight = UDim.new(0, align == "Left" and 0 or 14)
		end
		for _, s in ipairs(layoutBindings.SearchContainer) do
			s.LayoutOrder = (align == "Left") and 3 or 1
		end
		for _, p in ipairs(layoutBindings.ProfileBlock) do
			p.LayoutOrder = 2
		end
		for _, b in ipairs(layoutBindings.CloseBtn) do
			b.LayoutOrder = (align == "Left") and 1 or 3
		end
		for _, d in ipairs(layoutBindings.TopbarDesc) do
			if align == "Left" then
				d.Position = UDim2.new(0, 440, 0, 0)
				d.Size = UDim2.new(1, -455, 1, 0)
				d.TextXAlignment = Enum.TextXAlignment.Right
			else
				d.Position = UDim2.new(0, 15, 0, 0)
				d.Size = UDim2.new(1, -455, 1, 0)
				d.TextXAlignment = Enum.TextXAlignment.Left
			end
		end
	end

	function ctx.CleanupThemeSystem()
		table.clear(themeBindings)
		table.clear(doubleOutlines)
		table.clear(cornerRegistry.Main)
		table.clear(cornerRegistry.Element)
		table.clear(cornerRegistry.HUD)
		table.clear(strokeRegistry.Block)
		table.clear(strokeRegistry.Element)
		table.clear(strokeRegistry.MainOutline)
	end
end

local function createInputController(ctx)
	local dragHandler = nil
	local dragEndHandler = nil
	local dragEndType = nil
	local keyListeners = {}

	function ctx.StartDrag(endType, moveFn, endFn)
		dragEndType = endType
		dragHandler = moveFn
		dragEndHandler = endFn
	end

	function ctx.RegisterKeyListener(fn)
		table.insert(keyListeners, fn)
	end

	ctx.TrackConnection(UIS.InputChanged:Connect(function(input)
		if dragHandler and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			dragHandler(input)
		end
	end))

	ctx.TrackConnection(UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == ctx.RadialKeybind then
			if ctx.SetRadialHeld then
				ctx.SetRadialHeld(false)
			end
		end
		if dragHandler and (input.UserInputType == dragEndType or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
			if dragEndType == Enum.UserInputType.MouseButton2 and input.UserInputType ~= Enum.UserInputType.MouseButton2 then
				return
			end
			local cb = dragEndHandler
			dragHandler = nil
			dragEndHandler = nil
			dragEndType = nil
			if cb then cb(input) end
		end
	end))

	ctx.TrackConnection(UIS.WindowFocusReleased:Connect(function()
		if ctx.SetRadialHeld then
			ctx.SetRadialHeld(false)
		end
	end))

	ctx.TrackConnection(UIS.InputBegan:Connect(function(input, gameProcessed)
		if ctx.ActiveKeyBinder then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				local binder = ctx.ActiveKeyBinder
				ctx.ActiveKeyBinder = nil
				binder(input.KeyCode)
			end
			return
		end

		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == ctx.OpenKeybind and not UIS:GetFocusedTextBox() then
			ctx.ToggleUI()
			return
		end

		if ctx.RadialEnabled and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == ctx.RadialKeybind and ctx.RadialKeybind ~= Enum.KeyCode.Unknown and not UIS:GetFocusedTextBox() then
			if ctx.SetRadialHeld then
				ctx.SetRadialHeld(true)
			end
			return
		end

		if gameProcessed then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			for i = 1, #keyListeners do
				keyListeners[i](input.KeyCode)
			end
		end
	end))
end

local function createPopupController(ctx)
	local popupContainer = Instance.new("Frame")
	popupContainer.Name = "PopupLayer"
	popupContainer.Size = UDim2.fromScale(1, 1)
	popupContainer.BackgroundTransparency = 1
	popupContainer.BorderSizePixel = 0
	popupContainer.Active = false
	popupContainer.ZIndex = 100000
	popupContainer.Parent = ctx.screenGui
	ctx.PopupContainer = popupContainer

	local openPopups = {}
	ctx.Window._openPopups = openPopups

	local zCounter = 100000
	local trackConn = nil
	local clickGuardedThisInput = false
	local pendingEmptyCheck = false
	local touchEmptyCandidatePos = nil

	local function isPointInside(obj, pos)
		if not obj or not obj.Parent then return false end
		local ap = obj.AbsolutePosition
		local as = obj.AbsoluteSize
		if as.X <= 0 or as.Y <= 0 then return false end
		return pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
	end

	local function isAncestryVisible(obj)
		local cur = obj
		while cur and cur ~= ctx.screenGui do
			if cur:IsA("GuiObject") and not cur.Visible then
				return false
			end
			cur = cur.Parent
		end
		return cur == ctx.screenGui
	end

	function ctx.NextPopupZIndex()
		zCounter = zCounter + 20
		return zCounter
	end

	function ctx.IsAnchorVisible(rec)
		local anchor = rec.Anchor
		if not anchor or not anchor.Parent then return false end
		if not isAncestryVisible(anchor) then return false end
		if rec.IsInEditor then
			return ctx.EditorPanel ~= nil and ctx.EditorPanel.Visible
		end
		if rec.IsDetachedCheck and rec.IsDetachedCheck() then
			return true
		end
		if not ctx.IsUIOpen or not ctx.wrapper or not ctx.wrapper.Visible then
			return false
		end
		if ctx.SearchPage and ctx.SearchPage.Visible then
			return anchor:IsDescendantOf(ctx.SearchPage)
		end
		if rec.OwnerPage then
			return rec.OwnerPage.Visible
		end
		return true
	end

	function ctx.SyncOpenPopups()
		for i = #openPopups, 1, -1 do
			local rec = openPopups[i]
			if not rec.IsOpen or not rec.Anchor or not rec.Anchor.Parent then
				table.remove(openPopups, i)
			else
				local shouldShow = ctx.IsAnchorVisible(rec)
				if rec.Popup.Visible ~= shouldShow then
					rec.Popup.Visible = shouldShow
				end
				if shouldShow and rec.SyncPosition then
					rec.SyncPosition()
				end
			end
		end
		if #openPopups == 0 and trackConn then
			trackConn:Disconnect()
			trackConn = nil
			zCounter = 100000
		end
	end

	local function ensureTrackLoop()
		if trackConn then return end
		trackConn = RS.RenderStepped:Connect(function()
			ctx.SyncOpenPopups()
		end)
		ctx.TrackConnection(trackConn)
	end

	function ctx.RegisterOpenPopup(rec)
		for i = 1, #openPopups do
			if openPopups[i] == rec then
				ctx.SyncOpenPopups()
				return
			end
		end
		table.insert(openPopups, rec)
		ensureTrackLoop()
	end

	function ctx.UnregisterOpenPopup(rec)
		for i = #openPopups, 1, -1 do
			if openPopups[i] == rec then
				table.remove(openPopups, i)
				break
			end
		end
		if #openPopups == 0 then
			if trackConn then
				trackConn:Disconnect()
				trackConn = nil
			end
			zCounter = 100000
		end
	end

	function ctx.MarkClickGuarded()
		if #openPopups > 0 then
			clickGuardedThisInput = true
		end
	end

	function ctx.TrackClickGuard(guiObj)
		if not guiObj then return end
		ctx.TrackConnection(guiObj.InputBegan:Connect(function(input)
			if #openPopups > 0 and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				clickGuardedThisInput = true
			end
		end))
	end

	local function isPointProtected(pos)
		if ctx.wrapper and ctx.wrapper.Visible then
			if ctx.DragArea and isPointInside(ctx.DragArea, pos) then return true end
			if ctx.ResizeHitbox and isPointInside(ctx.ResizeHitbox, pos) then return true end
		end
		if ctx.EditorPanel and ctx.EditorPanel.Visible and ctx.EditorHeader and isPointInside(ctx.EditorHeader, pos) then
			return true
		end
		for i = 1, #openPopups do
			local rec = openPopups[i]
			if rec.Popup and rec.Popup.Visible and isPointInside(rec.Popup, pos) then
				return true
			end
			if rec.Trigger and rec.Trigger.Parent and ctx.IsAnchorVisible(rec) and isPointInside(rec.Trigger, pos) then
				return true
			end
		end
		return false
	end

	function ctx.Window.CloseAllPopups(onlyVisible)
		local snapshot = table.clone(openPopups)
		for i = 1, #snapshot do
			local rec = snapshot[i]
			if (not onlyVisible) or (rec.Popup and rec.Popup.Visible) then
				if rec.Close then rec.Close() end
			end
		end
	end
	ctx.Window.ClosePopup = function()
		ctx.Window.CloseAllPopups(false)
	end

	ctx.TrackConnection(UIS.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if #openPopups > 0 then
				local clickPos = Vector2.new(input.Position.X, input.Position.Y)
				local isTouch = (input.UserInputType == Enum.UserInputType.Touch)
				if not pendingEmptyCheck then
					pendingEmptyCheck = true
					task.defer(function()
						pendingEmptyCheck = false
						local wasGuarded = clickGuardedThisInput
						clickGuardedThisInput = false
						if wasGuarded or isPointProtected(clickPos) then
							touchEmptyCandidatePos = nil
							return
						end
						if isTouch then
							touchEmptyCandidatePos = clickPos
						else
							ctx.Window.CloseAllPopups(true)
						end
					end)
				end
			else
				clickGuardedThisInput = false
				touchEmptyCandidatePos = nil
			end
		end
	end))

	ctx.TrackConnection(UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and touchEmptyCandidatePos then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - touchEmptyCandidatePos
			touchEmptyCandidatePos = nil
			if delta.Magnitude < 12 and #openPopups > 0 then
				ctx.Window.CloseAllPopups(true)
			end
		end
	end))
end

local function createNotificationSystem(ctx, notifPosition)
	local THEME = ctx.THEME
	local notifHolder = Instance.new("Frame")
	notifHolder.Name = "NotificationHolder"
	notifHolder.BackgroundTransparency = 1
	notifHolder.Size = isMobile and UDim2.new(0, 280, 1, -120) or UDim2.new(0, 300, 1, -40)
	notifHolder.ZIndex = 100000
	notifHolder.Parent = ctx.screenGui

	local notifLayout = Instance.new("UIListLayout")
	notifLayout.Padding = UDim.new(0, 10)
	notifLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local notifScaleVal = isMobile and 0.65 or 1
	local notifScale = Instance.new("UIScale")
	notifScale.Scale = notifScaleVal
	notifScale.Parent = notifHolder

	local isTop = string.find(notifPosition, "Top") ~= nil
	local isLeft = string.find(notifPosition, "Left") ~= nil

	if isTop and isLeft then
		notifHolder.AnchorPoint = Vector2.new(0, 0)
		notifHolder.Position = isMobile and UDim2.new(0, 12, 0, 70) or UDim2.new(0, 20, 0, 20)
		notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	elseif isTop and not isLeft then
		notifHolder.AnchorPoint = Vector2.new(1, 0)
		notifHolder.Position = isMobile and UDim2.new(1, -12, 0, 70) or UDim2.new(1, -20, 0, 20)
		notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	elseif not isTop and isLeft then
		notifHolder.AnchorPoint = Vector2.new(0, 1)
		notifHolder.Position = isMobile and UDim2.new(0, 12, 1, -90) or UDim2.new(0, 20, 1, -20)
		notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	else
		notifHolder.AnchorPoint = Vector2.new(1, 1)
		notifHolder.Position = isMobile and UDim2.new(1, -12, 1, -90) or UDim2.new(1, -20, 1, -20)
		notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	end
	notifLayout.Parent = notifHolder

	local notifCount = 0
	local activeNotifs = {}
	local notifHeartbeat = nil

	local function ensureTimerLoop()
		if notifHeartbeat then return end
		notifHeartbeat = RS.Heartbeat:Connect(function()
			if #activeNotifs == 0 then
				notifHeartbeat:Disconnect()
				notifHeartbeat = nil
				return
			end
			local now = os.clock()
			for i = #activeNotifs, 1, -1 do
				local item = activeNotifs[i]
				local rem = math.max(0, item.EndTime - now)
				local fmt = string.format("%.1fs", rem)
				if fmt ~= item.LastFmt then
					item.LastFmt = fmt
					item.Label.Text = fmt
				end
				if rem <= 0 then
					table.remove(activeNotifs, i)
					item.Close()
				end
			end
		end)
		ctx.TrackConnection(notifHeartbeat)
	end

	function ctx.Window:Notify(notifConfig)
		local nTitle = notifConfig.Title or "Notification"
		local nContent = notifConfig.Description or notifConfig.Content or ""
		local nDuration = notifConfig.Duration or 5
		local nIcon = parseAsset(notifConfig.Icon)
		notifCount = notifCount + 1

		local notifWrapper = Instance.new("Frame")
		notifWrapper.Name = "NotifWrapper"
		notifWrapper.BackgroundTransparency = 1
		notifWrapper.Size = UDim2.new(1, 0, 0, 80)
		notifWrapper.LayoutOrder = isTop and -notifCount or notifCount
		notifWrapper.Parent = notifHolder

		local notif = Instance.new("Frame")
		notif.Name = "Notification"
		notif.Size = UDim2.new(1, 0, 0, 80)
		notif.BackgroundTransparency = 1
		notif.Parent = notifWrapper
		ctx.ApplyTheme(notif, "Background", "BackgroundColor3")
		ctx.ApplyTheme(notif, "HUDTransparency", "BackgroundTransparency")

		local corner = Instance.new("UICorner")
		corner.Parent = notif
		ctx.RegisterCorner(corner, "HUD")

		local stroke, doubleItem = ctx.AttachStroke(notif, "MainOutline", "HUD")

		local notifInner = Instance.new("Frame")
		notifInner.Size = UDim2.new(1, 0, 0, 0)
		notifInner.AutomaticSize = Enum.AutomaticSize.Y
		notifInner.BackgroundTransparency = 1
		notifInner.ZIndex = 2
		notifInner.Parent = notif

		local function syncNotifH()
			if not notifInner.Parent then return end
			local h = math.max(40, math.round(notifInner.AbsoluteSize.Y / notifScaleVal))
			notif.Size = UDim2.new(1, 0, 0, h)
			notifWrapper.Size = UDim2.new(1, 0, 0, h)
		end
		ctx.TrackConnection(notifInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncNotifH))

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingBottom = UDim.new(0, 10)
		pad.PaddingLeft = UDim.new(0, 11)
		pad.PaddingRight = UDim.new(0, 11)
		pad.Parent = notifInner

		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Vertical
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = notifInner

		local topContent = Instance.new("Frame")
		topContent.Size = UDim2.new(1, 0, 0, 0)
		topContent.AutomaticSize = Enum.AutomaticSize.Y
		topContent.BackgroundTransparency = 1
		topContent.LayoutOrder = 1
		topContent.Parent = notifInner

		local topLayout = Instance.new("UIListLayout")
		topLayout.FillDirection = Enum.FillDirection.Horizontal
		topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		topLayout.Padding = UDim.new(0, 9)
		topLayout.SortOrder = Enum.SortOrder.LayoutOrder
		topLayout.Parent = topContent

		local hasIcon = (nIcon and nIcon ~= "")
		local iconSize = 28
		local iconImg
		if hasIcon then
			iconImg = Instance.new("ImageLabel")
			iconImg.Size = UDim2.new(0, iconSize, 0, iconSize)
			iconImg.BackgroundTransparency = 1
			iconImg.Image = nIcon
			iconImg.LayoutOrder = isLeft and 2 or 1
			iconImg.Parent = topContent
			ctx.ApplyTheme(iconImg, "Text", "ImageColor3")
		end

		local txtFrame = Instance.new("Frame")
		txtFrame.BackgroundTransparency = 1
		txtFrame.Size = UDim2.new(1, hasIcon and -(iconSize + 9) or 0, 0, 0)
		txtFrame.AutomaticSize = Enum.AutomaticSize.Y
		txtFrame.LayoutOrder = isLeft and 1 or 2
		txtFrame.Parent = topContent

		local txtLayout = Instance.new("UIListLayout")
		txtLayout.FillDirection = Enum.FillDirection.Vertical
		txtLayout.Padding = UDim.new(0, 3)
		txtLayout.Parent = txtFrame

		local titleLbl = Instance.new("TextLabel")
		titleLbl.BackgroundTransparency = 1
		titleLbl.Size = UDim2.new(1, 0, 0, 0)
		titleLbl.AutomaticSize = Enum.AutomaticSize.Y
		titleLbl.TextWrapped = true
		titleLbl.TextXAlignment = isLeft and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
		titleLbl.TextSize = 13
		titleLbl.Text = nTitle
		titleLbl.Parent = txtFrame
		ctx.ApplyTheme(titleLbl, "Text", "TextColor3")
		ctx.ApplyTheme(titleLbl, "TextFont", "Font")

		local descLbl = Instance.new("TextLabel")
		descLbl.BackgroundTransparency = 1
		descLbl.Size = UDim2.new(1, 0, 0, 0)
		descLbl.AutomaticSize = Enum.AutomaticSize.Y
		descLbl.TextWrapped = true
		descLbl.TextXAlignment = isLeft and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
		descLbl.TextSize = 11
		descLbl.Text = nContent
		descLbl.Parent = txtFrame
		ctx.ApplyTheme(descLbl, "TextMuted", "TextColor3")
		ctx.ApplyTheme(descLbl, "SubtextFont", "Font")

		local bottomContainer = Instance.new("Frame")
		bottomContainer.Size = UDim2.new(1, 0, 0, 16)
		bottomContainer.BackgroundTransparency = 1
		bottomContainer.LayoutOrder = 2
		bottomContainer.Parent = notifInner

		local badgeW = 36
		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -(badgeW + 8), 0, 3)
		track.AnchorPoint = Vector2.new(0, 0.5)
		track.Position = UDim2.new(0, 0, 0.5, 0)
		track.BorderSizePixel = 0
		track.Parent = bottomContainer
		ctx.ApplyTheme(track, "Input", "BackgroundColor3")
		ctx.ApplyTheme(track, "InputTrans", "BackgroundTransparency")

		local trackCorner = Instance.new("UICorner")
		trackCorner.CornerRadius = UDim.new(1, 0)
		trackCorner.Parent = track

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(1, 0, 1, 0)
		fill.BorderSizePixel = 0
		fill.Parent = track
		ctx.ApplyTheme(fill, "Accent", "BackgroundColor3")

		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(1, 0)
		fillCorner.Parent = fill

		local timeBadge = Instance.new("Frame")
		timeBadge.Size = UDim2.new(0, badgeW, 1, 0)
		timeBadge.AnchorPoint = Vector2.new(1, 0.5)
		timeBadge.Position = UDim2.new(1, 0, 0.5, 0)
		timeBadge.BorderSizePixel = 0
		timeBadge.Parent = bottomContainer
		ctx.ApplyTheme(timeBadge, "Input", "BackgroundColor3")
		ctx.ApplyTheme(timeBadge, "InputTrans", "BackgroundTransparency")

		local timeBadgeCorner = Instance.new("UICorner")
		timeBadgeCorner.Parent = timeBadge
		ctx.RegisterCorner(timeBadgeCorner, "HUD")

		local timeBadgeStroke = Instance.new("UIStroke")
		timeBadgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		timeBadgeStroke.Thickness = 1
		timeBadgeStroke.Parent = timeBadge
		ctx.ApplyTheme(timeBadgeStroke, "Outlines", "Color")

		local timeLabel = Instance.new("TextLabel")
		timeLabel.Size = UDim2.new(1, 0, 1, 0)
		timeLabel.Position = UDim2.new(0, 0, 0, -1)
		timeLabel.BackgroundTransparency = 1
		timeLabel.TextSize = 10
		timeLabel.TextXAlignment = Enum.TextXAlignment.Center
		timeLabel.Text = string.format("%.1fs", nDuration)
		timeLabel.Parent = timeBadge
		ctx.ApplyTheme(timeLabel, "TextMuted", "TextColor3")
		ctx.ApplyTheme(timeLabel, "SubtextFont", "Font")

		syncNotifH()
		task.defer(syncNotifH)

		local closed = false

		local function closeNotification()
			if closed then return end
			closed = true
			local ds = doubleItem and doubleItem.stroke
			local fadeOut = TS:Create(notif, TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				BackgroundTransparency = 1,
				Position = isLeft and UDim2.new(0, -350, 0, 0) or UDim2.new(0, 350, 0, 0)
			})
			TS:Create(stroke, T_MED, { Transparency = 1 }):Play()
			if ds then TS:Create(ds, T_MED, { Transparency = 1 }):Play() end
			fadeOut:Play()
			fadeOut.Completed:Once(function()
				notifWrapper:Destroy()
			end)
		end

		local doubleStroke = doubleItem and doubleItem.stroke
		notif.Position = isLeft and UDim2.new(0, -350, 0, 0) or UDim2.new(0, 350, 0, 0)
		notif.BackgroundTransparency = 1
		stroke.Transparency = 1
		if doubleStroke then doubleStroke.Transparency = 1 end

		TS:Create(notif, TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			BackgroundTransparency = THEME.HUDTransparency,
			Position = UDim2.new(0, 0, 0, 0)
		}):Play()
		TS:Create(stroke, T_MED, { Transparency = 0 }):Play()
		if doubleStroke then TS:Create(doubleStroke, T_MED, { Transparency = 0 }):Play() end

		TS:Create(fill, TweenInfo.new(nDuration, Enum.EasingStyle.Linear), {
			Size = UDim2.new(0, 0, 1, 0)
		}):Play()

		table.insert(activeNotifs, {
			EndTime = os.clock() + nDuration,
			LastFmt = "",
			Label = timeLabel,
			Close = closeNotification
		})
		ensureTimerLoop()

		local api = {}
		function api:SetTitle(newTitle) if titleLbl then titleLbl.Text = newTitle end end
		function api:SetDescription(newDesc) if descLbl then descLbl.Text = newDesc end end
		function api:SetIcon(newIcon) if iconImg then iconImg.Image = parseAsset(newIcon) end end
		function api:Close() closeNotification() end
		return api
	end
end

local function createWatermarkSystem(ctx, watermarkEnabled, logoIconId)
	local WATERMARK_SCALE = isMobile and 0.9 or 1.15
	local wmH = isMobile and 28 or 32

	local wmHolder = Instance.new("Frame")
	wmHolder.Name = "WatermarkHolder"
	wmHolder.AnchorPoint = Vector2.new(0.5, 0)
	wmHolder.Position = isMobile and UDim2.new(0.5, 0, 0, 8) or UDim2.new(0.5, 0, 0, 20)
	wmHolder.Size = UDim2.new(0, 200, 0, wmH)
	wmHolder.BackgroundTransparency = 1
	wmHolder.Active = true
	wmHolder.ZIndex = 99999
	wmHolder.Visible = watermarkEnabled
	wmHolder.Parent = ctx.screenGui

	local wmScale = Instance.new("UIScale")
	wmScale.Scale = WATERMARK_SCALE
	wmScale.Parent = wmHolder

	local wmBar = Instance.new("Frame")
	wmBar.Name = "WatermarkBar"
	wmBar.Size = UDim2.fromScale(1, 1)
	wmBar.BorderSizePixel = 0
	wmBar.ZIndex = 2
	wmBar.Parent = wmHolder
	ctx.ApplyTheme(wmBar, "Background", "BackgroundColor3")
	ctx.ApplyTheme(wmBar, "HUDTransparency", "BackgroundTransparency")

	local wmCorner = Instance.new("UICorner")
	wmCorner.Parent = wmBar
	ctx.RegisterCorner(wmCorner, "HUD")
	ctx.AttachStroke(wmBar, "MainOutline", "HUD")

	local wmInner = Instance.new("Frame")
	wmInner.Size = UDim2.new(0, 0, 1, 0)
	wmInner.AutomaticSize = Enum.AutomaticSize.X
	wmInner.BackgroundTransparency = 1
	wmInner.ZIndex = 3
	wmInner.Parent = wmBar

	local function syncWMSize()
		if wmInner.AbsoluteSize.X > 0 then
			wmHolder.Size = UDim2.new(0, math.round(wmInner.AbsoluteSize.X / WATERMARK_SCALE), 0, wmH)
		end
	end
	ctx.TrackConnection(wmInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncWMSize))

	local wmPadding = Instance.new("UIPadding")
	wmPadding.PaddingLeft = UDim.new(0, isMobile and 9 or 12)
	wmPadding.PaddingRight = UDim.new(0, isMobile and 10 or 14)
	wmPadding.Parent = wmInner

	local wmLayout = Instance.new("UIListLayout")
	wmLayout.FillDirection = Enum.FillDirection.Horizontal
	wmLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	wmLayout.SortOrder = Enum.SortOrder.LayoutOrder
	wmLayout.Padding = UDim.new(0, isMobile and 7 or 9)
	wmLayout.Parent = wmInner

	local wmLogo = Instance.new("ImageLabel")
	wmLogo.Name = "WMLogo"
	wmLogo.Size = UDim2.new(0, isMobile and 16 or 18, 0, isMobile and 16 or 18)
	wmLogo.BackgroundTransparency = 1
	wmLogo.Image = (logoIconId and logoIconId ~= "") and logoIconId or SEARCH_ICON_ID
	wmLogo.LayoutOrder = 1
	wmLogo.Parent = wmInner
	ctx.ApplyTheme(wmLogo, "Accent", "ImageColor3")

	local function createDiv(order)
		local div = Instance.new("Frame")
		div.Size = UDim2.new(0, 1, 0, isMobile and 12 or 14)
		div.BorderSizePixel = 0
		div.LayoutOrder = order
		div.Parent = wmInner
		ctx.ApplyTheme(div, "Outlines", "BackgroundColor3")
	end

	createDiv(2)
	local wmFps = Instance.new("TextLabel")
	wmFps.AutomaticSize = Enum.AutomaticSize.X
	wmFps.Size = UDim2.new(0, 0, 1, 0)
	wmFps.BackgroundTransparency = 1
	wmFps.TextSize = isMobile and 11 or 13
	wmFps.Text = "60 fps"
	wmFps.LayoutOrder = 3
	wmFps.Parent = wmInner
	ctx.ApplyTheme(wmFps, "Text", "TextColor3")
	ctx.ApplyTheme(wmFps, "TextFont", "Font")

	createDiv(4)
	local wmPing = Instance.new("TextLabel")
	wmPing.AutomaticSize = Enum.AutomaticSize.X
	wmPing.Size = UDim2.new(0, 0, 1, 0)
	wmPing.BackgroundTransparency = 1
	wmPing.TextSize = isMobile and 11 or 13
	wmPing.Text = "0 ms"
	wmPing.LayoutOrder = 5
	wmPing.Parent = wmInner
	ctx.ApplyTheme(wmPing, "Text", "TextColor3")
	ctx.ApplyTheme(wmPing, "TextFont", "Font")

	createDiv(6)
	local wmUser = Instance.new("TextLabel")
	wmUser.AutomaticSize = Enum.AutomaticSize.X
	wmUser.Size = UDim2.new(0, 0, 1, 0)
	wmUser.BackgroundTransparency = 1
	wmUser.TextSize = isMobile and 11 or 13
	wmUser.Text = LP.DisplayName
	wmUser.LayoutOrder = 7
	wmUser.Parent = wmInner
	ctx.ApplyTheme(wmUser, "Text", "TextColor3")
	ctx.ApplyTheme(wmUser, "TextFont", "Font")

	task.defer(syncWMSize)

	local wmTargetPos = wmHolder.Position
	local wmDragging = false
	local wmDragConn = nil

	local function startWMLoop()
		if wmDragConn then return end
		local curX, curY = wmHolder.Position.X.Offset, wmHolder.Position.Y.Offset
		wmDragConn = RS.RenderStepped:Connect(function(dt)
			if not wmHolder.Parent then
				if wmDragConn then wmDragConn:Disconnect(); wmDragConn = nil end
				return
			end
			local diffX = wmTargetPos.X.Offset - curX
			local diffY = wmTargetPos.Y.Offset - curY
			if math.abs(diffX) > 0.35 or math.abs(diffY) > 0.35 then
				local alpha = 1 - math.exp(-28 * dt)
				curX = curX + diffX * alpha
				curY = curY + diffY * alpha
				wmHolder.Position = UDim2.new(wmTargetPos.X.Scale, math.round(curX), wmTargetPos.Y.Scale, math.round(curY))
			else
				wmHolder.Position = wmTargetPos
				if not wmDragging then
					wmDragConn:Disconnect()
					wmDragConn = nil
				end
			end
		end)
		ctx.TrackConnection(wmDragConn)
	end

	ctx.TrackClickGuard(wmHolder)
	ctx.TrackConnection(wmHolder.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			wmDragging = true
			local startMouse = input.Position
			local startPos = wmTargetPos
			startWMLoop()
			ctx.StartDrag(input.UserInputType, function(moveInput)
				local delta = moveInput.Position - startMouse
				wmTargetPos = UDim2.new(startPos.X.Scale, math.round(startPos.X.Offset + delta.X), startPos.Y.Scale, math.round(startPos.Y.Offset + delta.Y))
				startWMLoop()
			end, function()
				wmDragging = false
			end)
		end
	end))

	local cachedDataPing, cachedPerfPing
	local function getPingMs()
		local pingVal = 0
		pcall(function()
			if not cachedDataPing or not cachedDataPing.Parent then
				local netStats = StatsService:FindFirstChild("Network")
				local ssi = netStats and netStats:FindFirstChild("ServerStatsItem")
				cachedDataPing = ssi and ssi:FindFirstChild("Data Ping") or nil
			end
			if cachedDataPing then
				pingVal = math.round(cachedDataPing:GetValue())
			end
			if pingVal == 0 then
				if not cachedPerfPing or not cachedPerfPing.Parent then
					local perf = StatsService:FindFirstChild("PerformanceStats")
					cachedPerfPing = perf and perf:FindFirstChild("Ping") or nil
				end
				if cachedPerfPing then
					pingVal = math.round(cachedPerfPing:GetValue())
				end
			end
			if pingVal == 0 then
				local rawPing = LP:GetNetworkPing()
				if rawPing and rawPing > 0 then
					pingVal = math.round(rawPing * 2000)
				end
			end
		end)
		return pingVal
	end

	local UPDATE_INTERVAL = 2.0
	local TRANSITION_TIME = 0.8
	local CURVE_POWER = 5

	local fpsFrames, fpsElapsed = 0, 0
	local curFps, startFps, targetFps = 60, 60, 60
	local curPing, startPing, targetPing = 0, 0, 0
	local animElapsed = 0
	local animActive = false

	local statConn
	statConn = ctx.TrackConnection(RS.RenderStepped:Connect(function(dt)
		if not wmHolder.Parent then
			if statConn then statConn:Disconnect(); statConn = nil end
			return
		end
		if not wmHolder.Visible then
			fpsFrames, fpsElapsed = 0, 0
			animActive = false
			return
		end

		fpsFrames = fpsFrames + 1
		fpsElapsed = fpsElapsed + dt

		if fpsElapsed >= UPDATE_INTERVAL then
			local newFps = math.round(fpsFrames / fpsElapsed)
			local newPing = getPingMs()
			fpsFrames, fpsElapsed = 0, 0

			if newFps ~= targetFps or newPing ~= targetPing then
				startFps, targetFps = curFps, newFps
				startPing, targetPing = curPing, newPing
				animElapsed = 0
				animActive = true
			end
		end

		if animActive then
			animElapsed = animElapsed + dt
			local t = animElapsed / TRANSITION_TIME
			if t >= 1 then
				t = 1
				animActive = false
			end

			local ease
			if t < 0.5 then
				ease = (2 ^ (CURVE_POWER - 1)) * (t ^ CURVE_POWER)
			else
				ease = 1 - ((-2 * t + 2) ^ CURVE_POWER) * 0.5
			end

			if targetFps ~= curFps then
				local nextFps = math.round(startFps + (targetFps - startFps) * ease)
				if nextFps ~= curFps then
					curFps = nextFps
					wmFps.Text = curFps .. " fps"
				end
			end

			if targetPing ~= curPing then
				local nextPing = math.round(startPing + (targetPing - startPing) * ease)
				if nextPing ~= curPing then
					curPing = nextPing
					wmPing.Text = curPing .. " ms"
				end
			end
		end
	end))

	ctx.GetWatermarkPos = function()
		return { wmTargetPos.X.Scale, wmTargetPos.X.Offset, wmTargetPos.Y.Scale, wmTargetPos.Y.Offset }
	end
	ctx.SetWatermarkPos = function(arr)
		if type(arr) == "table" and #arr == 4 then
			wmTargetPos = UDim2.new(arr[1], arr[2], arr[3], arr[4])
			wmHolder.Position = wmTargetPos
		end
	end

	ctx.Window.Watermark = {
		SetVisible = function(self, state)
			wmHolder.Visible = state
			local control = ctx.Window._themeControls["Layout & Styles~Show Watermark"]
			if control then control.API:Set(state == true) end
		end,
		SetLogo = function(self, id)
			wmLogo.Image = parseAsset(id)
		end
	}
	return wmHolder
end

local function createKeybindsHUD(ctx, keybindsEnabled)
	local KB_WIDTH = 195
	local VISIBLE_EDGE = 14
	local kbDockSide = "Right"
	local kbIsOpen = false
	local kbOffsetY = 0
	local kbDragging = false
	local kbDirty = true

	local kbHolder = Instance.new("Frame")
	kbHolder.Name = "KeybindsHUD"
	kbHolder.Size = UDim2.new(0, KB_WIDTH, 0, 61)
	kbHolder.AnchorPoint = Vector2.new(0, 0.5)
	kbHolder.BackgroundTransparency = 1
	kbHolder.ZIndex = 9000
	kbHolder.Visible = keybindsEnabled
	kbHolder.Parent = ctx.screenGui

	local kbMain = Instance.new("Frame")
	kbMain.Name = "MainCard"
	kbMain.Size = UDim2.fromScale(1, 1)
	kbMain.BorderSizePixel = 0
	kbMain.ZIndex = 9001
	kbMain.Parent = kbHolder
	ctx.ApplyTheme(kbMain, "Background", "BackgroundColor3")
	ctx.ApplyTheme(kbMain, "HUDTransparency", "BackgroundTransparency")

	local kbCorner = Instance.new("UICorner")
	kbCorner.Parent = kbMain
	ctx.RegisterCorner(kbCorner, "HUD")
	ctx.AttachStroke(kbMain, "MainOutline", "HUD")

	local kbBar = Instance.new("Frame")
	kbBar.Size = UDim2.new(0, 3, 0, 44)
	kbBar.BorderSizePixel = 0
	kbBar.ZIndex = 9003
	kbBar.Parent = kbMain
	ctx.ApplyTheme(kbBar, "Accent", "BackgroundColor3")

	local kbBarCorner = Instance.new("UICorner")
	kbBarCorner.CornerRadius = UDim.new(1, 0)
	kbBarCorner.Parent = kbBar

	local kbEdgeBtn = Instance.new("TextButton")
	kbEdgeBtn.BackgroundTransparency = 1
	kbEdgeBtn.Text = ""
	kbEdgeBtn.ZIndex = 9004
	kbEdgeBtn.Parent = kbMain
	ctx.TrackClickGuard(kbEdgeBtn)

	local kbHeader = Instance.new("TextButton")
	kbHeader.Size = UDim2.new(1, 0, 0, 28)
	kbHeader.BackgroundTransparency = 1
	kbHeader.Text = ""
	kbHeader.ZIndex = 9002
	kbHeader.Parent = kbMain
	ctx.TrackClickGuard(kbHeader)

	local kbTitle = Instance.new("TextLabel")
	kbTitle.Size = UDim2.new(1, -20, 1, 0)
	kbTitle.Position = UDim2.new(0, 16, 0, 0)
	kbTitle.BackgroundTransparency = 1
	kbTitle.Text = "Keybinds"
	kbTitle.TextSize = 12
	kbTitle.TextXAlignment = Enum.TextXAlignment.Left
	kbTitle.Parent = kbHeader
	ctx.ApplyTheme(kbTitle, "Text", "TextColor3")
	ctx.ApplyTheme(kbTitle, "TextFont", "Font")

	local kbDivider = Instance.new("Frame")
	kbDivider.Size = UDim2.new(1, -20, 0, 1)
	kbDivider.Position = UDim2.new(0.5, 0, 1, -1)
	kbDivider.AnchorPoint = Vector2.new(0.5, 1)
	kbDivider.BorderSizePixel = 0
	kbDivider.Parent = kbHeader
	ctx.ApplyTheme(kbDivider, "Outlines", "BackgroundColor3")

	local kbEntries = Instance.new("ScrollingFrame")
	kbEntries.Size = UDim2.new(1, 0, 0, 32)
	kbEntries.Position = UDim2.new(0, 0, 0, 29)
	kbEntries.BackgroundTransparency = 1
	kbEntries.BorderSizePixel = 0
	kbEntries.ScrollBarThickness = 2
	kbEntries.CanvasSize = UDim2.new(0, 0, 0, 0)
	kbEntries.AutomaticCanvasSize = Enum.AutomaticSize.Y
	kbEntries.ZIndex = 9002
	kbEntries.Parent = kbMain
	ctx.ApplyTheme(kbEntries, "Outlines", "ScrollBarImageColor3")

	local kbLayout = Instance.new("UIListLayout")
	kbLayout.SortOrder = Enum.SortOrder.LayoutOrder
	kbLayout.Padding = UDim.new(0, 4)
	kbLayout.Parent = kbEntries

	local kbPad = Instance.new("UIPadding")
	kbPad.PaddingTop = UDim.new(0, 6)
	kbPad.PaddingBottom = UDim.new(0, 8)
	kbPad.PaddingLeft = UDim.new(0, 14)
	kbPad.PaddingRight = UDim.new(0, 8)
	kbPad.Parent = kbEntries

	local kbTargetPos = UDim2.new(1, -VISIBLE_EDGE, 0.5, kbOffsetY)

	local function UpdateKBDocking()
		if kbDockSide == "Right" then
			kbBar.AnchorPoint = Vector2.new(0, 0.5)
			kbBar.Position = UDim2.new(0, 5, 0.5, 0)
			kbEdgeBtn.AnchorPoint = Vector2.new(0, 0)
			kbEdgeBtn.Position = UDim2.new(0, 0, 0, 0)
			kbEdgeBtn.Size = UDim2.new(0, VISIBLE_EDGE + 6, 1, 0)
			kbTitle.Position = UDim2.new(0, 16, 0, 0)
			kbPad.PaddingLeft = UDim.new(0, 15)
			kbPad.PaddingRight = UDim.new(0, 8)
			kbTargetPos = kbIsOpen and UDim2.new(1, -KB_WIDTH - 8, 0.5, kbOffsetY) or UDim2.new(1, -VISIBLE_EDGE, 0.5, kbOffsetY)
		else
			kbBar.AnchorPoint = Vector2.new(1, 0.5)
			kbBar.Position = UDim2.new(1, -5, 0.5, 0)
			kbEdgeBtn.AnchorPoint = Vector2.new(1, 0)
			kbEdgeBtn.Position = UDim2.new(1, 0, 0, 0)
			kbEdgeBtn.Size = UDim2.new(0, VISIBLE_EDGE + 6, 1, 0)
			kbTitle.Position = UDim2.new(0, 10, 0, 0)
			kbPad.PaddingLeft = UDim.new(0, 8)
			kbPad.PaddingRight = UDim.new(0, 15)
			kbTargetPos = kbIsOpen and UDim2.new(0, 8, 0.5, kbOffsetY) or UDim2.new(0, -KB_WIDTH + VISIBLE_EDGE, 0.5, kbOffsetY)
		end
	end

	local kbStepConn = nil
	local function startKBLoop()
		if kbStepConn then return end
		local curX, curY = kbHolder.Position.X.Offset, kbHolder.Position.Y.Offset
		kbStepConn = RS.RenderStepped:Connect(function(dt)
			if not kbHolder.Parent then
				if kbStepConn then kbStepConn:Disconnect(); kbStepConn = nil end
				return
			end
			local diffX = kbTargetPos.X.Offset - curX
			local diffY = kbTargetPos.Y.Offset - curY
			if math.abs(diffX) > 0.35 or math.abs(diffY) > 0.35 then
				local alpha = 1 - math.exp(-26 * dt)
				curX = curX + diffX * alpha
				curY = curY + diffY * alpha
				kbHolder.Position = UDim2.new(kbTargetPos.X.Scale, math.round(curX), kbTargetPos.Y.Scale, math.round(curY))
			else
				kbHolder.Position = kbTargetPos
				if not kbDragging then
					kbStepConn:Disconnect()
					kbStepConn = nil
				end
			end
		end)
		ctx.TrackConnection(kbStepConn)
	end

	UpdateKBDocking()
	kbHolder.Position = kbTargetPos

	ctx.TrackConnection(kbEdgeBtn.MouseButton1Click:Connect(function()
		kbIsOpen = not kbIsOpen
		UpdateKBDocking()
		startKBLoop()
	end))

	ctx.TrackConnection(kbHeader.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			kbDragging = true
			local startMouseX, startMouseY = input.Position.X, input.Position.Y
			local startPosX, startPosY = kbHolder.Position.X.Offset, kbHolder.Position.Y.Offset
			startKBLoop()
			ctx.StartDrag(input.UserInputType, function(moveInput)
				kbTargetPos = UDim2.new(kbHolder.Position.X.Scale, math.round(startPosX + (moveInput.Position.X - startMouseX)), 0.5, math.round(startPosY + (moveInput.Position.Y - startMouseY)))
				startKBLoop()
			end, function(endInput)
				kbDragging = false
				local screenW = ctx.screenGui.AbsoluteSize.X
				local screenH = ctx.screenGui.AbsoluteSize.Y
				kbDockSide = (endInput.Position.X < screenW / 2) and "Left" or "Right"
				kbOffsetY = safeClamp(kbTargetPos.Y.Offset, -screenH / 2 + 60, screenH / 2 - 60)
				UpdateKBDocking()
				startKBLoop()
			end)
		end
	end))

	local function UpdateKeybindList()
		if not kbHolder.Visible then
			kbDirty = true
			return
		end
		kbDirty = false
		for _, child in ipairs(kbEntries:GetChildren()) do
			if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
		end
		local count = 0
		for uniqueId, element in pairs(ctx.Window._keybindElements) do
			local success, data = pcall(function() return element.API:Save() end)
			if success and type(data) == "table" and data.Bind and data.Bind ~= "" and data.Bind ~= "Unknown" and data.Bind ~= "None" then
				local shortKeyTxt = shortKeys[data.Bind] or tostring(data.Bind)
				if shortKeyTxt ~= "None" and shortKeyTxt ~= "Unknown" and shortKeyTxt ~= "" then
					count = count + 1
					local itemName = uniqueId:match("~[^~]+~([^~]+)$") or uniqueId
					local isToggle = (element.Type == "Toggle")
					local isActive = (data.State == true)

					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 22)
					row.BackgroundTransparency = 1
					row.Parent = kbEntries

					local rowTitle = Instance.new("TextLabel")
					rowTitle.Size = UDim2.new(1, -40, 1, 0)
					rowTitle.BackgroundTransparency = 1
					rowTitle.TextSize = 12
					rowTitle.Text = tostring(itemName)
					rowTitle.TextXAlignment = Enum.TextXAlignment.Left
					rowTitle.TextTruncate = Enum.TextTruncate.AtEnd
					rowTitle.Parent = row
					ctx.ApplyTheme(rowTitle, "Text", "TextColor3")
					ctx.ApplyTheme(rowTitle, "TextFont", "Font")

					local badge = Instance.new("Frame")
					badge.Size = UDim2.new(0, 26, 0, 18)
					badge.AnchorPoint = Vector2.new(1, 0.5)
					badge.Position = UDim2.new(1, 0, 0.5, 0)
					badge.AutomaticSize = Enum.AutomaticSize.X
					badge.BorderSizePixel = 0
					badge.Parent = row
					ctx.ApplyTheme(badge, "Input", "BackgroundColor3")
					ctx.ApplyTheme(badge, "InputTrans", "BackgroundTransparency")

					local badgeCorner = Instance.new("UICorner")
					badgeCorner.Parent = badge
					ctx.RegisterCorner(badgeCorner, "HUD")

					local badgeStroke = Instance.new("UIStroke")
					badgeStroke.Thickness = 1
					badgeStroke.Parent = badge
					ctx.ApplyTheme(badgeStroke, (isToggle and isActive) and "Accent" or "Outlines", "Color")

					local badgeTxt = Instance.new("TextLabel")
					badgeTxt.Size = UDim2.new(1, 0, 1, 0)
					badgeTxt.BackgroundTransparency = 1
					badgeTxt.TextSize = 11
					badgeTxt.Text = shortKeyTxt
					badgeTxt.Parent = badge
					ctx.ApplyTheme(badgeTxt, "SubtextFont", "Font")
					ctx.ApplyTheme(badgeTxt, (isToggle and isActive) and "Accent" or "TextMuted", "TextColor3")

					local badgePad = Instance.new("UIPadding")
					badgePad.PaddingLeft = UDim.new(0, 5)
					badgePad.PaddingRight = UDim.new(0, 5)
					badgePad.Parent = badgeTxt
				end
			end
		end

		local entriesH
		if count == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.Size = UDim2.new(1, 0, 0, 18)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.TextSize = 11
			emptyLbl.Text = "No active binds"
			emptyLbl.Parent = kbEntries
			ctx.ApplyTheme(emptyLbl, "TextMuted", "TextColor3")
			ctx.ApplyTheme(emptyLbl, "SubtextFont", "Font")
			entriesH = 32
		else
			local visibleCount = math.min(count, 10)
			entriesH = 14 + (visibleCount * 22) + ((visibleCount - 1) * 4)
		end
		kbEntries.Size = UDim2.new(1, 0, 0, entriesH)
		kbHolder.Size = UDim2.new(0, KB_WIDTH, 0, 29 + entriesH)
	end

	ctx.Window.Keybinds = {
		SetVisible = function(self, state)
			kbHolder.Visible = state
			local control = ctx.Window._themeControls["Layout & Styles~Show Keybinds HUD"]
			if control then control.API:Set(state == true) end
			if state and kbDirty then
				UpdateKeybindList()
			end
		end
	}

	local isUpdatingKB = false
	ctx.Window.UpdateKeybinds = function()
		if not kbHolder.Visible then
			kbDirty = true
			return
		end
		if isUpdatingKB then return end
		isUpdatingKB = true
		task.delay(0.08, function()
			isUpdatingKB = false
			if kbHolder.Parent then UpdateKeybindList() end
		end)
	end

	task.spawn(function()
		task.wait(1.2)
		if kbHolder.Parent then UpdateKeybindList() end
	end)
end

local function createEditModeSystem(ctx)
	local THEME = ctx.THEME

	local editBackdrop = Instance.new("Frame")
	editBackdrop.Name = "EditModeBackdrop"
	editBackdrop.Position = UDim2.new(0, -20, 0, -100)
	editBackdrop.Size = UDim2.new(1, 40, 1, 200)
	editBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	editBackdrop.BackgroundTransparency = 1
	editBackdrop.BorderSizePixel = 0
	editBackdrop.ZIndex = 1
	editBackdrop.Visible = false
	editBackdrop.Parent = ctx.screenGui

	local editBlur = Instance.new("BlurEffect")
	editBlur.Name = "UI_EditMode_Blur"
	editBlur.Size = 0
	editBlur.Enabled = false
	editBlur.Parent = Lighting
	ctx.EditBlur = editBlur

	local editorPanel = Instance.new("Frame")
	editorPanel.Name = "ThemeEditorPanel"
	editorPanel.AnchorPoint = Vector2.new(0, 0.5)
	editorPanel.Size = UDim2.new(0, 560, 0, 520)
	editorPanel.Position = UDim2.new(0, 20, 0.5, 0)
	editorPanel.BorderSizePixel = 0
	editorPanel.Visible = false
	editorPanel.Active = true
	editorPanel.ZIndex = 15
	editorPanel.Parent = ctx.screenGui
	ctx.ApplyTheme(editorPanel, "Background", "BackgroundColor3")
	ctx.ApplyTheme(editorPanel, "BackgroundTrans", "BackgroundTransparency")
	ctx.EditorPanel = editorPanel

	local panelScaleVal = isMobile and 0.65 or 1
	local panelScale = Instance.new("UIScale")
	panelScale.Scale = panelScaleVal
	panelScale.Parent = editorPanel
	ctx.EditorScaleVal = panelScaleVal

	local panelCorner = Instance.new("UICorner")
	panelCorner.Parent = editorPanel
	ctx.RegisterCorner(panelCorner, "Main")

	local panelStroke = ctx.AttachStroke(editorPanel, "MainOutline", "Main")

	local editorHeader = Instance.new("Frame")
	editorHeader.Name = "EditorHeader"
	editorHeader.Size = UDim2.new(1, 0, 0, 42)
	editorHeader.BackgroundTransparency = 1
	editorHeader.Active = true
	editorHeader.ZIndex = 16
	editorHeader.Parent = editorPanel
	ctx.EditorHeader = editorHeader
	ctx.TrackClickGuard(editorHeader)

	local headerDivider = Instance.new("Frame")
	headerDivider.Size = UDim2.new(1, 0, 0, 1)
	headerDivider.Position = UDim2.new(0, 0, 1, -1)
	headerDivider.BorderSizePixel = 0
	headerDivider.Parent = editorHeader
	ctx.ApplyTheme(headerDivider, "Outlines", "BackgroundColor3")

	local headerTitleRow = Instance.new("Frame")
	headerTitleRow.Size = UDim2.new(1, -170, 1, 0)
	headerTitleRow.Position = UDim2.new(0, 14, 0, 0)
	headerTitleRow.BackgroundTransparency = 1
	headerTitleRow.Parent = editorHeader

	local hLayout = Instance.new("UIListLayout")
	hLayout.FillDirection = Enum.FillDirection.Horizontal
	hLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	hLayout.Padding = UDim.new(0, 8)
	hLayout.Parent = headerTitleRow

	local accentDot = Instance.new("Frame")
	accentDot.Size = UDim2.new(0, 8, 0, 8)
	accentDot.BorderSizePixel = 0
	accentDot.Parent = headerTitleRow
	ctx.ApplyTheme(accentDot, "Accent", "BackgroundColor3")
	local dotC = Instance.new("UICorner")
	dotC.CornerRadius = UDim.new(1, 0)
	dotC.Parent = accentDot

	local editorTitle = Instance.new("TextLabel")
	editorTitle.AutomaticSize = Enum.AutomaticSize.X
	editorTitle.Size = UDim2.new(0, 0, 1, 0)
	editorTitle.BackgroundTransparency = 1
	editorTitle.Text = "Theme & Layout Editor"
	editorTitle.TextSize = 13
	editorTitle.TextXAlignment = Enum.TextXAlignment.Left
	editorTitle.Parent = headerTitleRow
	ctx.ApplyTheme(editorTitle, "Text", "TextColor3")
	ctx.ApplyTheme(editorTitle, "TextFont", "Font")

	local headerActions = Instance.new("Frame")
	headerActions.Size = UDim2.new(0, 150, 1, 0)
	headerActions.AnchorPoint = Vector2.new(1, 0)
	headerActions.Position = UDim2.new(1, -10, 0, 0)
	headerActions.BackgroundTransparency = 1
	headerActions.Parent = editorHeader

	local actLayout = Instance.new("UIListLayout")
	actLayout.FillDirection = Enum.FillDirection.Horizontal
	actLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	actLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	actLayout.Padding = UDim.new(0, 6)
	actLayout.Parent = headerActions

	local dockMode = "Left"
	local snapBtn = Instance.new("TextButton")
	snapBtn.Size = UDim2.new(0, 96, 0, 26)
	snapBtn.AutoButtonColor = false
	snapBtn.TextSize = 11
	snapBtn.Text = "Snap: Left"
	snapBtn.Parent = headerActions
	ctx.ApplyTheme(snapBtn, "Card", "BackgroundColor3")
	ctx.ApplyTheme(snapBtn, "CardTrans", "BackgroundTransparency")
	ctx.ApplyTheme(snapBtn, "Text", "TextColor3")
	ctx.ApplyTheme(snapBtn, "TextFont", "Font")
	ctx.TrackClickGuard(snapBtn)
	local snapC = Instance.new("UICorner")
	snapC.Parent = snapBtn
	ctx.RegisterCorner(snapC, "Element")
	ctx.AttachStroke(snapBtn, "Element", "Element")

	local closeEditBtn = Instance.new("TextButton")
	closeEditBtn.Size = UDim2.new(0, 26, 0, 26)
	closeEditBtn.AutoButtonColor = false
	closeEditBtn.Text = ""
	closeEditBtn.Parent = headerActions
	ctx.ApplyTheme(closeEditBtn, "Card", "BackgroundColor3")
	ctx.ApplyTheme(closeEditBtn, "CardTrans", "BackgroundTransparency")
	ctx.TrackClickGuard(closeEditBtn)
	local ceC = Instance.new("UICorner")
	ceC.Parent = closeEditBtn
	ctx.RegisterCorner(ceC, "Element")
	ctx.AttachStroke(closeEditBtn, "Element", "Element")

	local x1 = Instance.new("Frame")
	x1.Size = UDim2.new(0, 10, 0, 1)
	x1.Position = UDim2.fromScale(0.5, 0.5)
	x1.AnchorPoint = Vector2.new(0.5, 0.5)
	x1.Rotation = 45
	x1.BorderSizePixel = 0
	x1.Parent = closeEditBtn
	ctx.ApplyTheme(x1, "TextMuted", "BackgroundColor3")
	local x2 = x1:Clone()
	x2.Rotation = -45
	x2.Parent = closeEditBtn

	local themeScroll = Instance.new("ScrollingFrame")
	themeScroll.Name = "ThemeEditorContainer"
	themeScroll.Size = UDim2.new(1, 0, 1, -42)
	themeScroll.Position = UDim2.new(0, 0, 0, 42)
	themeScroll.BackgroundTransparency = 1
	themeScroll.BorderSizePixel = 0
	themeScroll.ScrollBarThickness = 3
	themeScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	themeScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	themeScroll.Parent = editorPanel
	ctx.ApplyTheme(themeScroll, "Outlines", "ScrollBarImageColor3")

	local themePad = Instance.new("UIPadding")
	themePad.PaddingTop, themePad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	themePad.PaddingLeft, themePad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	themePad.Parent = themeScroll

	local themeLayout = Instance.new("UIListLayout")
	themeLayout.FillDirection = Enum.FillDirection.Horizontal
	themeLayout.Padding = UDim.new(0, 8)
	themeLayout.SortOrder = Enum.SortOrder.LayoutOrder
	themeLayout.Parent = themeScroll

	local themeLeft = Instance.new("Frame")
	themeLeft.Size = UDim2.new(0.5, -4, 0, 0)
	themeLeft.AutomaticSize = Enum.AutomaticSize.Y
	themeLeft.BackgroundTransparency = 1
	themeLeft.Parent = themeScroll
	local tlLayout = Instance.new("UIListLayout")
	tlLayout.Padding = UDim.new(0, 8)
	tlLayout.Parent = themeLeft

	local themeRight = Instance.new("Frame")
	themeRight.Size = UDim2.new(0.5, -4, 0, 0)
	themeRight.AutomaticSize = Enum.AutomaticSize.Y
	themeRight.BackgroundTransparency = 1
	themeRight.Parent = themeScroll
	local trLayout = Instance.new("UIListLayout")
	trLayout.Padding = UDim.new(0, 8)
	trLayout.Parent = themeRight

	local function snapEditorLeft(animate)
		local sw = ctx.screenGui.AbsoluteSize.X
		local sh = ctx.screenGui.AbsoluteSize.Y
		local scale = isMobile and 0.65 or 1
		if sw > 0 and sh > 0 then
			local panelW = math.min(560, (sw - 40) / scale)
			local panelH = safeClamp((sh - 60) / scale, 340, 560)
			editorPanel.Size = UDim2.new(0, panelW, 0, panelH)
		end
		local dest = UDim2.new(0, 20, 0.5, 0)
		if animate then
			TS:Create(editorPanel, T_MED, { Position = dest }):Play()
		else
			editorPanel.Position = dest
		end
	end

	ctx.TrackConnection(snapBtn.MouseEnter:Connect(function()
		ctx.TweenTheme(snapBtn, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(snapBtn.MouseLeave:Connect(function()
		ctx.TweenTheme(snapBtn, "Card", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(snapBtn.MouseButton1Click:Connect(function()
		dockMode = "Left"
		snapBtn.Text = "Snap: Left"
		snapEditorLeft(true)
	end))

	ctx.TrackConnection(closeEditBtn.MouseEnter:Connect(function()
		ctx.PlayTween(x1, T_FAST, { BackgroundColor3 = THEME.CloseBtn })
		ctx.PlayTween(x2, T_FAST, { BackgroundColor3 = THEME.CloseBtn })
	end))
	ctx.TrackConnection(closeEditBtn.MouseLeave:Connect(function()
		ctx.TweenTheme(x1, "TextMuted", "BackgroundColor3", T_FAST)
		ctx.TweenTheme(x2, "TextMuted", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(closeEditBtn.MouseButton1Click:Connect(function()
		if ctx.EditToggleAPI then
			ctx.EditToggleAPI:Set(false)
		else
			ctx.Window.ToggleEditMode(false)
		end
	end))

	ctx.TrackConnection(editorHeader.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dockMode = "Free"
			snapBtn.Text = "Snap: Free"
			local dragStart = input.Position
			local startPos = editorPanel.Position
			ctx.StartDrag(input.UserInputType, function(moveInput)
				local delta = moveInput.Position - dragStart
				editorPanel.Position = UDim2.new(startPos.X.Scale, math.round(startPos.X.Offset + delta.X), startPos.Y.Scale, math.round(startPos.Y.Offset + delta.Y))
				if ctx.Window._openPopups and #ctx.Window._openPopups > 0 then
					ctx.SyncOpenPopups()
				end
			end)
		end
	end))

	ctx.EditorSyncCallbacks = {}

	local editModeLoop = nil
	local function setEditMode(state)
		ctx.Window.IsEditMode = state
		if state then
			if ctx.ForceCloseRadial then
				ctx.ForceCloseRadial(false)
			end
			if not editModeLoop then
				editModeLoop = RS.RenderStepped:Connect(function()
					UIS.MouseIconEnabled = true
					UIS.MouseBehavior = Enum.MouseBehavior.Default
				end)
			end
			CAS:BindAction("AxiomEditSink", function() return Enum.ContextActionResult.Sink end, false,
				Enum.UserInputType.MouseButton2, Enum.UserInputType.MouseButton3,
				Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Space
			)
			editBackdrop.Visible = true
			editBlur.Enabled = true
			TS:Create(editBackdrop, T_EDIT, { BackgroundTransparency = 0.45 }):Play()
			TS:Create(editBlur, T_EDIT, { Size = 14 }):Play()

			if dockMode == "Left" then
				snapEditorLeft(false)
			end
			local targetPos = editorPanel.Position
			editorPanel.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset - 16, targetPos.Y.Scale, targetPos.Y.Offset)
			editorPanel.Visible = true
			for _, fn in ipairs(ctx.EditorSyncCallbacks) do
				fn(true)
			end
			TS:Create(editorPanel, T_EDIT, { Position = targetPos }):Play()
		else
			if editModeLoop then editModeLoop:Disconnect(); editModeLoop = nil end
			CAS:UnbindAction("AxiomEditSink")
			local bdTween = TS:Create(editBackdrop, T_MED, { BackgroundTransparency = 1 })
			bdTween:Play()
			bdTween.Completed:Once(function()
				if not ctx.Window.IsEditMode and editBackdrop.Parent then
					editBackdrop.Visible = false
				end
			end)
			local blTween = TS:Create(editBlur, T_MED, { Size = 0 })
			blTween:Play()
			blTween.Completed:Once(function()
				if not ctx.Window.IsEditMode and editBlur.Parent then
					editBlur.Enabled = false
				end
			end)
			editorPanel.Visible = false
			ctx.SyncOpenPopups()
		end
	end

	ctx.Window.ToggleEditMode = setEditMode
	ctx.ThemeEditorLeft = themeLeft
	ctx.ThemeEditorRight = themeRight
	ctx.EditorPanelStroke = panelStroke
end

local function createRadialMenuSystem(ctx, windowTitle, logoIconId)
	local THEME = ctx.THEME
	local radialScaleVal = isMobile and 0.65 or 1

	local radialBackdrop = Instance.new("TextButton")
	radialBackdrop.Name = "RadialMenuBackdrop"
	radialBackdrop.Position = UDim2.new(0, -20, 0, -100)
	radialBackdrop.Size = UDim2.new(1, 40, 1, 200)
	radialBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	radialBackdrop.BackgroundTransparency = 1
	radialBackdrop.BorderSizePixel = 0
	radialBackdrop.Text = ""
	radialBackdrop.AutoButtonColor = false
	radialBackdrop.Active = false
	radialBackdrop.Modal = false
	radialBackdrop.Visible = false
	radialBackdrop.ZIndex = 50000
	radialBackdrop.Parent = ctx.screenGui

	local radialBlur = Instance.new("BlurEffect")
	radialBlur.Name = "UI_RadialMenu_Blur"
	radialBlur.Size = 0
	radialBlur.Enabled = false
	radialBlur.Parent = Lighting
	ctx.RadialBlur = radialBlur

	local radialRoot = Instance.new("Frame")
	radialRoot.Name = "RadialMenuRoot"
	radialRoot.Size = UDim2.fromScale(1, 1)
	radialRoot.Position = UDim2.fromScale(0, 0)
	radialRoot.BackgroundTransparency = 1
	radialRoot.BorderSizePixel = 0
	radialRoot.Visible = false
	radialRoot.ZIndex = 50001
	radialRoot.Parent = ctx.screenGui

	local rootScale = Instance.new("UIScale")
	rootScale.Scale = radialScaleVal
	rootScale.Parent = radialRoot

	local wheelLayer = Instance.new("Frame")
	wheelLayer.Name = "WheelLayer"
	wheelLayer.Size = UDim2.fromScale(1, 1)
	wheelLayer.BackgroundTransparency = 1
	wheelLayer.ZIndex = 50005
	wheelLayer.Parent = radialRoot

	local wheelLinesFolder = Instance.new("Frame")
	wheelLinesFolder.Name = "WheelLines"
	wheelLinesFolder.Size = UDim2.fromScale(1, 1)
	wheelLinesFolder.BackgroundTransparency = 1
	wheelLinesFolder.ZIndex = 50006
	wheelLinesFolder.Parent = wheelLayer

	local wheelCenterHolder = Instance.new("Frame")
	wheelCenterHolder.Name = "WheelCenter"
	wheelCenterHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	wheelCenterHolder.Position = UDim2.fromScale(0.5, 0.5)
	wheelCenterHolder.Size = UDim2.fromOffset(108, 108)
	wheelCenterHolder.BackgroundTransparency = 1
	wheelCenterHolder.ZIndex = 50008
	wheelCenterHolder.Parent = wheelLayer

	local wheelCenterScale = Instance.new("UIScale")
	wheelCenterScale.Scale = 1
	wheelCenterScale.Parent = wheelCenterHolder

	local wheelCenterRing = Instance.new("Frame")
	wheelCenterRing.Size = UDim2.fromScale(1, 1)
	wheelCenterRing.BorderSizePixel = 0
	wheelCenterRing.ZIndex = 50008
	wheelCenterRing.Parent = wheelCenterHolder
	ctx.ApplyTheme(wheelCenterRing, "Background", "BackgroundColor3")
	local wcCorner = Instance.new("UICorner")
	wcCorner.CornerRadius = UDim.new(1, 0)
	wcCorner.Parent = wheelCenterRing

	local wcStroke = Instance.new("UIStroke")
	wcStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	wcStroke.Thickness = 1
	wcStroke.Parent = wheelCenterRing
	ctx.ApplyTheme(wcStroke, "Outlines", "Color")
	ctx.AttachDoubleOutline(wheelCenterRing, wcStroke, nil, 999)

	local wcTitle = Instance.new("TextLabel")
	wcTitle.Size = UDim2.new(1, -18, 0, 20)
	wcTitle.Position = UDim2.new(0.5, 0, 0.5, -13)
	wcTitle.AnchorPoint = Vector2.new(0.5, 0.5)
	wcTitle.BackgroundTransparency = 1
	wcTitle.TextSize = 13
	wcTitle.Text = windowTitle or "Menu"
	wcTitle.TextTruncate = Enum.TextTruncate.AtEnd
	wcTitle.ZIndex = 50009
	wcTitle.Parent = wheelCenterRing
	ctx.ApplyTheme(wcTitle, "Text", "TextColor3")
	ctx.ApplyTheme(wcTitle, "TextFont", "Font")

	local wcSubPill = Instance.new("Frame")
	wcSubPill.AnchorPoint = Vector2.new(0.5, 0.5)
	wcSubPill.Position = UDim2.new(0.5, 0, 0.5, 13)
	wcSubPill.AutomaticSize = Enum.AutomaticSize.X
	wcSubPill.Size = UDim2.new(0, 0, 0, 18)
	wcSubPill.BorderSizePixel = 0
	wcSubPill.ZIndex = 50009
	wcSubPill.Parent = wheelCenterRing
	ctx.ApplyTheme(wcSubPill, "Input", "BackgroundColor3")
	local wcSubC = Instance.new("UICorner")
	wcSubC.Parent = wcSubPill
	ctx.RegisterCorner(wcSubC, "Element")
	local wcSubStroke = Instance.new("UIStroke")
	wcSubStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	wcSubStroke.Thickness = 1
	wcSubStroke.Parent = wcSubPill
	ctx.ApplyTheme(wcSubStroke, "Outlines", "Color")
	local wcSubPad = Instance.new("UIPadding")
	wcSubPad.PaddingLeft, wcSubPad.PaddingRight = UDim.new(0, 7), UDim.new(0, 7)
	wcSubPad.Parent = wcSubPill

	local wcSub = Instance.new("TextLabel")
	wcSub.AutomaticSize = Enum.AutomaticSize.X
	wcSub.Size = UDim2.new(0, 0, 1, 0)
	wcSub.BackgroundTransparency = 1
	wcSub.TextSize = 10
	wcSub.Text = "Select Tab"
	wcSub.TextTruncate = Enum.TextTruncate.AtEnd
	wcSub.ZIndex = 50010
	wcSub.Parent = wcSubPill
	ctx.ApplyTheme(wcSub, "TextMuted", "TextColor3")
	ctx.ApplyTheme(wcSub, "SubtextFont", "Font")

	local wheelNodesFolder = Instance.new("Frame")
	wheelNodesFolder.Name = "WheelNodes"
	wheelNodesFolder.Size = UDim2.fromScale(1, 1)
	wheelNodesFolder.BackgroundTransparency = 1
	wheelNodesFolder.ZIndex = 50010
	wheelNodesFolder.Parent = wheelLayer

	local cursorDot = Instance.new("Frame")
	cursorDot.Name = "CursorOriginDot"
	cursorDot.Size = UDim2.fromOffset(8, 8)
	cursorDot.AnchorPoint = Vector2.new(0.5, 0.5)
	cursorDot.BorderSizePixel = 0
	cursorDot.ZIndex = 50025
	cursorDot.Parent = wheelLayer
	ctx.ApplyTheme(cursorDot, "Accent", "BackgroundColor3")
	local cdCorner = Instance.new("UICorner")
	cdCorner.CornerRadius = UDim.new(1, 0)
	cdCorner.Parent = cursorDot

	local cdRing = Instance.new("Frame")
	cdRing.Size = UDim2.fromOffset(16, 16)
	cdRing.Position = UDim2.fromScale(0.5, 0.5)
	cdRing.AnchorPoint = Vector2.new(0.5, 0.5)
	cdRing.BackgroundTransparency = 1
	cdRing.ZIndex = 50024
	cdRing.Parent = cursorDot
	local cdrC = Instance.new("UICorner")
	cdrC.CornerRadius = UDim.new(1, 0)
	cdrC.Parent = cdRing
	local cursorRingStroke = Instance.new("UIStroke")
	cursorRingStroke.Thickness = 1
	cursorRingStroke.Parent = cdRing
	ctx.ApplyTheme(cursorRingStroke, "Accent", "Color")

	local tabViewLayer = Instance.new("Frame")
	tabViewLayer.Name = "TabViewLayer"
	tabViewLayer.Size = UDim2.fromScale(1, 1)
	tabViewLayer.BackgroundTransparency = 1
	tabViewLayer.Visible = false
	tabViewLayer.ZIndex = 50015
	tabViewLayer.Parent = radialRoot

	local tabLinesFolder = Instance.new("Frame")
	tabLinesFolder.Name = "TabConnectorLines"
	tabLinesFolder.Size = UDim2.fromScale(1, 1)
	tabLinesFolder.BackgroundTransparency = 1
	tabLinesFolder.ZIndex = 50016
	tabLinesFolder.Parent = tabViewLayer

	local tabPodsFolder = Instance.new("Frame")
	tabPodsFolder.Name = "TabPods"
	tabPodsFolder.Size = UDim2.fromScale(1, 1)
	tabPodsFolder.BackgroundTransparency = 1
	tabPodsFolder.ZIndex = 50020
	tabPodsFolder.Parent = tabViewLayer

	local function makeWingScroll(name)
		local sf = Instance.new("ScrollingFrame")
		sf.Name = name
		sf.BackgroundTransparency = 1
		sf.BorderSizePixel = 0
		sf.ScrollBarThickness = 2
		sf.ScrollingDirection = Enum.ScrollingDirection.Y
		sf.ClipsDescendants = true
		sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.AutomaticCanvasSize = Enum.AutomaticSize.None
		sf.Visible = false
		sf.ZIndex = 50020
		sf.Parent = tabPodsFolder
		ctx.ApplyTheme(sf, "Outlines", "ScrollBarImageColor3")
		return sf
	end

	local wingLeftScroll = makeWingScroll("WingLeftScroll")
	local wingRightScroll = makeWingScroll("WingRightScroll")
	local wingCenterScroll = makeWingScroll("WingCenterScroll")

	local hubHolder = Instance.new("Frame")
	hubHolder.Name = "RadialReturnHub"
	hubHolder.Size = UDim2.fromOffset(86, 86)
	hubHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	hubHolder.Position = UDim2.fromScale(0.5, 0.5)
	hubHolder.BackgroundTransparency = 1
	hubHolder.ZIndex = 50035
	hubHolder.Parent = tabViewLayer

	local hubScale = Instance.new("UIScale")
	hubScale.Scale = 1
	hubScale.Parent = hubHolder

	local hubButton = Instance.new("TextButton")
	hubButton.Name = "HubBackButton"
	hubButton.Size = UDim2.fromScale(1, 1)
	hubButton.AutoButtonColor = false
	hubButton.Text = ""
	hubButton.BorderSizePixel = 0
	hubButton.ZIndex = 50036
	hubButton.Parent = hubHolder
	ctx.ApplyTheme(hubButton, "Background", "BackgroundColor3")
	ctx.TrackClickGuard(hubButton)

	local hubCorner = Instance.new("UICorner")
	hubCorner.CornerRadius = UDim.new(1, 0)
	hubCorner.Parent = hubButton

	local hubStroke = Instance.new("UIStroke")
	hubStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	hubStroke.Thickness = 1
	hubStroke.Parent = hubButton
	ctx.ApplyTheme(hubStroke, "Outlines", "Color")
	ctx.AttachDoubleOutline(hubButton, hubStroke, nil, 999)

	local hubIcon = Instance.new("ImageLabel")
	hubIcon.Size = UDim2.fromOffset(26, 26)
	hubIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	hubIcon.Position = UDim2.new(0.5, 0, 0.5, -10)
	hubIcon.BackgroundTransparency = 1
	hubIcon.ZIndex = 50038
	hubIcon.Parent = hubButton
	ctx.ApplyTheme(hubIcon, "Text", "ImageColor3")

	local hubLetter = Instance.new("TextLabel")
	hubLetter.Size = UDim2.fromOffset(26, 26)
	hubLetter.AnchorPoint = Vector2.new(0.5, 0.5)
	hubLetter.Position = UDim2.new(0.5, 0, 0.5, -10)
	hubLetter.BackgroundTransparency = 1
	hubLetter.TextSize = 20
	hubLetter.Text = "T"
	hubLetter.Visible = false
	hubLetter.ZIndex = 50038
	hubLetter.Parent = hubButton
	ctx.ApplyTheme(hubLetter, "Text", "TextColor3")
	ctx.ApplyTheme(hubLetter, "TextFont", "Font")

	local hubBackText = Instance.new("TextLabel")
	hubBackText.Size = UDim2.new(1, -14, 0, 16)
	hubBackText.AnchorPoint = Vector2.new(0.5, 0.5)
	hubBackText.Position = UDim2.new(0.5, 0, 0.5, 16)
	hubBackText.BackgroundTransparency = 1
	hubBackText.TextSize = 11
	hubBackText.Text = "← Tabs"
	hubBackText.ZIndex = 50038
	hubBackText.Parent = hubButton
	ctx.ApplyTheme(hubBackText, "Accent", "TextColor3")
	ctx.ApplyTheme(hubBackText, "TextFont", "Font")

	local hubTabPill = Instance.new("Frame")
	hubTabPill.AnchorPoint = Vector2.new(0.5, 0)
	hubTabPill.Position = UDim2.new(0.5, 0, 1, 7)
	hubTabPill.AutomaticSize = Enum.AutomaticSize.X
	hubTabPill.Size = UDim2.new(0, 0, 0, 20)
	hubTabPill.BorderSizePixel = 0
	hubTabPill.ZIndex = 50037
	hubTabPill.Parent = hubHolder
	ctx.ApplyTheme(hubTabPill, "Input", "BackgroundColor3")
	ctx.ApplyTheme(hubTabPill, "InputTrans", "BackgroundTransparency")
	local htpC = Instance.new("UICorner")
	htpC.Parent = hubTabPill
	ctx.RegisterCorner(htpC, "Element")
	local htpStroke = Instance.new("UIStroke")
	htpStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	htpStroke.Thickness = 1
	htpStroke.Parent = hubTabPill
	ctx.ApplyTheme(htpStroke, "Outlines", "Color")
	local htpPad = Instance.new("UIPadding")
	htpPad.PaddingLeft, htpPad.PaddingRight = UDim.new(0, 9), UDim.new(0, 9)
	htpPad.Parent = hubTabPill
	local hubTabLbl = Instance.new("TextLabel")
	hubTabLbl.AutomaticSize = Enum.AutomaticSize.X
	hubTabLbl.Size = UDim2.new(0, 0, 1, 0)
	hubTabLbl.BackgroundTransparency = 1
	hubTabLbl.TextSize = 11
	hubTabLbl.Text = "Tab"
	hubTabLbl.ZIndex = 50038
	hubTabLbl.Parent = hubTabPill
	ctx.ApplyTheme(hubTabLbl, "Text", "TextColor3")
	ctx.ApplyTheme(hubTabLbl, "TextFont", "Font")

	local isHeld = false
	local isOpen = false
	local viewMode = "Wheel"
	local savedTab = nil
	local savedPodPositions = {}
	local openAlpha = 0
	local tabAnimAlpha = 0
	local wheelTime = 0
	local orbitAngle = 0
	local spinSpeed = 0.28
	local radialLoopConn = nil
	local prevMouseIcon = true
	local prevMouseBehavior = Enum.MouseBehavior.Default
	local prevMousePos = nil
	local mouseUnlockBound = false

	local wheelNodes = {}
	local wheelConns = {}
	local hoveredNode = nil
	local currentRingRadius = 175

	local activePods = {}
	local emptyPod = nil
	local currentBorrowedTab = nil
	local hubTargetPos = Vector2.zero
	local hubHoverAlpha = 0
	local relayoutQueued = false
	local isRelayoutingPods = false
	local pendingRelayout = false
	local usingWingScroll = false

	local function getScreenDims()
		local abs = ctx.screenGui.AbsoluteSize
		local sw = math.max(320, abs.X / radialScaleVal)
		local sh = math.max(240, abs.Y / radialScaleVal)
		return sw, sh
	end

	local function getMouseLocal()
		local okInset, tlInset = pcall(function()
			return GuiService:GetGuiInset()
		end)
		local inset = (okInset and tlInset and not ctx.screenGui.IgnoreGuiInset) and tlInset or Vector2.zero
		local raw = UIS:GetMouseLocation()
		return (raw - inset) / radialScaleVal
	end

	local function createConnectorLine(parent, zIdx)
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BorderSizePixel = 0
		line.ZIndex = zIdx
		line.Visible = false
		line.Parent = parent

		local lc = Instance.new("UICorner")
		lc.CornerRadius = UDim.new(1, 0)
		lc.Parent = line

		local grad = Instance.new("UIGradient")
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.45, 0.2),
			NumberSequenceKeypoint.new(1, 0)
		})
		grad.Parent = line
		return line
	end

	local function restoreBorrowedBlocks()
		for _, pod in ipairs(activePods) do
			pod.IsDragging = false
			if pod.Block and pod.Block.SetInRadial then
				pod.Block.SetInRadial(false)
			end
			if pod.Line then pod.Line:Destroy() end
			if pod.Holder then pod.Holder:Destroy() end
		end
		table.clear(activePods)
		if emptyPod then
			emptyPod:Destroy()
			emptyPod = nil
		end
		wingLeftScroll.Visible = false
		wingRightScroll.Visible = false
		wingCenterScroll.Visible = false
		wingLeftScroll.CanvasPosition = Vector2.zero
		wingRightScroll.CanvasPosition = Vector2.zero
		wingCenterScroll.CanvasPosition = Vector2.zero
		usingWingScroll = false
		if currentBorrowedTab then
			currentBorrowedTab._needsSync = true
			if currentBorrowedTab == ctx.Window.CurrentTab and currentBorrowedTab.Page and currentBorrowedTab.Page.Visible then
				currentBorrowedTab:_flushSync()
			end
			currentBorrowedTab = nil
		end
		if ctx.RestoreSearchAfterRadial then
			ctx.RestoreSearchAfterRadial()
		end
	end

	local scheduleRelayoutPods

	local function relayoutRadialPodsInner(preserveDraggedPos)
		if viewMode ~= "Tab" or not currentBorrowedTab then return end
		local sw, sh = getScreenDims()
		local cx, cy = sw * 0.5, sh * 0.5
		local marginX, marginY = 26, 26
		local hubHalfW, hubHalfH = 56, 58
		local podGapY = 16

		if #activePods == 0 then
			hubTargetPos = Vector2.new(cx, cy - 46)
			if emptyPod then
				emptyPod.Size = UDim2.fromOffset(safeClamp(math.floor(sw * 0.34), 240, 320), 66)
				emptyPod.Position = UDim2.fromOffset(cx, cy + 56)
			end
			return
		end

		local sideAvailW = (sw * 0.5) - hubHalfW - 34 - marginX
		local singleColMode = (#activePods >= 2 and sideAvailW < 230)
		local podW
		if #activePods == 1 or singleColMode then
			podW = safeClamp(math.floor(sw * 0.36), 250, 380)
			podW = math.min(podW, math.max(180, sw - marginX * 2))
		else
			podW = safeClamp(math.floor(sideAvailW), 230, 330)
		end

		for _, pod in ipairs(activePods) do
			pod.Holder.Size = UDim2.new(0, podW, 0, pod.Holder.Size.Y.Offset > 0 and pod.Holder.Size.Y.Offset or 100)
			pod.Block.Container.Size = UDim2.new(1, 0, 0, math.max(40, math.round(pod.Block.Inner.AbsoluteSize.Y / radialScaleVal)))
		end

		currentBorrowedTab._needsSync = true
		currentBorrowedTab:_flushSync()

		for _, pod in ipairs(activePods) do
			local natH = math.max(54, math.round(pod.Block.Inner.AbsoluteSize.Y / radialScaleVal))
			pod.NatH = natH
		end

		wingLeftScroll.Visible = false
		wingRightScroll.Visible = false
		wingCenterScroll.Visible = false
		usingWingScroll = false

		local tabSavedMap = savedPodPositions[currentBorrowedTab]

		if #activePods == 1 then
			local pod = activePods[1]
			pod.InScrollWing = false
			if pod.Holder.Parent ~= tabPodsFolder then pod.Holder.Parent = tabPodsFolder end
			local maxBelowH = math.max(150, sh - marginY * 2 - 122)
			local visH = math.min(pod.NatH, maxBelowH)
			local needsScroll = (pod.NatH > visH)
			pod.PodScroll.CanvasSize = UDim2.new(0, 0, 0, pod.NatH)
			pod.PodScroll.ScrollingEnabled = needsScroll
			pod.PodScroll.ClipsDescendants = needsScroll
			pod.PodScroll.ScrollBarThickness = needsScroll and 2 or 0

			local groupH = 92 + 24 + visH
			local startY = math.max(marginY, cy - groupH * 0.5)
			hubTargetPos = Vector2.new(cx, startY + 42)
			local defaultPos = Vector2.new(cx, startY + 92 + 24 + visH * 0.5)

			pod.TargetSize = Vector2.new(podW, visH)
			pod.Size = pod.TargetSize
			pod.Holder.Size = UDim2.fromOffset(podW, visH)
			pod.BaseDistX = 0
			pod.BaseDistY = math.abs(defaultPos.Y - hubTargetPos.Y)

			if preserveDraggedPos and pod.PosInitialized and not pod.WasInScrollWing then
				pod.Pos = Vector2.new(
					safeClamp(pod.Pos.X, marginX + podW * 0.5, sw - marginX - podW * 0.5),
					safeClamp(pod.Pos.Y, marginY + visH * 0.5, sh - marginY - visH * 0.5)
				)
			elseif tabSavedMap and tabSavedMap[pod.Block] then
				local sp = tabSavedMap[pod.Block]
				pod.Pos = Vector2.new(
					safeClamp(sp.X, marginX + podW * 0.5, sw - marginX - podW * 0.5),
					safeClamp(sp.Y, marginY + visH * 0.5, sh - marginY - visH * 0.5)
				)
				pod.PosInitialized = true
			else
				pod.Pos = defaultPos
				pod.PosInitialized = true
			end
			pod.WasInScrollWing = false
			return
		end

		if singleColMode then
			usingWingScroll = true
			hubTargetPos = Vector2.new(cx, marginY + 42)
			local topOffset = marginY + 114
			local availH = math.max(150, sh - topOffset - marginY)
			local totalH = 0
			for i, pod in ipairs(activePods) do
				totalH = totalH + pod.NatH
				if i < #activePods then totalH = totalH + podGapY end
			end
			wingCenterScroll.Visible = true
			wingCenterScroll.AnchorPoint = Vector2.new(0.5, 0)
			wingCenterScroll.Position = UDim2.fromOffset(cx, topOffset)
			wingCenterScroll.Size = UDim2.fromOffset(podW + 10, availH)
			wingCenterScroll.CanvasSize = UDim2.new(0, 0, 0, totalH + 8)

			local curY = 2
			for _, pod in ipairs(activePods) do
				pod.InScrollWing = true
				pod.WasInScrollWing = true
				pod.IsDragging = false
				pod.Holder.Parent = wingCenterScroll
				pod.PodScroll.CanvasSize = UDim2.new(0, 0, 0, pod.NatH)
				pod.PodScroll.ScrollingEnabled = false
				pod.PodScroll.ClipsDescendants = false
				pod.PodScroll.ScrollBarThickness = 0
				pod.TargetSize = Vector2.new(podW, pod.NatH)
				pod.Size = pod.TargetSize
				pod.Holder.Size = UDim2.fromOffset(podW, pod.NatH)
				local pos = Vector2.new(podW * 0.5 + 5, curY + pod.NatH * 0.5)
				pod.Pos = pos
				pod.PosInitialized = true
				pod.Holder.Position = UDim2.fromOffset(pos.X, pos.Y)
				curY = curY + pod.NatH + podGapY
			end
			return
		end

		hubTargetPos = Vector2.new(cx, cy)

		local origLeftCount, origRightCount = 0, 0
		for _, pod in ipairs(activePods) do
			if pod.Block.Side == "Right" then
				origRightCount = origRightCount + 1
			else
				origLeftCount = origLeftCount + 1
			end
		end

		local leftPods, rightPods = {}, {}
		if #activePods == 2 then
			table.insert(leftPods, activePods[1])
			table.insert(rightPods, activePods[2])
		elseif origLeftCount > 0 and origRightCount > 0 and math.abs(origLeftCount - origRightCount) <= 1 then
			for _, pod in ipairs(activePods) do
				if pod.Block.Side == "Right" then
					table.insert(rightPods, pod)
				else
					table.insert(leftPods, pod)
				end
			end
		else
			local leftH, rightH = 0, 0
			for _, pod in ipairs(activePods) do
				if leftH <= rightH then
					table.insert(leftPods, pod)
					leftH = leftH + pod.NatH + podGapY
				else
					table.insert(rightPods, pod)
					rightH = rightH + pod.NatH + podGapY
				end
			end
		end

		local availWingH = math.max(180, sh - marginY * 2)
		local wingGapX = hubHalfW + 34

		local function layoutWing(wingPods, sideSign, wingScroll)
			if #wingPods == 0 then return end
			local sumH = 0
			for i, pod in ipairs(wingPods) do
				sumH = sumH + pod.NatH
				if i < #wingPods then sumH = sumH + podGapY end
			end

			if sumH <= availWingH then
				local startY = cy - sumH * 0.5
				local curY = startY
				for _, pod in ipairs(wingPods) do
					local h = pod.NatH
					pod.InScrollWing = false
					if pod.Holder.Parent ~= tabPodsFolder then pod.Holder.Parent = tabPodsFolder end
					pod.PodScroll.CanvasSize = UDim2.new(0, 0, 0, h)
					pod.PodScroll.ScrollingEnabled = false
					pod.PodScroll.ClipsDescendants = false
					pod.PodScroll.ScrollBarThickness = 0

					local podCenterY = curY + h * 0.5
					local dy = math.abs(podCenterY - cy)
					local inward = 0
					local outwardBow = 0
					if #wingPods >= 2 then
						if dy >= hubHalfH + h * 0.5 + 14 then
							inward = 18 * math.min(1, (dy - 70) / 140)
						elseif dy < 65 then
							outwardBow = 10 * (1 - dy / 65)
						end
					end
					local innerEdge = math.max(wingGapX - inward + outwardBow, 44)
					if dy < hubHalfH + h * 0.5 + 14 then
						innerEdge = math.max(innerEdge, hubHalfW + 26)
					end
					local podCenterX = cx + sideSign * (innerEdge + podW * 0.5)
					podCenterX = safeClamp(podCenterX, marginX + podW * 0.5, sw - marginX - podW * 0.5)

					local defaultPos = Vector2.new(podCenterX, podCenterY)
					pod.TargetSize = Vector2.new(podW, h)
					pod.Size = pod.TargetSize
					pod.Holder.Size = UDim2.fromOffset(podW, h)
					pod.BaseDistX = math.abs(defaultPos.X - hubTargetPos.X)
					pod.BaseDistY = math.abs(defaultPos.Y - hubTargetPos.Y)

					if preserveDraggedPos and pod.PosInitialized and not pod.WasInScrollWing then
						pod.Pos = Vector2.new(
							safeClamp(pod.Pos.X, marginX + podW * 0.5, sw - marginX - podW * 0.5),
							safeClamp(pod.Pos.Y, marginY + h * 0.5, sh - marginY - h * 0.5)
						)
					elseif tabSavedMap and tabSavedMap[pod.Block] then
						local sp = tabSavedMap[pod.Block]
						pod.Pos = Vector2.new(
							safeClamp(sp.X, marginX + podW * 0.5, sw - marginX - podW * 0.5),
							safeClamp(sp.Y, marginY + h * 0.5, sh - marginY - h * 0.5)
						)
						pod.PosInitialized = true
					else
						pod.Pos = defaultPos
						pod.PosInitialized = true
					end
					pod.WasInScrollWing = false
					curY = curY + h + podGapY
				end
			else
				usingWingScroll = true
				local wingCenterX = cx + sideSign * (wingGapX + podW * 0.5)
				wingCenterX = safeClamp(wingCenterX, marginX + podW * 0.5, sw - marginX - podW * 0.5)
				wingScroll.Visible = true
				wingScroll.AnchorPoint = Vector2.new(0.5, 0.5)
				wingScroll.Position = UDim2.fromOffset(wingCenterX, cy)
				wingScroll.Size = UDim2.fromOffset(podW + 10, availWingH)
				wingScroll.CanvasSize = UDim2.new(0, 0, 0, sumH + 8)

				local curY = 2
				for _, pod in ipairs(wingPods) do
					local h = pod.NatH
					pod.InScrollWing = true
					pod.WasInScrollWing = true
					pod.IsDragging = false
					pod.Holder.Parent = wingScroll
					pod.PodScroll.CanvasSize = UDim2.new(0, 0, 0, h)
					pod.PodScroll.ScrollingEnabled = false
					pod.PodScroll.ClipsDescendants = false
					pod.PodScroll.ScrollBarThickness = 0
					pod.TargetSize = Vector2.new(podW, h)
					pod.Size = pod.TargetSize
					pod.Holder.Size = UDim2.fromOffset(podW, h)
					local pos = Vector2.new(podW * 0.5 + 5, curY + h * 0.5)
					pod.Pos = pos
					pod.PosInitialized = true
					pod.Holder.Position = UDim2.fromOffset(pos.X, pos.Y)
					curY = curY + h + podGapY
				end
			end
		end

		layoutWing(leftPods, -1, wingLeftScroll)
		layoutWing(rightPods, 1, wingRightScroll)
	end

	local function relayoutRadialPods(preserveDraggedPos)
		if viewMode ~= "Tab" or not currentBorrowedTab then return end
		if isRelayoutingPods then
			pendingRelayout = true
			return
		end
		isRelayoutingPods = true
		local ok, err = pcall(relayoutRadialPodsInner, preserveDraggedPos)
		isRelayoutingPods = false
		if not ok then
			warn("Radial relayout error:", err)
		end
		if pendingRelayout then
			pendingRelayout = false
			scheduleRelayoutPods()
		end
	end

	scheduleRelayoutPods = function()
		if isRelayoutingPods then
			pendingRelayout = true
			return
		end
		if relayoutQueued then return end
		relayoutQueued = true
		task.defer(function()
			relayoutQueued = false
			if isOpen and viewMode == "Tab" then
				relayoutRadialPods(true)
			end
		end)
	end

	local function beginPodDrag(pod, input)
		if not isOpen or viewMode ~= "Tab" or pod.InScrollWing then return end
		pod.IsDragging = true
		pod.Vel = Vector2.zero
		local startMouseRaw = input.Position
		local startPodPos = pod.Pos
		ctx.StartDrag(input.UserInputType, function(moveInput)
			if not pod.IsDragging then return end
			local sw, sh = getScreenDims()
			local marginX, marginY = 18, 18
			local delta = Vector2.new(moveInput.Position.X - startMouseRaw.X, moveInput.Position.Y - startMouseRaw.Y) / radialScaleVal
			local nx = safeClamp(startPodPos.X + delta.X, marginX + pod.Size.X * 0.5, sw - marginX - pod.Size.X * 0.5)
			local ny = safeClamp(startPodPos.Y + delta.Y, marginY + pod.Size.Y * 0.5, sh - marginY - pod.Size.Y * 0.5)
			pod.Pos = Vector2.new(nx, ny)
		end, function()
			pod.IsDragging = false
		end)
	end

	local function openTabInRadial(tabData)
		if not tabData then return end
		ctx.Window.CloseAllPopups(false)
		restoreBorrowedBlocks()
		if ctx.PauseSearchForRadial then
			ctx.PauseSearchForRadial()
		end

		savedTab = tabData
		currentBorrowedTab = tabData
		viewMode = "Tab"
		tabAnimAlpha = 0
		hubHoverAlpha = 0

		wheelLayer.Visible = false
		tabViewLayer.Visible = true

		if tabData.IconAsset and tabData.IconAsset ~= "" then
			hubIcon.Image = tabData.IconAsset
			hubIcon.Visible = true
			hubLetter.Visible = false
		else
			hubLetter.Text = getFirstChar(tabData.Name)
			hubLetter.Visible = true
			hubIcon.Visible = false
		end
		hubTabLbl.Text = tabData.Name

		local blocks = tabData._blocks or {}
		if #blocks == 0 then
			emptyPod = Instance.new("Frame")
			emptyPod.AnchorPoint = Vector2.new(0.5, 0.5)
			emptyPod.Size = UDim2.fromOffset(260, 66)
			emptyPod.BorderSizePixel = 0
			emptyPod.ZIndex = 50021
			emptyPod.Parent = tabPodsFolder
			ctx.ApplyTheme(emptyPod, "Background", "BackgroundColor3")
			ctx.ApplyTheme(emptyPod, "BackgroundTrans", "BackgroundTransparency")
			local ec = Instance.new("UICorner")
			ec.Parent = emptyPod
			ctx.RegisterCorner(ec, "Element")
			ctx.AttachStroke(emptyPod, "Always", "Element", true)

			local eLbl = Instance.new("TextLabel")
			eLbl.Size = UDim2.fromScale(1, 1)
			eLbl.BackgroundTransparency = 1
			eLbl.Text = "No blocks in this tab"
			eLbl.TextSize = 13
			eLbl.Parent = emptyPod
			ctx.ApplyTheme(eLbl, "TextMuted", "TextColor3")
			ctx.ApplyTheme(eLbl, "SubtextFont", "Font")
		else
			for _, blockEntry in ipairs(blocks) do
				local podHolder = Instance.new("Frame")
				podHolder.Name = "RadialPod_" .. tostring(blockEntry.Name)
				podHolder.AnchorPoint = Vector2.new(0.5, 0.5)
				podHolder.Size = UDim2.fromOffset(290, 100)
				podHolder.BackgroundTransparency = 1
				podHolder.ZIndex = 50021
				podHolder.Parent = tabPodsFolder

				local podScroll = Instance.new("ScrollingFrame")
				podScroll.Size = UDim2.fromScale(1, 1)
				podScroll.BackgroundTransparency = 1
				podScroll.BorderSizePixel = 0
				podScroll.ScrollBarThickness = 0
				podScroll.ScrollingDirection = Enum.ScrollingDirection.Y
				podScroll.ClipsDescendants = false
				podScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
				podScroll.ZIndex = 50021
				podScroll.Parent = podHolder
				ctx.ApplyTheme(podScroll, "Outlines", "ScrollBarImageColor3")

				local line = createConnectorLine(tabLinesFolder, 50016)

				local pod = {
					Block = blockEntry,
					Holder = podHolder,
					PodScroll = podScroll,
					Line = line,
					HoverAlpha = 0,
					NatH = 100,
					Size = Vector2.new(290, 100),
					TargetSize = Vector2.new(290, 100),
					Pos = Vector2.zero,
					Vel = Vector2.zero,
					BaseDistX = 200,
					BaseDistY = 0,
					PosInitialized = false,
					IsDragging = false,
					InScrollWing = false,
					WasInScrollWing = false
				}

				blockEntry.SetInRadial(true, podScroll, radialScaleVal, scheduleRelayoutPods, function(input)
					beginPodDrag(pod, input)
				end)

				table.insert(activePods, pod)
			end
		end

		relayoutRadialPods(false)
		task.defer(function()
			if isOpen and viewMode == "Tab" then
				relayoutRadialPods(true)
			end
		end)
	end

	local function clearWheelNodes()
		for _, c in ipairs(wheelConns) do
			if c.Connected then c:Disconnect() end
		end
		table.clear(wheelConns)
		for _, node in ipairs(wheelNodes) do
			if node.Line then node.Line:Destroy() end
			if node.Holder then node.Holder:Destroy() end
		end
		table.clear(wheelNodes)
		hoveredNode = nil
	end

	local function buildWheelNodes()
		clearWheelNodes()
		local sw, sh = getScreenDims()
		local sortedTabs = {}
		for _, t in ipairs(ctx.Window.Tabs) do
			table.insert(sortedTabs, t)
		end
		table.sort(sortedTabs, function(a, b)
			if a.IsSettings ~= b.IsSettings then
				return not a.IsSettings
			end
			return (a.Button.LayoutOrder or 0) < (b.Button.LayoutOrder or 0)
		end)

		local count = #sortedTabs
		if count == 0 then return end

		local circleD = (count <= 7) and 72 or (count <= 10 and 62 or 54)
		local circleR = circleD * 0.5
		local minDim = math.min(sw, sh)
		local idealR = safeClamp(125 + count * 11, 150, 228)
		currentRingRadius = math.min(idealR, math.max(98, minDim * 0.34))

		for i, tabData in ipairs(sortedTabs) do
			local baseAngle = -math.pi * 0.5 + (i - 1) * ((math.pi * 2) / count)
			local line = createConnectorLine(wheelLinesFolder, 50006)

			local holder = Instance.new("Frame")
			holder.Name = "WheelNode_" .. tostring(tabData.Name)
			holder.Size = UDim2.fromOffset(circleD, circleD)
			holder.AnchorPoint = Vector2.new(0.5, 0.5)
			holder.BackgroundTransparency = 1
			holder.ZIndex = 50010
			holder.Parent = wheelNodesFolder

			local hScale = Instance.new("UIScale")
			hScale.Scale = 1
			hScale.Parent = holder

			local circleBtn = Instance.new("TextButton")
			circleBtn.Size = UDim2.fromScale(1, 1)
			circleBtn.AutoButtonColor = false
			circleBtn.Text = ""
			circleBtn.BorderSizePixel = 0
			circleBtn.ZIndex = 50011
			circleBtn.Parent = holder
			ctx.ApplyTheme(circleBtn, "Background", "BackgroundColor3")
			ctx.TrackClickGuard(circleBtn)

			local cCorner = Instance.new("UICorner")
			cCorner.CornerRadius = UDim.new(1, 0)
			cCorner.Parent = circleBtn

			local cStroke = Instance.new("UIStroke")
			cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			cStroke.Thickness = 1
			cStroke.Parent = circleBtn
			ctx.ApplyTheme(cStroke, "Outlines", "Color")
			local _, _, cDoubleItem = ctx.AttachDoubleOutline(circleBtn, cStroke, nil, 999)

			local iconImg, letterLbl
			local hasIcon = (tabData.IconAsset and tabData.IconAsset ~= "")
			if hasIcon then
				local iSz = math.round(circleD * 0.44)
				iconImg = Instance.new("ImageLabel")
				iconImg.Size = UDim2.fromOffset(iSz, iSz)
				iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
				iconImg.Position = UDim2.fromScale(0.5, 0.5)
				iconImg.BackgroundTransparency = 1
				iconImg.Image = tabData.IconAsset
				iconImg.ZIndex = 50013
				iconImg.Parent = circleBtn
				ctx.ApplyTheme(iconImg, "Text", "ImageColor3")
			else
				letterLbl = Instance.new("TextLabel")
				letterLbl.Size = UDim2.fromScale(1, 1)
				letterLbl.BackgroundTransparency = 1
				letterLbl.TextSize = math.round(circleD * 0.36)
				letterLbl.Text = getFirstChar(tabData.Name)
				letterLbl.ZIndex = 50013
				letterLbl.Parent = circleBtn
				ctx.ApplyTheme(letterLbl, "Text", "TextColor3")
				ctx.ApplyTheme(letterLbl, "TextFont", "Font")
			end

			local namePill = Instance.new("Frame")
			namePill.AnchorPoint = Vector2.new(0.5, 0)
			namePill.Position = UDim2.new(0.5, 0, 1, 7)
			namePill.AutomaticSize = Enum.AutomaticSize.X
			namePill.Size = UDim2.new(0, 0, 0, 20)
			namePill.BorderSizePixel = 0
			namePill.ZIndex = 50012
			namePill.Parent = holder
			ctx.ApplyTheme(namePill, "Input", "BackgroundColor3")
			local npC = Instance.new("UICorner")
			npC.Parent = namePill
			ctx.RegisterCorner(npC, "Element")
			local pillStroke = Instance.new("UIStroke")
			pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			pillStroke.Thickness = 1
			pillStroke.Parent = namePill
			ctx.ApplyTheme(pillStroke, "Outlines", "Color")
			local npPad = Instance.new("UIPadding")
			npPad.PaddingLeft, npPad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
			npPad.Parent = namePill

			local nameLbl = Instance.new("TextLabel")
			nameLbl.AutomaticSize = Enum.AutomaticSize.X
			nameLbl.Size = UDim2.new(0, 0, 1, 0)
			nameLbl.BackgroundTransparency = 1
			nameLbl.TextSize = 11
			nameLbl.Text = tabData.Name
			nameLbl.ZIndex = 50013
			nameLbl.Parent = namePill
			ctx.ApplyTheme(nameLbl, "TextMuted", "TextColor3")
			ctx.ApplyTheme(nameLbl, "SubtextFont", "Font")

			local node = {
				Tab = tabData,
				BaseAngle = baseAngle,
				BaseRadius = circleR,
				Holder = holder,
				Scale = hScale,
				Btn = circleBtn,
				Stroke = cStroke,
				DoubleItem = cDoubleItem,
				Icon = iconImg,
				Letter = letterLbl,
				NamePill = namePill,
				PillStroke = pillStroke,
				NameLbl = nameLbl,
				Line = line,
				Offset = Vector2.zero,
				Vel = Vector2.zero,
				HoverAlpha = 0,
				CurrentPos = Vector2.zero,
				Weight = 0.88 + ((i * 37) % 10) * 0.025,
				Phase = i * 1.93
			}

			table.insert(wheelConns, circleBtn.MouseButton1Click:Connect(function()
				if isOpen and viewMode == "Wheel" then
					openTabInRadial(tabData)
				end
			end))

			table.insert(wheelNodes, node)
		end
	end

	local function saveCurrentPodPositions()
		if currentBorrowedTab and not usingWingScroll and #activePods > 0 then
			local map = {}
			for _, pod in ipairs(activePods) do
				if pod.PosInitialized and not pod.WasInScrollWing then
					map[pod.Block] = pod.Pos
				end
			end
			savedPodPositions[currentBorrowedTab] = map
		end
	end

	local function returnToWheel()
		ctx.Window.CloseAllPopups(false)
		if currentBorrowedTab then
			savedPodPositions[currentBorrowedTab] = nil
		end
		restoreBorrowedBlocks()
		savedTab = nil
		viewMode = "Wheel"
		tabViewLayer.Visible = false
		wheelLayer.Visible = true
		buildWheelNodes()
		openAlpha = 0.25
		prevMousePos = getMouseLocal()
	end

	ctx.TrackConnection(hubButton.MouseButton1Click:Connect(function()
		if isOpen and viewMode == "Tab" then
			returnToWheel()
		end
	end))

	local function drawLineSegment(lineFrame, a, b, thickness, color, transparency)
		local seg = b - a
		local len = seg.Magnitude
		if len <= 2 then
			lineFrame.Visible = false
			return
		end
		local mid = (a + b) * 0.5
		lineFrame.Visible = true
		lineFrame.Position = UDim2.fromOffset(mid.X, mid.Y)
		lineFrame.Size = UDim2.fromOffset(len, thickness)
		lineFrame.Rotation = math.deg(math.atan2(seg.Y, seg.X))
		lineFrame.BackgroundColor3 = color
		lineFrame.BackgroundTransparency = safeClamp(transparency, 0, 1)
	end

	local function unbindMouseUnlock()
		if mouseUnlockBound then
			pcall(function() RS:UnbindFromRenderStep("AxiomRadialMouseUnlock") end)
			mouseUnlockBound = false
		end
		CAS:UnbindAction("AxiomRadialSink")
	end

	local function restoreMouseState()
		if not ctx.Window.IsEditMode and not ctx.IsUIOpen then
			UIS.MouseIconEnabled = prevMouseIcon
			UIS.MouseBehavior = prevMouseBehavior
		end
	end

	local function finishClose()
		if radialLoopConn then
			radialLoopConn:Disconnect()
			radialLoopConn = nil
		end
		restoreBorrowedBlocks()
		clearWheelNodes()
		radialBackdrop.Visible = false
		radialRoot.Visible = false
		tabViewLayer.Visible = false
		wheelLayer.Visible = false
		radialBlur.Enabled = false
		radialBlur.Size = 0
		prevMousePos = nil
	end

	local function startRadialLoop()
		if radialLoopConn then return end
		radialLoopConn = RS.RenderStepped:Connect(function(rawDt)
			if not radialRoot.Parent then
				if radialLoopConn then radialLoopConn:Disconnect(); radialLoopConn = nil end
				unbindMouseUnlock()
				return
			end

			local dt = math.min(rawDt, 0.05)
			local speed = isOpen and (1 / 0.16) or (1 / 0.13)
			if isOpen then
				openAlpha = math.min(1, openAlpha + dt * speed)
			else
				openAlpha = math.max(0, openAlpha - dt * speed)
			end

			local easedOpen = 1 - ((1 - openAlpha) ^ 3)
			radialBackdrop.BackgroundTransparency = 1 - (0.48 * easedOpen)
			radialBlur.Size = 8 * easedOpen

			if not isOpen and openAlpha <= 0.001 then
				finishClose()
				return
			end

			local sw, sh = getScreenDims()
			local center = Vector2.new(sw * 0.5, sh * 0.5)
			local mouseLocal = getMouseLocal()
			if not prevMousePos then prevMousePos = mouseLocal end
			local mouseDelta = mouseLocal - prevMousePos
			if mouseDelta.Magnitude > 110 then
				mouseDelta = mouseDelta.Unit * 110
			end
			prevMousePos = mouseLocal
			wheelTime = wheelTime + dt

			local bgTrans = safeClamp(THEME.BackgroundTrans, 0, 0.9)
			local inpTrans = safeClamp(THEME.InputTrans, 0, 0.9)

			if viewMode == "Wheel" then
				local targetSpinSpeed = hoveredNode and 0.05 or 0.30
				spinSpeed = spinSpeed + (targetSpinSpeed - spinSpeed) * math.min(1, dt * 8)
				orbitAngle = (orbitAngle + spinSpeed * dt) % (math.pi * 2)

				local curR = currentRingRadius * (0.35 + 0.65 * easedOpen)
				wheelCenterHolder.Position = UDim2.fromOffset(center.X, center.Y)
				wheelCenterScale.Scale = 0.45 + 0.55 * easedOpen
				wheelCenterRing.BackgroundTransparency = 1 - easedOpen * (1 - bgTrans)
				wcStroke.Transparency = 1 - easedOpen
				wcSubPill.BackgroundTransparency = 1 - easedOpen * (1 - inpTrans)
				wcSubStroke.Transparency = 1 - easedOpen
				wcTitle.TextTransparency = 1 - easedOpen
				wcSub.TextTransparency = 1 - easedOpen

				cursorDot.Position = UDim2.fromOffset(mouseLocal.X, mouseLocal.Y)
				cursorDot.BackgroundTransparency = 1 - easedOpen * 0.85
				cursorRingStroke.Transparency = 1 - easedOpen * 0.55

				local bestNode = nil
				local bestDist = math.huge
				if isOpen then
					for _, node in ipairs(wheelNodes) do
						local ang = node.BaseAngle + orbitAngle
						local dir = Vector2.new(math.cos(ang), math.sin(ang))
						local checkPos = (node.CurrentPos.Magnitude > 0) and node.CurrentPos or (center + dir * curR)
						local d = (mouseLocal - checkPos).Magnitude
						local hitR = node.BaseRadius * 1.24
						if d <= hitR and d < bestDist then
							bestDist = d
							bestNode = node
						end
					end
				end
				hoveredNode = bestNode

				if hoveredNode then
					wcTitle.Text = hoveredNode.Tab.Name
					local bCount = hoveredNode.Tab._blocks and #hoveredNode.Tab._blocks or 0
					wcSub.Text = tostring(bCount) .. (bCount == 1 and " block" or " blocks")
					wcStroke.Color = THEME.Accent
					wcStroke.Thickness = 1.4
					wcSubStroke.Color = THEME.Accent
					wcTitle.TextColor3 = THEME.Accent
				else
					wcTitle.Text = windowTitle or "Menu"
					wcSub.Text = "Select Tab"
					wcStroke.Color = THEME.Outlines
					wcStroke.Thickness = 1
					wcSubStroke.Color = THEME.Outlines
					wcTitle.TextColor3 = THEME.Text
				end

				local stiffness = 180
				local damping = 18
				local deltaMag = mouseDelta.Magnitude

				for _, node in ipairs(wheelNodes) do
					local isHov = (hoveredNode == node)
					local targetHov = isHov and 1 or 0
					node.HoverAlpha = node.HoverAlpha + (targetHov - node.HoverAlpha) * math.min(1, dt * 15)

					local ang = node.BaseAngle + orbitAngle
					local dir = Vector2.new(math.cos(ang), math.sin(ang))
					local basePos = center + dir * curR

					if deltaMag > 0.4 then
						local distToMouse = (basePos - mouseLocal).Magnitude
						local prox = safeClamp(1.15 - distToMouse / 540, 0.45, 1.15)
						local dragImpulse = mouseDelta * (1.45 * prox * node.Weight)
						local jitterAngle = wheelTime * 22 + node.Phase
						local jitterKick = Vector2.new(math.cos(jitterAngle), math.sin(jitterAngle * 1.31)) * math.min(deltaMag * 0.8, 26) * node.Weight
						node.Vel = node.Vel + (dragImpulse + jitterKick) * (isHov and 0.25 or 1)
					end

					local acc = (-stiffness * node.Offset) - (damping * node.Vel)
					node.Vel = node.Vel + acc * dt
					node.Offset = node.Offset + node.Vel * dt

					local maxOff = isHov and 3 or 9
					if node.Offset.Magnitude > maxOff then
						node.Offset = node.Offset.Unit * maxOff
					end

					local finalPos = basePos + node.Offset
					node.CurrentPos = finalPos

					local s = (0.35 + 0.65 * easedOpen) * (1 + 0.16 * node.HoverAlpha)
					node.Holder.Position = UDim2.fromOffset(math.round(finalPos.X), math.round(finalPos.Y))
					node.Scale.Scale = s
					node.Btn.Rotation = safeClamp(node.Offset.X * 0.25, -4, 4)

					node.Btn.BackgroundColor3 = THEME.Background:Lerp(THEME.Card, node.HoverAlpha * 0.45)
					node.Btn.BackgroundTransparency = 1 - easedOpen * (1 - bgTrans)
					node.Stroke.Color = THEME.Outlines:Lerp(THEME.Accent, node.HoverAlpha)
					node.Stroke.Thickness = 1 + 0.7 * node.HoverAlpha
					node.Stroke.Transparency = 1 - easedOpen
					if node.DoubleItem and node.DoubleItem.stroke then
						node.DoubleItem.stroke.Transparency = 1 - easedOpen
					end

					if node.Icon then
						node.Icon.ImageColor3 = THEME.Text:Lerp(THEME.Accent, node.HoverAlpha * 0.7)
						node.Icon.ImageTransparency = 1 - easedOpen
					end
					if node.Letter then
						node.Letter.TextColor3 = THEME.Text:Lerp(THEME.Accent, node.HoverAlpha * 0.85)
						node.Letter.TextTransparency = 1 - easedOpen
					end

					node.NamePill.BackgroundColor3 = THEME.Input
					node.NamePill.BackgroundTransparency = 1 - easedOpen * (1 - inpTrans)
					node.PillStroke.Color = THEME.Outlines:Lerp(THEME.Accent, node.HoverAlpha)
					node.PillStroke.Transparency = 1 - easedOpen
					node.NameLbl.TextColor3 = THEME.TextMuted:Lerp(THEME.Text, node.HoverAlpha)
					node.NameLbl.TextTransparency = 1 - easedOpen

					local v = finalPos - mouseLocal
					local dist = v.Magnitude
					local visCircleR = node.BaseRadius * s
					if dist > visCircleR + 6 then
						local ldir = v / dist
						local startPt = mouseLocal + ldir * 7
						local endPt = finalPos - ldir * (visCircleR + 2)
						local baseLineCol = THEME.Outlines:Lerp(THEME.TextMuted, 0.35)
						local lineCol = baseLineCol:Lerp(THEME.Accent, node.HoverAlpha)
						local lineThick = 1.2 + 1.3 * node.HoverAlpha
						local lineTrans = 1 - easedOpen * (0.45 + 0.5 * node.HoverAlpha)
						drawLineSegment(node.Line, startPt, endPt, lineThick, lineCol, lineTrans)
					else
						node.Line.Visible = false
					end
				end
			elseif viewMode == "Tab" then
				tabAnimAlpha = math.min(1, tabAnimAlpha + dt * (1 / 0.18))
				local easedTab = 1 - ((1 - tabAnimAlpha) ^ 3)

				local hubR = 43
				local distToHub = (mouseLocal - hubTargetPos).Magnitude
				local isHubHov = isOpen and (distToHub <= hubR * 1.18)
				hubHoverAlpha = hubHoverAlpha + ((isHubHov and 1 or 0) - hubHoverAlpha) * math.min(1, dt * 15)

				local hScale = (0.55 + 0.45 * easedTab) * (1 + 0.12 * hubHoverAlpha)
				hubHolder.Position = UDim2.fromOffset(math.round(hubTargetPos.X), math.round(hubTargetPos.Y))
				hubScale.Scale = hScale

				hubButton.BackgroundColor3 = THEME.Background:Lerp(THEME.Card, hubHoverAlpha * 0.45)
				hubButton.BackgroundTransparency = bgTrans
				hubStroke.Color = THEME.Outlines:Lerp(THEME.Accent, hubHoverAlpha)
				hubStroke.Thickness = 1 + 0.7 * hubHoverAlpha
				htpStroke.Color = THEME.Outlines:Lerp(THEME.Accent, hubHoverAlpha)

				if not usingWingScroll and #activePods > 0 then
					local marginX, marginY = 18, 18

					for _, pod in ipairs(activePods) do
						if not pod.IsDragging then
							local rel = pod.Pos - hubTargetPos
							local leashX = math.max(10, pod.BaseDistX + 36, (sw * 0.5 - pod.Size.X * 0.5 - 28) * 0.78)
							local leashY = math.max(10, pod.BaseDistY + 36, (sh * 0.5 - pod.Size.Y * 0.5 - 28) * 0.78)
							local norm = math.sqrt((rel.X / leashX) ^ 2 + (rel.Y / leashY) ^ 2)
							if norm > 1.0 then
								local boundaryPt = hubTargetPos + rel / norm
								local pull = boundaryPt - pod.Pos
								pod.Vel = pod.Vel + pull * (40 * dt)
							end
						end
					end

					local podGapPad = 14
					for i = 1, #activePods - 1 do
						local a = activePods[i]
						for j = i + 1, #activePods do
							local b = activePods[j]
							local diff = b.Pos - a.Pos
							local minX = (a.Size.X + b.Size.X) * 0.5 + podGapPad
							local minY = (a.Size.Y + b.Size.Y) * 0.5 + podGapPad
							local ox = minX - math.abs(diff.X)
							local oy = minY - math.abs(diff.Y)
							if ox > 0 and oy > 0 then
								local push
								if ox < oy then
									local sx = (diff.X >= 0) and 1 or -1
									if math.abs(diff.X) < 0.01 then sx = 1 end
									push = Vector2.new(sx * ox, 0)
								else
									local sy = (diff.Y >= 0) and 1 or -1
									if math.abs(diff.Y) < 0.01 then sy = 1 end
									push = Vector2.new(0, sy * oy)
								end

								if a.IsDragging and not b.IsDragging then
									b.Vel = b.Vel + push * (28 * dt)
									b.Pos = b.Pos + push * math.min(1, dt * 14)
								elseif b.IsDragging and not a.IsDragging then
									a.Vel = a.Vel - push * (28 * dt)
									a.Pos = a.Pos - push * math.min(1, dt * 14)
								elseif not a.IsDragging and not b.IsDragging then
									a.Vel = a.Vel - push * (16 * dt)
									b.Vel = b.Vel + push * (16 * dt)
									a.Pos = a.Pos - push * (0.5 * math.min(1, dt * 10))
									b.Pos = b.Pos + push * (0.5 * math.min(1, dt * 10))
								end
							end
						end
					end

					for _, pod in ipairs(activePods) do
						if not pod.IsDragging then
							local diff = pod.Pos - hubTargetPos
							local minX = (pod.Size.X * 0.5) + 56
							local minY = (pod.Size.Y * 0.5) + 64
							local ox = minX - math.abs(diff.X)
							local oy = minY - math.abs(diff.Y)
							if ox > 0 and oy > 0 then
								local push
								if ox < oy then
									local sx = (diff.X >= 0) and 1 or -1
									push = Vector2.new(sx * ox, 0)
								else
									local sy = (diff.Y >= 0) and 1 or -1
									push = Vector2.new(0, sy * oy)
								end
								pod.Vel = pod.Vel + push * (20 * dt)
								pod.Pos = pod.Pos + push * math.min(1, dt * 10)
							end
						end
					end

					local damp = math.exp(-9.5 * dt)
					for _, pod in ipairs(activePods) do
						if not pod.IsDragging then
							pod.Vel = pod.Vel * damp
							if pod.Vel.Magnitude < 0.4 then pod.Vel = Vector2.zero end
							pod.Pos = pod.Pos + pod.Vel * dt
							pod.Pos = Vector2.new(
								safeClamp(pod.Pos.X, marginX + pod.Size.X * 0.5, sw - marginX - pod.Size.X * 0.5),
								safeClamp(pod.Pos.Y, marginY + pod.Size.Y * 0.5, sh - marginY - pod.Size.Y * 0.5)
							)
						end
						local dispPos = hubTargetPos + (pod.Pos - hubTargetPos) * (0.82 + 0.18 * easedTab)
						pod.Holder.Position = UDim2.fromOffset(math.round(dispPos.X), math.round(dispPos.Y))
					end
				end

				local rootAbsPos = radialRoot.AbsolutePosition
				local hubRadiusActual = hubR * hScale

				for _, pod in ipairs(activePods) do
					local pAbsPos = (pod.Holder.AbsolutePosition - rootAbsPos) / radialScaleVal
					local pAbsSize = pod.Holder.AbsoluteSize / radialScaleVal
					local podCenter = pAbsPos + pAbsSize * 0.5

					local isPodHov = isOpen
						and mouseLocal.X >= pAbsPos.X and mouseLocal.X <= pAbsPos.X + pAbsSize.X
						and mouseLocal.Y >= pAbsPos.Y and mouseLocal.Y <= pAbsPos.Y + pAbsSize.Y
					pod.HoverAlpha = pod.HoverAlpha + ((isPodHov and 1 or 0) - pod.HoverAlpha) * math.min(1, dt * 15)

					if pod.Block and pod.Block.Stroke then
						pod.Block.Stroke.Enabled = true
						pod.Block.Stroke.Thickness = 1 + 0.6 * pod.HoverAlpha
						pod.Block.Stroke.Color = THEME.Outlines:Lerp(THEME.Accent, pod.HoverAlpha)
					end

					local offscreenFade = 1
					if usingWingScroll then
						if podCenter.Y < 20 or podCenter.Y > sh - 20 then
							offscreenFade = 0
						end
					end

					local dirToPod = podCenter - hubTargetPos
					local dist = dirToPod.Magnitude
					if dist > hubRadiusActual + 8 and offscreenFade > 0.05 then
						local dx = dirToPod.X
						local dy = dirToPod.Y
						local tx = (math.abs(dx) > 1e-4) and ((pAbsSize.X * 0.5) / math.abs(dx)) or 1e9
						local ty = (math.abs(dy) > 1e-4) and ((pAbsSize.Y * 0.5) / math.abs(dy)) or 1e9
						local tEdge = math.min(tx, ty)
						local podEdgePt = podCenter - dirToPod * tEdge
						local toEdge = podEdgePt - hubTargetPos
						if toEdge.Magnitude > hubRadiusActual + 6 then
							local u = toEdge.Unit
							local startPt = hubTargetPos + u * (hubRadiusActual + 3)
							local endPt = podEdgePt - u * 3
							local boost = math.max(pod.HoverAlpha, hubHoverAlpha * 0.75)
							local baseLineCol = THEME.Outlines:Lerp(THEME.TextMuted, 0.35)
							local lineCol = baseLineCol:Lerp(THEME.Accent, boost)
							local lineThick = 1.2 + 1.2 * boost
							local lineTrans = 1 - easedTab * (0.45 + 0.5 * boost) * offscreenFade
							drawLineSegment(pod.Line, startPt, endPt, lineThick, lineCol, lineTrans)
						else
							pod.Line.Visible = false
						end
					else
						pod.Line.Visible = false
					end
				end
			end
		end)
	end

	local function openRadial()
		if not ctx.RadialEnabled or isOpen or ctx.Window.IsEditMode or ctx.IsRadialDestroyed then return end
		isOpen = true

		prevMouseIcon = UIS.MouseIconEnabled
		prevMouseBehavior = UIS.MouseBehavior
		prevMousePos = getMouseLocal()

		radialBackdrop.Visible = true
		radialBackdrop.Active = true
		radialBackdrop.Modal = true
		radialRoot.Visible = true
		radialBlur.Enabled = true

		CAS:BindAction("AxiomRadialSink", function()
			return Enum.ContextActionResult.Sink
		end, false, Enum.UserInputType.MouseButton2, Enum.UserInputType.MouseButton3)

		if not mouseUnlockBound then
			mouseUnlockBound = true
			RS:BindToRenderStep("AxiomRadialMouseUnlock", Enum.RenderPriority.Last.Value, function()
				UIS.MouseIconEnabled = true
				UIS.MouseBehavior = Enum.MouseBehavior.Default
			end)
		end

		if savedTab and table.find(ctx.Window.Tabs, savedTab) then
			openTabInRadial(savedTab)
		else
			savedTab = nil
			viewMode = "Wheel"
			tabViewLayer.Visible = false
			wheelLayer.Visible = true
			buildWheelNodes()
		end

		startRadialLoop()
	end

	local function closeRadial(instant)
		if not isOpen and not instant then return end
		ctx.Window.CloseAllPopups(false)
		local focusedTB = UIS:GetFocusedTextBox()
		if focusedTB and focusedTB:IsDescendantOf(radialRoot) then
			focusedTB:ReleaseFocus()
		end

		if viewMode == "Tab" then
			saveCurrentPodPositions()
		end

		isOpen = false
		radialBackdrop.Modal = false
		radialBackdrop.Active = false
		unbindMouseUnlock()
		restoreMouseState()

		if viewMode == "Tab" then
			restoreBorrowedBlocks()
			tabViewLayer.Visible = false
		end

		if instant then
			openAlpha = 0
			finishClose()
		else
			startRadialLoop()
		end
	end

	function ctx.SetRadialHeld(held)
		if ctx.IsRadialDestroyed then return end
		if held then
			if not ctx.RadialEnabled or isHeld then return end
			isHeld = true
			openRadial()
		else
			if not isHeld and not isOpen then return end
			isHeld = false
			closeRadial(false)
		end
	end

	function ctx.ToggleRadial()
		if ctx.IsRadialDestroyed or not ctx.RadialEnabled then return end
		if isOpen then
			isHeld = false
			closeRadial(false)
		else
			isHeld = true
			openRadial()
		end
	end

	function ctx.ForceCloseRadial(destroyCleanup)
		isHeld = false
		if destroyCleanup then
			ctx.IsRadialDestroyed = true
		end
		closeRadial(true)
	end

	ctx.TrackConnection(ctx.screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if isOpen and viewMode == "Tab" then
			scheduleRelayoutPods()
		end
	end))
end

local function attachColorPicker(ctx, previewBox, initialColor, callback, reg)
	local h, s, v = initialColor:ToHSV()
	local currentColor = initialColor
	previewBox.BackgroundColor3 = currentColor
	ctx.TrackClickGuard(previewBox)

	local popupBuilt = false
	local isOpen = false
	local animToken = 0
	local lastAnchorX, lastAnchorY

	local popupHolder, popup, popupStroke
	local rInput, gInput, bInput, svSquare, hueOverlay, blackOverlay, dot, hueSlider, hueKnob
	local zLayers = {}

	local function setCPZIndex(baseZ)
		if not popupBuilt then return end
		popupHolder.ZIndex = baseZ
		popup.ZIndex = baseZ
		for _, entry in ipairs(zLayers) do
			entry.obj.ZIndex = baseZ + entry.offset
		end
	end

	local function updateColors(fromRGB, silent)
		currentColor = Color3.fromHSV(h, s, v)
		previewBox.BackgroundColor3 = currentColor
		if popupBuilt then
			if not fromRGB then
				rInput.Text = tostring(math.round(currentColor.R * 255))
				gInput.Text = tostring(math.round(currentColor.G * 255))
				bInput.Text = tostring(math.round(currentColor.B * 255))
			end
			hueOverlay.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			dot.Position = UDim2.new(s, 0, 1 - v, 0)
			hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
		end
		if not silent then
			callback(currentColor)
		end
	end

	local popupRecord = {
		Kind = "Colorpicker",
		Popup = nil,
		Anchor = previewBox,
		Trigger = previewBox,
		IsOpen = false,
		OwnerPage = reg and reg.OwnerPage or nil,
		IsInEditor = reg and reg.IsEditor or false,
		IsDetachedCheck = reg and reg.IsDetachedCheck or nil,
		Close = nil,
		SyncPosition = nil
	}

	local function computeTargetPos()
		local sw = ctx.screenGui.AbsoluteSize.X
		local sh = ctx.screenGui.AbsoluteSize.Y
		local absX = math.round(previewBox.AbsolutePosition.X + previewBox.AbsoluteSize.X + 10)
		local absY = math.round(previewBox.AbsolutePosition.Y)
		if sw > 0 then
			absX = safeClamp(absX, 184, math.max(184, sw - 4))
		end
		if sh > 0 then
			absY = safeClamp(absY, 4, math.max(4, sh - 248))
		end
		return absX, absY
	end

	local function closeCP()
		if not isOpen then return end
		isOpen = false
		popupRecord.IsOpen = false
		animToken = animToken + 1
		local token = animToken
		ctx.UnregisterOpenPopup(popupRecord)
		if popupHolder then
			local sizeT = ctx.PlayTween(popupHolder, T_FAST, { Size = UDim2.new(0, 162, 0, 220) })
			ctx.PlayTween(popup, T_FAST, { BackgroundTransparency = 1 })
			ctx.PlayTween(popupStroke, T_FAST, { Transparency = 1 })
			sizeT.Completed:Once(function()
				if token == animToken and not isOpen and popupHolder then
					popupHolder.Visible = false
				end
			end)
		end
	end

	popupRecord.Close = closeCP
	popupRecord.SyncPosition = function()
		if not popupHolder then return end
		local nx, ny = computeTargetPos()
		if nx ~= lastAnchorX or ny ~= lastAnchorY then
			lastAnchorX, lastAnchorY = nx, ny
			popupHolder.Position = UDim2.new(0, nx, 0, ny)
		end
	end

	local function ensurePopupBuilt()
		if popupBuilt then return end
		popupBuilt = true

		local function addZ(obj, offset)
			table.insert(zLayers, { obj = obj, offset = offset })
		end

		popupHolder = Instance.new("Frame")
		popupHolder.Name = "ColorPopupHolder"
		popupHolder.Size = UDim2.new(0, 180, 0, 244)
		popupHolder.AnchorPoint = Vector2.new(1, 0)
		popupHolder.BackgroundTransparency = 1
		popupHolder.Active = true
		popupHolder.Visible = false
		popupHolder.ZIndex = 100000
		popupHolder.Parent = ctx.PopupContainer
		ctx.TrackClickGuard(popupHolder)
		popupRecord.Popup = popupHolder

		popup = Instance.new("Frame")
		popup.Name = "ColorPopup"
		popup.Size = UDim2.fromScale(1, 1)
		popup.Position = UDim2.fromScale(0.5, 0.5)
		popup.AnchorPoint = Vector2.new(0.5, 0.5)
		popup.BorderSizePixel = 0
		popup.ClipsDescendants = true
		popup.Active = true
		popup.ZIndex = 100000
		popup.Parent = popupHolder
		ctx.ApplyTheme(popup, "Background", "BackgroundColor3")
		ctx.ApplyTheme(popup, "BackgroundTrans", "BackgroundTransparency")
		ctx.TrackClickGuard(popup)

		local popupCorner = Instance.new("UICorner")
		popupCorner.Parent = popup
		ctx.RegisterCorner(popupCorner, "Element")

		popupStroke = Instance.new("UIStroke")
		popupStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		popupStroke.Thickness = 1
		popupStroke.Enabled = (ctx.THEME.InternalOutlines == "Only Elements" or ctx.THEME.InternalOutlines == "All")
		popupStroke.Parent = popupHolder
		ctx.ApplyTheme(popupStroke, "Outlines", "Color")
		local holderCorner = Instance.new("UICorner")
		holderCorner.Parent = popupHolder
		ctx.RegisterCorner(holderCorner, "Element")

		local popupPadding = Instance.new("UIPadding")
		popupPadding.PaddingTop, popupPadding.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
		popupPadding.PaddingLeft, popupPadding.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
		popupPadding.Parent = popup

		local popupLayout = Instance.new("UIListLayout")
		popupLayout.SortOrder = Enum.SortOrder.LayoutOrder
		popupLayout.Padding = UDim.new(0, 10)
		popupLayout.Parent = popup

		local rgbContainer = Instance.new("Frame")
		rgbContainer.Size = UDim2.new(1, 0, 0, 24)
		rgbContainer.BackgroundTransparency = 1
		rgbContainer.LayoutOrder = 1
		rgbContainer.Parent = popup
		addZ(rgbContainer, 1)

		local rgbLayout = Instance.new("UIListLayout")
		rgbLayout.FillDirection = Enum.FillDirection.Horizontal
		rgbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		rgbLayout.Padding = UDim.new(0, 8)
		rgbLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rgbLayout.Parent = rgbContainer

		local function createRGBBox(order, prefix)
			local box = Instance.new("Frame")
			box.Size = UDim2.new(0, 48, 1, 0)
			box.LayoutOrder = order
			box.Parent = rgbContainer
			ctx.ApplyTheme(box, "Input", "BackgroundColor3")
			ctx.ApplyTheme(box, "InputTrans", "BackgroundTransparency")
			addZ(box, 1)

			local corner = Instance.new("UICorner")
			corner.Parent = box
			ctx.RegisterCorner(corner, "Element")
			ctx.AttachStroke(box, "Element", "Element")

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0, 16, 1, 0)
			lbl.Position = UDim2.new(0, 4, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = prefix
			lbl.TextSize = 11
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = box
			ctx.ApplyTheme(lbl, "TextMuted", "TextColor3")
			ctx.ApplyTheme(lbl, "TextFont", "Font")
			addZ(lbl, 2)

			local inp = Instance.new("TextBox")
			inp.Size = UDim2.new(1, -20, 1, 0)
			inp.Position = UDim2.new(0, 16, 0, 0)
			inp.BackgroundTransparency = 1
			inp.Text = "255"
			inp.TextSize = 11
			inp.TextXAlignment = Enum.TextXAlignment.Center
			inp.Parent = box
			ctx.ApplyTheme(inp, "Text", "TextColor3")
			ctx.ApplyTheme(inp, "TextFont", "Font")
			ctx.TrackClickGuard(inp)
			addZ(inp, 2)
			return inp
		end

		rInput = createRGBBox(1, "R:")
		gInput = createRGBBox(2, "G:")
		bInput = createRGBBox(3, "B:")

		svSquare = Instance.new("TextButton")
		svSquare.Size = UDim2.new(1, 0, 0, 160)
		svSquare.BackgroundColor3 = Color3.new(1, 1, 1)
		svSquare.BorderSizePixel = 0
		svSquare.AutoButtonColor = false
		svSquare.Text = ""
		svSquare.LayoutOrder = 2
		svSquare.Parent = popup
		ctx.TrackClickGuard(svSquare)
		addZ(svSquare, 1)
		local svC = Instance.new("UICorner")
		svC.CornerRadius = UDim.new(0, 6)
		svC.Parent = svSquare
		ctx.RegisterCorner(svC, "Element")

		hueOverlay = Instance.new("Frame")
		hueOverlay.Size = UDim2.fromScale(1, 1)
		hueOverlay.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		hueOverlay.BorderSizePixel = 0
		hueOverlay.Parent = svSquare
		addZ(hueOverlay, 1)
		local hoC = Instance.new("UICorner")
		hoC.CornerRadius = UDim.new(0, 6)
		hoC.Parent = hueOverlay
		ctx.RegisterCorner(hoC, "Element")

		local hueGrad = Instance.new("UIGradient")
		hueGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
		hueGrad.Parent = hueOverlay

		blackOverlay = Instance.new("Frame")
		blackOverlay.Size = UDim2.fromScale(1, 1)
		blackOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
		blackOverlay.BorderSizePixel = 0
		blackOverlay.Parent = svSquare
		addZ(blackOverlay, 2)
		local boC = Instance.new("UICorner")
		boC.CornerRadius = UDim.new(0, 6)
		boC.Parent = blackOverlay
		ctx.RegisterCorner(boC, "Element")

		local blackGrad = Instance.new("UIGradient")
		blackGrad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
		blackGrad.Rotation = 90
		blackGrad.Parent = blackOverlay

		dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, 10, 0, 10)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.new(s, 0, 1 - v, 0)
		dot.BackgroundColor3 = Color3.new(1, 1, 1)
		dot.BorderSizePixel = 0
		dot.Parent = svSquare
		addZ(dot, 3)
		local dotC = Instance.new("UICorner")
		dotC.CornerRadius = UDim.new(1, 0)
		dotC.Parent = dot
		local dotS = Instance.new("UIStroke")
		dotS.Color = Color3.new(0, 0, 0)
		dotS.Thickness = 1
		dotS.Parent = dot

		hueSlider = Instance.new("TextButton")
		hueSlider.Size = UDim2.new(1, 0, 0, 12)
		hueSlider.BackgroundColor3 = Color3.new(1, 1, 1)
		hueSlider.BorderSizePixel = 0
		hueSlider.AutoButtonColor = false
		hueSlider.Text = ""
		hueSlider.LayoutOrder = 3
		hueSlider.Parent = popup
		ctx.TrackClickGuard(hueSlider)
		addZ(hueSlider, 1)
		local hsC = Instance.new("UICorner")
		hsC.CornerRadius = UDim.new(0, 6)
		hsC.Parent = hueSlider
		ctx.RegisterCorner(hsC, "Element")

		local rainbowGrad = Instance.new("UIGradient")
		rainbowGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
		})
		rainbowGrad.Parent = hueSlider

		hueKnob = Instance.new("Frame")
		hueKnob.Size = UDim2.new(0, 4, 1, 4)
		hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
		hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
		hueKnob.BackgroundColor3 = Color3.new(1, 1, 1)
		hueKnob.BorderSizePixel = 0
		hueKnob.Parent = hueSlider
		addZ(hueKnob, 2)
		local hkC = Instance.new("UICorner")
		hkC.CornerRadius = UDim.new(1, 0)
		hkC.Parent = hueKnob
		local hkS = Instance.new("UIStroke")
		hkS.Color = Color3.new(0, 0, 0)
		hkS.Parent = hueKnob

		local function onRGBFocusLost()
			local r = math.clamp(tonumber(rInput.Text) or math.round(currentColor.R * 255), 0, 255)
			local g = math.clamp(tonumber(gInput.Text) or math.round(currentColor.G * 255), 0, 255)
			local b = math.clamp(tonumber(bInput.Text) or math.round(currentColor.B * 255), 0, 255)
			rInput.Text, gInput.Text, bInput.Text = tostring(r), tostring(g), tostring(b)
			h, s, v = Color3.fromRGB(r, g, b):ToHSV()
			updateColors(true, false)
		end
		ctx.TrackConnection(rInput.FocusLost:Connect(onRGBFocusLost))
		ctx.TrackConnection(gInput.FocusLost:Connect(onRGBFocusLost))
		ctx.TrackConnection(bInput.FocusLost:Connect(onRGBFocusLost))

		local function moveSV(input)
			s = math.clamp((input.Position.X - svSquare.AbsolutePosition.X) / math.max(svSquare.AbsoluteSize.X, 1), 0, 1)
			v = 1 - math.clamp((input.Position.Y - svSquare.AbsolutePosition.Y) / math.max(svSquare.AbsoluteSize.Y, 1), 0, 1)
			updateColors(false, false)
		end
		ctx.TrackConnection(svSquare.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				moveSV(input)
				ctx.StartDrag(input.UserInputType, moveSV)
			end
		end))

		local function moveHue(input)
			h = math.clamp((input.Position.X - hueSlider.AbsolutePosition.X) / math.max(hueSlider.AbsoluteSize.X, 1), 0, 1)
			updateColors(false, false)
		end
		ctx.TrackConnection(hueSlider.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				moveHue(input)
				ctx.StartDrag(input.UserInputType, moveHue)
			end
		end))

		updateColors(false, true)
	end

	ctx.TrackConnection(previewBox.MouseButton1Click:Connect(function()
		if isOpen then
			closeCP()
			return
		end
		ensurePopupBuilt()
		isOpen = true
		popupRecord.IsOpen = true
		animToken = animToken + 1

		setCPZIndex(ctx.NextPopupZIndex())
		popupStroke.Enabled = (ctx.THEME.InternalOutlines == "Only Elements" or ctx.THEME.InternalOutlines == "All")
		local nx, ny = computeTargetPos()
		lastAnchorX, lastAnchorY = nx, ny
		popupHolder.Position = UDim2.new(0, nx, 0, ny)
		popupHolder.Size = UDim2.new(0, 162, 0, 220)
		popup.BackgroundTransparency = 1
		popupStroke.Transparency = 1
		popupHolder.Visible = true
		updateColors(false, true)

		ctx.RegisterOpenPopup(popupRecord)
		ctx.PlayTween(popupHolder, T_BACK, { Size = UDim2.new(0, 180, 0, 244) })
		ctx.PlayTween(popup, T_MED, { BackgroundTransparency = ctx.THEME.BackgroundTrans })
		ctx.PlayTween(popupStroke, T_MED, { Transparency = 0 })
	end))

	local api = {}
	function api:SetColor(c, silent)
		h, s, v = c:ToHSV()
		updateColors(false, silent == true)
	end
	function api:GetColor()
		return currentColor
	end
	return api
end

local function createElementBase(ctx, blockContainer, height, strokeKind, bgKey, transKey)
	local elContainer = Instance.new("Frame")
	elContainer.Name = "ElementContainer"
	elContainer.Size = UDim2.new(1, 0, 0, height or 24)
	elContainer.BorderSizePixel = 0
	elContainer.LayoutOrder = 2
	elContainer.Parent = blockContainer
	ctx.ApplyTheme(elContainer, bgKey or "Element", "BackgroundColor3")
	ctx.ApplyTheme(elContainer, transKey or "ElementTrans", "BackgroundTransparency")

	local corner = Instance.new("UICorner")
	corner.Parent = elContainer
	ctx.RegisterCorner(corner, "Element")

	local stroke = ctx.AttachStroke(elContainer, strokeKind or "Element", "Element")
	return elContainer, stroke
end

local function buildDropdownElement(ctx, reg, dropConfig)
	local rawName = dropConfig.Name
	local dropName
	if rawName == false or rawName == "" then
		dropName = ""
	elseif rawName == nil then
		dropName = "Dropdown"
	else
		dropName = tostring(rawName)
	end
	local hasName = (dropName:match("%S") ~= nil)
	if not hasName then dropName = "" end
	local regName = hasName and dropName or (dropConfig.Flag or ("Dropdown_" .. tostring(reg.NextId())))

	local rawOptions = dropConfig.Options or {}
	local iconMap = dropConfig.Icons
	local callback = dropConfig.Callback or function() end
	local maxSelections = dropConfig.MaxSelections or math.huge
	local defaultOpt = dropConfig.Default
	local isMulti = dropConfig.Multi or false

	local parsedOptions = {}
	local optionNames = {}
	local optionIconMap = {}
	local hasAnyIcon = false

	local function ingestOptions(list)
		table.clear(parsedOptions)
		table.clear(optionNames)
		table.clear(optionIconMap)
		hasAnyIcon = false
		for _, opt in ipairs(list or {}) do
			local oName, oIcon = parseDropdownOption(opt, iconMap)
			table.insert(parsedOptions, { Name = oName, Icon = oIcon })
			table.insert(optionNames, oName)
			if oIcon ~= "" then
				optionIconMap[oName] = oIcon
				hasAnyIcon = true
			end
		end
	end
	ingestOptions(rawOptions)

	local selectedItems = isMulti and {} or nil
	local selectedItem = nil

	local ELEMENT_H = 24
	local ROW_H = 22

	local selectedBox, selectedBoxStroke = createElementBase(ctx, reg.Container, ELEMENT_H, "Always", "Element", "ElementTrans")
	selectedBox.Name = "DropdownBox"

	local topBar = Instance.new("TextButton")
	topBar.Size = UDim2.fromScale(1, 1)
	topBar.BackgroundTransparency = 1
	topBar.Text = ""
	topBar.ZIndex = 3
	topBar.Parent = selectedBox
	ctx.TrackClickGuard(topBar)

	local arrow = Instance.new("ImageLabel")
	arrow.Size = UDim2.new(0, 14, 0, 14)
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -10, 0.5, 0)
	arrow.BackgroundTransparency = 1
	arrow.Image = CHEVRON_DOWN_ICON_ID
	arrow.Rotation = 0
	arrow.ZIndex = 4
	arrow.Parent = selectedBox
	ctx.ApplyTheme(arrow, "TextMuted", "ImageColor3")

	local selectedIcon = Instance.new("ImageLabel")
	selectedIcon.Size = UDim2.new(0, 16, 0, 16)
	selectedIcon.AnchorPoint = Vector2.new(0, 0.5)
	selectedIcon.Position = UDim2.new(0, 10, 0.5, 0)
	selectedIcon.BackgroundTransparency = 1
	selectedIcon.ScaleType = Enum.ScaleType.Fit
	selectedIcon.Visible = false
	selectedIcon.ZIndex = 4
	selectedIcon.Parent = selectedBox

	local selectedText = Instance.new("TextLabel")
	selectedText.Size = UDim2.new(1, -42, 1, 0)
	selectedText.Position = UDim2.new(0, 10, 0, 0)
	selectedText.BackgroundTransparency = 1
	selectedText.TextSize = 12
	selectedText.Text = dropName
	selectedText.TextXAlignment = Enum.TextXAlignment.Left
	selectedText.TextTruncate = Enum.TextTruncate.None
	selectedText.ZIndex = 4
	selectedText.Parent = selectedBox
	ctx.ApplyTheme(selectedText, "TextMuted", "TextColor3")
	ctx.ApplyTheme(selectedText, "TextFont", "Font")

	local popupBuilt = false
	local popupDirty = true
	local isOpen = false
	local animToken = 0
	local isAnimatingPopup = false
	local dropPopup, dropClip, headerBar, searchClickCatcher, searchBox, arrowCloseBtn, headerArrow, headerIcon, headerText, dividerLine, scroll, scrollLayout, scrollPad, noResultsLabel
	local optionRows = {}
	local optionConns = {}
	local popupZLayers = {}
	local lastDropX, lastDropY, lastPopupBoxW, lastPopupBoxH, currentTargetH = 0, 0, 0, 0, 0
	local currentVisibleCount = #parsedOptions

	local function setDropdownZIndex(baseZ)
		if not popupBuilt then return end
		dropPopup.ZIndex = baseZ
		for _, entry in ipairs(popupZLayers) do
			entry.obj.ZIndex = baseZ + entry.offset
		end
		for _, row in ipairs(optionRows) do
			row.Btn.ZIndex = baseZ + 2
			row.HoverBg.ZIndex = baseZ + 2
			row.SelBg.ZIndex = baseZ + 3
			if row.Icon then row.Icon.ZIndex = baseZ + 4 end
			row.Label.ZIndex = baseZ + 4
			row.Check.ZIndex = baseZ + 4
		end
	end

	local function hasSelectionNow()
		if isMulti then
			return #selectedItems > 0
		else
			return selectedItem ~= nil
		end
	end

	local function getDisplayText()
		if hasSelectionNow() then
			local selStr = isMulti and table.concat(selectedItems, ", ") or selectedItem
			return hasName and (dropName .. " | " .. selStr) or selStr
		end
		return dropName
	end

	local function syncHeaderDisplay()
		local isSel = hasSelectionNow()
		local rawTxt = getDisplayText()
		local font = Enum.Font[ctx.THEME.TextFont] or Enum.Font.Gotham
		local sc = reg.GetScale(selectedBox)
		local availW = selectedText.AbsoluteSize.X / sc
		if availW <= 8 then
			availW = (selectedBox.AbsoluteSize.X / sc) - 42
		end

		local dispTxt
		if availW > 8 then
			dispTxt = truncateTwoDots(rawTxt, font, 12, availW - 2)
		else
			dispTxt = rawTxt
			reg.MarkDirty()
		end

		selectedText.Text = dispTxt
		selectedIcon.Visible = false
		selectedText.Position = UDim2.new(0, 10, 0, 0)
		selectedText.Size = UDim2.new(1, -42, 1, 0)
		ctx.ApplyTheme(selectedText, isSel and "Text" or "TextMuted", "TextColor3")
		if headerText then
			headerText.Text = dispTxt
			ctx.ApplyTheme(headerText, isSel and "Text" or "TextMuted", "TextColor3")
			if headerIcon then
				headerIcon.Visible = false
			end
			headerText.Position = UDim2.new(0, 10, 0, 0)
			headerText.Size = UDim2.new(1, -42, 1, 0)
		end
	end

	if defaultOpt then
		if isMulti and type(defaultOpt) == "table" then
			for _, opt in ipairs(defaultOpt) do
				local oName = parseDropdownOption(opt, iconMap)
				if table.find(optionNames, oName) and #selectedItems < maxSelections then
					table.insert(selectedItems, oName)
				end
			end
		elseif not isMulti then
			local oName = parseDropdownOption(defaultOpt, iconMap)
			if table.find(optionNames, oName) then
				selectedItem = oName
			end
		end
	end
	syncHeaderDisplay()

	reg.RegisterSync(syncHeaderDisplay)
	ctx.TrackConnection(selectedBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if not ctx.IsZooming and reg.IsVisible(selectedBox) then
			syncHeaderDisplay()
		end
	end))
	ctx.TrackConnection(selectedText:GetPropertyChangedSignal("Font"):Connect(syncHeaderDisplay))
	task.defer(syncHeaderDisplay)

	local function updateVisuals()
		if not popupBuilt then return end
		for _, row in ipairs(optionRows) do
			local isSel = (isMulti and table.find(selectedItems, row.Name) ~= nil) or (not isMulti and selectedItem == row.Name)
			if row.IsSelected ~= isSel then
				row.IsSelected = isSel
				row.Check.Visible = isSel
				if isOpen then
					ctx.PlayTween(row.SelBg, T_FAST, { BackgroundTransparency = isSel and 0.72 or 1 })
				else
					row.SelBg.BackgroundTransparency = isSel and 0.72 or 1
				end
			end
		end
	end

	local popupRecord = {
		Kind = "Dropdown",
		Popup = nil,
		Anchor = selectedBox,
		Trigger = topBar,
		IsOpen = false,
		OwnerPage = reg.OwnerPage,
		IsInEditor = reg.IsEditor,
		IsDetachedCheck = reg.IsDetachedCheck,
		Close = nil,
		SyncPosition = nil
	}

	local function computePopupHeight(boxH, countOverride)
		local total = (countOverride ~= nil) and countOverride or currentVisibleCount
		local visibleCount = math.clamp(total, 1, 5)
		return boxH + 1 + (visibleCount * ROW_H)
	end

	local function filterOptions(query, animateResize)
		if not popupBuilt then return end
		local q = string.lower(tostring(query or "")):match("^%s*(.-)%s*$") or ""
		local visibleCount = 0
		for _, row in ipairs(optionRows) do
			local match = (q == "") or (string.find(row.LowerName, q, 1, true) ~= nil)
			row.Btn.Visible = match
			if match then
				visibleCount = visibleCount + 1
			end
		end
		if noResultsLabel then
			noResultsLabel.Visible = (visibleCount == 0)
		end
		currentVisibleCount = visibleCount
		scroll.CanvasPosition = Vector2.zero
		if animateResize and isOpen then
			currentTargetH = computePopupHeight(lastPopupBoxH, currentVisibleCount)
			ctx.PlayTween(dropPopup, T_FAST, { Size = UDim2.new(0, lastPopupBoxW, 0, currentTargetH) })
		end
	end

	local function closeDropdown()
		if not isOpen then return end
		isOpen = false
		popupRecord.IsOpen = false
		animToken = animToken + 1
		local myToken = animToken
		isAnimatingPopup = true
		ctx.UnregisterOpenPopup(popupRecord)

		if dropPopup then
			if searchBox then
				if searchBox:IsFocused() then
					searchBox:ReleaseFocus()
				end
				searchBox.ClipsDescendants = false
				searchBox.Visible = false
				searchBox.Text = ""
			end
			if searchClickCatcher then
				searchClickCatcher.Visible = false
			end
			if headerText then
				headerText.Visible = true
			end

			local closeTween = ctx.PlayTween(dropPopup, T_MED, { Size = UDim2.new(0, lastPopupBoxW, 0, lastPopupBoxH) })
			ctx.PlayTween(arrow, T_MED, { Rotation = 0 })
			ctx.PlayTween(headerArrow, T_MED, { Rotation = 0 })
			closeTween.Completed:Once(function()
				if myToken ~= animToken or isOpen then return end
				isAnimatingPopup = false
				dropPopup.Visible = false
				ctx.ApplyTheme(selectedBox, "ElementTrans", "BackgroundTransparency")
				selectedText.Visible = true
				selectedIcon.Visible = false
				arrow.Visible = true
				selectedBoxStroke.Enabled = true
			end)
		else
			isAnimatingPopup = false
		end
	end

	popupRecord.Close = closeDropdown
	popupRecord.SyncPosition = function()
		if not dropPopup then return end
		local curBoxPos = selectedBox.AbsolutePosition
		local nx = math.round(curBoxPos.X)
		local ny = math.round(curBoxPos.Y)
		if nx ~= lastDropX or ny ~= lastDropY then
			lastDropX, lastDropY = nx, ny
			dropPopup.Position = UDim2.new(0, nx, 0, ny)
		end
		if not isAnimatingPopup then
			local curW = selectedBox.AbsoluteSize.X
			local curH = selectedBox.AbsoluteSize.Y
			if math.abs(curW - lastPopupBoxW) > 1 or math.abs(curH - lastPopupBoxH) > 1 then
				lastPopupBoxW = curW
				lastPopupBoxH = curH
				currentTargetH = computePopupHeight(curH)
				dropPopup.Size = UDim2.new(0, curW, 0, currentTargetH)
				headerBar.Size = UDim2.new(1, 0, 0, curH)
				dividerLine.Position = UDim2.new(0, 0, 0, curH)
				scroll.Position = UDim2.new(0, 0, 0, curH + 1)
				scroll.Size = UDim2.new(1, 0, 1, -(curH + 1))
			end
		end
	end

	local function rebuildOptionRows()
		if not popupBuilt then return end
		popupDirty = false
		for _, c in ipairs(optionConns) do
			if c.Connected then c:Disconnect() end
		end
		table.clear(optionConns)
		for _, row in ipairs(optionRows) do
			row.Btn:Destroy()
		end
		table.clear(optionRows)

		local baseZ = dropPopup.ZIndex
		for idx, opt in ipairs(parsedOptions) do
			local btn = Instance.new("TextButton")
			btn.Name = "Option_" .. tostring(idx)
			btn.Size = UDim2.new(1, 0, 0, ROW_H)
			btn.BackgroundTransparency = 1
			btn.BorderSizePixel = 0
			btn.AutoButtonColor = false
			btn.Text = ""
			btn.LayoutOrder = idx
			btn.ZIndex = baseZ + 2
			btn.Parent = scroll
			ctx.TrackClickGuard(btn)

			local hoverBg = Instance.new("Frame")
			hoverBg.Size = UDim2.fromScale(1, 1)
			hoverBg.BorderSizePixel = 0
			hoverBg.BackgroundTransparency = 1
			hoverBg.ZIndex = baseZ + 2
			hoverBg.Parent = btn
			ctx.ApplyTheme(hoverBg, "ElementHover", "BackgroundColor3")

			local selBg = Instance.new("Frame")
			selBg.Size = UDim2.fromScale(1, 1)
			selBg.BorderSizePixel = 0
			selBg.BackgroundTransparency = 1
			selBg.ZIndex = baseZ + 3
			selBg.Parent = btn
			ctx.ApplyTheme(selBg, "Accent", "BackgroundColor3")

			local img
			if hasAnyIcon and opt.Icon ~= "" then
				img = Instance.new("ImageLabel")
				img.Size = UDim2.new(0, 16, 0, 16)
				img.Position = UDim2.new(0, 10, 0.5, 0)
				img.AnchorPoint = Vector2.new(0, 0.5)
				img.BackgroundTransparency = 1
				img.ScaleType = Enum.ScaleType.Fit
				img.Image = opt.Icon
				img.ZIndex = baseZ + 4
				img.Parent = btn
			end

			local textOffset = (hasAnyIcon and opt.Icon ~= "") and 32 or 10
			local textLbl = Instance.new("TextLabel")
			textLbl.Size = UDim2.new(1, -(textOffset + 28), 1, 0)
			textLbl.Position = UDim2.new(0, textOffset, 0, 0)
			textLbl.BackgroundTransparency = 1
			textLbl.TextSize = 12
			textLbl.Text = opt.Name
			textLbl.TextXAlignment = Enum.TextXAlignment.Left
			textLbl.TextTruncate = Enum.TextTruncate.AtEnd
			textLbl.ZIndex = baseZ + 4
			textLbl.Parent = btn
			ctx.ApplyTheme(textLbl, "TextFont", "Font")
			ctx.ApplyTheme(textLbl, "Text", "TextColor3")

			local checkImg = Instance.new("ImageLabel")
			checkImg.Size = UDim2.new(0, 14, 0, 14)
			checkImg.AnchorPoint = Vector2.new(1, 0.5)
			checkImg.Position = UDim2.new(1, -10, 0.5, 0)
			checkImg.BackgroundTransparency = 1
			checkImg.Image = CHECK_ICON_ID
			checkImg.Visible = false
			checkImg.ZIndex = baseZ + 4
			checkImg.Parent = btn
			ctx.ApplyTheme(checkImg, "Text", "ImageColor3")

			local row = {
				Btn = btn,
				HoverBg = hoverBg,
				SelBg = selBg,
				Label = textLbl,
				Icon = img,
				Check = checkImg,
				Name = opt.Name,
				LowerName = string.lower(opt.Name),
				IsSelected = false
			}
			table.insert(optionRows, row)

			table.insert(optionConns, btn.MouseEnter:Connect(function()
				if not row.IsSelected then
					ctx.PlayTween(hoverBg, T_FAST, { BackgroundTransparency = 0.45 })
				end
			end))
			table.insert(optionConns, btn.MouseLeave:Connect(function()
				ctx.PlayTween(hoverBg, T_FAST, { BackgroundTransparency = 1 })
			end))
			table.insert(optionConns, btn.MouseButton1Click:Connect(function()
				if isMulti then
					local foundIdx = table.find(selectedItems, opt.Name)
					if foundIdx then
						table.remove(selectedItems, foundIdx)
					elseif #selectedItems < maxSelections then
						table.insert(selectedItems, opt.Name)
					end
					syncHeaderDisplay()
					callback(selectedItems)
					updateVisuals()
				else
					if selectedItem == opt.Name then
						selectedItem = nil
						syncHeaderDisplay()
						updateVisuals()
						callback(nil)
					else
						selectedItem = opt.Name
						syncHeaderDisplay()
						updateVisuals()
						callback(opt.Name)
						closeDropdown()
					end
				end
			end))
		end
		updateVisuals()
	end

	local function ensurePopupBuilt()
		if popupBuilt then return end
		popupBuilt = true

		local function addZ(obj, offset)
			table.insert(popupZLayers, { obj = obj, offset = offset })
		end

		dropPopup = Instance.new("Frame")
		dropPopup.Name = "DropdownPopup"
		dropPopup.BorderSizePixel = 0
		dropPopup.AnchorPoint = Vector2.new(0, 0)
		dropPopup.Active = true
		dropPopup.Visible = false
		dropPopup.ZIndex = 100000
		dropPopup.Parent = ctx.PopupContainer
		ctx.ApplyTheme(dropPopup, "Element", "BackgroundColor3")
		ctx.ApplyTheme(dropPopup, "ElementTrans", "BackgroundTransparency")
		ctx.TrackClickGuard(dropPopup)
		popupRecord.Popup = dropPopup

		local dpCorner = Instance.new("UICorner")
		dpCorner.Parent = dropPopup
		ctx.RegisterCorner(dpCorner, "Element")
		ctx.AttachStroke(dropPopup, "Always", "Element")

		dropClip = Instance.new("CanvasGroup")
		dropClip.Size = UDim2.fromScale(1, 1)
		dropClip.BackgroundTransparency = 1
		dropClip.BorderSizePixel = 0
		dropClip.GroupTransparency = 0
		dropClip.ZIndex = 100001
		dropClip.Parent = dropPopup
		local dcCorner = Instance.new("UICorner")
		dcCorner.Parent = dropClip
		ctx.RegisterCorner(dcCorner, "Element")
		addZ(dropClip, 1)

		headerBar = Instance.new("Frame")
		headerBar.Size = UDim2.new(1, 0, 0, ELEMENT_H)
		headerBar.BackgroundTransparency = 1
		headerBar.ZIndex = 100001
		headerBar.Parent = dropClip
		addZ(headerBar, 1)

		headerArrow = Instance.new("ImageLabel")
		headerArrow.Size = UDim2.new(0, 14, 0, 14)
		headerArrow.AnchorPoint = Vector2.new(1, 0.5)
		headerArrow.Position = UDim2.new(1, -10, 0.5, 0)
		headerArrow.BackgroundTransparency = 1
		headerArrow.Image = CHEVRON_DOWN_ICON_ID
		headerArrow.Rotation = 0
		headerArrow.ZIndex = 100002
		headerArrow.Parent = headerBar
		ctx.ApplyTheme(headerArrow, "TextMuted", "ImageColor3")
		addZ(headerArrow, 2)

		arrowCloseBtn = Instance.new("TextButton")
		arrowCloseBtn.Size = UDim2.new(0, 32, 1, 0)
		arrowCloseBtn.AnchorPoint = Vector2.new(1, 0)
		arrowCloseBtn.Position = UDim2.new(1, 0, 0, 0)
		arrowCloseBtn.BackgroundTransparency = 1
		arrowCloseBtn.Text = ""
		arrowCloseBtn.ZIndex = 100003
		arrowCloseBtn.Parent = headerBar
		ctx.TrackClickGuard(arrowCloseBtn)
		addZ(arrowCloseBtn, 3)

		headerIcon = Instance.new("ImageLabel")
		headerIcon.Size = UDim2.new(0, 16, 0, 16)
		headerIcon.AnchorPoint = Vector2.new(0, 0.5)
		headerIcon.Position = UDim2.new(0, 10, 0.5, 0)
		headerIcon.BackgroundTransparency = 1
		headerIcon.ScaleType = Enum.ScaleType.Fit
		headerIcon.Visible = false
		headerIcon.ZIndex = 100002
		headerIcon.Parent = headerBar
		addZ(headerIcon, 2)

		headerText = Instance.new("TextLabel")
		headerText.Size = UDim2.new(1, -42, 1, 0)
		headerText.Position = UDim2.new(0, 10, 0, 0)
		headerText.BackgroundTransparency = 1
		headerText.TextSize = 12
		headerText.Text = dropName
		headerText.TextXAlignment = Enum.TextXAlignment.Left
		headerText.TextTruncate = Enum.TextTruncate.None
		headerText.Visible = false
		headerText.ZIndex = 100002
		headerText.Parent = headerBar
		ctx.ApplyTheme(headerText, "TextMuted", "TextColor3")
		ctx.ApplyTheme(headerText, "TextFont", "Font")
		addZ(headerText, 2)

		searchClickCatcher = Instance.new("TextButton")
		searchClickCatcher.Size = UDim2.new(1, -32, 1, 0)
		searchClickCatcher.Position = UDim2.new(0, 0, 0, 0)
		searchClickCatcher.BackgroundTransparency = 1
		searchClickCatcher.Text = ""
		searchClickCatcher.AutoButtonColor = false
		searchClickCatcher.ZIndex = 100002
		searchClickCatcher.Parent = headerBar
		ctx.TrackClickGuard(searchClickCatcher)
		addZ(searchClickCatcher, 2)

		searchBox = Instance.new("TextBox")
		searchBox.Size = UDim2.new(1, -42, 1, 0)
		searchBox.Position = UDim2.new(0, 10, 0, 0)
		searchBox.BackgroundTransparency = 1
		searchBox.TextSize = 12
		searchBox.PlaceholderText = "Search..."
		searchBox.Text = ""
		searchBox.TextXAlignment = Enum.TextXAlignment.Left
		searchBox.TextTruncate = Enum.TextTruncate.AtEnd
		searchBox.ClearTextOnFocus = false
		searchBox.ClipsDescendants = false
		searchBox.ZIndex = 100003
		searchBox.Parent = headerBar
		ctx.ApplyTheme(searchBox, "Text", "TextColor3")
		ctx.ApplyTheme(searchBox, "TextMuted", "PlaceholderColor3")
		ctx.ApplyTheme(searchBox, "TextFont", "Font")
		ctx.TrackClickGuard(searchBox)
		addZ(searchBox, 3)

		dividerLine = Instance.new("Frame")
		dividerLine.Size = UDim2.new(1, 0, 0, 1)
		dividerLine.Position = UDim2.new(0, 0, 0, ELEMENT_H)
		dividerLine.BorderSizePixel = 0
		dividerLine.ZIndex = 100002
		dividerLine.Parent = dropClip
		ctx.ApplyTheme(dividerLine, "Outlines", "BackgroundColor3")
		addZ(dividerLine, 2)

		scroll = Instance.new("ScrollingFrame")
		scroll.Position = UDim2.new(0, 0, 0, ELEMENT_H + 1)
		scroll.Size = UDim2.new(1, 0, 1, -(ELEMENT_H + 1))
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 2
		scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.ZIndex = 100001
		scroll.Parent = dropClip
		ctx.ApplyTheme(scroll, "Outlines", "ScrollBarImageColor3")
		ctx.TrackClickGuard(scroll)
		addZ(scroll, 1)

		scrollLayout = Instance.new("UIListLayout")
		scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
		scrollLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		scrollLayout.Padding = UDim.new(0, 0)
		scrollLayout.Parent = scroll

		scrollPad = Instance.new("UIPadding")
		scrollPad.PaddingTop, scrollPad.PaddingBottom = UDim.new(0, 0), UDim.new(0, 0)
		scrollPad.PaddingLeft, scrollPad.PaddingRight = UDim.new(0, 0), UDim.new(0, 0)
		scrollPad.Parent = scroll

		noResultsLabel = Instance.new("TextLabel")
		noResultsLabel.Size = UDim2.new(1, 0, 0, ROW_H)
		noResultsLabel.BackgroundTransparency = 1
		noResultsLabel.TextSize = 11
		noResultsLabel.Text = "No results"
		noResultsLabel.Visible = false
		noResultsLabel.LayoutOrder = 999999
		noResultsLabel.ZIndex = 100002
		noResultsLabel.Parent = scroll
		ctx.ApplyTheme(noResultsLabel, "TextMuted", "TextColor3")
		ctx.ApplyTheme(noResultsLabel, "SubtextFont", "Font")
		addZ(noResultsLabel, 2)

		ctx.TrackConnection(arrowCloseBtn.MouseButton1Click:Connect(closeDropdown))
		ctx.TrackConnection(searchClickCatcher.MouseButton1Click:Connect(function()
			if isOpen and searchBox then
				searchBox:CaptureFocus()
			end
		end))
		ctx.TrackConnection(searchBox.Focused:Connect(function()
			searchBox.ClipsDescendants = true
		end))
		ctx.TrackConnection(searchBox.FocusLost:Connect(function()
			searchBox.ClipsDescendants = false
		end))
		ctx.TrackConnection(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			if not isOpen then return end
			filterOptions(searchBox.Text, true)
		end))
		syncHeaderDisplay()
	end

	local function openDropdown()
		ensurePopupBuilt()
		if popupDirty then
			rebuildOptionRows()
		end

		isOpen = true
		popupRecord.IsOpen = true
		animToken = animToken + 1
		local myToken = animToken
		isAnimatingPopup = true

		setDropdownZIndex(ctx.NextPopupZIndex())
		syncHeaderDisplay()

		headerText.Visible = false
		searchBox.Text = ""
		searchBox.Visible = true
		searchClickCatcher.Visible = true
		filterOptions("", false)

		local absX = math.round(selectedBox.AbsolutePosition.X)
		local absY = math.round(selectedBox.AbsolutePosition.Y)
		local boxW, boxH = selectedBox.AbsoluteSize.X, selectedBox.AbsoluteSize.Y
		lastDropX, lastDropY = absX, absY
		lastPopupBoxW, lastPopupBoxH = boxW, boxH

		local targetH = computePopupHeight(boxH, currentVisibleCount)
		currentTargetH = targetH

		dropPopup.Position = UDim2.new(0, absX, 0, absY)
		dropPopup.Size = UDim2.new(0, boxW, 0, boxH)

		headerBar.Size = UDim2.new(1, 0, 0, boxH)
		dividerLine.Position = UDim2.new(0, 0, 0, boxH)
		scroll.Position = UDim2.new(0, 0, 0, boxH + 1)
		scroll.Size = UDim2.new(1, 0, 1, -(boxH + 1))

		selectedBox.BackgroundTransparency = 1
		selectedText.Visible = false
		selectedIcon.Visible = false
		arrow.Visible = false
		selectedBoxStroke.Enabled = false

		dropPopup.Visible = true
		scroll.CanvasPosition = Vector2.zero
		ctx.RegisterOpenPopup(popupRecord)

		local openTween = ctx.PlayTween(dropPopup, T_MED, { Size = UDim2.new(0, boxW, 0, targetH) })
		headerArrow.Rotation = 0
		arrow.Rotation = 0
		ctx.PlayTween(arrow, T_MED, { Rotation = 180 })
		ctx.PlayTween(headerArrow, T_MED, { Rotation = 180 })
		openTween.Completed:Once(function()
			if myToken == animToken and isOpen then
				isAnimatingPopup = false
			end
		end)
	end

	ctx.TrackConnection(topBar.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		ctx.TweenTheme(selectedBox, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(topBar.MouseLeave:Connect(function()
		ctx.TweenTheme(selectedBox, "Element", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(topBar.MouseButton1Click:Connect(function()
		if isOpen then
			closeDropdown()
		else
			openDropdown()
		end
	end))

	reg.RegisterElement(regName, selectedBox)

	local api = {}
	function api:Set(newSelection)
		if isMulti then
			if type(newSelection) == "table" then
				table.clear(selectedItems)
				for _, opt in ipairs(newSelection) do
					local oName = parseDropdownOption(opt, iconMap)
					if table.find(optionNames, oName) and #selectedItems < maxSelections then
						table.insert(selectedItems, oName)
					end
				end
			elseif newSelection == nil then
				table.clear(selectedItems)
			end
			syncHeaderDisplay()
			updateVisuals()
			callback(selectedItems)
		else
			if newSelection == nil then
				local changed = (selectedItem ~= nil)
				selectedItem = nil
				syncHeaderDisplay()
				updateVisuals()
				if changed then callback(nil) end
				return
			end
			local oName = parseDropdownOption(newSelection, iconMap)
			if selectedItem == oName then return end
			if table.find(optionNames, oName) then
				selectedItem = oName
				syncHeaderDisplay()
				updateVisuals()
				callback(oName)
			end
		end
	end
	function api:SetOptions(newOpts)
		ingestOptions(newOpts)
		if not popupBuilt then
			popupDirty = true
			return
		end
		if isOpen then
			rebuildOptionRows()
			filterOptions(searchBox and searchBox.Text or "", false)
			currentTargetH = computePopupHeight(lastPopupBoxH, currentVisibleCount)
			ctx.PlayTween(dropPopup, T_MED, { Size = UDim2.new(0, lastPopupBoxW, 0, currentTargetH) })
		else
			popupDirty = true
		end
	end
	function api:Save()
		return {
			Selected = isMulti and selectedItems or selectedItem
		}
	end
	function api:Load(val)
		if type(val) ~= "table" then return end
		if val.Selected ~= nil then api:Set(val.Selected) end
	end
	reg.RegisterAPI("Dropdown", regName, api)
	return api
end

local function buildSliderElement(ctx, reg, slConfig)
	local slName = slConfig.Name or "Slider"
	local min = slConfig.Min or 0
	local max = slConfig.Max or 100
	local span = math.max(max - min, 1e-9)
	local rawStep = slConfig.Step or 1
	local step = (type(rawStep) == "number" and rawStep > 0) and rawStep or 1
	local suffix = slConfig.Suffix or ""

	local stepStr = tostring(step)
	local decimals = 0
	local exp = stepStr:match("[eE]%-(%d+)")
	if exp then
		local mantissa = stepStr:match("^(.-)[eE]")
		local mantissaDecs = (mantissa and mantissa:find("%.")) and #mantissa:split(".")[2] or 0
		decimals = tonumber(exp) + mantissaDecs
	elseif stepStr:find("%.") then
		decimals = #stepStr:split(".")[2]
	end
	decimals = math.clamp(decimals, 0, 14)

	local function roundVal(val)
		val = math.clamp(val, min, max)
		local snapped = math.round(val / step) * step
		return math.clamp(tonumber(string.format("%." .. decimals .. "f", snapped)) or snapped, min, max)
	end
	local function formatVal(val)
		return formatCleanNumber(val, decimals) .. suffix
	end

	local default = roundVal(slConfig.Default or min)
	local callback = slConfig.Callback or function() end
	local currentValue = default

	local container = createElementBase(ctx, reg.Container, 24, "Always", "Element", "ElementTrans")
	container.Name = "SliderContainer"

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.Position = UDim2.fromScale(0, 0)
	fill.BorderSizePixel = 0
	fill.ZIndex = 2
	fill.Parent = container
	ctx.ApplyTheme(fill, "Accent", "BackgroundColor3")
	local fillCorner = Instance.new("UICorner")
	fillCorner.Parent = fill
	ctx.RegisterCorner(fillCorner, "Element")

	local fillGrad = Instance.new("UIGradient")
	fillGrad.Rotation = 0
	fillGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.4995, 0),
		NumberSequenceKeypoint.new(0.5005, 1),
		NumberSequenceKeypoint.new(1, 1)
	})
	fillGrad.Parent = fill

	local function getFillOffset(alpha)
		if alpha <= 0 then
			return Vector2.new(-0.502, 0)
		elseif alpha >= 1 then
			return Vector2.new(0.502, 0)
		end
		return Vector2.new(alpha - 0.5, 0)
	end

	local initAlpha = math.clamp((default - min) / span, 0, 1)
	fillGrad.Offset = getFillOffset(initAlpha)
	fill.Visible = (initAlpha > 0)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -68, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.TextSize = 12
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = slName
	label.ZIndex = 3
	label.Parent = container
	ctx.ApplyTheme(label, "Text", "TextColor3")
	ctx.ApplyTheme(label, "TextFont", "Font")

	local valueInput = Instance.new("TextBox")
	valueInput.Size = UDim2.new(0, 52, 1, 0)
	valueInput.AnchorPoint = Vector2.new(1, 0.5)
	valueInput.Position = UDim2.new(1, -10, 0.5, 0)
	valueInput.BackgroundTransparency = 1
	valueInput.TextSize = 12
	valueInput.Text = formatVal(default)
	valueInput.TextXAlignment = Enum.TextXAlignment.Right
	valueInput.TextTruncate = Enum.TextTruncate.AtEnd
	valueInput.ClearTextOnFocus = false
	valueInput.ZIndex = 3
	valueInput.Parent = container
	ctx.ApplyTheme(valueInput, "Text", "TextColor3")
	ctx.ApplyTheme(valueInput, "TextFont", "Font")
	ctx.TrackClickGuard(valueInput)

	local hitBtn = Instance.new("TextButton")
	hitBtn.Size = UDim2.fromScale(1, 1)
	hitBtn.BackgroundTransparency = 1
	hitBtn.Text = ""
	hitBtn.AutoButtonColor = false
	hitBtn.ZIndex = 4
	hitBtn.Parent = container
	ctx.TrackClickGuard(hitBtn)

	local fillVisToken = 0
	local function applyVisual(val, anim)
		local alpha = math.clamp((val - min) / span, 0, 1)
		valueInput.Text = formatVal(val)
		fillVisToken = fillVisToken + 1
		local token = fillVisToken
		local targetOffset = getFillOffset(alpha)
		if alpha > 0 then
			fill.Visible = true
		end
		if anim then
			local tw = ctx.PlayTween(fillGrad, T_SLIDER, { Offset = targetOffset })
			if alpha <= 0 then
				tw.Completed:Once(function()
					if token == fillVisToken and fill.Parent and math.clamp((currentValue - min) / span, 0, 1) <= 0 then
						fill.Visible = false
					end
				end)
			end
		else
			fillGrad.Offset = targetOffset
			fill.Visible = (alpha > 0)
		end
	end

	local function updateSliderFromX(posX)
		local rel = math.clamp((posX - container.AbsolutePosition.X) / math.max(container.AbsoluteSize.X, 1), 0, 1)
		local val = roundVal(min + span * rel)
		if val ~= currentValue then
			currentValue = val
			applyVisual(val, true)
			callback(val)
		end
	end

	local hoveringSlider, draggingSlider = false, false
	ctx.TrackConnection(hitBtn.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		hoveringSlider = true
		ctx.TweenTheme(container, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(hitBtn.MouseLeave:Connect(function()
		hoveringSlider = false
		if not draggingSlider then
			ctx.TweenTheme(container, "Element", "BackgroundColor3", T_FAST)
		end
	end))
	ctx.TrackConnection(hitBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = true
			local startX = input.Position.X
			local moved = false
			local clickedValueArea = (startX >= valueInput.AbsolutePosition.X)
			if not clickedValueArea then
				updateSliderFromX(startX)
			end
			ctx.StartDrag(input.UserInputType, function(moveInput)
				if not moved and math.abs(moveInput.Position.X - startX) > 4 then
					moved = true
				end
				if moved or not clickedValueArea then
					updateSliderFromX(moveInput.Position.X)
				end
			end, function()
				draggingSlider = false
				if not hoveringSlider then
					ctx.TweenTheme(container, "Element", "BackgroundColor3", T_FAST)
				end
				if not moved and clickedValueArea then
					valueInput.Text = formatCleanNumber(currentValue, decimals)
					valueInput:CaptureFocus()
				end
			end)
		end
	end))

	ctx.TrackConnection(valueInput.FocusLost:Connect(function()
		local rawNumStr = valueInput.Text:match("[-+]?%d*%.?%d+")
		local num = rawNumStr and tonumber(rawNumStr)
		local target = num and roundVal(num) or currentValue
		local changed = (target ~= currentValue)
		currentValue = target
		applyVisual(target, true)
		if changed then
			callback(target)
		end
	end))

	reg.RegisterElement(slName, container)

	local api = {}
	function api:Set(newVal)
		local v = roundVal(newVal)
		if currentValue == v then return end
		currentValue = v
		applyVisual(v, true)
		callback(v)
	end
	function api:Save() return { Value = currentValue } end
	function api:Load(val)
		if val and val.Value ~= nil then api:Set(val.Value) end
	end
	reg.RegisterAPI("Slider", slName, api)
	return api
end

local function buildRangeSliderElement(ctx, reg, slConfig)
	local slName = slConfig.Name or "Range Slider"
	local min = slConfig.Min or 0
	local max = slConfig.Max or 100
	local span = math.max(max - min, 1e-9)
	local rawStep = slConfig.Step or 1
	local step = (type(rawStep) == "number" and rawStep > 0) and rawStep or 1

	local stepStr = tostring(step)
	local decimals = 0
	local exp = stepStr:match("[eE]%-(%d+)")
	if exp then
		local mantissa = stepStr:match("^(.-)[eE]")
		local mantissaDecs = (mantissa and mantissa:find("%.")) and #mantissa:split(".")[2] or 0
		decimals = tonumber(exp) + mantissaDecs
	elseif stepStr:find("%.") then
		decimals = #stepStr:split(".")[2]
	end
	decimals = math.clamp(decimals, 0, 14)

	local function roundVal(val)
		val = math.clamp(val, min, max)
		local snapped = math.round(val / step) * step
		return math.clamp(tonumber(string.format("%." .. decimals .. "f", snapped)) or snapped, min, max)
	end
	local function formatPair(a, b)
		return formatCleanNumber(a, decimals) .. " - " .. formatCleanNumber(b, decimals)
	end

	local defMin, defMax = min, max
	if type(slConfig.Default) == "table" then
		defMin = slConfig.Default.Min or slConfig.Default[1] or min
		defMax = slConfig.Default.Max or slConfig.Default[2] or max
	end
	local curMin = roundVal(defMin)
	local curMax = roundVal(defMax)
	if curMin > curMax then curMin, curMax = curMax, curMin end

	local callback = slConfig.Callback or function() end
	local container = createElementBase(ctx, reg.Container, 24, "Always", "Element", "ElementTrans")
	container.Name = "RangeSliderContainer"

	local minAlpha = math.clamp((curMin - min) / span, 0, 1)
	local maxAlpha = math.clamp((curMax - min) / span, 0, 1)

	local fill = Instance.new("Frame")
	fill.Position = UDim2.fromScale(0, 0)
	fill.Size = UDim2.fromScale(1, 1)
	fill.BorderSizePixel = 0
	fill.ZIndex = 2
	fill.Parent = container
	ctx.ApplyTheme(fill, "Accent", "BackgroundColor3")
	local fillC = Instance.new("UICorner")
	fillC.Parent = fill
	ctx.RegisterCorner(fillC, "Element")

	local fillGrad = Instance.new("UIGradient")
	fillGrad.Rotation = 0
	fillGrad.Parent = fill

	local function buildRangeSequence(a1, a2)
		local eps = 0.0008
		if a2 <= a1 + 1e-4 then
			return nil
		end
		if a1 <= eps and a2 >= 1 - eps then
			return NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 0)
			})
		elseif a1 <= eps then
			local t1 = math.max(0, a2 - eps)
			local t2 = math.min(1, a2 + eps)
			local kps = { NumberSequenceKeypoint.new(0, 0) }
			if t1 > 0 then table.insert(kps, NumberSequenceKeypoint.new(t1, 0)) end
			if t2 < 1 then table.insert(kps, NumberSequenceKeypoint.new(t2, 1)) end
			table.insert(kps, NumberSequenceKeypoint.new(1, 1))
			return NumberSequence.new(kps)
		elseif a2 >= 1 - eps then
			local t1 = math.max(0, a1 - eps)
			local t2 = math.min(1, a1 + eps)
			local kps = { NumberSequenceKeypoint.new(0, 1) }
			if t1 > 0 then table.insert(kps, NumberSequenceKeypoint.new(t1, 1)) end
			if t2 < 1 then table.insert(kps, NumberSequenceKeypoint.new(t2, 0)) end
			table.insert(kps, NumberSequenceKeypoint.new(1, 0))
			return NumberSequence.new(kps)
		else
			local t1 = math.max(0, a1 - eps)
			local t2 = math.min(a2, a1 + eps)
			local t3 = math.max(t2, a2 - eps)
			local t4 = math.min(1, a2 + eps)
			local kps = { NumberSequenceKeypoint.new(0, 1) }
			if t1 > 0 then table.insert(kps, NumberSequenceKeypoint.new(t1, 1)) end
			if t2 > t1 then table.insert(kps, NumberSequenceKeypoint.new(t2, 0)) end
			if t3 > t2 then table.insert(kps, NumberSequenceKeypoint.new(t3, 0)) end
			if t4 > t3 and t4 < 1 then table.insert(kps, NumberSequenceKeypoint.new(t4, 1)) end
			table.insert(kps, NumberSequenceKeypoint.new(1, 1))
			return NumberSequence.new(kps)
		end
	end

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -92, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.TextSize = 12
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = slName
	label.ZIndex = 3
	label.Parent = container
	ctx.ApplyTheme(label, "Text", "TextColor3")
	ctx.ApplyTheme(label, "TextFont", "Font")

	local valueInput = Instance.new("TextBox")
	valueInput.Size = UDim2.new(0, 76, 1, 0)
	valueInput.AnchorPoint = Vector2.new(1, 0.5)
	valueInput.Position = UDim2.new(1, -10, 0.5, 0)
	valueInput.BackgroundTransparency = 1
	valueInput.TextSize = 11
	valueInput.Text = formatPair(curMin, curMax)
	valueInput.TextXAlignment = Enum.TextXAlignment.Right
	valueInput.TextTruncate = Enum.TextTruncate.AtEnd
	valueInput.ClearTextOnFocus = false
	valueInput.ZIndex = 3
	valueInput.Parent = container
	ctx.ApplyTheme(valueInput, "Text", "TextColor3")
	ctx.ApplyTheme(valueInput, "TextFont", "Font")
	ctx.TrackClickGuard(valueInput)

	local hitBtn = Instance.new("TextButton")
	hitBtn.Size = UDim2.fromScale(1, 1)
	hitBtn.BackgroundTransparency = 1
	hitBtn.Text = ""
	hitBtn.AutoButtonColor = false
	hitBtn.ZIndex = 4
	hitBtn.Parent = container
	ctx.TrackClickGuard(hitBtn)

	local visA1, visA2 = minAlpha, maxAlpha
	local targetA1, targetA2 = minAlpha, maxAlpha
	local animConn = nil

	local function setFillRange(a1, a2)
		local seq = buildRangeSequence(a1, a2)
		if seq then
			fillGrad.Transparency = seq
			fill.Visible = true
		else
			fill.Visible = false
		end
	end
	setFillRange(minAlpha, maxAlpha)

	local function applyVisual(a, b, anim)
		local a1 = math.clamp((a - min) / span, 0, 1)
		local a2 = math.clamp((b - min) / span, 0, 1)
		valueInput.Text = formatPair(a, b)
		targetA1, targetA2 = a1, a2
		if not anim then
			if animConn then animConn:Disconnect(); animConn = nil end
			visA1, visA2 = a1, a2
			setFillRange(visA1, visA2)
			return
		end
		if not animConn then
			animConn = RS.RenderStepped:Connect(function(dt)
				if not fill.Parent then
					if animConn then animConn:Disconnect(); animConn = nil end
					return
				end
				local k = 1 - math.exp(-28 * dt)
				visA1 = visA1 + (targetA1 - visA1) * k
				visA2 = visA2 + (targetA2 - visA2) * k
				if math.abs(targetA1 - visA1) < 0.0005 and math.abs(targetA2 - visA2) < 0.0005 then
					visA1, visA2 = targetA1, targetA2
					setFillRange(visA1, visA2)
					animConn:Disconnect()
					animConn = nil
				else
					setFillRange(visA1, visA2)
				end
			end)
			ctx.TrackConnection(animConn)
		end
	end

	local hoveringRange, draggingRange = false, false
	ctx.TrackConnection(hitBtn.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		hoveringRange = true
		ctx.TweenTheme(container, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(hitBtn.MouseLeave:Connect(function()
		hoveringRange = false
		if not draggingRange then
			ctx.TweenTheme(container, "Element", "BackgroundColor3", T_FAST)
		end
	end))
	ctx.TrackConnection(hitBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingRange = true
			local startX = input.Position.X
			local moved = false
			local clickedValueArea = (startX >= valueInput.AbsolutePosition.X)
			local rel = math.clamp((startX - container.AbsolutePosition.X) / math.max(container.AbsoluteSize.X, 1), 0, 1)
			local clickedVal = min + span * rel
			local activeHandle
			if math.abs(clickedVal - curMin) < math.abs(clickedVal - curMax) then
				activeHandle = "min"
			elseif math.abs(clickedVal - curMin) > math.abs(clickedVal - curMax) then
				activeHandle = "max"
			else
				activeHandle = (clickedVal <= curMin) and "min" or "max"
			end

			local function handleMove(posX)
				local r = math.clamp((posX - container.AbsolutePosition.X) / math.max(container.AbsoluteSize.X, 1), 0, 1)
				local v = roundVal(min + span * r)
				if activeHandle == "min" then
					v = math.min(v, curMax)
					if v ~= curMin then
						curMin = v
						applyVisual(curMin, curMax, true)
						callback(curMin, curMax)
					end
				else
					v = math.max(v, curMin)
					if v ~= curMax then
						curMax = v
						applyVisual(curMin, curMax, true)
						callback(curMin, curMax)
					end
				end
			end

			if not clickedValueArea then
				handleMove(startX)
			end
			ctx.StartDrag(input.UserInputType, function(moveInput)
				if not moved and math.abs(moveInput.Position.X - startX) > 4 then
					moved = true
				end
				if moved or not clickedValueArea then
					handleMove(moveInput.Position.X)
				end
			end, function()
				draggingRange = false
				if not hoveringRange then
					ctx.TweenTheme(container, "Element", "BackgroundColor3", T_FAST)
				end
				if not moved and clickedValueArea then
					valueInput:CaptureFocus()
				end
			end)
		end
	end))

	ctx.TrackConnection(valueInput.FocusLost:Connect(function()
		local nums = {}
		for m in string.gmatch(valueInput.Text, "[-+]?%d*%.?%d+") do
			local n = tonumber(m)
			if n then table.insert(nums, n) end
		end
		if #nums >= 2 then
			local a, b = roundVal(nums[1]), roundVal(nums[2])
			if a > b then a, b = b, a end
			curMin, curMax = a, b
			applyVisual(curMin, curMax, true)
			callback(curMin, curMax)
		elseif #nums == 1 then
			local v = roundVal(nums[1])
			if math.abs(v - curMin) <= math.abs(v - curMax) then
				curMin = math.min(v, curMax)
			else
				curMax = math.max(v, curMin)
			end
			applyVisual(curMin, curMax, true)
			callback(curMin, curMax)
		else
			valueInput.Text = formatPair(curMin, curMax)
		end
	end))

	reg.RegisterElement(slName, container)

	local api = {}
	function api:Set(newMin, newMax)
		if type(newMin) == "table" then
			newMax = newMin.Max or newMin[2]
			newMin = newMin.Min or newMin[1]
		end
		local a = roundVal(newMin or curMin)
		local b = roundVal(newMax or curMax)
		if a > b then a, b = b, a end
		if a == curMin and b == curMax then return end
		curMin, curMax = a, b
		applyVisual(curMin, curMax, true)
		callback(curMin, curMax)
	end
	function api:Get() return curMin, curMax end
	function api:Save() return { Min = curMin, Max = curMax } end
	function api:Load(val)
		if type(val) == "table" and val.Min ~= nil and val.Max ~= nil then
			api:Set(val.Min, val.Max)
		end
	end
	reg.RegisterAPI("RangeSlider", slName, api)
	return api
end

local function buildToggleElement(ctx, reg, cfg)
	local tglName = cfg.Name or "Toggle"
	local state = cfg.Default or false
	local callback = cfg.Callback or function() end

	local cpEnabled = {
		[1] = (cfg.Colorpicker == true) or (cfg.Color ~= nil),
		[2] = (cfg.Colorpicker2 == true) or (cfg.Color2 ~= nil),
		[3] = (cfg.Colorpicker3 == true) or (cfg.Color3 ~= nil),
		[4] = (cfg.Colorpicker4 == true) or (cfg.Color4 ~= nil)
	}
	local cpColors = {
		[1] = cfg.Color,
		[2] = cfg.Color2,
		[3] = cfg.Color3,
		[4] = cfg.Color4
	}
	if type(cfg.Colors) == "table" then
		for i = 1, math.min(#cfg.Colors, 4) do
			if typeof(cfg.Colors[i]) == "Color3" then
				cpEnabled[i] = true
				if cpColors[i] == nil then
					cpColors[i] = cfg.Colors[i]
				end
			end
		end
	end
	local anyCP = false
	for i = 1, 4 do
		if cpEnabled[i] then
			anyCP = true
			if cpColors[i] == nil then
				cpColors[i] = Color3.fromRGB(255, 255, 255)
			end
		end
	end

	local hasKB = (cfg.Keybind ~= nil)
	local bind = typeof(cfg.Keybind) == "EnumItem" and cfg.Keybind or (cfg.Keybind == true and Enum.KeyCode.Unknown or nil)
	local isCombo = anyCP or hasKB

	local row
	if hasKB then
		row = Instance.new("Frame")
		row.Name = "ToggleRow"
		row.Size = UDim2.new(1, 0, 0, 24)
		row.BackgroundTransparency = 1
		row.BorderSizePixel = 0
		row.LayoutOrder = 2
		row.Parent = reg.Container
	end

	local container = createElementBase(ctx, hasKB and row or reg.Container, 24)
	if hasKB then
		container.Size = UDim2.new(1, -(FIXED_KEYBIND_WIDTH + 5), 1, 0)
	end
	if isCombo then
		container:SetAttribute("TogglePos", ctx.THEME.TogglePosition)
		ctx.BindLayout("ComboToggle", container)
	end

	local fullBarBtn = Instance.new("TextButton")
	fullBarBtn.Size = UDim2.fromScale(1, 1)
	fullBarBtn.BackgroundTransparency = 1
	fullBarBtn.Text = ""
	fullBarBtn.ZIndex = 2
	fullBarBtn.Parent = container
	ctx.TrackClickGuard(fullBarBtn)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -38, 1, 0)
	label.Position = UDim2.new(0, 12, 0, 0)
	label.BackgroundTransparency = 1
	label.TextSize = 12
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = tglName
	label.ZIndex = 3
	label.Parent = container
	ctx.ApplyTheme(label, "Text", "TextColor3")
	ctx.ApplyTheme(label, "TextFont", "Font")
	if not isCombo then ctx.BindLayout("ToggleLabel", label) end

	local toggleBox = Instance.new("Frame")
	toggleBox.Size = UDim2.new(0, 16, 0, 16)
	toggleBox.AnchorPoint = Vector2.new(1, 0.5)
	toggleBox.Position = UDim2.new(1, -4, 0.5, 0)
	toggleBox.BackgroundTransparency = 1
	toggleBox.ZIndex = 3
	toggleBox.Parent = container
	if not isCombo then ctx.BindLayout("ToggleBox", toggleBox) end

	local tbCorner = Instance.new("UICorner")
	tbCorner.Parent = toggleBox
	ctx.RegisterCorner(tbCorner, "Element")

	local toggleStroke = Instance.new("UIStroke")
	toggleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	toggleStroke.Thickness = 1
	toggleStroke.Parent = toggleBox
	ctx.ApplyTheme(toggleStroke, state and "Accent" or "Outlines", "Color")

	local fill = Instance.new("Frame")
	fill.Position = UDim2.fromScale(0.5, 0.5)
	fill.AnchorPoint = Vector2.new(0.5, 0.5)
	fill.BorderSizePixel = 0
	fill.ZIndex = 4
	fill.Size = state and UDim2.new(1, -6, 1, -6) or UDim2.new(0, 0, 0, 0)
	fill.Visible = state
	fill.Parent = toggleBox
	ctx.ApplyTheme(fill, "Accent", "BackgroundColor3")
	local fCorner = Instance.new("UICorner")
	fCorner.Parent = fill
	ctx.RegisterCorner(fCorner, "Element")

	local function fireCallback()
		local args = { state }
		local n = 1
		for i = 1, 4 do
			if cpEnabled[i] then
				n = n + 1
				args[n] = cpColors[i]
			end
		end
		if hasKB then
			n = n + 1
			args[n] = bind
		end
		callback(table.unpack(args, 1, n))
	end

	local previewBoxes = {}
	local cpUpdaters = {}

	for i = 1, 4 do
		if cpEnabled[i] then
			local pb = Instance.new("TextButton")
			pb.BackgroundColor3 = cpColors[i]
			pb.BorderSizePixel = 0
			pb.Text = ""
			pb.ZIndex = 5
			pb.Parent = container
			local pc = Instance.new("UICorner")
			pc.Parent = pb
			ctx.RegisterCorner(pc, "Element")
			local ps = Instance.new("UIStroke")
			ps.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			ps.Thickness = 2
			ps.Parent = pb
			ctx.ApplyTheme(ps, "Outlines", "Color")

			previewBoxes[i] = pb
			cpUpdaters[i] = attachColorPicker(ctx, pb, cpColors[i], function(col)
				cpColors[i] = col
				fireCallback()
			end, reg)
		end
	end

	local kbBox, kbBtn, mobileToggle, getMobileBtn

	if hasKB then
		kbBox = Instance.new("Frame")
		kbBox.Name = "KeybindPart"
		kbBox.Size = UDim2.new(0, FIXED_KEYBIND_WIDTH, 1, 0)
		kbBox.AnchorPoint = Vector2.new(1, 0)
		kbBox.Position = UDim2.new(1, 0, 0, 0)
		kbBox.BorderSizePixel = 0
		kbBox.ZIndex = 5
		kbBox.Parent = row
		ctx.ApplyTheme(kbBox, "Element", "BackgroundColor3")
		ctx.ApplyTheme(kbBox, "ElementTrans", "BackgroundTransparency")
		local kc = Instance.new("UICorner")
		kc.Parent = kbBox
		ctx.RegisterCorner(kc, "Element")
		ctx.AttachStroke(kbBox, "Always", "Element")

		kbBtn = Instance.new("TextButton")
		kbBtn.Size = UDim2.fromScale(1, 1)
		kbBtn.BackgroundTransparency = 1
		kbBtn.Text = getShortKey(bind)
		kbBtn.TextSize = 11
		kbBtn.ZIndex = 6
		kbBtn.Parent = kbBox
		ctx.ApplyTheme(kbBtn, "TextMuted", "TextColor3")
		ctx.ApplyTheme(kbBtn, "TextFont", "Font")
		ctx.TrackClickGuard(kbBtn)
	end

	local function applyToggleLayout()
		local boxSize = 16
		local edge = 4
		local tPos = isCombo and (container:GetAttribute("TogglePos") or ctx.THEME.TogglePosition) or ctx.THEME.TogglePosition

		if not isCombo then
			if tPos == "Left" then
				toggleBox.AnchorPoint, toggleBox.Position = Vector2.new(0, 0.5), UDim2.new(0, edge, 0.5, 0)
				label.Position, label.Size = UDim2.new(0, edge + boxSize + 7, 0, 0), UDim2.new(1, -(edge + boxSize + 15), 1, 0)
			else
				toggleBox.AnchorPoint, toggleBox.Position = Vector2.new(1, 0.5), UDim2.new(1, -edge, 0.5, 0)
				label.Position, label.Size = UDim2.new(0, 12, 0, 0), UDim2.new(1, -(edge + boxSize + 18), 1, 0)
			end
		else
			for i = 1, 4 do
				if previewBoxes[i] then
					previewBoxes[i].Size = UDim2.new(0, boxSize, 0, boxSize)
				end
			end
			local gap = 5
			if tPos == "Left" then
				toggleBox.AnchorPoint, toggleBox.Position = Vector2.new(0, 0.5), UDim2.new(0, edge, 0.5, 0)
				local rightOffset = edge
				for i = 4, 1, -1 do
					if previewBoxes[i] then
						previewBoxes[i].AnchorPoint = Vector2.new(1, 0.5)
						previewBoxes[i].Position = UDim2.new(1, -rightOffset, 0.5, 0)
						rightOffset = rightOffset + boxSize + gap
					end
				end
				if mobileToggle then
					mobileToggle.AnchorPoint = Vector2.new(1, 0.5)
					mobileToggle.Position = UDim2.new(1, -rightOffset, 0.5, 0)
					rightOffset = rightOffset + 20 + gap
				end
				local leftOffset = edge + boxSize + gap
				label.Position = UDim2.new(0, leftOffset, 0, 0)
				label.Size = UDim2.new(1, -(leftOffset + rightOffset + 5), 1, 0)
			else
				toggleBox.AnchorPoint, toggleBox.Position = Vector2.new(1, 0.5), UDim2.new(1, -edge, 0.5, 0)
				local offset = edge + boxSize + gap
				for i = 4, 1, -1 do
					if previewBoxes[i] then
						previewBoxes[i].AnchorPoint = Vector2.new(1, 0.5)
						previewBoxes[i].Position = UDim2.new(1, -offset, 0.5, 0)
						offset = offset + boxSize + gap
					end
				end
				if mobileToggle then
					mobileToggle.AnchorPoint = Vector2.new(1, 0.5)
					mobileToggle.Position = UDim2.new(1, -offset, 0.5, 0)
					offset = offset + 20 + gap
				end
				label.Position = UDim2.new(0, 12, 0, 0)
				label.Size = UDim2.new(1, -offset - 16, 1, 0)
			end
		end
	end

	if isCombo then
		ctx.TrackConnection(container:GetAttributeChangedSignal("TogglePos"):Connect(applyToggleLayout))
	end
	applyToggleLayout()

	local fillToken = 0
	local function updateToggle(anim)
		fillToken = fillToken + 1
		local token = fillToken
		if state then
			fill.Visible = true
			ctx.TweenTheme(toggleStroke, "Accent", "Color", T_FAST)
			if anim then
				ctx.PlayTween(fill, T_BACK, { Size = UDim2.new(1, -6, 1, -6) })
			else
				fill.Size = UDim2.new(1, -6, 1, -6)
			end
		else
			ctx.TweenTheme(toggleStroke, "Outlines", "Color", T_FAST)
			if anim then
				local t = ctx.PlayTween(fill, T_FAST, { Size = UDim2.new(0, 0, 0, 0) })
				t.Completed:Once(function()
					if token == fillToken and not state and fill.Parent then
						fill.Visible = false
					end
				end)
			else
				fill.Size = UDim2.new(0, 0, 0, 0)
				fill.Visible = false
			end
		end
		fireCallback()
		if hasKB and ctx.Window.UpdateKeybinds then
			ctx.Window.UpdateKeybinds()
		end
	end

	if isMobile and hasKB then
		mobileToggle, _, getMobileBtn = ctx.CreateMobileToggle(container, function(enabled, removeBtn, saveBtn)
			if enabled then
				saveBtn(ctx.CreateMobileBindButton(getShortKey(bind), function()
					state = not state
					updateToggle(true)
				end))
			else
				removeBtn()
			end
		end)
		applyToggleLayout()
	end

	ctx.TrackConnection(fullBarBtn.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		ctx.TweenTheme(container, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(fullBarBtn.MouseLeave:Connect(function()
		ctx.TweenTheme(container, "Element", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(fullBarBtn.MouseButton1Click:Connect(function()
		state = not state
		updateToggle(true)
	end))

	if hasKB then
		ctx.TrackConnection(kbBtn.MouseEnter:Connect(function()
			if ctx.IsDraggingWindow then return end
			ctx.TweenTheme(kbBox, "ElementHover", "BackgroundColor3", T_FAST)
		end))
		ctx.TrackConnection(kbBtn.MouseLeave:Connect(function()
			ctx.TweenTheme(kbBox, "Element", "BackgroundColor3", T_FAST)
		end))
		ctx.TrackConnection(kbBtn.MouseButton1Click:Connect(function()
			kbBtn.Text = "..."
			ctx.TweenTheme(kbBtn, "Accent", "TextColor3", T_FAST)
			ctx.ActiveKeyBinder = function(keyCode)
				bind = keyCode
				kbBtn.Text = getShortKey(bind)
				ctx.TweenTheme(kbBtn, "TextMuted", "TextColor3", T_FAST)
				local mb = getMobileBtn and getMobileBtn()
				if mb then mb.Text = getShortKey(bind) end
				fireCallback()
				if ctx.Window.UpdateKeybinds then ctx.Window.UpdateKeybinds() end
			end
		end))
		ctx.RegisterKeyListener(function(keyCode)
			if bind and bind ~= Enum.KeyCode.Unknown and keyCode == bind then
				state = not state
				updateToggle(true)
			end
		end)
	end

	reg.RegisterElement(tglName, hasKB and row or container)

	local api = {}
	function api:Set(newState)
		if state == newState then return end
		state = newState
		updateToggle(true)
	end
	function api:SetColorAt(index, newColor)
		if not cpEnabled[index] or typeof(newColor) ~= "Color3" then return end
		cpColors[index] = newColor
		if cpUpdaters[index] then cpUpdaters[index]:SetColor(newColor, false) end
	end
	function api:SetColor(newColor) api:SetColorAt(1, newColor) end
	function api:SetColor2(newColor) api:SetColorAt(2, newColor) end
	function api:SetColor3(newColor) api:SetColorAt(3, newColor) end
	function api:SetColor4(newColor) api:SetColorAt(4, newColor) end
	function api:SetColors(a, b, c, d)
		local list = type(a) == "table" and a or { a, b, c, d }
		local changed = false
		local slotIdx = 0
		for i = 1, 4 do
			if cpEnabled[i] then
				slotIdx = slotIdx + 1
				local col = list[i] ~= nil and list[i] or list[slotIdx]
				if typeof(col) == "Color3" then
					cpColors[i] = col
					if cpUpdaters[i] then cpUpdaters[i]:SetColor(col, true) end
					changed = true
				end
			end
		end
		if changed then fireCallback() end
	end
	function api:GetColors()
		local res, n = {}, 0
		for i = 1, 4 do
			if cpEnabled[i] then
				n = n + 1
				res[n] = cpColors[i]
			end
		end
		return table.unpack(res, 1, n)
	end
	function api:SetKeybind(newKey)
		if not hasKB then return end
		bind = newKey
		kbBtn.Text = getShortKey(bind)
		local mb = getMobileBtn and getMobileBtn()
		if mb then mb.Text = getShortKey(bind) end
	end
	function api:Save()
		return {
			State = state,
			Color = cpEnabled[1] and { cpColors[1].R, cpColors[1].G, cpColors[1].B } or nil,
			Color2 = cpEnabled[2] and { cpColors[2].R, cpColors[2].G, cpColors[2].B } or nil,
			Color3 = cpEnabled[3] and { cpColors[3].R, cpColors[3].G, cpColors[3].B } or nil,
			Color4 = cpEnabled[4] and { cpColors[4].R, cpColors[4].G, cpColors[4].B } or nil,
			Bind = hasKB and (bind and bind.Name) or nil
		}
	end
	function api:Load(val)
		if not val then return end
		local silentColors = false
		local keys = { "Color", "Color2", "Color3", "Color4" }
		for i = 1, 4 do
			if cpEnabled[i] and val[keys[i]] then
				local col = Color3.new(unpack(val[keys[i]]))
				cpColors[i] = col
				if cpUpdaters[i] then cpUpdaters[i]:SetColor(col, true) end
				silentColors = true
			end
		end
		if hasKB and val.Bind then
			local resolved = resolveKeycode(val.Bind)
			if resolved then api:SetKeybind(resolved) end
		end
		if val.State ~= nil and state ~= val.State then
			state = val.State
			updateToggle(true)
		elseif silentColors then
			fireCallback()
		end
	end
	reg.RegisterAPI("Toggle", tglName, api, hasKB)
	if anyCP then fireCallback() end
	if state then task.spawn(fireCallback) end
	return api
end

local function buildInputElement(ctx, reg, inpConfig)
	local inpName = inpConfig.Name or "Input"
	local defaultText = inpConfig.Default or ""
	local callback = inpConfig.Callback or function() end

	local container, ibStroke = createElementBase(ctx, reg.Container, 24, "Always", "Element", "ElementTrans")
	container.Name = "InputContainer"

	local textBox = Instance.new("TextBox")
	textBox.Size = UDim2.new(1, -20, 1, 0)
	textBox.Position = UDim2.new(0, 10, 0, 0)
	textBox.BackgroundTransparency = 1
	textBox.TextSize = 12
	textBox.PlaceholderText = inpName
	textBox.Text = defaultText
	textBox.TextXAlignment = Enum.TextXAlignment.Left
	textBox.TextTruncate = Enum.TextTruncate.AtEnd
	textBox.ClearTextOnFocus = (inpConfig.ClearTextOnFocus == true)
	textBox.ClipsDescendants = false
	textBox.ZIndex = 2
	textBox.Parent = container
	ctx.ApplyTheme(textBox, "Text", "TextColor3")
	ctx.ApplyTheme(textBox, "TextMuted", "PlaceholderColor3")
	ctx.ApplyTheme(textBox, "TextFont", "Font")
	ctx.TrackClickGuard(textBox)

	local isFocused = false
	ctx.TrackConnection(container.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow or isFocused then return end
		ctx.TweenTheme(container, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(container.MouseLeave:Connect(function()
		if isFocused then return end
		ctx.TweenTheme(container, "Element", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(textBox.Focused:Connect(function()
		isFocused = true
		textBox.ClipsDescendants = true
		ctx.TweenTheme(ibStroke, "Accent", "Color", T_FAST)
		ctx.TweenTheme(container, "Element", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(textBox.FocusLost:Connect(function()
		isFocused = false
		textBox.ClipsDescendants = false
		ctx.TweenTheme(ibStroke, "Outlines", "Color", T_FAST)
		callback(textBox.Text)
	end))
	reg.RegisterElement(inpName, container)

	local api = {}
	function api:SetText(txt)
		textBox.Text = txt
		callback(txt)
	end
	function api:Save() return { Text = textBox.Text } end
	function api:Load(val)
		if val and val.Text ~= nil then api:SetText(val.Text) end
	end
	reg.RegisterAPI("Input", inpName, api)
	return api
end

local function buildButtonElement(ctx, reg, btnConfig)
	local cfg = type(btnConfig) == "table" and btnConfig or {}
	local btnName = cfg.Name or "Button"
	local callback = cfg.Callback or function() end

	local rawBind = nil
	if cfg.Keybind ~= nil and cfg.Keybind ~= false then
		rawBind = cfg.Keybind
	elseif cfg.Bind ~= nil and cfg.Bind ~= false then
		rawBind = cfg.Bind
	elseif cfg.Default ~= nil and cfg.Default ~= false then
		rawBind = cfg.Default
	end

	local hasKB = (rawBind ~= nil)
	local bind = hasKB and (resolveKeycode(rawBind) or Enum.KeyCode.Unknown) or nil
	local EL_H = 24

	local row = Instance.new("Frame")
	row.Name = "ButtonRow"
	row.Size = UDim2.new(1, 0, 0, EL_H)
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.LayoutOrder = 2
	row.Parent = reg.Container

	local btn = Instance.new("Frame")
	btn.Name = "ButtonPart"
	btn.Size = UDim2.fromScale(1, 1)
	btn.Position = UDim2.new(0, 0, 0, 0)
	btn.BorderSizePixel = 0
	btn.Parent = row
	ctx.ApplyTheme(btn, "Element", "BackgroundColor3")
	ctx.ApplyTheme(btn, "ElementTrans", "BackgroundTransparency")
	local btnC = Instance.new("UICorner")
	btnC.Parent = btn
	ctx.RegisterCorner(btnC, "Element")
	ctx.AttachStroke(btn, "Always", "Element")

	local btnInteractive = Instance.new("TextButton")
	btnInteractive.Size = UDim2.fromScale(1, 1)
	btnInteractive.BackgroundTransparency = 1
	btnInteractive.TextSize = 12
	btnInteractive.Text = btnName
	btnInteractive.TextTruncate = Enum.TextTruncate.AtEnd
	btnInteractive.Parent = btn
	ctx.ApplyTheme(btnInteractive, "Text", "TextColor3")
	ctx.ApplyTheme(btnInteractive, "TextFont", "Font")
	ctx.TrackClickGuard(btnInteractive)

	local kbContainer = Instance.new("Frame")
	kbContainer.Name = "KeybindPart"
	kbContainer.Size = UDim2.new(0, 38, 1, 0)
	kbContainer.AnchorPoint = Vector2.new(1, 0)
	kbContainer.Position = UDim2.new(1, 0, 0, 0)
	kbContainer.BorderSizePixel = 0
	kbContainer.Visible = hasKB
	kbContainer.ZIndex = 5
	kbContainer.Parent = row
	ctx.ApplyTheme(kbContainer, "Element", "BackgroundColor3")
	ctx.ApplyTheme(kbContainer, "ElementTrans", "BackgroundTransparency")
	local boxC = Instance.new("UICorner")
	boxC.Parent = kbContainer
	ctx.RegisterCorner(boxC, "Element")
	ctx.AttachStroke(kbContainer, "Always", "Element")

	local bBtn = Instance.new("TextButton")
	bBtn.Size = UDim2.fromScale(1, 1)
	bBtn.BackgroundTransparency = 1
	bBtn.TextSize = 11
	bBtn.Text = hasKB and getShortKey(bind) or "None"
	bBtn.ZIndex = 6
	bBtn.Parent = kbContainer
	ctx.ApplyTheme(bBtn, "TextMuted", "TextColor3")
	ctx.ApplyTheme(bBtn, "TextFont", "Font")
	ctx.TrackClickGuard(bBtn)

	local mobileToggle, getMobileBtn
	local function ensureMobileToggle()
		if isMobile and hasKB and not mobileToggle then
			mobileToggle, _, getMobileBtn = ctx.CreateMobileToggle(btn, function(enabled, removeBtn, saveBtn)
				if enabled then
					saveBtn(ctx.CreateMobileBindButton(getShortKey(bind), function() callback() end))
				else
					removeBtn()
				end
			end)
		end
	end
	ensureMobileToggle()

	local function applyBtnLayout()
		kbContainer.Visible = hasKB
		if mobileToggle then
			mobileToggle.Visible = hasKB
		end
		if hasKB then
			local gap = 5
			local boxW = FIXED_KEYBIND_WIDTH
			kbContainer.Size = UDim2.new(0, boxW, 1, 0)
			btn.Size = UDim2.new(1, -(boxW + gap), 1, 0)
			if mobileToggle then
				mobileToggle.AnchorPoint = Vector2.new(0, 0.5)
				mobileToggle.Position = UDim2.new(0, 6, 0.5, 0)
				mobileToggle.Size = UDim2.new(0, 16, 0, 16)
				btnInteractive.Position = UDim2.new(0, 26, 0, 0)
				btnInteractive.Size = UDim2.new(1, -30, 1, 0)
			else
				btnInteractive.Position = UDim2.new(0, 0, 0, 0)
				btnInteractive.Size = UDim2.fromScale(1, 1)
			end
		else
			btn.Size = UDim2.fromScale(1, 1)
			btnInteractive.Position = UDim2.new(0, 0, 0, 0)
			btnInteractive.Size = UDim2.fromScale(1, 1)
		end
	end
	applyBtnLayout()
	ctx.TrackConnection(bBtn:GetPropertyChangedSignal("Font"):Connect(applyBtnLayout))

	local hovering = false
	ctx.TrackConnection(btnInteractive.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		hovering = true
		ctx.TweenTheme(btn, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(btnInteractive.MouseLeave:Connect(function()
		hovering = false
		ctx.TweenTheme(btn, "Element", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(btnInteractive.MouseButton1Down:Connect(function()
		ctx.TweenTheme(btn, "CardHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(btnInteractive.MouseButton1Up:Connect(function()
		ctx.TweenTheme(btn, hovering and "ElementHover" or "Element", "BackgroundColor3", T_FAST)
		callback()
	end))

	ctx.TrackConnection(bBtn.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		ctx.TweenTheme(kbContainer, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(bBtn.MouseLeave:Connect(function()
		ctx.TweenTheme(kbContainer, "Element", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(bBtn.MouseButton1Click:Connect(function()
		bBtn.Text = "..."
		ctx.TweenTheme(bBtn, "Accent", "TextColor3", T_FAST)
		applyBtnLayout()
		ctx.ActiveKeyBinder = function(keyCode)
			bind = keyCode
			bBtn.Text = getShortKey(bind)
			ctx.TweenTheme(bBtn, "TextMuted", "TextColor3", T_FAST)
			applyBtnLayout()
			local mb = getMobileBtn and getMobileBtn()
			if mb then mb.Text = getShortKey(bind) end
			if ctx.Window.UpdateKeybinds then ctx.Window.UpdateKeybinds() end
		end
	end))

	local keyListenerRegistered = false
	local function ensureKeyListener()
		if keyListenerRegistered then return end
		keyListenerRegistered = true
		ctx.RegisterKeyListener(function(keyCode)
			if hasKB and bind and bind ~= Enum.KeyCode.Unknown and keyCode == bind then
				callback()
			end
		end)
	end
	if hasKB then
		ensureKeyListener()
	end

	reg.RegisterElement(btnName, row)

	local apiRegistered = false
	local api = {}
	local function ensureAPIRegistered()
		if apiRegistered then return end
		apiRegistered = true
		reg.RegisterAPI("Button", btnName, api, true)
	end

	function api:SetText(txt) btnInteractive.Text = txt end
	function api:SetKeybind(k)
		if k == false or k == nil then
			hasKB = false
			bind = nil
			bBtn.Text = "None"
			applyBtnLayout()
			if ctx.Window.UpdateKeybinds then ctx.Window.UpdateKeybinds() end
			return
		end
		hasKB = true
		bind = (k == true) and Enum.KeyCode.Unknown or (resolveKeycode(k) or Enum.KeyCode.Unknown)
		bBtn.Text = getShortKey(bind)
		ensureMobileToggle()
		ensureKeyListener()
		ensureAPIRegistered()
		applyBtnLayout()
		local mb = getMobileBtn and getMobileBtn()
		if mb then mb.Text = getShortKey(bind) end
		if ctx.Window.UpdateKeybinds then ctx.Window.UpdateKeybinds() end
	end
	function api:SetCallback(cb) callback = cb end
	function api:Save()
		return { Bind = (hasKB and bind) and bind.Name or nil }
	end
	function api:Load(val)
		if val and val.Bind then
			api:SetKeybind(val.Bind)
		end
	end
	if hasKB then
		ensureAPIRegistered()
	end
	return api
end

local function buildKeybindElement(ctx, reg, cfg, isSettings)
	local bind = cfg.Default
	local EL_H = 24

	local row = Instance.new("Frame")
	row.Name = "KeybindRow"
	row.Size = UDim2.new(1, 0, 0, EL_H)
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.LayoutOrder = 2
	row.Parent = reg.Container

	local labelPart = Instance.new("Frame")
	labelPart.Name = "LabelPart"
	labelPart.Size = UDim2.fromScale(1, 1)
	labelPart.Position = UDim2.new(0, 0, 0, 0)
	labelPart.BorderSizePixel = 0
	labelPart.Parent = row
	ctx.ApplyTheme(labelPart, "Element", "BackgroundColor3")
	ctx.ApplyTheme(labelPart, "ElementTrans", "BackgroundTransparency")
	local lpC = Instance.new("UICorner")
	lpC.Parent = labelPart
	ctx.RegisterCorner(lpC, "Element")
	ctx.AttachStroke(labelPart, "Always", "Element")

	ctx.TrackConnection(labelPart.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		ctx.TweenTheme(labelPart, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(labelPart.MouseLeave:Connect(function()
		ctx.TweenTheme(labelPart, "Element", "BackgroundColor3", T_FAST)
	end))

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -24, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextSize = 12
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = cfg.Name
	lbl.Parent = labelPart
	ctx.ApplyTheme(lbl, "Text", "TextColor3")
	ctx.ApplyTheme(lbl, "TextFont", "Font")

	local kbContainer = Instance.new("Frame")
	kbContainer.Name = "KeybindPart"
	kbContainer.Size = UDim2.new(0, 38, 1, 0)
	kbContainer.AnchorPoint = Vector2.new(1, 0)
	kbContainer.Position = UDim2.new(1, 0, 0, 0)
	kbContainer.BorderSizePixel = 0
	kbContainer.ZIndex = 5
	kbContainer.Parent = row
	ctx.ApplyTheme(kbContainer, "Element", "BackgroundColor3")
	ctx.ApplyTheme(kbContainer, "ElementTrans", "BackgroundTransparency")
	local boxC = Instance.new("UICorner")
	boxC.Parent = kbContainer
	ctx.RegisterCorner(boxC, "Element")
	ctx.AttachStroke(kbContainer, "Always", "Element")

	local bBtn = Instance.new("TextButton")
	bBtn.Size = UDim2.fromScale(1, 1)
	bBtn.BackgroundTransparency = 1
	bBtn.TextSize = 11
	bBtn.Text = getShortKey(bind)
	bBtn.ZIndex = 6
	bBtn.Parent = kbContainer
	ctx.ApplyTheme(bBtn, "TextMuted", "TextColor3")
	ctx.ApplyTheme(bBtn, "TextFont", "Font")
	ctx.TrackClickGuard(bBtn)

	local mobileToggle, getMobileBtn
	if isMobile then
		mobileToggle, _, getMobileBtn = ctx.CreateMobileToggle(labelPart, function(enabled, removeBtn, saveBtn)
			if enabled then
				saveBtn(ctx.CreateMobileBindButton(getShortKey(bind), function()
					if cfg.Callback then pcall(function() cfg.Callback(bind) end) end
				end))
			else
				removeBtn()
			end
		end)
	end

	local function applyKBLayout()
		local gap = 5
		local boxW = FIXED_KEYBIND_WIDTH
		kbContainer.Size = UDim2.new(0, boxW, 1, 0)
		labelPart.Size = UDim2.new(1, -(boxW + gap), 1, 0)
		if mobileToggle then
			mobileToggle.AnchorPoint = Vector2.new(0, 0.5)
			mobileToggle.Position = UDim2.new(0, 6, 0.5, 0)
			mobileToggle.Size = UDim2.new(0, 16, 0, 16)
			lbl.Position = UDim2.new(0, 26, 0, 0)
			lbl.Size = UDim2.new(1, -34, 1, 0)
		else
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.Size = UDim2.new(1, -24, 1, 0)
		end
	end
	applyKBLayout()
	ctx.TrackConnection(bBtn:GetPropertyChangedSignal("Font"):Connect(applyKBLayout))

	ctx.TrackConnection(bBtn.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		ctx.TweenTheme(kbContainer, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(bBtn.MouseLeave:Connect(function()
		ctx.TweenTheme(kbContainer, "Element", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(bBtn.MouseButton1Click:Connect(function()
		bBtn.Text = "..."
		ctx.TweenTheme(bBtn, "Accent", "TextColor3", T_FAST)
		applyKBLayout()
		ctx.ActiveKeyBinder = function(keyCode)
			bind = keyCode
			bBtn.Text = getShortKey(bind)
			ctx.TweenTheme(bBtn, "TextMuted", "TextColor3", T_FAST)
			applyKBLayout()
			local mb = getMobileBtn and getMobileBtn()
			if mb then mb.Text = getShortKey(bind) end
			if cfg.Callback then pcall(function() cfg.Callback(bind) end) end
			if ctx.Window.UpdateKeybinds then ctx.Window.UpdateKeybinds() end
		end
	end))

	if not (isSettings and (cfg.Name == "Open GUI Keybind" or cfg.Name == "Radial Menu Keybind")) then
		ctx.RegisterKeyListener(function(keyCode)
			if bind and bind ~= Enum.KeyCode.Unknown and keyCode == bind then
				if cfg.Callback then pcall(function() cfg.Callback(bind) end) end
			end
		end)
	end

	reg.RegisterElement(cfg.Name, row)

	local api = {}
	function api:SetKeybind(k)
		bind = k
		bBtn.Text = getShortKey(k)
		applyKBLayout()
		local mb = getMobileBtn and getMobileBtn()
		if mb then mb.Text = getShortKey(bind) end
		if ctx.Window.UpdateKeybinds then ctx.Window.UpdateKeybinds() end
	end
	function api:Save() return { Bind = bind and bind.Name or nil } end
	function api:Load(val)
		if val and val.Bind then
			local resolved = resolveKeycode(val.Bind)
			if resolved then
				api:SetKeybind(resolved)
				if isSettings and cfg.Name == "Open GUI Keybind" then
					ctx.Window:SetOpenKeybind(resolved)
				elseif isSettings and cfg.Name == "Radial Menu Keybind" then
					ctx.Window:SetRadialKeybind(resolved)
				end
			end
		end
	end
	reg.RegisterAPI("Keybind", cfg.Name, api, true)
	return api
end

local function buildColorpickerElement(ctx, reg, cpConfig)
	local cpName = cpConfig.Name or "Colorpicker"
	local callback = cpConfig.Callback or function() end

	local cpColors = {}
	local cpEnabled = {}

	local listInput = cpConfig.Colors or cpConfig.Defaults or (type(cpConfig.Default) == "table" and cpConfig.Default or nil)
	if type(listInput) == "table" then
		for i = 1, math.min(#listInput, 4) do
			if typeof(listInput[i]) == "Color3" then
				cpEnabled[i] = true
				cpColors[i] = listInput[i]
			end
		end
	end

	local explicitDefaults = {
		[1] = (typeof(cpConfig.Default) == "Color3" and cpConfig.Default) or (typeof(cpConfig.Color) == "Color3" and cpConfig.Color) or nil,
		[2] = (typeof(cpConfig.Default2) == "Color3" and cpConfig.Default2) or (typeof(cpConfig.Color2) == "Color3" and cpConfig.Color2) or nil,
		[3] = (typeof(cpConfig.Default3) == "Color3" and cpConfig.Default3) or (typeof(cpConfig.Color3) == "Color3" and cpConfig.Color3) or nil,
		[4] = (typeof(cpConfig.Default4) == "Color3" and cpConfig.Default4) or (typeof(cpConfig.Color4) == "Color3" and cpConfig.Color4) or nil
	}
	local explicitFlags = {
		[1] = cpConfig.Colorpicker == true,
		[2] = cpConfig.Colorpicker2 == true,
		[3] = cpConfig.Colorpicker3 == true,
		[4] = cpConfig.Colorpicker4 == true
	}

	for i = 1, 4 do
		if explicitDefaults[i] ~= nil or explicitFlags[i] then
			cpEnabled[i] = true
			cpColors[i] = explicitDefaults[i] or cpColors[i] or Color3.fromRGB(255, 255, 255)
		end
	end

	if type(cpConfig.Count) == "number" then
		local cnt = math.clamp(math.floor(cpConfig.Count), 1, 4)
		for i = 1, cnt do
			cpEnabled[i] = true
			cpColors[i] = cpColors[i] or Color3.fromRGB(255, 255, 255)
		end
	end

	local anyEnabled = false
	for i = 1, 4 do
		if cpEnabled[i] then anyEnabled = true; break end
	end
	if not anyEnabled then
		cpEnabled[1] = true
		cpColors[1] = Color3.fromRGB(255, 255, 255)
	end

	local container = createElementBase(ctx, reg.Container, 24)
	ctx.TrackConnection(container.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		ctx.TweenTheme(container, "ElementHover", "BackgroundColor3", T_FAST)
	end))
	ctx.TrackConnection(container.MouseLeave:Connect(function()
		ctx.TweenTheme(container, "Element", "BackgroundColor3", T_FAST)
	end))

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -42, 1, 0)
	label.Position = UDim2.new(0, 12, 0, 0)
	label.BackgroundTransparency = 1
	label.TextSize = 12
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = cpName
	label.Parent = container
	ctx.ApplyTheme(label, "Text", "TextColor3")
	ctx.ApplyTheme(label, "TextFont", "Font")

	local function fireCallback()
		local args, n = {}, 0
		for i = 1, 4 do
			if cpEnabled[i] then
				n = n + 1
				args[n] = cpColors[i]
			end
		end
		callback(table.unpack(args, 1, n))
	end

	local previewBoxes = {}
	local cpUpdaters = {}

	for i = 1, 4 do
		if cpEnabled[i] then
			local previewBox = Instance.new("TextButton")
			previewBox.Size = UDim2.new(0, 16, 0, 16)
			previewBox.AnchorPoint = Vector2.new(1, 0.5)
			previewBox.Position = UDim2.new(1, -4, 0.5, 0)
			previewBox.BackgroundColor3 = cpColors[i]
			previewBox.BorderSizePixel = 0
			previewBox.Text = ""
			previewBox.ZIndex = 3
			previewBox.Parent = container
			local pC = Instance.new("UICorner")
			pC.Parent = previewBox
			ctx.RegisterCorner(pC, "Element")
			local pStroke = Instance.new("UIStroke")
			pStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			pStroke.Thickness = 2
			pStroke.Parent = previewBox
			ctx.ApplyTheme(pStroke, "Outlines", "Color")

			previewBoxes[i] = previewBox
			cpUpdaters[i] = attachColorPicker(ctx, previewBox, cpColors[i], function(c)
				cpColors[i] = c
				fireCallback()
			end, reg)
		end
	end

	do
		local boxSize = 16
		local edge = 4
		local gap = 5
		local offset = edge
		for i = 4, 1, -1 do
			if previewBoxes[i] then
				previewBoxes[i].Size = UDim2.new(0, boxSize, 0, boxSize)
				previewBoxes[i].Position = UDim2.new(1, -offset, 0.5, 0)
				offset = offset + boxSize + gap
			end
		end
		label.Size = UDim2.new(1, -(offset + 16), 1, 0)
	end

	reg.RegisterElement(cpName, container)
	fireCallback()

	local api = {}
	function api:SetColorAt(index, c)
		if not cpEnabled[index] or typeof(c) ~= "Color3" then return end
		cpColors[index] = c
		if cpUpdaters[index] then cpUpdaters[index]:SetColor(c, false) end
	end
	function api:SetColor(c) api:SetColorAt(1, c) end
	function api:SetColor2(c) api:SetColorAt(2, c) end
	function api:SetColor3(c) api:SetColorAt(3, c) end
	function api:SetColor4(c) api:SetColorAt(4, c) end
	function api:SetColors(a, b, c, d)
		local list = type(a) == "table" and a or { a, b, c, d }
		local changed = false
		local slotIdx = 0
		for i = 1, 4 do
			if cpEnabled[i] then
				slotIdx = slotIdx + 1
				local col = list[i] ~= nil and list[i] or list[slotIdx]
				if typeof(col) == "Color3" then
					cpColors[i] = col
					if cpUpdaters[i] then cpUpdaters[i]:SetColor(col, true) end
					changed = true
				end
			end
		end
		if changed then fireCallback() end
	end
	function api:GetColor()
		for i = 1, 4 do
			if cpEnabled[i] then return cpColors[i] end
		end
		return nil
	end
	function api:GetColors()
		local res, n = {}, 0
		for i = 1, 4 do
			if cpEnabled[i] then
				n = n + 1
				res[n] = cpColors[i]
			end
		end
		return table.unpack(res, 1, n)
	end
	function api:Save()
		return {
			Color = cpEnabled[1] and { cpColors[1].R, cpColors[1].G, cpColors[1].B } or nil,
			Color2 = cpEnabled[2] and { cpColors[2].R, cpColors[2].G, cpColors[2].B } or nil,
			Color3 = cpEnabled[3] and { cpColors[3].R, cpColors[3].G, cpColors[3].B } or nil,
			Color4 = cpEnabled[4] and { cpColors[4].R, cpColors[4].G, cpColors[4].B } or nil
		}
	end
	function api:Load(val)
		if not val then return end
		local changed = false
		local keys = { "Color", "Color2", "Color3", "Color4" }
		for i = 1, 4 do
			if cpEnabled[i] and val[keys[i]] then
				local col = Color3.new(unpack(val[keys[i]]))
				cpColors[i] = col
				if cpUpdaters[i] then cpUpdaters[i]:SetColor(col, true) end
				changed = true
			end
		end
		if changed then fireCallback() end
	end
	reg.RegisterAPI("Colorpicker", cpName, api)
	return api
end

local function buildPictureElement(ctx, reg, picConfig)
	local name = picConfig.Name or "Picture"
	local imgId = parseAsset(picConfig.Image)
	local sizePct = math.clamp(picConfig.Size or 100, 0, 100)
	local desc = picConfig.Description or ""

	local container = createElementBase(ctx, reg.Container, 60)

	local contentFrame = Instance.new("Frame")
	contentFrame.Size = UDim2.new(1, 0, 0, 0)
	contentFrame.AutomaticSize = Enum.AutomaticSize.Y
	contentFrame.BackgroundTransparency = 1
	contentFrame.ZIndex = 2
	contentFrame.Parent = container

	local function syncPicH()
		if ctx.IsZooming then return end
		if contentFrame.Parent then
			local sc = reg.GetScale()
			container.Size = UDim2.new(1, 0, 0, math.max(28, math.round(contentFrame.AbsoluteSize.Y / sc)))
		end
	end

	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 10)
	pad.Parent = contentFrame

	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Image = imgId
	img.ScaleType = Enum.ScaleType.Crop
	img.Parent = contentFrame
	local imgC = Instance.new("UICorner")
	imgC.Parent = img
	ctx.RegisterCorner(imgC, "Element")

	local rightTextLbl = Instance.new("TextLabel")
	rightTextLbl.BackgroundTransparency = 1
	rightTextLbl.TextWrapped = true
	rightTextLbl.TextXAlignment = Enum.TextXAlignment.Left
	rightTextLbl.TextYAlignment = Enum.TextYAlignment.Top
	rightTextLbl.TextSize = 12
	rightTextLbl.Parent = contentFrame
	ctx.ApplyTheme(rightTextLbl, "TextMuted", "TextColor3")
	ctx.ApplyTheme(rightTextLbl, "SubtextFont", "Font")

	local bottomTextLbl = Instance.new("TextLabel")
	bottomTextLbl.BackgroundTransparency = 1
	bottomTextLbl.TextWrapped = true
	bottomTextLbl.TextXAlignment = Enum.TextXAlignment.Left
	bottomTextLbl.TextYAlignment = Enum.TextYAlignment.Top
	bottomTextLbl.TextSize = 12
	bottomTextLbl.Parent = contentFrame
	ctx.ApplyTheme(bottomTextLbl, "TextMuted", "TextColor3")
	ctx.ApplyTheme(bottomTextLbl, "SubtextFont", "Font")

	local function updateLayout(force)
		if ctx.IsZooming or not contentFrame.Parent then return end
		if not force and not reg.IsVisible() then
			reg.MarkDirty()
			return
		end
		local sc = reg.GetScale()
		local fullW = (contentFrame.AbsoluteSize.X / sc) - 20
		if fullW <= 0 then return end
		local imgW = math.floor(fullW * (sizePct / 100))
		local imgH = imgW
		img.Size = UDim2.new(0, imgW, 0, imgH)
		local availRightW = fullW - imgW - 12

		if sizePct == 100 or sizePct == 0 or availRightW < 40 or desc == "" then
			rightTextLbl.Visible = false
			bottomTextLbl.Visible = (desc ~= "")
			img.Visible = (sizePct > 0)
			bottomTextLbl.Size = UDim2.new(1, 0, 0, 0)
			bottomTextLbl.Position = UDim2.new(0, 0, 0, sizePct > 0 and (imgH + 8) or 0)
			bottomTextLbl.Text = desc
			bottomTextLbl.AutomaticSize = Enum.AutomaticSize.Y
		else
			rightTextLbl.Visible = true
			img.Visible = true
			local len = string.len(desc)
			local l, r, splitIdx = 1, len, len
			while l <= r do
				local m = math.floor((l + r) / 2)
				local bounds = TextService:GetTextSize(string.sub(desc, 1, m), 12, Enum.Font.Gotham, Vector2.new(availRightW, 10000))
				if bounds.Y > imgH then r = m - 1 else splitIdx = m; l = m + 1 end
			end
			if splitIdx < len then
				local safeIdx = splitIdx
				while safeIdx > 0 and string.sub(desc, safeIdx, safeIdx):match("%S") do safeIdx = safeIdx - 1 end
				if safeIdx > 0 then splitIdx = safeIdx end
			end
			rightTextLbl.Position = UDim2.new(0, imgW + 12, 0, 0)
			rightTextLbl.Size = UDim2.new(0, availRightW, 0, imgH)
			rightTextLbl.Text = string.sub(desc, 1, splitIdx)
			rightTextLbl.AutomaticSize = Enum.AutomaticSize.None
			local bottomText = string.gsub(string.sub(desc, splitIdx + 1), "^%s+", "")
			if bottomText ~= "" then
				bottomTextLbl.Visible = true
				bottomTextLbl.Position = UDim2.new(0, 0, 0, imgH + 8)
				bottomTextLbl.Size = UDim2.new(1, 0, 0, 0)
				bottomTextLbl.Text = bottomText
				bottomTextLbl.AutomaticSize = Enum.AutomaticSize.Y
			else
				bottomTextLbl.Visible = false
			end
		end
		syncPicH()
	end

	reg.RegisterSync(function() updateLayout(true) end)
	ctx.TrackConnection(contentFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		updateLayout(false)
	end))
	task.defer(function() updateLayout(true) end)
	reg.RegisterElement(name, container)

	local api = {}
	function api:SetImage(id) img.Image = parseAsset(id) end
	function api:SetSize(pct) sizePct = math.clamp(pct, 0, 100); updateLayout(true) end
	function api:SetDescription(txt) desc = txt; updateLayout(true) end
	return api
end

local function buildObjectElement(ctx, reg, objConfig)
	local name = objConfig.Name or "Object Preview"
	local rawObj = objConfig.Object
	local sizePct = math.clamp(objConfig.Size or 100, 0, 100)
	local desc = objConfig.Description or ""
	local zoomMult = tonumber(objConfig.Zoom) or tonumber(objConfig.CameraZoom) or 1.45
	local fixedDistance = tonumber(objConfig.CameraDistance) or tonumber(objConfig.Distance)

	local function parseAngleInput(arg1, arg2)
		local pDeg, yDeg = nil, nil
		if typeof(arg1) == "Vector2" or typeof(arg1) == "Vector3" then
			pDeg = arg1.X
			yDeg = arg1.Y
		elseif type(arg1) == "table" then
			pDeg = arg1.Pitch or arg1.X or arg1[1]
			yDeg = arg1.Yaw or arg1.Y or arg1[2]
		elseif type(arg1) == "number" then
			pDeg = arg1
			yDeg = tonumber(arg2)
		end
		return pDeg, yDeg
	end

	local initPitchDeg, initYawDeg = parseAngleInput(objConfig.CameraAngle or objConfig.Angle or objConfig.Rotation)
	if initPitchDeg == nil and objConfig.Pitch ~= nil then initPitchDeg = tonumber(objConfig.Pitch) end
	if initYawDeg == nil and objConfig.Yaw ~= nil then initYawDeg = tonumber(objConfig.Yaw) end

	local defaultRotX = math.rad(math.clamp(tonumber(initPitchDeg) or 0, -80, 80))
	local defaultRotY = (initYawDeg ~= nil) and math.rad(tonumber(initYawDeg)) or math.pi

	local container = createElementBase(ctx, reg.Container, 60)

	local contentFrame = Instance.new("Frame")
	contentFrame.Size = UDim2.new(1, 0, 0, 0)
	contentFrame.AutomaticSize = Enum.AutomaticSize.Y
	contentFrame.BackgroundTransparency = 1
	contentFrame.ZIndex = 2
	contentFrame.Parent = container

	local function syncObjH()
		if ctx.IsZooming then return end
		if contentFrame.Parent then
			local sc = reg.GetScale()
			container.Size = UDim2.new(1, 0, 0, math.max(28, math.round(contentFrame.AbsoluteSize.Y / sc)))
		end
	end

	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 10)
	pad.Parent = contentFrame

	local viewport = Instance.new("ViewportFrame")
	viewport.BackgroundTransparency = 1
	viewport.BorderSizePixel = 0
	viewport.ClipsDescendants = true
	viewport.Ambient = Color3.fromRGB(220, 220, 220)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(-1, -2, -1)
	viewport.Parent = contentFrame

	local worldModel = Instance.new("WorldModel")
	worldModel.Parent = viewport

	local camera = Instance.new("Camera")
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = 50
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local rightTextLbl = Instance.new("TextLabel")
	rightTextLbl.BackgroundTransparency = 1
	rightTextLbl.TextWrapped = true
	rightTextLbl.TextXAlignment = Enum.TextXAlignment.Left
	rightTextLbl.TextYAlignment = Enum.TextYAlignment.Top
	rightTextLbl.TextSize = 12
	rightTextLbl.Parent = contentFrame
	ctx.ApplyTheme(rightTextLbl, "TextMuted", "TextColor3")
	ctx.ApplyTheme(rightTextLbl, "SubtextFont", "Font")

	local bottomTextLbl = Instance.new("TextLabel")
	bottomTextLbl.BackgroundTransparency = 1
	bottomTextLbl.TextWrapped = true
	bottomTextLbl.TextXAlignment = Enum.TextXAlignment.Left
	bottomTextLbl.TextYAlignment = Enum.TextYAlignment.Top
	bottomTextLbl.TextSize = 12
	bottomTextLbl.Parent = contentFrame
	ctx.ApplyTheme(bottomTextLbl, "TextMuted", "TextColor3")
	ctx.ApplyTheme(bottomTextLbl, "SubtextFont", "Font")

	local function resolveInstance(input)
		if typeof(input) == "Instance" then
			if input:IsA("Player") then return input.Character or input.CharacterAdded:Wait() end
			return input
		elseif type(input) == "string" then
			local clean = input:match("^%s*['\"]?(.-)['\"]?%s*$") or input
			local lower = string.lower(clean)
			if lower == "character" or lower == "localplayer" or lower == "me" or lower == "player"
				or lower == "game.players.localplayer" or lower == "game.players.localplayer.character"
				or lower == "players.localplayer" or lower == "players.localplayer.character" then
				return LP.Character or LP.CharacterAdded:Wait()
			end
			if workspace:FindFirstChild(clean) then return workspace:FindFirstChild(clean) end
			if Players:FindFirstChild(clean) then
				local p = Players:FindFirstChild(clean)
				return p.Character or p.CharacterAdded:Wait()
			end
			local current = game
			for seg in string.gmatch(clean, "[^%.]+") do
				local segLower = string.lower(seg)
				if segLower == "game" then current = game
				elseif segLower == "workspace" then current = workspace
				elseif segLower == "players" then current = Players
				elseif segLower == "localplayer" and current == Players then current = LP.Character or LP.CharacterAdded:Wait()
				elseif segLower == "character" and current:IsA("Player") then current = current.Character or current.CharacterAdded:Wait()
				else current = current and current:FindFirstChild(seg) end
			end
			if current and current ~= game then
				if current:IsA("Player") then return current.Character or current.CharacterAdded:Wait() end
				return current
			end
			if input == LP.Name and LP.Character then return LP.Character end
		end
		return nil
	end

	local currentClone, currentCenter, currentDistance, rotX, rotY, renderConn = nil, Vector3.new(0, 1.5, 0), fixedDistance or 7.5, defaultRotX, defaultRotY, nil
	local function updateCamera()
		local rotCFrame = CFrame.Angles(0, rotY, 0) * CFrame.Angles(rotX, 0, 0)
		camera.CFrame = CFrame.lookAt(currentCenter + (rotCFrame * Vector3.new(0, 0, currentDistance)), currentCenter)
	end

	local function loadTargetObject(target)
		if renderConn then renderConn:Disconnect(); renderConn = nil end
		if currentClone then currentClone:Destroy(); currentClone = nil end

		local src = resolveInstance(target)
		if not src and (target == nil or target == "Character") then
			src = LP.Character or LP.CharacterAdded:Wait()
		end
		if not src then return end

		local isChar = (src == LP.Character or src:FindFirstChildOfClass("Humanoid") ~= nil)
		if isChar and src == LP.Character then
			local t = 0
			while not LP:HasAppearanceLoaded() and t < 2 do task.wait(0.1); t = t + 0.1 end
		end

		local archCache = { [src] = src.Archivable }
		src.Archivable = true
		for _, d in ipairs(src:GetDescendants()) do
			archCache[d] = d.Archivable
			pcall(function() d.Archivable = true end)
		end
		local clone = src:Clone()
		for obj, arch in pairs(archCache) do
			if obj and obj.Parent then pcall(function() obj.Archivable = arch end) end
		end
		if not clone then return end

		if not clone:IsA("Model") and not clone:IsA("BasePart") then
			local wrap = Instance.new("Model")
			wrap.Name = clone.Name
			for _, child in ipairs(clone:GetChildren()) do child.Parent = wrap end
			clone:Destroy()
			clone = wrap
		end

		if isChar then
			for _, child in ipairs(clone:GetChildren()) do
				if child:IsA("Tool") or child:IsA("Folder") or child:IsA("Model") then child:Destroy()
				elseif child:IsA("BasePart") and not VALID_CHAR_PARTS[child.Name] then child:Destroy() end
			end
			for _, desc in ipairs(clone:GetDescendants()) do
				if desc:IsA("BasePart") and not VALID_CHAR_PARTS[desc.Name] and not desc:FindFirstAncestorOfClass("Accessory") then
					desc:Destroy()
				elseif desc:IsA("BillboardGui") or desc:IsA("SurfaceGui") or desc:IsA("Highlight") or desc:IsA("ParticleEmitter") or desc:IsA("Sound") or desc:IsA("LuaSourceContainer") then
					desc:Destroy()
				end
			end
		else
			for _, desc in ipairs(clone:GetDescendants()) do
				if desc:IsA("LuaSourceContainer") or desc:IsA("Sound") then desc:Destroy() end
			end
		end

		local motorMap = {}
		if isChar then
			for _, cd in ipairs(clone:GetDescendants()) do
				if cd:IsA("Motor6D") then
					local rd = src:FindFirstChild(cd.Name, true)
					if rd and rd:IsA("Motor6D") then table.insert(motorMap, { Real = rd, Clone = cd }) end
				end
			end
		end

		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = false
				if isChar then
					d.Anchored = (d.Name == "HumanoidRootPart")
					if d.Name == "HumanoidRootPart" then d.Transparency = 1
					else
						d.LocalTransparencyModifier = 0
						if (VALID_CHAR_PARTS[d.Name] or d:IsA("MeshPart") or d:FindFirstChildWhichIsA("DataModelMesh")) and d.Transparency >= 1 then
							d.Transparency = 0
						end
					end
				else
					d.Anchored = true
				end
			end
		end

		local hum = clone:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		end

		clone.Parent = worldModel
		currentClone = clone
		local srcRoot = src:FindFirstChild("HumanoidRootPart") or (src:IsA("Model") and src.PrimaryPart) or src:FindFirstChildWhichIsA("BasePart") or (src:IsA("BasePart") and src)
		local cloneRoot = clone:FindFirstChild("HumanoidRootPart") or (clone:IsA("Model") and clone.PrimaryPart) or clone:FindFirstChildWhichIsA("BasePart") or (clone:IsA("BasePart") and clone)

		local cf, size
		if isChar then
			if cloneRoot then cloneRoot.CFrame = CFrame.new(0, 0, 0) end
			for _, pair in ipairs(motorMap) do
				pair.Clone.Transform, pair.Clone.C0, pair.Clone.C1 = pair.Real.Transform, pair.Real.C0, pair.Real.C1
			end
			cf, size = clone:GetBoundingBox()
			currentCenter = cf.Position
		elseif clone:IsA("Model") then
			clone.PrimaryPart = nil
			local tempCF = clone:GetBoundingBox()
			clone:PivotTo(clone:GetPivot() + (-tempCF.Position))
			cf, size = clone:GetBoundingBox()
			currentCenter = cf.Position
		else
			clone.CFrame = CFrame.new(0, 0, 0)
			size = clone.Size
			currentCenter = Vector3.new(0, 0, 0)
		end

		local maxDim = math.max(size.X, size.Y, size.Z, 0.1)
		if fixedDistance then
			currentDistance = math.max(0.2, fixedDistance)
		else
			currentDistance = (maxDim / 2) / math.tan(math.rad(camera.FieldOfView / 2)) * zoomMult
		end
		updateCamera()

		renderConn = RS.RenderStepped:Connect(function()
			if not viewport.Parent then
				if renderConn then renderConn:Disconnect(); renderConn = nil end
				return
			end
			if not reg.IsVisible() or not viewport.Visible or viewport.AbsoluteSize.X <= 0 then return end
			if not src or not src.Parent then return end

			if isChar then
				if cloneRoot then cloneRoot.CFrame = CFrame.new(0, 0, 0) end
				for _, pair in ipairs(motorMap) do
					pair.Clone.Transform, pair.Clone.C0, pair.Clone.C1 = pair.Real.Transform, pair.Real.C0, pair.Real.C1
				end
			elseif srcRoot and srcRoot.Parent then
				local rot = srcRoot.CFrame - srcRoot.CFrame.Position
				if clone:IsA("Model") then clone:PivotTo(CFrame.new(currentCenter) * rot)
				elseif clone:IsA("BasePart") then clone.CFrame = CFrame.new(currentCenter) * rot end
			end
			updateCamera()
		end)
		ctx.TrackConnection(renderConn)
	end

	task.spawn(function()
		task.wait(0.2)
		loadTargetObject(rawObj)
	end)

	ctx.TrackConnection(LP.CharacterAdded:Connect(function(newChar)
		if rawObj == nil or rawObj == "Character" or rawObj == LP.Character or (type(rawObj) == "string" and string.find(string.lower(rawObj), "character")) then
			task.wait(0.5)
			loadTargetObject(newChar)
		end
	end))

	ctx.TrackConnection(viewport.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			local lastPos = Vector2.new(input.Position.X, input.Position.Y)
			ctx.StartDrag(Enum.UserInputType.MouseButton2, function(moveInput)
				local curPos = Vector2.new(moveInput.Position.X, moveInput.Position.Y)
				local delta = curPos - lastPos
				lastPos = curPos
				rotY = rotY - (delta.X * 0.015)
				rotX = math.clamp(rotX - (delta.Y * 0.015), -math.rad(80), math.rad(80))
				updateCamera()
			end)
		end
	end))

	local function updateLayout(force)
		if ctx.IsZooming or not contentFrame.Parent then return end
		if not force and not reg.IsVisible() then
			reg.MarkDirty()
			return
		end
		local sc = reg.GetScale()
		local fullW = (contentFrame.AbsoluteSize.X / sc) - 20
		if fullW <= 0 then return end
		local vpW = math.floor(fullW * (sizePct / 100))
		local vpH = vpW
		viewport.Size = UDim2.new(0, vpW, 0, vpH)
		local availRightW = fullW - vpW - 12

		if sizePct == 100 or sizePct == 0 or availRightW < 40 or desc == "" then
			rightTextLbl.Visible = false
			bottomTextLbl.Visible = (desc ~= "")
			viewport.Visible = (sizePct > 0)
			bottomTextLbl.Size = UDim2.new(1, 0, 0, 0)
			bottomTextLbl.Position = UDim2.new(0, 0, 0, sizePct > 0 and (vpH + 8) or 0)
			bottomTextLbl.Text = desc
			bottomTextLbl.AutomaticSize = Enum.AutomaticSize.Y
		else
			rightTextLbl.Visible = true
			viewport.Visible = true
			local len = string.len(desc)
			local l, r, splitIdx = 1, len, len
			while l <= r do
				local m = math.floor((l + r) / 2)
				local bounds = TextService:GetTextSize(string.sub(desc, 1, m), 12, Enum.Font.Gotham, Vector2.new(availRightW, 10000))
				if bounds.Y > vpH then r = m - 1 else splitIdx = m; l = m + 1 end
			end
			if splitIdx < len then
				local safeIdx = splitIdx
				while safeIdx > 0 and string.sub(desc, safeIdx, safeIdx):match("%S") do safeIdx = safeIdx - 1 end
				if safeIdx > 0 then splitIdx = safeIdx end
			end
			rightTextLbl.Position = UDim2.new(0, vpW + 12, 0, 0)
			rightTextLbl.Size = UDim2.new(0, availRightW, 0, vpH)
			rightTextLbl.Text = string.sub(desc, 1, splitIdx)
			rightTextLbl.AutomaticSize = Enum.AutomaticSize.None
			local bottomText = string.gsub(string.sub(desc, splitIdx + 1), "^%s+", "")
			if bottomText ~= "" then
				bottomTextLbl.Visible = true
				bottomTextLbl.Position = UDim2.new(0, 0, 0, vpH + 8)
				bottomTextLbl.Size = UDim2.new(1, 0, 0, 0)
				bottomTextLbl.Text = bottomText
				bottomTextLbl.AutomaticSize = Enum.AutomaticSize.Y
			else
				bottomTextLbl.Visible = false
			end
		end
		syncObjH()
	end

	reg.RegisterSync(function() updateLayout(true) end)
	ctx.TrackConnection(contentFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		updateLayout(false)
	end))
	task.defer(function() updateLayout(true) end)
	reg.RegisterElement(name, container)

	local api = {}
	function api:SetObject(newObj)
		rawObj = newObj
		loadTargetObject(newObj)
	end
	function api:SetCameraAngle(arg1, arg2)
		local pDeg, yDeg = parseAngleInput(arg1, arg2)
		if pDeg ~= nil then rotX = math.rad(math.clamp(pDeg, -80, 80)) end
		if yDeg ~= nil then rotY = math.rad(yDeg) end
		updateCamera()
	end
	function api:GetCameraAngle()
		return Vector2.new(math.deg(rotX), math.deg(rotY))
	end
	function api:SetRotation(rxRad, ryRad)
		if type(rxRad) == "number" then rotX = math.clamp(rxRad, -math.rad(80), math.rad(80)) end
		if type(ryRad) == "number" then rotY = ryRad end
		updateCamera()
	end
	function api:GetRotation()
		return rotX, rotY
	end
	function api:SetCameraDistance(dist)
		if type(dist) == "number" then
			fixedDistance = math.max(0.2, dist)
			currentDistance = fixedDistance
			updateCamera()
		elseif dist == nil then
			fixedDistance = nil
			loadTargetObject(rawObj)
		end
	end
	function api:SetSize(pct) sizePct = math.clamp(pct, 0, 100); updateLayout(true) end
	function api:SetDescription(txt) desc = txt; updateLayout(true) end
	function api:ResetRotation()
		rotX = defaultRotX
		rotY = defaultRotY
		updateCamera()
	end
	return api
end

local function buildLabelElement(ctx, reg, text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.Y
	lbl.BackgroundTransparency = 1
	lbl.TextSize = 12
	lbl.Text = text
	lbl.TextWrapped = true
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.LayoutOrder = 2
	lbl.Parent = reg.Container
	ctx.ApplyTheme(lbl, "TextMuted", "TextColor3")
	ctx.ApplyTheme(lbl, "SubtextFont", "Font")
	reg.RegisterElement(text, lbl)

	local api = {}
	function api:SetText(txt) lbl.Text = txt end
	return api
end

local function buildSectionElement(ctx, reg, text)
	local hasText = type(text) == "string" and text ~= ""
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 14)
	container.BackgroundTransparency = 1
	container.LayoutOrder = 2
	container.Parent = reg.Container

	local label, leftLine, rightLine
	local function updateLines(force)
		if ctx.IsZooming or not label or not container.Parent then return end
		if not force and not reg.IsVisible() then
			reg.MarkDirty()
			return
		end
		local sc = reg.GetScale()
		local totalW = container.AbsoluteSize.X / sc
		if totalW <= 0 then return end
		local textWidth = label.AbsoluteSize.X / sc
		local lineW = math.max(0, (totalW / 2) - (textWidth / 2) - 12)
		if leftLine then
			leftLine.Size = UDim2.new(0, lineW, 0, 1)
			leftLine.Position = UDim2.new(0.5, -((textWidth / 2) + 8), 0.5, 0)
		end
		if rightLine then
			rightLine.Size = UDim2.new(0, lineW, 0, 1)
			rightLine.Position = UDim2.new(0.5, ((textWidth / 2) + 8), 0.5, 0)
		end
	end

	if not hasText then
		local line = Instance.new("Frame")
		line.Size = UDim2.new(1, -8, 0, 1)
		line.Position = UDim2.fromScale(0.5, 0.5)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BorderSizePixel = 0
		line.Parent = container
		ctx.ApplyTheme(line, "Outlines", "BackgroundColor3")
	else
		label = Instance.new("TextLabel")
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.new(0, 0, 1, 0)
		label.Position = UDim2.fromScale(0.5, 0.5)
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.BackgroundTransparency = 1
		label.TextSize = 11
		label.Text = text
		label.ZIndex = 2
		label.Parent = container
		ctx.ApplyTheme(label, "TextMuted", "TextColor3")
		ctx.ApplyTheme(label, "SubtextFont", "Font")

		leftLine = Instance.new("Frame")
		leftLine.AnchorPoint = Vector2.new(1, 0.5)
		leftLine.BorderSizePixel = 0
		leftLine.Parent = container
		ctx.ApplyTheme(leftLine, "Outlines", "BackgroundColor3")

		rightLine = Instance.new("Frame")
		rightLine.AnchorPoint = Vector2.new(0, 0.5)
		rightLine.BorderSizePixel = 0
		rightLine.Parent = container
		ctx.ApplyTheme(rightLine, "Outlines", "BackgroundColor3")

		reg.RegisterSync(function() updateLines(true) end)
		ctx.TrackConnection(label:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() updateLines(false) end))
		ctx.TrackConnection(container:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() updateLines(false) end))
		task.defer(function() updateLines(true) end)
	end
	reg.RegisterElement(text or "Section", container)

	local api = {}
	function api:SetText(txt)
		if label then label.Text = txt; task.defer(function() updateLines(true) end) end
	end
	return api
end

local function buildElementAPI(ctx, blockContainer, bName, bIcon, bSide, tabName, isSettings, ownerInfo)
	local BlockObj = {}
	local elementCount = 2
	ownerInfo = ownerInfo or {}

	local reg = {
		Container = blockContainer,
		OwnerPage = ownerInfo.OwnerPage,
		IsEditor = ownerInfo.IsEditor == true,
		IsDetachedCheck = ownerInfo.IsDetachedCheck,
		NextId = function()
			return elementCount + 1
		end,
		IsVisible = function(targetObj)
			local checkObj = targetObj or blockContainer
			if ctx.SearchPage and ctx.SearchPage.Visible then
				return checkObj:IsDescendantOf(ctx.SearchPage)
			end
			if ownerInfo.IsDetachedCheck and ownerInfo.IsDetachedCheck() then
				return true
			end
			if ownerInfo.IsEditor then
				return ctx.EditorPanel ~= nil and ctx.EditorPanel.Visible
			end
			if not ctx.IsUIOpen or not ctx.wrapper or not ctx.wrapper.Visible then
				return false
			end
			if ownerInfo.OwnerPage then
				return ownerInfo.OwnerPage.Visible
			end
			return true
		end,
		GetScale = function(targetObj)
			local checkObj = targetObj or blockContainer
			if ctx.SearchPage and ctx.SearchPage.Visible and checkObj:IsDescendantOf(ctx.SearchPage) then
				return isMobile and 0.65 or 1
			end
			if ownerInfo.IsDetachedCheck and ownerInfo.IsDetachedCheck() then
				if blockContainer:GetAttribute("IsInRadial") then
					return isMobile and 0.65 or 1
				end
				return 1
			end
			return isMobile and 0.65 or 1
		end,
		MarkDirty = function()
			if ownerInfo.MarkDirty then ownerInfo.MarkDirty() end
		end,
		RegisterSync = function(fn)
			if ownerInfo.RegisterSync then ownerInfo.RegisterSync(fn) end
		end,
		RegisterAPI = function(elType, elName, api, hasBind)
			if not bName or not tabName or not elName then return end
			local uniqueId = tabName .. "~" .. bName .. "~" .. elName
			if isSettings then
				ctx.Window._themeElements[uniqueId] = { Type = elType, API = api }
				ctx.Window._themeControls[bName .. "~" .. elName] = { Type = elType, API = api }
			else
				ctx.Window._configElements[uniqueId] = { Type = elType, API = api }
				if elType == "Keybind" or ((elType == "Toggle" or elType == "Button") and hasBind) then
					ctx.Window._keybindElements[uniqueId] = { Type = elType, API = api }
				end
			end
		end,
		RegisterElement = function(name, container)
			elementCount = elementCount + 1
			container.LayoutOrder = elementCount
			if bName and bSide and not isSettings then
				table.insert(ctx.Window._searchRegistry, {
					Name = string.lower(tostring(name)),
					UI = container,
					OriginalParent = blockContainer,
					BlockName = bName,
					BlockIcon = bIcon,
					BlockSide = bSide,
					InSearch = false
				})
			end
		end
	}

	function BlockObj:CreatePicture(c) return buildPictureElement(ctx, reg, c) end
	function BlockObj:CreateObject(c) return buildObjectElement(ctx, reg, c) end
	function BlockObj:CreateButton(c) return buildButtonElement(ctx, reg, c) end
	function BlockObj:CreateToggle(c) return buildToggleElement(ctx, reg, c) end
	function BlockObj:CreateInput(c) return buildInputElement(ctx, reg, c) end
	function BlockObj:CreateDropdown(c) return buildDropdownElement(ctx, reg, c) end
	function BlockObj:CreateSlider(c) return buildSliderElement(ctx, reg, c) end
	function BlockObj:CreateRangeSlider(c) return buildRangeSliderElement(ctx, reg, c) end
	function BlockObj:CreateColorpicker(c) return buildColorpickerElement(ctx, reg, c) end
	function BlockObj:CreateLabel(t) return buildLabelElement(ctx, reg, t) end
	function BlockObj:CreateSection(t) return buildSectionElement(ctx, reg, t) end
	function BlockObj:CreateKeybind(c) return buildKeybindElement(ctx, reg, c, isSettings) end

	return BlockObj
end

local function populateSettingsTab(ctx)
	local Window = ctx.Window
	local THEME = ctx.THEME
	local settingsTab = Window.SettingsTab

	local MainSettingsBlock = settingsTab:CreateBlock({ Name = "UI Configuration", Side = "Left" })
	local editToggle = MainSettingsBlock:CreateToggle({
		Name = "GUI Edit",
		Default = false,
		Callback = function(state)
			Window.ToggleEditMode(state)
		end
	})
	ctx.EditToggleAPI = editToggle
	MainSettingsBlock:CreateLabel("Enable GUI Edit to visually customize the menu with a blurred backdrop. Drag the editor header or Snap it near the GUI.")

	local ThemeSaveBlock = settingsTab:CreateBlock({ Name = "Theme Management", Side = "Left" })
	safeMakeFolder(Window.ThemeFolder)

	local function getThemes()
		local list = {}
		safeMakeFolder(Window.ThemeFolder)
		for _, file in pairs(safeListFiles(Window.ThemeFolder)) do
			local clean = tostring(file):gsub("[%z\r\n%s]+$", "")
			if clean:lower():match("%.json$") then
				local name = clean:match("([^/\\]+)%.[jJ][sS][oO][nN]$")
				if name and name ~= "" then table.insert(list, name) end
			end
		end
		return list
	end

	local themeAutoLoadPath = Window.ThemeFolder .. "/autoload_theme.txt"
	local currentThemeAutoLoad = safeReadFile(themeAutoLoadPath)
	currentThemeAutoLoad = currentThemeAutoLoad and currentThemeAutoLoad:match("^%s*(.-)%s*$") or ""

	local themeNameInput = ThemeSaveBlock:CreateInput({ Name = "Theme Name" })
	local themeDropdown = ThemeSaveBlock:CreateDropdown({
		Name = "Select Theme",
		Options = getThemes(),
		Default = (currentThemeAutoLoad ~= "" and currentThemeAutoLoad or nil)
	})

	ThemeSaveBlock:CreateButton({
		Name = "Load Theme",
		Callback = function()
			local tName = themeDropdown:Save().Selected
			if tName and tName ~= "" then
				local raw = safeReadFile(Window.ThemeFolder .. "/" .. tName .. ".json")
				if raw and raw ~= "" then
					local ok, res = pcall(function() return HttpService:JSONDecode(raw) end)
					if ok and type(res) == "table" then
						for id, val in pairs(res) do
							if id == "SidebarWidth" then ctx.UpdateSidebarWidth(val)
							elseif Window._themeElements[id] then Window._themeElements[id].API:Load(val) end
						end
						Window:Notify({ Title = "Theme System", Description = "Loaded theme: " .. tName, Duration = 3, Icon = SETTINGS_ICON_ID })
					end
				end
			end
		end
	})

	ThemeSaveBlock:CreateButton({
		Name = "Save Theme",
		Callback = function()
			local tName = themeNameInput:Save().Text
			if not tName or tName == "" then tName = themeDropdown:Save().Selected end
			if tName and tName ~= "" then
				local data = {}
				for id, el in pairs(Window._themeElements) do
					if not string.find(id, "~Configuration~") and not string.find(id, "~Theme Management~") and not string.find(id, "~UI Configuration~") then
						local sd = el.API:Save()
						if sd then data[id] = sd end
					end
				end
				data["SidebarWidth"] = ctx.CurrentSidebarWidth
				safeMakeFolder(Window.ThemeFolder)
				safeWriteFile(Window.ThemeFolder .. "/" .. tName .. ".json", HttpService:JSONEncode(data))
				themeDropdown:SetOptions(getThemes())
				themeDropdown:Set(tName)
				Window:Notify({ Title = "Theme System", Description = "Saved theme: " .. tName, Duration = 3, Icon = SETTINGS_ICON_ID })
			else
				Window:Notify({ Title = "Theme Error", Description = "Enter a theme name first.", Duration = 3 })
			end
		end
	})

	ThemeSaveBlock:CreateButton({
		Name = "Refresh List",
		Callback = function()
			themeDropdown:SetOptions(getThemes())
			Window:Notify({ Title = "Theme System", Description = "Theme list refreshed.", Duration = 2 })
		end
	})

	ThemeSaveBlock:CreateButton({
		Name = "Delete Theme",
		Callback = function()
			local tName = themeDropdown:Save().Selected
			if tName and tName ~= "" then
				safeDelFile(Window.ThemeFolder .. "/" .. tName .. ".json")
				themeDropdown:SetOptions(getThemes())
				themeDropdown:Set(nil)
				Window:Notify({ Title = "Theme System", Description = "Deleted theme: " .. tName, Duration = 3, Icon = SETTINGS_ICON_ID })
			end
		end
	})

	local initTAuto = true
	ThemeSaveBlock:CreateToggle({
		Name = "Auto-Load Selected Theme",
		Default = (currentThemeAutoLoad ~= ""),
		Callback = function(state)
			if initTAuto then return end
			if state then
				local tName = themeDropdown:Save().Selected
				if tName and tName ~= "" then safeWriteFile(themeAutoLoadPath, tName)
				else Window:Notify({ Title = "Error", Description = "Please select a theme first to auto-load.", Duration = 3 }) end
			else
				safeDelFile(themeAutoLoadPath)
			end
		end
	})
	initTAuto = false

	local function createEditorBlock(name, sideName)
		local blockContainer = Instance.new("Frame")
		blockContainer.Size = UDim2.new(1, 0, 0, 40)
		blockContainer.Parent = (sideName == "Right") and ctx.ThemeEditorRight or ctx.ThemeEditorLeft
		ctx.ApplyTheme(blockContainer, "Card", "BackgroundColor3")
		ctx.ApplyTheme(blockContainer, "CardTrans", "BackgroundTransparency")

		local corner = Instance.new("UICorner")
		corner.Parent = blockContainer
		ctx.RegisterCorner(corner, "Element")
		ctx.AttachStroke(blockContainer, "Block", "Element")

		local blockInner = Instance.new("Frame")
		blockInner.Size = UDim2.new(1, 0, 0, 0)
		blockInner.AutomaticSize = Enum.AutomaticSize.Y
		blockInner.BackgroundTransparency = 1
		blockInner.ZIndex = 2
		blockInner.Parent = blockContainer

		local function syncEditorBlock()
			if blockContainer.Parent then
				local sc = ctx.EditorScaleVal or 1
				blockContainer.Size = UDim2.new(1, 0, 0, math.max(30, math.round(blockInner.AbsoluteSize.Y / sc)))
			end
		end
		ctx.TrackConnection(blockInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncEditorBlock))
		task.defer(syncEditorBlock)

		local blockPadding = Instance.new("UIPadding")
		blockPadding.PaddingTop, blockPadding.PaddingBottom, blockPadding.PaddingLeft, blockPadding.PaddingRight = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8)
		blockPadding.Parent = blockInner

		local blockLayout = Instance.new("UIListLayout")
		blockLayout.FillDirection = Enum.FillDirection.Vertical
		blockLayout.SortOrder = Enum.SortOrder.LayoutOrder
		blockLayout.Padding = UDim.new(0, 5)
		blockLayout.Parent = blockInner

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, 0, 0, 18)
		titleLbl.BackgroundTransparency = 1
		titleLbl.TextSize = 13
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.Text = name
		titleLbl.Parent = blockInner
		ctx.ApplyTheme(titleLbl, "Text", "TextColor3")
		ctx.ApplyTheme(titleLbl, "TextFont", "Font")

		local div = Instance.new("Frame")
		div.Size = UDim2.new(1, 0, 0, 1)
		div.BorderSizePixel = 0
		div.Parent = blockInner
		ctx.ApplyTheme(div, "Outlines", "BackgroundColor3")

		local editorOwnerInfo = {
			IsEditor = true,
			RegisterSync = function(fn)
				table.insert(ctx.EditorSyncCallbacks, fn)
			end
		}
		return buildElementAPI(ctx, blockInner, name, "", sideName, "SettingsTab", true, editorOwnerInfo)
	end

	local colorsBlock = createEditorBlock("Colors", "Left")
	colorsBlock:CreateColorpicker({ Name = "Accent Color", Default = THEME.Accent, Callback = function(c) ctx.UpdateTheme("Accent", c) end })
	colorsBlock:CreateColorpicker({ Name = "Background", Default = THEME.Background, Callback = function(c) ctx.UpdateTheme("Background", c) end })
	colorsBlock:CreateColorpicker({ Name = "Sidebar", Default = THEME.Sidebar, Callback = function(c) ctx.UpdateTheme("Sidebar", c) end })
	colorsBlock:CreateColorpicker({ Name = "Cards & Panels", Default = THEME.Card, Callback = function(c) ctx.UpdateTheme("Card", c) end })
	colorsBlock:CreateColorpicker({ Name = "Elements", Default = THEME.Element, Callback = function(c) ctx.UpdateTheme("Element", c) end })
	colorsBlock:CreateColorpicker({ Name = "Inputs & Highlights", Default = THEME.Input, Callback = function(c) ctx.UpdateTheme("Input", c) end })
	colorsBlock:CreateColorpicker({ Name = "Outlines & Borders", Default = THEME.Outlines, Callback = function(c) ctx.UpdateTheme("Outlines", c) end })
	colorsBlock:CreateColorpicker({ Name = "Main Text", Default = THEME.Text, Callback = function(c) ctx.UpdateTheme("Text", c) end })
	colorsBlock:CreateColorpicker({ Name = "Subtext", Default = THEME.TextMuted, Callback = function(c) ctx.UpdateTheme("TextMuted", c) end })

	local transBlock = createEditorBlock("Transparency", "Left")
	transBlock:CreateSlider({ Name = "Background", Min = 0, Max = 100, Step = 1, Default = math.round(THEME.BackgroundTrans * 100), Callback = function(v) ctx.UpdateTheme("BackgroundTrans", v / 100) end })
	transBlock:CreateSlider({ Name = "Bg Image", Min = 0, Max = 100, Step = 1, Default = math.round(THEME.BgImageTrans * 100), Callback = function(v) ctx.UpdateTheme("BgImageTrans", v / 100) end })
	transBlock:CreateSlider({ Name = "Cards & Panels", Min = 0, Max = 100, Step = 1, Default = math.round(THEME.CardTrans * 100), Callback = function(v) ctx.UpdateTheme("CardTrans", v / 100) end })
	transBlock:CreateSlider({ Name = "Elements", Min = 0, Max = 100, Step = 1, Default = math.round(THEME.ElementTrans * 100), Callback = function(v) ctx.UpdateTheme("ElementTrans", v / 100) end })
	transBlock:CreateSlider({ Name = "Inputs", Min = 0, Max = 100, Step = 1, Default = math.round(THEME.InputTrans * 100), Callback = function(v) ctx.UpdateTheme("InputTrans", v / 100) end })
	transBlock:CreateSlider({ Name = "HUD", Min = 0, Max = 100, Step = 1, Default = math.round(THEME.HUDTransparency * 100), Callback = function(v) ctx.UpdateTheme("HUDTransparency", v / 100) end })

	local miscBlock = createEditorBlock("Fonts & Extras", "Left")
	miscBlock:CreateInput({ Name = "Bg Image ID", Default = THEME.BackgroundImage or "", Callback = function(t) ctx.UpdateTheme("BackgroundImage", t) end })
	miscBlock:CreateDropdown({ Name = "Primary Font", Options = FontsList, Default = THEME.TextFont, Callback = function(v) ctx.UpdateTheme("TextFont", v) end })
	miscBlock:CreateDropdown({ Name = "Subtext Font", Options = FontsList, Default = THEME.SubtextFont, Callback = function(v) ctx.UpdateTheme("SubtextFont", v) end })

	local layoutBlock = createEditorBlock("Layout & Styles", "Right")
	layoutBlock:CreateSlider({
		Name = "Sidebar Width",
		Min = ctx.MIN_SIDEBAR_WIDTH,
		Max = ctx.MAX_SIDEBAR_WIDTH,
		Step = 1,
		Default = math.clamp(ctx.CurrentSidebarWidth, ctx.MIN_SIDEBAR_WIDTH, ctx.MAX_SIDEBAR_WIDTH),
		Callback = function(width) ctx.UpdateSidebarWidth(width) end
	})
	layoutBlock:CreateKeybind({
		Name = "Open GUI Keybind",
		Default = ctx.OpenKeybind,
		Callback = function(key) Window:SetOpenKeybind(key) end
	})
	layoutBlock:CreateToggle({
		Name = "Radial Menu",
		Default = ctx.RadialEnabled,
		Callback = function(s) Window:SetRadialEnabled(s) end
	})
	layoutBlock:CreateKeybind({
		Name = "Radial Menu Keybind",
		Default = ctx.RadialKeybind,
		Callback = function(key) Window:SetRadialKeybind(key) end
	})
	layoutBlock:CreateToggle({
		Name = "Main GUI Outline",
		Default = THEME.MainOutlineEnabled,
		Callback = function(s) ctx.UpdateMainOutline(s) end
	})
	layoutBlock:CreateToggle({
		Name = "Double Outline",
		Default = THEME.DoubleOutline,
		Callback = function(s) ctx.UpdateDoubleOutlineMode(s) end
	})
	layoutBlock:CreateDropdown({
		Name = "Internal Outlines",
		Options = { "Off", "Only Blocks", "Only Elements", "All" },
		Default = THEME.InternalOutlines,
		Callback = function(opt) ctx.UpdateInternalOutlines(opt) end
	})
	layoutBlock:CreateToggle({
		Name = "Open/Close Animation",
		Default = THEME.OpenCloseAnimation,
		Callback = function(s) THEME.OpenCloseAnimation = s end
	})
	layoutBlock:CreateDropdown({
		Name = "Close Animation",
		Options = { "Fade Slide Down", "Fade Slide Up", "Zoom Fade", "Slide Right" },
		Default = (THEME.CloseAnimation == 2 and "Fade Slide Up") or (THEME.CloseAnimation == 3 and "Zoom Fade") or (THEME.CloseAnimation == 4 and "Slide Right") or "Fade Slide Down",
		Callback = function(opt)
			THEME.CloseAnimation = (opt == "Fade Slide Up" and 2) or (opt == "Zoom Fade" and 3) or (opt == "Slide Right" and 4) or 1
		end
	})
	layoutBlock:CreateToggle({
		Name = "Show Watermark",
		Default = ctx.InitFlags.Watermark,
		Callback = function(s) ctx.WatermarkHolder.Visible = s end
	})
	layoutBlock:CreateToggle({
		Name = "Show Keybinds HUD",
		Default = ctx.InitFlags.Keybinds,
		Callback = function(s) if Window.Keybinds then Window.Keybinds:SetVisible(s) end end
	})
	layoutBlock:CreateDropdown({
		Name = "Topbar Elements Pos",
		Options = { "Right", "Left" },
		Default = THEME.TopbarAlign or "Right",
		Callback = function(opt) ctx.UpdateTopbarAlign(opt) end
	})
	layoutBlock:CreateToggle({
		Name = "Show Search Bar",
		Default = ctx.InitFlags.SearchBar,
		Callback = function(s) ctx.SearchContainer.Visible = s end
	})
	layoutBlock:CreateToggle({
		Name = "Show Profile",
		Default = ctx.InitFlags.Profile,
		Callback = function(s) ctx.ProfileBlock.Visible = s end
	})
	layoutBlock:CreateSlider({
		Name = "Main Corner Radius",
		Min = 0, Max = 30, Step = 1,
		Default = ctx.MainRadius,
		Callback = function(v) ctx.UpdateCorners("Main", v); ctx.FullUpdateLayout() end
	})
	layoutBlock:CreateSlider({
		Name = "Elements Corner Radius",
		Min = 0, Max = 30, Step = 1,
		Default = ctx.ElementRadius,
		Callback = function(v) ctx.UpdateCorners("Element", v) end
	})
	layoutBlock:CreateSlider({
		Name = "HUD Corner Radius",
		Min = 0, Max = 30, Step = 1,
		Default = ctx.HUDRadius,
		Callback = function(v) ctx.UpdateCorners("HUD", v) end
	})
	layoutBlock:CreateDropdown({
		Name = "Sidebar Position",
		Options = { "Left", "Right", "Top", "Bottom" },
		Default = ctx.SIDEBAR_STATE.Position or "Left",
		Callback = function(opt) ctx.SIDEBAR_STATE.Position = opt; ctx.FullUpdateLayout() end
	})
	layoutBlock:CreateToggle({
		Name = "Detached Sidebar",
		Default = ctx.SIDEBAR_STATE.Detached or false,
		Callback = function(s) ctx.SIDEBAR_STATE.Detached = s; ctx.FullUpdateLayout() end
	})
	layoutBlock:CreateDropdown({
		Name = "Toggle Checkbox Pos",
		Options = { "Right", "Left" },
		Default = THEME.TogglePosition or "Right",
		Callback = function(opt) ctx.UpdateTogglePosition(opt) end
	})

	local configBlock = settingsTab:CreateBlock({ Name = "Configuration", Side = "Right" })
	safeMakeFolder(Window.ConfigFolder)

	local function getConfigs()
		local list = {}
		safeMakeFolder(Window.ConfigFolder)
		for _, file in pairs(safeListFiles(Window.ConfigFolder)) do
			local clean = tostring(file):gsub("[%z\r\n%s]+$", "")
			if clean:lower():match("%.json$") then
				local name = clean:match("([^/\\]+)%.[jJ][sS][oO][nN]$")
				if name and name ~= "" then table.insert(list, name) end
			end
		end
		return list
	end

	local autoLoadPath = Window.ConfigFolder .. "/autoload.txt"
	local currentAutoLoad = safeReadFile(autoLoadPath)
	currentAutoLoad = currentAutoLoad and currentAutoLoad:match("^%s*(.-)%s*$") or ""

	local configNameInput = configBlock:CreateInput({ Name = "Config Name" })
	local configDropdown = configBlock:CreateDropdown({
		Name = "Select Config",
		Options = getConfigs(),
		Default = (currentAutoLoad ~= "" and currentAutoLoad or nil)
	})

	local function applyConfigTable(res)
		for id, val in pairs(res) do
			if id ~= "_layoutState" and Window._configElements[id] then
				pcall(function() Window._configElements[id].API:Load(val) end)
			end
		end
		if type(res._layoutState) == "table" then
			ctx.ApplyLayoutState(res._layoutState)
		end
	end

	configBlock:CreateButton({
		Name = "Load Config",
		Callback = function()
			local cfgName = configDropdown:Save().Selected
			if not cfgName or cfgName == "" then
				Window:Notify({ Title = "Config Error", Description = "No config selected.", Duration = 3 })
				return
			end
			local raw = safeReadFile(Window.ConfigFolder .. "/" .. cfgName .. ".json")
			if not raw or raw == "" then
				Window:Notify({ Title = "Config Error", Description = "File is empty or cannot be read.", Duration = 3 })
				return
			end
			local ok, res = pcall(function() return HttpService:JSONDecode(raw) end)
			if ok and type(res) == "table" then
				applyConfigTable(res)
				Window:Notify({ Title = "Config System", Description = "Loaded config: " .. cfgName, Duration = 3, Icon = SETTINGS_ICON_ID })
			else
				Window:Notify({ Title = "Config Error", Description = "Failed to parse JSON file.", Duration = 3 })
			end
		end
	})

	configBlock:CreateButton({
		Name = "Save Config",
		Callback = function()
			local cfgName = configNameInput:Save().Text
			if not cfgName or cfgName == "" then cfgName = configDropdown:Save().Selected end
			if not cfgName or cfgName == "" then
				Window:Notify({ Title = "Config Error", Description = "Enter a config name first.", Duration = 3 })
				return
			end
			safeMakeFolder(Window.ConfigFolder)
			local data = {}
			for id, el in pairs(Window._configElements) do
				local s, sd = pcall(function() return el.API:Save() end)
				if s and sd ~= nil then data[id] = sd end
			end
			data._layoutState = ctx.CaptureLayoutState()

			local sEnc, json = pcall(function() return HttpService:JSONEncode(data) end)
			if not sEnc then
				Window:Notify({ Title = "Config Error", Description = "JSON serialization failed.", Duration = 3 })
				return
			end
			local sWrite, err = safeWriteFile(Window.ConfigFolder .. "/" .. cfgName .. ".json", json)
			if sWrite then
				configDropdown:SetOptions(getConfigs())
				configDropdown:Set(cfgName)
				Window:Notify({ Title = "Config System", Description = "Saved config: " .. cfgName, Duration = 3, Icon = SETTINGS_ICON_ID })
			else
				Window:Notify({ Title = "Config Error", Description = "Executor blocked writing file: " .. tostring(err), Duration = 4 })
			end
		end
	})

	configBlock:CreateButton({
		Name = "Refresh List",
		Callback = function()
			configDropdown:SetOptions(getConfigs())
			Window:Notify({ Title = "Config System", Description = "Config list refreshed.", Duration = 2 })
		end
	})

	configBlock:CreateButton({
		Name = "Delete Config",
		Callback = function()
			local cfgName = configDropdown:Save().Selected
			if cfgName and cfgName ~= "" then
				safeDelFile(Window.ConfigFolder .. "/" .. cfgName .. ".json")
				configDropdown:SetOptions(getConfigs())
				configDropdown:Set(nil)
				Window:Notify({ Title = "Config System", Description = "Deleted config: " .. cfgName, Duration = 3, Icon = SETTINGS_ICON_ID })
			end
		end
	})

	local initCAuto = true
	configBlock:CreateToggle({
		Name = "Auto-Load Selected Config",
		Default = (currentAutoLoad ~= ""),
		Callback = function(state)
			if initCAuto then return end
			if state then
				local cfgName = configDropdown:Save().Selected
				if cfgName and cfgName ~= "" then safeWriteFile(autoLoadPath, cfgName)
				else Window:Notify({ Title = "Error", Description = "Please select a config first to auto-load.", Duration = 3 }) end
			else
				safeDelFile(autoLoadPath)
			end
		end
	})
	initCAuto = false

	task.spawn(function()
		task.wait(1.2)
		local tAuto = safeReadFile(themeAutoLoadPath)
		if tAuto and tAuto ~= "" then
			tAuto = tAuto:match("^%s*(.-)%s*$")
			local rawT = safeReadFile(Window.ThemeFolder .. "/" .. tAuto .. ".json")
			if rawT and rawT ~= "" then
				local ok, tRes = pcall(function() return HttpService:JSONDecode(rawT) end)
				if ok and type(tRes) == "table" then
					for id, val in pairs(tRes) do
						if id == "SidebarWidth" then ctx.UpdateSidebarWidth(val)
						elseif Window._themeElements[id] then Window._themeElements[id].API:Load(val) end
					end
					themeDropdown:Set(tAuto)
					Window:Notify({ Title = "Theme System", Description = "Auto-loaded theme: " .. tAuto, Duration = 3, Icon = SETTINGS_ICON_ID })
				end
			end
		end

		task.wait(0.35)
		local cAuto = safeReadFile(autoLoadPath)
		if cAuto and cAuto ~= "" then
			cAuto = cAuto:match("^%s*(.-)%s*$")
			local rawC = safeReadFile(Window.ConfigFolder .. "/" .. cAuto .. ".json")
			if rawC and rawC ~= "" then
				local ok, res = pcall(function() return HttpService:JSONDecode(rawC) end)
				if ok and type(res) == "table" then
					applyConfigTable(res)
					configDropdown:Set(cAuto)
					Window:Notify({ Title = "Config System", Description = "Auto-loaded config: " .. cAuto, Duration = 3, Icon = SETTINGS_ICON_ID })
				end
			end
		end
	end)
end

function Library.CreateWindow(arg1, arg2)
	local config = (arg1 == Library and arg2) or (type(arg1) == "table" and arg1) or {}
	local title = config.Title or "iu"
	local searchPlaceholder = config.SearchPlaceholder or "Search components..."
	local logoIconId = (config.Logo or config.LogoIcon) and parseAsset(config.Logo or config.LogoIcon) or nil
	local description = config.Description
	local isInitiallyCollapsed = (config.Collapsed == true) or (config.SidebarCollapsed == true)
	local notifPosition = config.NotificationPosition or "BottomRight"

	local THEME = copyThemeDefaults()
	local customTheme = type(config.Theme) == "table" and config.Theme or {}
	local function getSetting(key, fallback)
		if customTheme[key] ~= nil then return customTheme[key] end
		if config[key] ~= nil then return config[key] end
		return fallback
	end
	for k in pairs(THEME) do
		local v = getSetting(k)
		if v ~= nil then THEME[k] = v end
	end
	if customTheme.ElementHover == nil and config.ElementHover == nil then
		local c = THEME.Element
		local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
		THEME.ElementHover = (lum > 0.65) and c:Lerp(Color3.new(0, 0, 0), 0.08) or c:Lerp(Color3.new(1, 1, 1), 0.05)
	end
	if customTheme.CardHover == nil and config.CardHover == nil then
		local c = THEME.Card
		local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
		THEME.CardHover = (lum > 0.65) and c:Lerp(Color3.new(0, 0, 0), 0.08) or c:Lerp(Color3.new(1, 1, 1), 0.05)
	end
	THEME.HUDTransparency = math.clamp(tonumber(THEME.HUDTransparency) or 0, 0, 1)

	local openCloseAnim = THEME.OpenCloseAnimation ~= false
	local rawAnimFlag = getSetting("OpenCloseAnimation", nil)
	if rawAnimFlag == nil then rawAnimFlag = getSetting("Animations", nil) end
	if rawAnimFlag == nil then rawAnimFlag = getSetting("CloseAnimationEnabled", nil) end
	if rawAnimFlag ~= nil then openCloseAnim = (rawAnimFlag == true) end

	local disableAnimFlag = getSetting("DisableAnimations", nil)
	if disableAnimFlag == nil then disableAnimFlag = getSetting("DisableCloseAnimation", nil) end
	if disableAnimFlag == nil then disableAnimFlag = getSetting("DisableOpenCloseAnim", nil) end
	if disableAnimFlag == nil then disableAnimFlag = getSetting("NoCloseAnimation", nil) end
	if disableAnimFlag ~= nil then openCloseAnim = not (disableAnimFlag == true) end

	if THEME.CloseAnimation == false or THEME.CloseAnimation == 0 or THEME.CloseAnimation == "None" or THEME.CloseAnimation == "Instant" then
		openCloseAnim = false
		THEME.CloseAnimation = 1
	elseif type(THEME.CloseAnimation) == "string" then
		local animMap = { ["Fade Slide Down"] = 1, ["Fade Slide Up"] = 2, ["Zoom Fade"] = 3, ["Slide Right"] = 4 }
		THEME.CloseAnimation = animMap[THEME.CloseAnimation] or 1
	end
	THEME.OpenCloseAnimation = openCloseAnim

	local keybindsEnabled = getSetting("ShowKeybindsHUD", nil)
	if keybindsEnabled == nil then
		if config.Keybinds ~= nil then keybindsEnabled = config.Keybinds
		elseif config.KeybindsMenu ~= nil then keybindsEnabled = config.KeybindsMenu
		elseif config.KeybindsHUD ~= nil then keybindsEnabled = config.KeybindsHUD
		else keybindsEnabled = true end
	end

	local radialEnabled = config.RadialMenu
	if radialEnabled == nil then radialEnabled = config.RadialEnabled end
	if radialEnabled == nil then radialEnabled = getSetting("RadialMenu", nil) end
	if radialEnabled == nil then radialEnabled = getSetting("RadialEnabled", nil) end
	if radialEnabled == nil then radialEnabled = true end

	local initRadialKey = config.RadialKeybind
	if initRadialKey == nil then initRadialKey = getSetting("RadialKeybind", nil) end

	local initFlags = {
		Watermark = getSetting("ShowWatermark", config.Watermark ~= false),
		SearchBar = getSetting("ShowSearchBar", true),
		Profile = getSetting("ShowProfile", true),
		Keybinds = keybindsEnabled
	}

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ModernDashboardGui"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local okCore = pcall(function() screenGui.Parent = game:GetService("CoreGui") end)
	if not okCore then screenGui.Parent = LP:WaitForChild("PlayerGui") end

	local Window = {
		Tabs = {},
		CurrentTab = nil,
		_connections = {},
		_detachedBlocks = {},
		_openPopups = {},
		ActivePopupClose = nil,
		IsEditMode = false,
		_searchRegistry = {},
		_configElements = {},
		_keybindElements = {},
		_themeElements = {},
		_themeControls = {},
		ConfigFolder = config.ConfigFolder or "AxiomConfigs",
		ThemeFolder = "AxiomUIThemes"
	}

	local mainCornerNum = tonumber(getSetting("CornerRadius", 20)) or 20
	local elCornerNum = tonumber(getSetting("ElementsCornerRadius", mainCornerNum)) or mainCornerNum
	local hudCornerNum = tonumber(getSetting("HUDCornerRadius", 10)) or 10

	local MIN_SIDEBAR_WIDTH = isMobile and 48 or 58
	local MAX_SIDEBAR_WIDTH = isMobile and 150 or 210

	local ctx = {
		Library = Library,
		Window = Window,
		THEME = THEME,
		screenGui = screenGui,
		MainRadius = mainCornerNum,
		ElementRadius = elCornerNum,
		HUDRadius = hudCornerNum,
		OpenKeybind = resolveKeycode(getSetting("OpenKeybind")) or Enum.KeyCode.RightShift,
		RadialKeybind = resolveKeycode(initRadialKey) or Enum.KeyCode.V,
		RadialEnabled = (radialEnabled == true),
		IsUIOpen = true,
		IsZooming = false,
		IsDraggingWindow = false,
		InitFlags = initFlags,
		MIN_SIDEBAR_WIDTH = MIN_SIDEBAR_WIDTH,
		MAX_SIDEBAR_WIDTH = MAX_SIDEBAR_WIDTH,
		CurrentSidebarWidth = math.round(getSetting("SidebarWidth", isInitiallyCollapsed and MIN_SIDEBAR_WIDTH or MAX_SIDEBAR_WIDTH)),
		SIDEBAR_STATE = {
			Position = customTheme.SidebarPosition or config.SidebarPosition or "Left",
			Detached = getSetting("DetachedSidebar", false)
		}
	}

	function ctx.TrackConnection(conn)
		table.insert(Window._connections, conn)
		return conn
	end

	createThemeSystem(ctx)
	createPopupController(ctx)
	createInputController(ctx)
	createNotificationSystem(ctx, notifPosition)

	local mobileBindOrder = 0
	function ctx.CreateMobileBindButton(text, callback)
		local btn = Instance.new("TextButton")
		btn.Name = "MobileBindButton"
		btn.Size = UDim2.new(0, 48, 0, 48)
		btn.AnchorPoint = Vector2.new(0.5, 0.5)
		mobileBindOrder = mobileBindOrder + 1
		btn.Position = UDim2.new(1, -78, 1, -180 - ((mobileBindOrder - 1) * 54))
		btn.AutoButtonColor = false
		btn.Text = text or "None"
		btn.TextSize = 13
		btn.TextWrapped = true
		btn.Active = true
		btn.ZIndex = 100001
		btn.Parent = screenGui
		ctx.ApplyTheme(btn, "Element", "BackgroundColor3")
		ctx.ApplyTheme(btn, "ElementTrans", "BackgroundTransparency")
		ctx.ApplyTheme(btn, "Text", "TextColor3")
		ctx.ApplyTheme(btn, "TextFont", "Font")
		ctx.TrackClickGuard(btn)
		local c = Instance.new("UICorner")
		c.Parent = btn
		ctx.RegisterCorner(c, "Element")
		ctx.AttachStroke(btn, "Element", "Element")

		local moved = false
		ctx.TrackConnection(btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				moved = false
				local dragStart, startPos = input.Position, btn.Position
				ctx.StartDrag(input.UserInputType, function(moveInput)
					local delta = moveInput.Position - dragStart
					if delta.Magnitude > 8 then moved = true end
					btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
				end)
			end
		end))
		ctx.TrackConnection(btn.MouseButton1Click:Connect(function()
			if not moved then callback() end
		end))
		return btn
	end

	function ctx.CreateMobileToggle(parent, callback)
		local box = Instance.new("TextButton")
		box.Size = UDim2.new(0, 18, 0, 18)
		box.BackgroundTransparency = 1
		box.Text = ""
		box.ZIndex = 5
		box.Parent = parent
		ctx.TrackClickGuard(box)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = box
		ctx.ApplyTheme(stroke, "Outlines", "Color")

		local fill = Instance.new("Frame")
		fill.AnchorPoint = Vector2.new(0.5, 0.5)
		fill.Position = UDim2.fromScale(0.5, 0.5)
		fill.BorderSizePixel = 0
		fill.Size = UDim2.new(0, 0, 0, 0)
		fill.Visible = false
		fill.Parent = box
		ctx.ApplyTheme(fill, "Accent", "BackgroundColor3")

		local c1 = Instance.new("UICorner")
		c1.Parent = box
		ctx.RegisterCorner(c1, "Element")
		local c2 = Instance.new("UICorner")
		c2.Parent = fill
		ctx.RegisterCorner(c2, "Element")

		local enabled, mobileBtn = false, nil
		local function setEnabled(val)
			enabled = val
			ctx.TweenTheme(stroke, enabled and "Accent" or "Outlines", "Color", T_FAST)
			if enabled then fill.Visible = true end
			local t = ctx.PlayTween(fill, T_FAST, { Size = enabled and UDim2.new(1, -6, 1, -6) or UDim2.new(0, 0, 0, 0) })
			if not enabled then
				t.Completed:Once(function()
					if not enabled and fill.Parent then fill.Visible = false end
				end)
			end
			callback(enabled, function()
				if mobileBtn then mobileBtn:Destroy(); mobileBtn = nil end
			end, function(b) mobileBtn = b end)
		end
		ctx.TrackConnection(box.MouseButton1Click:Connect(function() setEnabled(not enabled) end))
		return box, setEnabled, function() return mobileBtn end
	end

	local uiScaleValue = isMobile and 0.65 or 1
	local finalW, finalH
	do
		local targetSize = config.WindowSize or Vector2.new(950, 600)
		local reqW = typeof(targetSize) == "Vector2" and targetSize.X or targetSize[1] or 950
		local reqH = typeof(targetSize) == "Vector2" and targetSize.Y or targetSize[2] or 600
		local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
		local maxAvailW = (viewport.X / uiScaleValue) - 40
		local maxAvailH = (viewport.Y / uiScaleValue) - 40
		local minUIW, minUIH = isMobile and 350 or 500, isMobile and 250 or 350
		finalW = safeClamp(reqW, minUIW, math.max(minUIW, maxAvailW))
		finalH = safeClamp(reqH, minUIH, math.max(minUIH, maxAvailH))
	end

	local wrapper = Instance.new("Frame")
	wrapper.Name = "Wrapper"
	wrapper.AnchorPoint = Vector2.new(0.5, 0.5)
	wrapper.Size = UDim2.new(0, finalW, 0, finalH)
	wrapper.Position = UDim2.fromScale(0.5, 0.5)
	wrapper.BackgroundTransparency = 1
	wrapper.Active = true
	wrapper.ZIndex = 5
	wrapper.Parent = screenGui
	ctx.wrapper = wrapper

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = uiScaleValue
	uiScale.Parent = wrapper

	local contentWrapper = Instance.new("Frame")
	contentWrapper.Name = "ContentWrapper"
	contentWrapper.AnchorPoint = Vector2.new(0.5, 0.5)
	contentWrapper.Position = UDim2.fromScale(0.5, 0.5)
	contentWrapper.Size = UDim2.fromScale(1, 1)
	contentWrapper.BackgroundTransparency = 1
	contentWrapper.ZIndex = 2
	contentWrapper.Parent = wrapper

	local animScale = Instance.new("UIScale")
	animScale.Scale = 1
	animScale.Parent = contentWrapper

	local dragShield = Instance.new("TextButton")
	dragShield.Name = "DragHoverShield"
	dragShield.Size = UDim2.fromScale(1, 1)
	dragShield.BackgroundTransparency = 1
	dragShield.Text = ""
	dragShield.AutoButtonColor = false
	dragShield.Visible = false
	dragShield.ZIndex = 500
	dragShield.Parent = contentWrapper

	local main = Instance.new("Frame")
	main.Name = "MainFrame"
	main.Size = UDim2.fromScale(1, 1)
	main.BorderSizePixel = 0
	main.ZIndex = 2
	main.BackgroundTransparency = 1
	main.Parent = contentWrapper
	ctx.main = main

	local mainCorner = Instance.new("UICorner")
	mainCorner.Parent = main
	ctx.RegisterCorner(mainCorner, "Main")

	local mainOutlineStroke = Instance.new("UIStroke")
	mainOutlineStroke.Name = "MainOutlineStroke"
	mainOutlineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	mainOutlineStroke.Enabled = THEME.MainOutlineEnabled
	mainOutlineStroke.Thickness = 1
	mainOutlineStroke.Parent = main
	ctx.ApplyTheme(mainOutlineStroke, "Outlines", "Color")

	local mainDoubleHolder = Instance.new("Frame")
	mainDoubleHolder.Size = UDim2.fromScale(1, 1)
	mainDoubleHolder.BackgroundTransparency = 1
	mainDoubleHolder.ZIndex = 2
	mainDoubleHolder.Parent = contentWrapper
	ctx.AttachDoubleOutline(main, mainOutlineStroke, "Main", nil, mainDoubleHolder)

	local bgImage = Instance.new("ImageLabel")
	bgImage.Size = UDim2.fromScale(1, 1)
	bgImage.ZIndex = 0
	bgImage.BackgroundTransparency = 1
	bgImage.ScaleType = Enum.ScaleType.Crop
	bgImage.Parent = main
	ctx.ApplyTheme(bgImage, "BgImageTrans", "ImageTransparency")
	ctx.ApplyTheme(bgImage, "BackgroundImage", "Image")
	local bgImgCorner = Instance.new("UICorner")
	bgImgCorner.Parent = bgImage
	ctx.RegisterCorner(bgImgCorner, "Main")

	local bgOverlayClip = Instance.new("Frame")
	bgOverlayClip.Name = "BgOverlayClip"
	bgOverlayClip.Size = UDim2.fromScale(1, 1)
	bgOverlayClip.BackgroundTransparency = 1
	bgOverlayClip.ClipsDescendants = true
	bgOverlayClip.ZIndex = 1
	bgOverlayClip.Parent = main

	local bgColorOverlay = Instance.new("Frame")
	bgColorOverlay.Size = UDim2.fromScale(1, 1)
	bgColorOverlay.ZIndex = 1
	bgColorOverlay.BorderSizePixel = 0
	bgColorOverlay.Parent = bgOverlayClip
	ctx.ApplyTheme(bgColorOverlay, "Background", "BackgroundColor3")
	ctx.ApplyTheme(bgColorOverlay, "BackgroundTrans", "BackgroundTransparency")
	local bgOverlayCorner = Instance.new("UICorner")
	bgOverlayCorner.Parent = bgColorOverlay
	ctx.RegisterCorner(bgOverlayCorner, "Main")

	local dragArea = Instance.new("Frame")
	dragArea.Size = UDim2.new(1, 0, 0, 60)
	dragArea.BackgroundTransparency = 1
	dragArea.Active = true
	dragArea.ZIndex = 1
	dragArea.Parent = wrapper
	ctx.DragArea = dragArea
	ctx.TrackClickGuard(dragArea)

	local targetPos = wrapper.Position
	local draggingWindow = false
	local dragConn = nil
	local curPosX = wrapper.Position.X.Offset
	local curPosY = wrapper.Position.Y.Offset
	local lastSetX = curPosX
	local lastSetY = curPosY

	local function startDragLoop()
		if dragConn then return end
		curPosX = wrapper.Position.X.Offset
		curPosY = wrapper.Position.Y.Offset
		lastSetX = curPosX
		lastSetY = curPosY
		dragConn = RS.RenderStepped:Connect(function(dt)
			if not wrapper.Parent then
				if dragConn then dragConn:Disconnect(); dragConn = nil end
				return
			end
			local tX = targetPos.X.Offset
			local tY = targetPos.Y.Offset
			local diffX = tX - curPosX
			local diffY = tY - curPosY
			if math.abs(diffX) > 0.45 or math.abs(diffY) > 0.45 then
				local alpha = 1 - math.exp(-32 * dt)
				curPosX = curPosX + diffX * alpha
				curPosY = curPosY + diffY * alpha
				local rx = math.round(curPosX)
				local ry = math.round(curPosY)
				if rx ~= lastSetX or ry ~= lastSetY then
					lastSetX = rx
					lastSetY = ry
					wrapper.Position = UDim2.new(targetPos.X.Scale, rx, targetPos.Y.Scale, ry)
					if #Window._openPopups > 0 then
						ctx.SyncOpenPopups()
					end
				end
			else
				curPosX = tX
				curPosY = tY
				if lastSetX ~= tX or lastSetY ~= tY then
					lastSetX = tX
					lastSetY = tY
					wrapper.Position = targetPos
					if #Window._openPopups > 0 then
						ctx.SyncOpenPopups()
					end
				end
				if not draggingWindow then
					dragConn:Disconnect()
					dragConn = nil
				end
			end
		end)
		ctx.TrackConnection(dragConn)
	end

	ctx.TrackConnection(dragArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingWindow = true
			ctx.IsDraggingWindow = true
			dragShield.Visible = true
			local dragStart, startPos = input.Position, targetPos
			startDragLoop()
			ctx.StartDrag(input.UserInputType, function(moveInput)
				local delta = moveInput.Position - dragStart
				targetPos = UDim2.new(startPos.X.Scale, math.round(startPos.X.Offset + delta.X), startPos.Y.Scale, math.round(startPos.Y.Offset + delta.Y))
				startDragLoop()
			end, function()
				draggingWindow = false
				ctx.IsDraggingWindow = false
				dragShield.Visible = false
				if ctx.PositionEditorNearGUI then ctx.PositionEditorNearGUI() end
			end)
		end
	end))

	local resizeHitbox = Instance.new("TextButton")
	resizeHitbox.Size = UDim2.new(0, isMobile and 64 or 50, 0, isMobile and 64 or 50)
	resizeHitbox.Position = UDim2.new(1, 10, 1, 10)
	resizeHitbox.AnchorPoint = Vector2.new(1, 1)
	resizeHitbox.BackgroundTransparency = 1
	resizeHitbox.Text = ""
	resizeHitbox.Active = true
	resizeHitbox.ZIndex = 20
	resizeHitbox.Parent = wrapper
	ctx.ResizeHitbox = resizeHitbox
	ctx.TrackClickGuard(resizeHitbox)

	local updateResizeCorner
	do
		local GAP, STROKE_THICK = 5, 4
		local CAP_OFF = 4
		local CAP_SIZE = STROKE_THICK + 0.6

		local arcMaster = Instance.new("Frame")
		arcMaster.BackgroundTransparency = 1
		arcMaster.ZIndex = 3
		arcMaster.Parent = contentWrapper

		local arcClipped = Instance.new("Frame")
		arcClipped.Size = UDim2.new(1, -CAP_OFF, 1, -CAP_OFF)
		arcClipped.Position = UDim2.new(0, CAP_OFF, 0, CAP_OFF)
		arcClipped.BackgroundTransparency = 1
		arcClipped.ClipsDescendants = true
		arcClipped.Parent = arcMaster

		local arcOuter = Instance.new("Frame")
		arcOuter.Position = UDim2.new(0, -CAP_OFF, 0, -CAP_OFF)
		arcOuter.AnchorPoint = Vector2.new(0.5, 0.5)
		arcOuter.BackgroundTransparency = 1
		arcOuter.Parent = arcClipped

		local aC = Instance.new("UICorner")
		aC.Parent = arcOuter

		local arcOuterStroke = Instance.new("UIStroke")
		arcOuterStroke.Thickness = STROKE_THICK
		arcOuterStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		arcOuterStroke.Parent = arcOuter
		ctx.ApplyTheme(arcOuterStroke, "TextMuted", "Color")

		local topCap = Instance.new("Frame")
		topCap.Size = UDim2.new(0, CAP_SIZE, 0, CAP_SIZE)
		topCap.AnchorPoint = Vector2.new(0.5, 0.5)
		topCap.BorderSizePixel = 0
		topCap.Parent = arcMaster
		ctx.ApplyTheme(topCap, "TextMuted", "BackgroundColor3")
		local tcC = Instance.new("UICorner")
		tcC.CornerRadius = UDim.new(1, 0)
		tcC.Parent = topCap

		local leftCap = topCap:Clone()
		leftCap.Parent = arcMaster
		ctx.ApplyTheme(leftCap, "TextMuted", "BackgroundColor3")

		updateResizeCorner = function(r)
			r = math.max(0, tonumber(r) or 0)
			local effR = math.max(18, r)
			local R_CENTER = effR + GAP
			local FRAME_R = R_CENTER - (STROKE_THICK / 2)
			local OUTER_R = R_CENTER + (STROKE_THICK / 2)
			local cornerR = (r == 0) and 0 or (r + GAP - (STROKE_THICK / 2))
			local straightLen = FRAME_R - cornerR
			local capPosX
			if r == 0 or CAP_OFF <= straightLen then
				capPosX = R_CENTER
			else
				local dy = CAP_OFF - straightLen
				local arcCenterR = cornerR + (STROKE_THICK / 2)
				capPosX = straightLen + math.sqrt(math.max(0, arcCenterR * arcCenterR - dy * dy))
			end

			arcMaster.Size = UDim2.new(0, OUTER_R, 0, OUTER_R)
			arcMaster.Position = UDim2.new(1, -effR, 1, -effR)
			arcOuter.Size = UDim2.new(0, FRAME_R * 2, 0, FRAME_R * 2)
			aC.CornerRadius = UDim.new(0, cornerR)
			topCap.Position = UDim2.new(0, capPosX, 0, CAP_OFF)
			leftCap.Position = UDim2.new(0, CAP_OFF, 0, capPosX)
		end

		updateResizeCorner(mainCornerNum)
		ctx.OnMainRadiusChanged = updateResizeCorner
	end

	ctx.TrackConnection(resizeHitbox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local startPos = input.Position
			local startSize = wrapper.AbsoluteSize / uiScaleValue
			ctx.StartDrag(input.UserInputType, function(moveInput)
				local delta = (moveInput.Position - startPos) / uiScaleValue
				local sw, sh = screenGui.AbsoluteSize.X, screenGui.AbsoluteSize.Y
				local minW, minH = isMobile and 350 or 500, isMobile and 250 or 350
				local maxW = math.max(minW, (sw / uiScaleValue) - 40)
				local maxH = math.max(minH, (sh / uiScaleValue) - 40)
				wrapper.Size = UDim2.new(0, math.round(safeClamp(startSize.X + (delta.X * 2), minW, maxW)), 0, math.round(safeClamp(startSize.Y + (delta.Y * 2), minH, maxH)))
				if #Window._openPopups > 0 then ctx.SyncOpenPopups() end
				if ctx.PositionEditorNearGUI then ctx.PositionEditorNearGUI() end
			end)
		end
	end))

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, ctx.CurrentSidebarWidth, 1, 0)
	sidebar.BackgroundTransparency = 1
	sidebar.ZIndex = 3
	sidebar.Parent = main
	local sidebarCorner = Instance.new("UICorner")
	sidebarCorner.Parent = sidebar

	local sidebarOutlineStroke = Instance.new("UIStroke")
	sidebarOutlineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	sidebarOutlineStroke.Enabled = false
	sidebarOutlineStroke.Thickness = 1
	sidebarOutlineStroke.Parent = sidebar
	ctx.ApplyTheme(sidebarOutlineStroke, "Outlines", "Color")
	ctx.AttachDoubleOutline(sidebar, sidebarOutlineStroke, "Main")

	local sidebarVisuals = Instance.new("Frame")
	sidebarVisuals.Name = "SidebarVisuals"
	sidebarVisuals.Size = UDim2.fromScale(1, 1)
	sidebarVisuals.Position = UDim2.fromScale(0, 0)
	sidebarVisuals.BorderSizePixel = 0
	sidebarVisuals.ZIndex = 1
	sidebarVisuals.ClipsDescendants = true
	sidebarVisuals.BackgroundTransparency = 1
	sidebarVisuals.Parent = sidebar
	local svCorner = Instance.new("UICorner")
	svCorner.Parent = sidebarVisuals

	local sidebarBgImage = Instance.new("ImageLabel")
	sidebarBgImage.Size = UDim2.fromScale(1, 1)
	sidebarBgImage.ZIndex = 0
	sidebarBgImage.BackgroundTransparency = 1
	sidebarBgImage.ScaleType = Enum.ScaleType.Crop
	sidebarBgImage.Visible = false
	sidebarBgImage.Parent = sidebarVisuals
	ctx.ApplyTheme(sidebarBgImage, "BgImageTrans", "ImageTransparency")
	ctx.ApplyTheme(sidebarBgImage, "BackgroundImage", "Image")
	local sbImgCorner = Instance.new("UICorner")
	sbImgCorner.Parent = sidebarBgImage
	ctx.RegisterCorner(sbImgCorner, "Main")

	local sidebarBase = Instance.new("Frame")
	sidebarBase.Size = UDim2.fromScale(1, 1)
	sidebarBase.ZIndex = 1
	sidebarBase.BorderSizePixel = 0
	sidebarBase.Parent = sidebarVisuals
	ctx.ApplyTheme(sidebarBase, "Sidebar", "BackgroundColor3")
	ctx.ApplyTheme(sidebarBase, "BackgroundTrans", "BackgroundTransparency")
	local sbCorner = Instance.new("UICorner")
	sbCorner.Parent = sidebarBase
	ctx.RegisterCorner(sbCorner, "Main")

	local logoContainer = Instance.new("Frame")
	logoContainer.Size = UDim2.new(1, 0, 0, 60)
	logoContainer.Position = UDim2.new(0, 0, 0, -2)
	logoContainer.BackgroundTransparency = 1
	logoContainer.ClipsDescendants = true
	logoContainer.ZIndex = 2
	logoContainer.Parent = sidebar

	local logoLayout = Instance.new("UIListLayout")
	logoLayout.FillDirection = Enum.FillDirection.Horizontal
	logoLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	logoLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	logoLayout.SortOrder = Enum.SortOrder.LayoutOrder
	logoLayout.Padding = UDim.new(0, 10)
	logoLayout.Parent = logoContainer

	local logoPadding = Instance.new("UIPadding")
	logoPadding.Parent = logoContainer

	local logoImage, logoLabel
	if logoIconId and logoIconId ~= "" then
		logoImage = Instance.new("ImageLabel")
		logoImage.Size = UDim2.new(0, 32, 0, 32)
		logoImage.BackgroundTransparency = 1
		logoImage.Image = logoIconId
		logoImage.LayoutOrder = 1
		logoImage.Parent = logoContainer
	end

	logoLabel = Instance.new("TextLabel")
	logoLabel.AutomaticSize = Enum.AutomaticSize.X
	logoLabel.Size = UDim2.new(0, 0, 1, 0)
	logoLabel.BackgroundTransparency = 1
	logoLabel.TextSize = 30
	logoLabel.Text = title
	logoLabel.TextTruncate = Enum.TextTruncate.AtEnd
	logoLabel.LayoutOrder = 2
	logoLabel.Parent = logoContainer
	ctx.ApplyTheme(logoLabel, "Text", "TextColor3")
	ctx.ApplyTheme(logoLabel, "TextFont", "Font")

	local sidebarDivider = Instance.new("Frame")
	sidebarDivider.Size = UDim2.new(1, 0, 0, 1)
	sidebarDivider.Position = UDim2.new(0, 0, 0, 60)
	sidebarDivider.BorderSizePixel = 0
	sidebarDivider.ZIndex = 3
	sidebarDivider.Parent = sidebar
	ctx.ApplyTheme(sidebarDivider, "Outlines", "BackgroundColor3")

	local tabList = Instance.new("ScrollingFrame")
	tabList.Size = UDim2.new(1, -20, 1, (description and type(description) == "string") and -140 or -90)
	tabList.Position = UDim2.new(0, 10, 0, 75)
	tabList.BackgroundTransparency = 1
	tabList.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabList.ScrollBarThickness = 2
	tabList.ZIndex = 2
	tabList.Parent = sidebar
	ctx.ApplyTheme(tabList, "Outlines", "ScrollBarImageColor3")

	local tabListLayout = Instance.new("UIListLayout")
	tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	tabListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	tabListLayout.Padding = UDim.new(0, 2)
	tabListLayout.Parent = tabList

	local tabListPadding = Instance.new("UIPadding")
	tabListPadding.PaddingTop, tabListPadding.PaddingBottom = UDim.new(0, 2), UDim.new(0, 2)
	tabListPadding.PaddingLeft, tabListPadding.PaddingRight = UDim.new(0, 2), UDim.new(0, 2)
	tabListPadding.Parent = tabList

	local settingsContainer = Instance.new("Frame")
	settingsContainer.Size = UDim2.new(0, 70, 1, 0)
	settingsContainer.Position = UDim2.new(1, -70, 0, 0)
	settingsContainer.BackgroundTransparency = 1
	settingsContainer.Visible = false
	settingsContainer.ZIndex = 2
	settingsContainer.Parent = sidebar

	local settingsLayout = Instance.new("UIListLayout")
	settingsLayout.FillDirection = Enum.FillDirection.Horizontal
	settingsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	settingsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	settingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	settingsLayout.Padding = UDim.new(0, 4)
	settingsLayout.Parent = settingsContainer

	local dividerContainer = Instance.new("Frame")
	dividerContainer.Size = UDim2.new(1, 0, 0, 14)
	dividerContainer.BackgroundTransparency = 1
	dividerContainer.LayoutOrder = 9998
	dividerContainer.Parent = tabList

	local divider = Instance.new("Frame")
	divider.Size = UDim2.new(0.8, 0, 0, 1)
	divider.Position = UDim2.fromScale(0.5, 0.5)
	divider.AnchorPoint = Vector2.new(0.5, 0.5)
	divider.BorderSizePixel = 0
	divider.Parent = dividerContainer
	ctx.ApplyTheme(divider, "Outlines", "BackgroundColor3")

	local descLabel = nil
	if description and type(description) == "string" then
		descLabel = Instance.new("TextLabel")
		descLabel.Size = UDim2.new(1, -16, 0, 36)
		descLabel.Position = UDim2.new(0, 8, 1, -44)
		descLabel.BackgroundTransparency = 1
		descLabel.TextSize = 11
		descLabel.TextWrapped = true
		descLabel.TextXAlignment = Enum.TextXAlignment.Center
		descLabel.TextYAlignment = Enum.TextYAlignment.Bottom
		descLabel.Text = description
		descLabel.ZIndex = 2
		descLabel.Parent = sidebar
		ctx.ApplyTheme(descLabel, "TextMuted", "TextColor3")
		ctx.ApplyTheme(descLabel, "SubtextFont", "Font")
	end

	local topbar = Instance.new("Frame")
	topbar.Size = UDim2.new(1, -ctx.CurrentSidebarWidth, 0, 60)
	topbar.Position = UDim2.new(0, ctx.CurrentSidebarWidth, 0, 0)
	topbar.BackgroundTransparency = 1
	topbar.ZIndex = 5
	topbar.Parent = main

	local topbarDivider = Instance.new("Frame")
	topbarDivider.Size = UDim2.new(1, -ctx.CurrentSidebarWidth, 0, 1)
	topbarDivider.Position = UDim2.new(0, ctx.CurrentSidebarWidth, 0, 60)
	topbarDivider.BorderSizePixel = 0
	topbarDivider.ZIndex = 6
	topbarDivider.Parent = main
	ctx.ApplyTheme(topbarDivider, "Outlines", "BackgroundColor3")

	local topbarDescLabel = nil
	if description and type(description) == "string" then
		topbarDescLabel = Instance.new("TextLabel")
		topbarDescLabel.Size = UDim2.new(1, -455, 1, 0)
		topbarDescLabel.Position = UDim2.new(0, 15, 0, 0)
		topbarDescLabel.BackgroundTransparency = 1
		topbarDescLabel.TextSize = 11
		topbarDescLabel.TextWrapped = true
		topbarDescLabel.TextTruncate = Enum.TextTruncate.AtEnd
		topbarDescLabel.TextXAlignment = Enum.TextXAlignment.Left
		topbarDescLabel.Text = description
		topbarDescLabel.ZIndex = 6
		topbarDescLabel.Visible = false
		topbarDescLabel.Parent = topbar
		ctx.ApplyTheme(topbarDescLabel, "TextMuted", "TextColor3")
		ctx.ApplyTheme(topbarDescLabel, "SubtextFont", "Font")
		ctx.BindLayout("TopbarDesc", topbarDescLabel)
	end

	local topbarControls = Instance.new("Frame")
	topbarControls.Size = UDim2.fromScale(1, 1)
	topbarControls.BackgroundTransparency = 1
	topbarControls.ZIndex = 5
	topbarControls.Parent = topbar

	local topbarLayout = Instance.new("UIListLayout")
	topbarLayout.FillDirection = Enum.FillDirection.Horizontal
	topbarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	topbarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topbarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	topbarLayout.Padding = UDim.new(0, 15)
	topbarLayout.Parent = topbarControls
	ctx.BindLayout("TopbarLayout", topbarLayout)

	local topbarPadding = Instance.new("UIPadding")
	topbarPadding.PaddingRight = UDim.new(0, 14)
	topbarPadding.Parent = topbarControls
	ctx.BindLayout("TopbarPadding", topbarPadding)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 42, 0, 42)
	closeBtn.Text = ""
	closeBtn.AutoButtonColor = false
	closeBtn.LayoutOrder = 3
	closeBtn.ZIndex = 50
	closeBtn.Parent = topbarControls
	ctx.ApplyTheme(closeBtn, "Card", "BackgroundColor3")
	ctx.ApplyTheme(closeBtn, "CardTrans", "BackgroundTransparency")
	ctx.BindLayout("CloseBtn", closeBtn)
	ctx.TrackClickGuard(closeBtn)
	local cbC = Instance.new("UICorner")
	cbC.Parent = closeBtn
	ctx.RegisterCorner(cbC, "Main")
	ctx.AttachStroke(closeBtn, "Block", "Main")

	local crossLine1 = Instance.new("Frame")
	crossLine1.Size = UDim2.new(0, 14, 0, 1)
	crossLine1.Position = UDim2.fromScale(0.5, 0.5)
	crossLine1.AnchorPoint = Vector2.new(0.5, 0.5)
	crossLine1.Rotation = 45
	crossLine1.BorderSizePixel = 0
	crossLine1.Parent = closeBtn
	ctx.ApplyTheme(crossLine1, "TextMuted", "BackgroundColor3")
	local crossLine2 = crossLine1:Clone()
	crossLine2.Rotation = -45
	crossLine2.Parent = closeBtn

	local profileBlock = Instance.new("Frame")
	profileBlock.Size = UDim2.new(0, 120, 0, 42)
	profileBlock.LayoutOrder = 2
	profileBlock.Parent = topbarControls
	ctx.ApplyTheme(profileBlock, "Card", "BackgroundColor3")
	ctx.ApplyTheme(profileBlock, "CardTrans", "BackgroundTransparency")
	ctx.BindLayout("ProfileBlock", profileBlock)
	local pbC = Instance.new("UICorner")
	pbC.Parent = profileBlock
	ctx.RegisterCorner(pbC, "Main")
	ctx.AttachStroke(profileBlock, "Block", "Main")
	ctx.ProfileBlock = profileBlock

	do
		local profileInner = Instance.new("Frame")
		profileInner.AutomaticSize = Enum.AutomaticSize.X
		profileInner.Size = UDim2.new(0, 0, 1, 0)
		profileInner.BackgroundTransparency = 1
		profileInner.ZIndex = 2
		profileInner.Parent = profileBlock
		local function syncProf()
			if ctx.IsZooming then return end
			if profileInner.AbsoluteSize.X > 0 then
				profileBlock.Size = UDim2.new(0, math.round(profileInner.AbsoluteSize.X / uiScaleValue), 0, 42)
			end
		end
		ctx.TrackConnection(profileInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncProf))
		task.defer(syncProf)

		local pPad = Instance.new("UIPadding")
		pPad.PaddingLeft, pPad.PaddingRight = UDim.new(0, 15), UDim.new(0, 5)
		pPad.Parent = profileInner
		local pLay = Instance.new("UIListLayout")
		pLay.FillDirection = Enum.FillDirection.Horizontal
		pLay.VerticalAlignment = Enum.VerticalAlignment.Center
		pLay.SortOrder = Enum.SortOrder.LayoutOrder
		pLay.Padding = UDim.new(0, 10)
		pLay.Parent = profileInner

		local namesC = Instance.new("Frame")
		namesC.AutomaticSize = Enum.AutomaticSize.X
		namesC.Size = UDim2.new(0, 0, 1, 0)
		namesC.BackgroundTransparency = 1
		namesC.LayoutOrder = 1
		namesC.Parent = profileInner
		local nLay = Instance.new("UIListLayout")
		nLay.FillDirection = Enum.FillDirection.Vertical
		nLay.VerticalAlignment = Enum.VerticalAlignment.Center
		nLay.HorizontalAlignment = Enum.HorizontalAlignment.Right
		nLay.Padding = UDim.new(0, 2)
		nLay.Parent = namesC

		local dispName = Instance.new("TextLabel")
		dispName.AutomaticSize = Enum.AutomaticSize.X
		dispName.Size = UDim2.new(0, 0, 0, 14)
		dispName.BackgroundTransparency = 1
		dispName.TextSize = 13
		dispName.Text = LP.DisplayName
		dispName.TextTruncate = Enum.TextTruncate.AtEnd
		dispName.Parent = namesC
		ctx.ApplyTheme(dispName, "Text", "TextColor3")
		ctx.ApplyTheme(dispName, "TextFont", "Font")

		local uName = Instance.new("TextLabel")
		uName.AutomaticSize = Enum.AutomaticSize.X
		uName.Size = UDim2.new(0, 0, 0, 12)
		uName.BackgroundTransparency = 1
		uName.TextSize = 11
		uName.Text = "@" .. LP.Name
		uName.TextTruncate = Enum.TextTruncate.AtEnd
		uName.Parent = namesC
		ctx.ApplyTheme(uName, "TextMuted", "TextColor3")
		ctx.ApplyTheme(uName, "SubtextFont", "Font")

		local avatar = Instance.new("ImageLabel")
		avatar.Size = UDim2.new(0, 32, 0, 32)
		avatar.BackgroundTransparency = 1
		pcall(function()
			avatar.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		avatar.LayoutOrder = 2
		avatar.Parent = profileInner
		local avC = Instance.new("UICorner")
		avC.CornerRadius = UDim.new(1, 0)
		avC.Parent = avatar
	end

	local searchContainer = Instance.new("Frame")
	searchContainer.Size = UDim2.new(0, 230, 0, 42)
	searchContainer.LayoutOrder = 1
	searchContainer.Parent = topbarControls
	ctx.ApplyTheme(searchContainer, "Card", "BackgroundColor3")
	ctx.ApplyTheme(searchContainer, "CardTrans", "BackgroundTransparency")
	ctx.BindLayout("SearchContainer", searchContainer)
	local scC = Instance.new("UICorner")
	scC.Parent = searchContainer
	ctx.RegisterCorner(scC, "Main")
	ctx.AttachStroke(searchContainer, "Block", "Main")
	ctx.SearchContainer = searchContainer

	local searchInput = Instance.new("TextBox")
	searchInput.Size = UDim2.new(1, -45, 1, 0)
	searchInput.Position = UDim2.new(0, 15, 0, 0)
	searchInput.BackgroundTransparency = 1
	searchInput.TextSize = 13
	searchInput.PlaceholderText = searchPlaceholder
	searchInput.Text = ""
	searchInput.TextTruncate = Enum.TextTruncate.AtEnd
	searchInput.TextXAlignment = Enum.TextXAlignment.Left
	searchInput.Parent = searchContainer
	ctx.ApplyTheme(searchInput, "Text", "TextColor3")
	ctx.ApplyTheme(searchInput, "TextMuted", "PlaceholderColor3")
	ctx.ApplyTheme(searchInput, "TextFont", "Font")
	ctx.TrackClickGuard(searchInput)
	ctx.TrackConnection(searchInput.Focused:Connect(function() searchInput.ClipsDescendants = true end))
	ctx.TrackConnection(searchInput.FocusLost:Connect(function() searchInput.ClipsDescendants = false end))

	local searchIcon = Instance.new("ImageLabel")
	searchIcon.Size = UDim2.new(0, 20, 0, 20)
	searchIcon.Position = UDim2.new(1, -32, 0.5, -10)
	searchIcon.BackgroundTransparency = 1
	searchIcon.Image = SEARCH_ICON_ID
	searchIcon.Parent = searchContainer
	ctx.ApplyTheme(searchIcon, "TextMuted", "ImageColor3")

	local pagesFolder = Instance.new("Frame")
	pagesFolder.Size = UDim2.new(1, -ctx.CurrentSidebarWidth, 1, -60)
	pagesFolder.Position = UDim2.new(0, ctx.CurrentSidebarWidth, 0, 60)
	pagesFolder.BackgroundTransparency = 1
	pagesFolder.ClipsDescendants = true
	pagesFolder.ZIndex = 5
	pagesFolder.Parent = main

	local function createColumnsContainer(parentFrame)
		local pad = 8
		local horizPad = 6
		local gap = 4
		local colOff = gap / 2

		local splitHost = Instance.new("Frame")
		splitHost.Name = "SplitScrollHost"
		splitHost.Size = UDim2.fromScale(1, 1)
		splitHost.BackgroundTransparency = 1
		splitHost.BorderSizePixel = 0
		splitHost.ClipsDescendants = true
		splitHost.Parent = parentFrame

		local splitPadding = Instance.new("UIPadding")
		splitPadding.PaddingLeft = UDim.new(0, horizPad)
		splitPadding.PaddingRight = UDim.new(0, horizPad)
		splitPadding.Parent = splitHost

		local splitLayout = Instance.new("UIListLayout")
		splitLayout.FillDirection = Enum.FillDirection.Horizontal
		splitLayout.SortOrder = Enum.SortOrder.LayoutOrder
		splitLayout.Padding = UDim.new(0, gap)
		splitLayout.Parent = splitHost

		local function makeSplitCol(order)
			local sc = Instance.new("ScrollingFrame")
			sc.Size = UDim2.new(0.5, -colOff, 1, 0)
			sc.BackgroundTransparency = 1
			sc.BorderSizePixel = 0
			sc.ScrollBarThickness = 0
			sc.ScrollingEnabled = true
			sc.ScrollingDirection = Enum.ScrollingDirection.Y
			sc.ClipsDescendants = true
			sc.CanvasSize = UDim2.new(0, 0, 0, 0)
			sc.AutomaticCanvasSize = Enum.AutomaticSize.None
			sc.LayoutOrder = order
			sc.Parent = splitHost

			local sp = Instance.new("UIPadding")
			sp.PaddingTop = UDim.new(0, pad)
			sp.PaddingBottom = UDim.new(0, pad)
			sp.Parent = sc

			local col = Instance.new("Frame")
			col.Size = UDim2.new(1, 0, 0, 0)
			col.BackgroundTransparency = 1
			col.BorderSizePixel = 0
			col.ClipsDescendants = false
			col.AutomaticSize = Enum.AutomaticSize.Y
			col.Parent = sc

			local colLayout = Instance.new("UIListLayout")
			colLayout.SortOrder = Enum.SortOrder.LayoutOrder
			colLayout.Padding = UDim.new(0, pad)
			colLayout.Parent = col

			local colPad = Instance.new("UIPadding")
			colPad.PaddingLeft = UDim.new(0, 2)
			colPad.PaddingRight = UDim.new(0, 2)
			colPad.Parent = col

			return sc, col, colLayout
		end

		local leftScroll, leftCol, leftLayout = makeSplitCol(1)
		local rightScroll, rightCol, rightLayout = makeSplitCol(2)

		local function syncCanvasSize()
			if ctx.IsZooming or not parentFrame.Parent then return end
			local lh = math.ceil(math.max(leftLayout.AbsoluteContentSize.Y, leftCol.AbsoluteSize.Y) / uiScaleValue) + (pad * 2)
			local rh = math.ceil(math.max(rightLayout.AbsoluteContentSize.Y, rightCol.AbsoluteSize.Y) / uiScaleValue) + (pad * 2)
			leftScroll.CanvasSize = UDim2.new(0, 0, 0, lh)
			rightScroll.CanvasSize = UDim2.new(0, 0, 0, rh)
		end

		local function resetScroll()
			leftScroll.CanvasPosition = Vector2.zero
			rightScroll.CanvasPosition = Vector2.zero
		end

		ctx.TrackConnection(leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvasSize))
		ctx.TrackConnection(rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvasSize))
		ctx.TrackConnection(leftCol:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncCanvasSize))
		ctx.TrackConnection(rightCol:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncCanvasSize))
		ctx.TrackConnection(parentFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncCanvasSize))

		syncCanvasSize()
		task.defer(syncCanvasSize)

		return splitHost, leftCol, rightCol, syncCanvasSize, resetScroll
	end

	local searchPage = Instance.new("Frame")
	searchPage.Name = "SearchPage"
	searchPage.Size = UDim2.fromScale(1, 1)
	searchPage.BackgroundTransparency = 1
	searchPage.ClipsDescendants = true
	searchPage.Visible = false
	searchPage.Parent = pagesFolder
	ctx.SearchPage = searchPage

	local _, searchLeftCol, searchRightCol, syncSearchColumns, resetSearchScroll = createColumnsContainer(searchPage)

	local function constructMockBlock(bName, bIcon, parent)
		local bc = Instance.new("Frame")
		bc.Size = UDim2.new(1, 0, 0, 40)
		bc.Parent = parent
		ctx.ApplyTheme(bc, "Card", "BackgroundColor3")
		ctx.ApplyTheme(bc, "CardTrans", "BackgroundTransparency")
		local bcC = Instance.new("UICorner")
		bcC.Parent = bc
		ctx.RegisterCorner(bcC, "Element")
		ctx.AttachStroke(bc, "Block", "Element")

		local bcInner = Instance.new("Frame")
		bcInner.Size = UDim2.new(1, 0, 0, 0)
		bcInner.AutomaticSize = Enum.AutomaticSize.Y
		bcInner.BackgroundTransparency = 1
		bcInner.ZIndex = 2
		bcInner.Parent = bc
		ctx.TrackConnection(bcInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if ctx.IsZooming then return end
			if bc.Parent then bc.Size = UDim2.new(1, 0, 0, math.max(30, math.round(bcInner.AbsoluteSize.Y / uiScaleValue))) end
		end))

		local bp = Instance.new("UIPadding")
		bp.PaddingTop, bp.PaddingBottom, bp.PaddingLeft, bp.PaddingRight = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8)
		bp.Parent = bcInner

		local bl = Instance.new("UIListLayout")
		bl.FillDirection = Enum.FillDirection.Vertical
		bl.SortOrder = Enum.SortOrder.LayoutOrder
		bl.Padding = UDim.new(0, 5)
		bl.Parent = bcInner

		local header = Instance.new("Frame")
		header.Size = UDim2.new(1, 0, 0, 22)
		header.BackgroundTransparency = 1
		header.LayoutOrder = 0
		header.Parent = bcInner

		local hl = Instance.new("UIListLayout")
		hl.FillDirection = Enum.FillDirection.Horizontal
		hl.VerticalAlignment = Enum.VerticalAlignment.Center
		hl.SortOrder = Enum.SortOrder.LayoutOrder
		hl.Padding = UDim.new(0, 8)
		hl.Parent = header

		if bIcon and bIcon ~= "" then
			local bi = Instance.new("ImageLabel")
			bi.Size = UDim2.new(0, 22, 0, 22)
			bi.BackgroundTransparency = 1
			bi.Image = bIcon
			bi.Parent = header
			ctx.ApplyTheme(bi, "Text", "ImageColor3")
		end

		local bt = Instance.new("TextLabel")
		bt.AutomaticSize = Enum.AutomaticSize.X
		bt.Size = UDim2.new(0, 0, 1, 0)
		bt.BackgroundTransparency = 1
		bt.TextSize = 13
		bt.TextTruncate = Enum.TextTruncate.AtEnd
		bt.Text = bName
		bt.Parent = header
		ctx.ApplyTheme(bt, "Text", "TextColor3")
		ctx.ApplyTheme(bt, "TextFont", "Font")

		local bd = Instance.new("Frame")
		bd.Size = UDim2.new(1, 0, 0, 1)
		bd.BorderSizePixel = 0
		bd.LayoutOrder = 1
		bd.Parent = bcInner
		ctx.ApplyTheme(bd, "Outlines", "BackgroundColor3")
		return bcInner
	end

	local lastSearchQuery = ""
	local movedSearchEntries = {}
	local savedSearchQuery = nil
	ctx.TrackConnection(searchInput:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(searchInput.Text)
		if q == lastSearchQuery then return end
		lastSearchQuery = q

		for i = 1, #movedSearchEntries do
			local entry = movedSearchEntries[i]
			entry.UI.Parent = entry.OriginalParent
			entry.InSearch = false
		end
		table.clear(movedSearchEntries)

		for _, b in ipairs(searchLeftCol:GetChildren()) do if b:IsA("Frame") then b:Destroy() end end
		for _, b in ipairs(searchRightCol:GetChildren()) do if b:IsA("Frame") then b:Destroy() end end

		resetSearchScroll()

		if q == "" then
			searchPage.Visible = false
			if Window.CurrentTab and Window.CurrentTab.Page then
				Window.CurrentTab.Page.Visible = true
				Window.CurrentTab:_flushSync()
			end
			ctx.SyncOpenPopups()
			return
		end

		if Window.CurrentTab and Window.CurrentTab.Page then
			Window.CurrentTab.Page.Visible = false
		end

		local matched = { Left = {}, Right = {} }
		local order = { Left = {}, Right = {} }
		for _, entry in ipairs(Window._searchRegistry) do
			if string.find(entry.Name, q, 1, true) then
				local side = entry.BlockSide
				local bName = entry.BlockName
				if not matched[side][bName] then
					matched[side][bName] = { Icon = entry.BlockIcon, Elements = {} }
					table.insert(order[side], bName)
				end
				table.insert(matched[side][bName].Elements, entry)
			end
		end

		for side, col in pairs({ Left = searchLeftCol, Right = searchRightCol }) do
			for _, bName in ipairs(order[side]) do
				local data = matched[side][bName]
				local mockInner = constructMockBlock(bName, data.Icon, col)
				for _, entry in ipairs(data.Elements) do
					entry.UI.Parent = mockInner
					entry.InSearch = true
					table.insert(movedSearchEntries, entry)
				end
			end
		end
		searchPage.Visible = true
		syncSearchColumns()
		task.defer(syncSearchColumns)
		ctx.SyncOpenPopups()
	end))

	function ctx.PauseSearchForRadial()
		if searchInput.Text ~= "" and savedSearchQuery == nil then
			savedSearchQuery = searchInput.Text
			searchInput.Text = ""
		end
	end

	function ctx.RestoreSearchAfterRadial()
		if savedSearchQuery ~= nil then
			local q = savedSearchQuery
			savedSearchQuery = nil
			searchInput.Text = q
		end
	end

	local sidebarResizer = Instance.new("TextButton")
	sidebarResizer.Size = UDim2.new(0, 12, 1, 0)
	sidebarResizer.Position = UDim2.new(0, ctx.CurrentSidebarWidth, 0, 0)
	sidebarResizer.AnchorPoint = Vector2.new(0.5, 0)
	sidebarResizer.BackgroundTransparency = 1
	sidebarResizer.Text = ""
	sidebarResizer.AutoButtonColor = false
	sidebarResizer.ZIndex = 25
	sidebarResizer.Parent = main
	ctx.TrackClickGuard(sidebarResizer)

	local resizerLine = Instance.new("Frame")
	resizerLine.Size = UDim2.new(0, 1, 1, 0)
	resizerLine.Position = UDim2.fromScale(0.5, 0)
	resizerLine.AnchorPoint = Vector2.new(0.5, 0)
	resizerLine.BorderSizePixel = 0
	resizerLine.Parent = sidebarResizer
	ctx.ApplyTheme(resizerLine, "Outlines", "BackgroundColor3")

	function ctx.FullUpdateLayout()
		local SIDEBAR_STATE = ctx.SIDEBAR_STATE
		local isTopOrBottom = (SIDEBAR_STATE.Position == "Top" or SIDEBAR_STATE.Position == "Bottom")
		local effWidth = isTopOrBottom and MIN_SIDEBAR_WIDTH or math.round(ctx.CurrentSidebarWidth)
		local isCollapsed = (effWidth < 115) or isTopOrBottom
		local r = math.max(0, ctx.MainRadius)

		tabListLayout.Padding = UDim.new(0, 2)
		sidebarResizer.Visible = not SIDEBAR_STATE.Detached

		if not SIDEBAR_STATE.Detached and SIDEBAR_STATE.Position == "Top" then
			dragArea.Size = UDim2.new(1, 0, 0, MIN_SIDEBAR_WIDTH + 60)
		else
			dragArea.Size = UDim2.new(1, 0, 0, 60)
		end

		if SIDEBAR_STATE.Detached then
			sidebarBgImage.Visible = true
			local rUDim = UDim.new(0, r)
			svCorner.CornerRadius = rUDim
			sidebarCorner.CornerRadius = rUDim

			sidebarBase.Position = UDim2.new(0, 0, 0, 0)
			sidebarBase.Size = UDim2.fromScale(1, 1)
			sidebarBgImage.Position = UDim2.new(0, 0, 0, 0)
			sidebarBgImage.Size = UDim2.fromScale(1, 1)

			bgOverlayClip.Position = UDim2.new(0, 0, 0, 0)
			bgOverlayClip.Size = UDim2.fromScale(1, 1)
			bgColorOverlay.Position = UDim2.new(0, 0, 0, 0)
			bgColorOverlay.Size = UDim2.fromScale(1, 1)

			sidebar.Parent = contentWrapper
			sidebar.ZIndex = 5
			sidebarOutlineStroke.Enabled = THEME.MainOutlineEnabled
			sidebarOutlineStroke.Transparency = 0

			topbar.Size, topbar.Position = UDim2.new(1, 0, 0, 60), UDim2.new(0, 0, 0, 0)
			pagesFolder.Size, pagesFolder.Position = UDim2.new(1, 0, 1, -60), UDim2.new(0, 0, 0, 60)
			topbarDivider.Size, topbarDivider.Position = UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 0, 60)

			if SIDEBAR_STATE.Position == "Left" then
				sidebar.Size, sidebar.Position = UDim2.new(0, effWidth, 1, 0), UDim2.new(0, -effWidth - 15, 0, 0)
			elseif SIDEBAR_STATE.Position == "Right" then
				sidebar.Size, sidebar.Position = UDim2.new(0, effWidth, 1, 0), UDim2.new(1, 15, 0, 0)
			elseif SIDEBAR_STATE.Position == "Top" then
				sidebar.Size, sidebar.Position = UDim2.new(1, 0, 0, MIN_SIDEBAR_WIDTH), UDim2.new(0, 0, 0, -MIN_SIDEBAR_WIDTH - 15)
			elseif SIDEBAR_STATE.Position == "Bottom" then
				sidebar.Size, sidebar.Position = UDim2.new(1, 0, 0, MIN_SIDEBAR_WIDTH), UDim2.new(0, 0, 1, 15)
			end
		else
			sidebarBgImage.Visible = false
			local zUDim = UDim.new(0, 0)
			svCorner.CornerRadius = zUDim
			sidebarCorner.CornerRadius = zUDim

			sidebar.Parent = main
			sidebar.ZIndex = 3
			sidebarOutlineStroke.Enabled = false

			if SIDEBAR_STATE.Position == "Left" then
				sidebar.Size, sidebar.Position = UDim2.new(0, effWidth, 1, 0), UDim2.new(0, 0, 0, 0)
				sidebarBase.Position, sidebarBase.Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, r, 1, 0)
				bgOverlayClip.Position, bgOverlayClip.Size = UDim2.new(0, effWidth, 0, 0), UDim2.new(1, -effWidth, 1, 0)
				bgColorOverlay.Position, bgColorOverlay.Size = UDim2.new(0, -r, 0, 0), UDim2.new(1, r, 1, 0)

				topbar.Size, topbar.Position = UDim2.new(1, -effWidth, 0, 60), UDim2.new(0, effWidth, 0, 0)
				pagesFolder.Size, pagesFolder.Position = UDim2.new(1, -effWidth, 1, -60), UDim2.new(0, effWidth, 0, 60)
				topbarDivider.Size, topbarDivider.Position = UDim2.new(1, -effWidth, 0, 1), UDim2.new(0, effWidth, 0, 60)
				sidebarResizer.Size, sidebarResizer.Position, sidebarResizer.AnchorPoint = UDim2.new(0, 12, 1, 0), UDim2.new(0, effWidth, 0, 0), Vector2.new(0.5, 0)
				resizerLine.Size, resizerLine.Position, resizerLine.AnchorPoint = UDim2.new(0, 1, 1, 0), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)
			elseif SIDEBAR_STATE.Position == "Right" then
				sidebar.Size, sidebar.Position = UDim2.new(0, effWidth, 1, 0), UDim2.new(1, -effWidth, 0, 0)
				sidebarBase.Position, sidebarBase.Size = UDim2.new(0, -r, 0, 0), UDim2.new(1, r, 1, 0)
				bgOverlayClip.Position, bgOverlayClip.Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, -effWidth, 1, 0)
				bgColorOverlay.Position, bgColorOverlay.Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, r, 1, 0)

				topbar.Size, topbar.Position = UDim2.new(1, -effWidth, 0, 60), UDim2.new(0, 0, 0, 0)
				pagesFolder.Size, pagesFolder.Position = UDim2.new(1, -effWidth, 1, -60), UDim2.new(0, 0, 0, 60)
				topbarDivider.Size, topbarDivider.Position = UDim2.new(1, -effWidth, 0, 1), UDim2.new(0, 0, 0, 60)
				sidebarResizer.Size, sidebarResizer.Position, sidebarResizer.AnchorPoint = UDim2.new(0, 12, 1, 0), UDim2.new(1, -effWidth, 0, 0), Vector2.new(0.5, 0)
				resizerLine.Size, resizerLine.Position, resizerLine.AnchorPoint = UDim2.new(0, 1, 1, 0), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)
			elseif SIDEBAR_STATE.Position == "Top" then
				sidebar.Size, sidebar.Position = UDim2.new(1, 0, 0, MIN_SIDEBAR_WIDTH), UDim2.new(0, 0, 0, 0)
				sidebarBase.Position, sidebarBase.Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, r)
				bgOverlayClip.Position, bgOverlayClip.Size = UDim2.new(0, 0, 0, MIN_SIDEBAR_WIDTH), UDim2.new(1, 0, 1, -MIN_SIDEBAR_WIDTH)
				bgColorOverlay.Position, bgColorOverlay.Size = UDim2.new(0, 0, 0, -r), UDim2.new(1, 0, 1, r)

				topbar.Size, topbar.Position = UDim2.new(1, 0, 0, 60), UDim2.new(0, 0, 0, MIN_SIDEBAR_WIDTH)
				pagesFolder.Size, pagesFolder.Position = UDim2.new(1, 0, 1, -60 - MIN_SIDEBAR_WIDTH), UDim2.new(0, 0, 0, 60 + MIN_SIDEBAR_WIDTH)
				topbarDivider.Size, topbarDivider.Position = UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 0, 60 + MIN_SIDEBAR_WIDTH)
				sidebarResizer.Size, sidebarResizer.Position, sidebarResizer.AnchorPoint = UDim2.new(1, 0, 0, 12), UDim2.new(0, 0, 0, MIN_SIDEBAR_WIDTH), Vector2.new(0, 0.5)
				resizerLine.Size, resizerLine.Position, resizerLine.AnchorPoint = UDim2.new(1, 0, 0, 1), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)
			elseif SIDEBAR_STATE.Position == "Bottom" then
				sidebar.Size, sidebar.Position = UDim2.new(1, 0, 0, MIN_SIDEBAR_WIDTH), UDim2.new(0, 0, 1, -MIN_SIDEBAR_WIDTH)
				sidebarBase.Position, sidebarBase.Size = UDim2.new(0, 0, 0, -r), UDim2.new(1, 0, 1, r)
				bgOverlayClip.Position, bgOverlayClip.Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, -MIN_SIDEBAR_WIDTH)
				bgColorOverlay.Position, bgColorOverlay.Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, r)

				topbar.Size, topbar.Position = UDim2.new(1, 0, 0, 60), UDim2.new(0, 0, 0, 0)
				pagesFolder.Size, pagesFolder.Position = UDim2.new(1, 0, 1, -60 - MIN_SIDEBAR_WIDTH), UDim2.new(0, 0, 0, 60)
				topbarDivider.Size, topbarDivider.Position = UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 0, 60)
				sidebarResizer.Size, sidebarResizer.Position, sidebarResizer.AnchorPoint = UDim2.new(1, 0, 0, 12), UDim2.new(0, 0, 1, -MIN_SIDEBAR_WIDTH), Vector2.new(0, 0.5)
				resizerLine.Size, resizerLine.Position, resizerLine.AnchorPoint = UDim2.new(1, 0, 0, 1), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)
			end
		end

		if isTopOrBottom then
			logoContainer.Size, logoContainer.Position = UDim2.new(0, 60, 1, 0), UDim2.new(0, 0, 0, 0)
			logoLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			logoPadding.PaddingLeft = UDim.new(0, 15)
			settingsContainer.Visible = true
			settingsContainer.Position = UDim2.new(1, -120, 0, 0)
			tabList.Position, tabList.Size = UDim2.new(0, 60, 0, 0), UDim2.new(1, -120, 1, 0)
			tabListLayout.FillDirection = Enum.FillDirection.Horizontal
			tabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			tabListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			tabList.AutomaticCanvasSize = Enum.AutomaticSize.X
			if Window.SettingsTab and Window.SettingsTab.Button then
				Window.SettingsTab.Button.Parent = settingsContainer
				dividerContainer.Parent = settingsContainer
				dividerContainer.Size = UDim2.new(0, 16, 1, 0)
				divider.Size = UDim2.new(0, 1, 0.6, 0)
			end
		else
			logoContainer.Size, logoContainer.Position = UDim2.new(1, 0, 0, 60), UDim2.new(0, 0, 0, -2)
			logoLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			logoPadding.PaddingLeft = UDim.new(0, 0)
			settingsContainer.Visible = false
			local hOff = (description and type(description) == "string") and -140 or -90
			if isCollapsed then
				tabList.Position, tabList.Size = UDim2.new(0, 0, 0, 75), UDim2.new(1, 0, 1, hOff)
			else
				tabList.Position, tabList.Size = UDim2.new(0, 10, 0, 75), UDim2.new(1, -20, 1, hOff)
			end
			tabListLayout.FillDirection = Enum.FillDirection.Vertical
			tabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			tabListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
			if Window.SettingsTab and Window.SettingsTab.Button then
				Window.SettingsTab.Button.Parent = tabList
				dividerContainer.Parent = tabList
				dividerContainer.Size = UDim2.new(1, 0, 0, 14)
				divider.Size = UDim2.new(0.8, 0, 0, 1)
			end
		end

		if logoImage then
			logoImage.Visible = true
			if logoLabel then logoLabel.Visible = not isCollapsed end
		elseif logoLabel then
			logoLabel.Visible = true
			logoLabel.Text = isCollapsed and getFirstChar(title) or title
		end
		if descLabel then descLabel.Visible = not isCollapsed end
		if topbarDescLabel then topbarDescLabel.Visible = isCollapsed end

		local btnSizeList = 26
		local iconSizeList = 18
		local letterSizeList = 14

		for _, tab in ipairs(Window.Tabs) do
			local hasIcon = (tab.Icon ~= nil)
			if isTopOrBottom or isCollapsed then
				tab.Button.Size = UDim2.new(0, 36, 0, 36)
				tab.Padding.PaddingLeft, tab.Padding.PaddingRight = UDim.new(0, 0), UDim.new(0, 0)
				tab.Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
				tab.Label.Visible = false
				if hasIcon then
					tab.Icon.Visible = true
					tab.Icon.Size = UDim2.new(0, 30, 0, 30)
					if tab.LetterLabel then tab.LetterLabel.Visible = false end
				elseif tab.LetterLabel then
					tab.LetterLabel.Visible = true
					tab.LetterLabel.Size = UDim2.new(0, 30, 0, 30)
					tab.LetterLabel.TextSize = 24
				end
			else
				tab.Button.Size = UDim2.new(1, -4, 0, btnSizeList)
				local isCurrent = (Window.CurrentTab == tab)
				tab.Padding.PaddingLeft = isCurrent and UDim.new(0, 22) or UDim.new(0, 15)
				tab.Padding.PaddingRight = UDim.new(0, 15)
				tab.Layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
				tab.Label.Visible = true
				tab.Label.Text = tab.Name
				if hasIcon then tab.Icon.Visible = true; tab.Icon.Size = UDim2.new(0, iconSizeList, 0, iconSizeList) end
				if tab.LetterLabel then
					tab.LetterLabel.Visible = false
					tab.LetterLabel.Size = UDim2.new(0, iconSizeList, 0, iconSizeList)
					tab.LetterLabel.TextSize = letterSizeList
				end
			end
		end
	end

	function ctx.UpdateSidebarWidth(newWidth)
		ctx.CurrentSidebarWidth = math.round(safeClamp(newWidth, MIN_SIDEBAR_WIDTH, MAX_SIDEBAR_WIDTH))
		local bound = Window._themeControls["Layout & Styles~Sidebar Width"]
		if bound and bound.API:Save().Value ~= ctx.CurrentSidebarWidth then
			bound.API:Set(ctx.CurrentSidebarWidth)
		end
		ctx.FullUpdateLayout()
	end

	local resizingSidebar = false
	ctx.TrackConnection(sidebarResizer.InputBegan:Connect(function(input)
		if ctx.SIDEBAR_STATE.Position == "Top" or ctx.SIDEBAR_STATE.Position == "Bottom" then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizingSidebar = true
			local startX, startW = input.Position.X, ctx.CurrentSidebarWidth
			ctx.TweenTheme(resizerLine, "Accent", "BackgroundColor3", T_FAST)
			ctx.StartDrag(input.UserInputType, function(moveInput)
				local delta = (moveInput.Position.X - startX) / uiScaleValue
				if ctx.SIDEBAR_STATE.Position == "Right" then delta = -delta end
				ctx.UpdateSidebarWidth(startW + delta)
			end, function()
				resizingSidebar = false
				ctx.TweenTheme(resizerLine, "Outlines", "BackgroundColor3", T_FAST)
			end)
		end
	end))
	ctx.TrackConnection(sidebarResizer.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		if ctx.SIDEBAR_STATE.Position ~= "Top" and ctx.SIDEBAR_STATE.Position ~= "Bottom" and not resizingSidebar then
			ctx.TweenTheme(resizerLine, "Accent", "BackgroundColor3", T_FAST)
		end
	end))
	ctx.TrackConnection(sidebarResizer.MouseLeave:Connect(function()
		if ctx.SIDEBAR_STATE.Position ~= "Top" and ctx.SIDEBAR_STATE.Position ~= "Bottom" and not resizingSidebar then
			ctx.TweenTheme(resizerLine, "Outlines", "BackgroundColor3", T_FAST)
		end
	end))

	local isDestroyed = false
	local fadeConn = nil
	local fadeTargets = nil
	local fadeT = 0
	local targetFadeT = 0
	local FADE_DURATION = 0.16

	local function getAnimHideTransform(animType)
		if animType == 2 then return 0, -20, 1
		elseif animType == 3 then return 0, 0, 0.95
		elseif animType == 4 then return 25, 0, 1
		else return 0, 20, 1 end
	end

	local function collectFadeTargets(root)
		local bgObjs, bgBases = {}, {}
		local txtObjs, txtBases = {}, {}
		local imgObjs, imgBases = {}, {}
		local strokeObjs, strokeBases = {}, {}
		local sbObjs, sbBases = {}, {}
		local nBg, nTxt, nImg, nStroke, nSb = 0, 0, 0, 0, 0

		local function walk(node, clipMinX, clipMinY, clipMaxX, clipMaxY)
			local children = node:GetChildren()
			for i = 1, #children do
				local child = children[i]
				if child:IsA("GuiObject") then
					if child.Visible then
						local nextMinX, nextMinY, nextMaxX, nextMaxY = clipMinX, clipMinY, clipMaxX, clipMaxY
						if clipMinY then
							local pos = child.AbsolutePosition
							local sz = child.AbsoluteSize
							if sz.X > 0 and sz.Y > 0 then
								if pos.Y > clipMaxY or (pos.Y + sz.Y) < clipMinY or pos.X > clipMaxX or (pos.X + sz.X) < clipMinX then
									continue
								end
							end
						end

						if child.BackgroundTransparency < 1 then
							nBg = nBg + 1
							bgObjs[nBg] = child
							bgBases[nBg] = child.BackgroundTransparency
						end
						if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
							if child.TextTransparency < 1 then
								nTxt = nTxt + 1
								txtObjs[nTxt] = child
								txtBases[nTxt] = child.TextTransparency
							end
						elseif child:IsA("ImageLabel") or child:IsA("ImageButton") or child:IsA("ViewportFrame") then
							if child.ImageTransparency < 1 then
								nImg = nImg + 1
								imgObjs[nImg] = child
								imgBases[nImg] = child.ImageTransparency
							end
						elseif child:IsA("ScrollingFrame") then
							if child.ScrollBarImageTransparency < 1 and child.ScrollBarThickness > 0 then
								nSb = nSb + 1
								sbObjs[nSb] = child
								sbBases[nSb] = child.ScrollBarImageTransparency
							end
							if child.ClipsDescendants then
								local sPos = child.AbsolutePosition
								local sSz = child.AbsoluteSize
								if sSz.X > 0 and sSz.Y > 0 then
									local l = sPos.X - 6
									local t = sPos.Y - 6
									local r = sPos.X + sSz.X + 6
									local b = sPos.Y + sSz.Y + 6
									nextMinX = nextMinX and math.max(nextMinX, l) or l
									nextMinY = nextMinY and math.max(nextMinY, t) or t
									nextMaxX = nextMaxX and math.min(nextMaxX, r) or r
									nextMaxY = nextMaxY and math.min(nextMaxY, b) or b
								end
							end
						end

						walk(child, nextMinX, nextMinY, nextMaxX, nextMaxY)
					end
				elseif child:IsA("UIStroke") then
					if child.Enabled and child.Transparency < 1 then
						nStroke = nStroke + 1
						strokeObjs[nStroke] = child
						strokeBases[nStroke] = child.Transparency
					end
				end
			end
		end

		walk(root, nil, nil, nil, nil)
		return {
			bgObjs = bgObjs, bgBases = bgBases, nBg = nBg,
			txtObjs = txtObjs, txtBases = txtBases, nTxt = nTxt,
			imgObjs = imgObjs, imgBases = imgBases, nImg = nImg,
			strokeObjs = strokeObjs, strokeBases = strokeBases, nStroke = nStroke,
			sbObjs = sbObjs, sbBases = sbBases, nSb = nSb
		}
	end

	local function applyFadeState(alpha, offX, offY, hideScale)
		contentWrapper.Position = UDim2.new(0.5, math.round(offX * alpha), 0.5, math.round(offY * alpha))
		local targetS = 1 - (1 - hideScale) * alpha
		ctx.IsZooming = (targetS ~= 1)
		if animScale.Scale ~= targetS then
			animScale.Scale = targetS
		end

		local ft = fadeTargets
		if not ft then return end

		local invAlpha = 1 - alpha
		local bgObjs, bgBases = ft.bgObjs, ft.bgBases
		for i = 1, ft.nBg do
			local obj = bgObjs[i]
			if obj.Parent then obj.BackgroundTransparency = alpha + bgBases[i] * invAlpha end
		end

		local txtObjs, txtBases = ft.txtObjs, ft.txtBases
		for i = 1, ft.nTxt do
			local obj = txtObjs[i]
			if obj.Parent then obj.TextTransparency = alpha + txtBases[i] * invAlpha end
		end

		local imgObjs, imgBases = ft.imgObjs, ft.imgBases
		for i = 1, ft.nImg do
			local obj = imgObjs[i]
			if obj.Parent then obj.ImageTransparency = alpha + imgBases[i] * invAlpha end
		end

		local strokeObjs, strokeBases = ft.strokeObjs, ft.strokeBases
		for i = 1, ft.nStroke do
			local obj = strokeObjs[i]
			if obj.Parent then obj.Transparency = alpha + strokeBases[i] * invAlpha end
		end

		local sbObjs, sbBases = ft.sbObjs, ft.sbBases
		for i = 1, ft.nSb do
			local obj = sbObjs[i]
			if obj.Parent then obj.ScrollBarImageTransparency = alpha + sbBases[i] * invAlpha end
		end
	end

	local function finishFade(isClosing)
		if fadeConn then fadeConn:Disconnect(); fadeConn = nil end
		if isClosing then
			wrapper.Visible = false
		end
		local ft = fadeTargets
		if ft then
			local bgObjs, bgBases = ft.bgObjs, ft.bgBases
			for i = 1, ft.nBg do
				if bgObjs[i].Parent then bgObjs[i].BackgroundTransparency = bgBases[i] end
			end
			local txtObjs, txtBases = ft.txtObjs, ft.txtBases
			for i = 1, ft.nTxt do
				if txtObjs[i].Parent then txtObjs[i].TextTransparency = txtBases[i] end
			end
			local imgObjs, imgBases = ft.imgObjs, ft.imgBases
			for i = 1, ft.nImg do
				if imgObjs[i].Parent then imgObjs[i].ImageTransparency = imgBases[i] end
			end
			local strokeObjs, strokeBases = ft.strokeObjs, ft.strokeBases
			for i = 1, ft.nStroke do
				if strokeObjs[i].Parent then strokeObjs[i].Transparency = strokeBases[i] end
			end
			local sbObjs, sbBases = ft.sbObjs, ft.sbBases
			for i = 1, ft.nSb do
				if sbObjs[i].Parent then sbObjs[i].ScrollBarImageTransparency = sbBases[i] end
			end
			fadeTargets = nil
		end
		contentWrapper.Position = UDim2.fromScale(0.5, 0.5)
		animScale.Scale = 1
		ctx.IsZooming = false
		ctx.SyncOpenPopups()
	end

	local function PlayFadeAnim(show)
		if not THEME.OpenCloseAnimation then
			if fadeConn then
				finishFade(not show)
			end
			ctx.IsZooming = false
			contentWrapper.Position = UDim2.fromScale(0.5, 0.5)
			animScale.Scale = 1
			wrapper.Visible = show
			ctx.SyncOpenPopups()
			return
		end

		local offX, offY, hideScale = getAnimHideTransform(THEME.CloseAnimation or 1)
		if show then
			targetFadeT = 0
			if not fadeConn then
				fadeTargets = collectFadeTargets(contentWrapper)
				fadeT = 1
				applyFadeState(1, offX, offY, hideScale)
				wrapper.Visible = true
			end
		else
			ctx.SyncOpenPopups()
			targetFadeT = 1
			if not fadeConn then
				fadeTargets = collectFadeTargets(contentWrapper)
				fadeT = 0
			end
		end

		if not fadeConn then
			fadeConn = RS.RenderStepped:Connect(function(dt)
				if not wrapper.Parent then
					if fadeConn then fadeConn:Disconnect(); fadeConn = nil end
					return
				end
				local step = dt / FADE_DURATION
				if targetFadeT == 1 then
					fadeT = math.min(1, fadeT + step)
				else
					fadeT = math.max(0, fadeT - step)
				end
				local alpha = fadeT * fadeT * (3 - 2 * fadeT)
				local curOffX, curOffY, curScale = getAnimHideTransform(THEME.CloseAnimation or 1)
				applyFadeState(alpha, curOffX, curOffY, curScale)
				if targetFadeT == 1 and fadeT >= 1 then
					finishFade(true)
				elseif targetFadeT == 0 and fadeT <= 0 then
					finishFade(false)
				end
			end)
		end
	end

	function ctx.ToggleUI()
		ctx.IsUIOpen = not ctx.IsUIOpen
		PlayFadeAnim(ctx.IsUIOpen)
	end

	ctx.TrackConnection(closeBtn.Activated:Connect(function()
		if isDestroyed then return end
		isDestroyed = true
		if ctx.ForceCloseRadial then ctx.ForceCloseRadial(true) end
		if Window.IsEditMode then CAS:UnbindAction("AxiomEditSink") end
		pcall(function() Window.ToggleEditMode(false) end)
		Window.CloseAllPopups(false)
		ctx.IsUIOpen = false
		PlayFadeAnim(false)
		task.delay(THEME.OpenCloseAnimation and 0.22 or 0.02, function()
			if fadeConn then fadeConn:Disconnect(); fadeConn = nil end
			for _, conn in ipairs(Window._connections) do
				if conn.Connected then conn:Disconnect() end
			end
			table.clear(Window._connections)
			table.clear(Window._openPopups)
			ctx.CleanupThemeSystem()
			if ctx.EditBlur then pcall(function() ctx.EditBlur:Destroy() end) end
			if ctx.RadialBlur then pcall(function() ctx.RadialBlur:Destroy() end) end
			pcall(function() screenGui:Destroy() end)
		end)
	end))

	ctx.TrackConnection(closeBtn.MouseEnter:Connect(function()
		if ctx.IsDraggingWindow then return end
		ctx.PlayTween(crossLine1, T_FAST, { BackgroundColor3 = THEME.CloseBtn })
		ctx.PlayTween(crossLine2, T_FAST, { BackgroundColor3 = THEME.CloseBtn })
	end))
	ctx.TrackConnection(closeBtn.MouseLeave:Connect(function()
		ctx.TweenTheme(crossLine1, "TextMuted", "BackgroundColor3", T_FAST)
		ctx.TweenTheme(crossLine2, "TextMuted", "BackgroundColor3", T_FAST)
	end))

	local mobileRadialBtn = nil
	if isMobile then
		local mtBtn = Instance.new("ImageButton")
		mtBtn.Size = UDim2.new(0, 40, 0, 40)
		mtBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		mtBtn.Position = UDim2.new(0.5, 0, 0, 30)
		mtBtn.Image = (logoIconId and logoIconId ~= "") and logoIconId or SEARCH_ICON_ID
		mtBtn.ZIndex = 999999
		mtBtn.Parent = screenGui
		ctx.ApplyTheme(mtBtn, "Sidebar", "BackgroundColor3")
		ctx.TrackClickGuard(mtBtn)
		local mtC = Instance.new("UICorner")
		mtC.CornerRadius = UDim.new(0, 10)
		mtC.Parent = mtBtn
		ctx.AttachStroke(mtBtn, "Always", "HUD", true)

		local mtMoved = false
		ctx.TrackConnection(mtBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				mtMoved = false
				local ds, sp = input.Position, mtBtn.Position
				ctx.StartDrag(input.UserInputType, function(mi)
					local d = mi.Position - ds
					if d.Magnitude > 5 then mtMoved = true end
					mtBtn.Position = UDim2.new(sp.X.Scale, math.round(sp.X.Offset + d.X), sp.Y.Scale, math.round(sp.Y.Offset + d.Y))
				end)
			end
		end))
		ctx.TrackConnection(mtBtn.Activated:Connect(function()
			if not mtMoved then ctx.ToggleUI() end
		end))

		local mrBtn = Instance.new("TextButton")
		mrBtn.Size = UDim2.new(0, 40, 0, 40)
		mrBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		mrBtn.Position = UDim2.new(0.5, 50, 0, 30)
		mrBtn.AutoButtonColor = false
		mrBtn.Text = "◎"
		mrBtn.TextSize = 20
		mrBtn.Visible = ctx.RadialEnabled
		mrBtn.ZIndex = 999999
		mrBtn.Parent = screenGui
		ctx.ApplyTheme(mrBtn, "Sidebar", "BackgroundColor3")
		ctx.ApplyTheme(mrBtn, "Accent", "TextColor3")
		ctx.TrackClickGuard(mrBtn)
		local mrC = Instance.new("UICorner")
		mrC.CornerRadius = UDim.new(0, 10)
		mrC.Parent = mrBtn
		ctx.AttachStroke(mrBtn, "Always", "HUD", true)
		mobileRadialBtn = mrBtn

		local mrMoved = false
		ctx.TrackConnection(mrBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				mrMoved = false
				local ds, sp = input.Position, mrBtn.Position
				ctx.StartDrag(input.UserInputType, function(mi)
					local d = mi.Position - ds
					if d.Magnitude > 5 then mrMoved = true end
					mrBtn.Position = UDim2.new(sp.X.Scale, math.round(sp.X.Offset + d.X), sp.Y.Scale, math.round(sp.Y.Offset + d.Y))
				end)
			end
		end))
		ctx.TrackConnection(mrBtn.Activated:Connect(function()
			if not mrMoved and ctx.ToggleRadial then ctx.ToggleRadial() end
		end))
	end
	ctx.MobileRadialBtn = mobileRadialBtn

	function Window:CreateTab(tabConfig, legacyIcon, legacyIsSettings)
		local name, icon, isSettings
		if type(tabConfig) == "table" then
			name = tabConfig.Name or "Tab"
			icon = tabConfig.Icon
			isSettings = tabConfig.IsSettings or false
		else
			name = tostring(tabConfig or "Tab")
			icon = legacyIcon
			isSettings = legacyIsSettings or false
		end

		local tabData = {
			Name = name,
			IsSettings = isSettings,
			_syncCallbacks = {},
			_needsSync = false,
			_blocks = {}
		}
		function tabData:_registerSync(fn)
			table.insert(tabData._syncCallbacks, fn)
		end
		function tabData:_flushSync()
			if not tabData._needsSync then return end
			tabData._needsSync = false
			for i = 1, #tabData._syncCallbacks do
				tabData._syncCallbacks[i]()
			end
			if tabData._syncColumns then
				tabData._syncColumns()
			end
		end

		local iconAsset = parseAsset(icon)
		local hasIcon = (iconAsset and iconAsset ~= "")
		local isCollapsed = (ctx.CurrentSidebarWidth < 115)
		tabData.IconAsset = iconAsset

		local tabButton = Instance.new("TextButton")
		tabButton.Name = "TabButton_" .. name
		tabButton.Size = isCollapsed and UDim2.new(0, 36, 0, 36) or UDim2.new(1, -4, 0, 26)
		tabButton.AutoButtonColor = false
		tabButton.Text = ""
		tabButton.BackgroundTransparency = 1
		tabButton.BorderSizePixel = 0
		tabButton.LayoutOrder = isSettings and 9999 or (#Window.Tabs + 1)
		tabButton.Parent = tabList
		ctx.TrackClickGuard(tabButton)

		local tabStroke = Instance.new("UIStroke")
		tabStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		tabStroke.Thickness = 1
		tabStroke.Transparency = 1
		tabStroke.Enabled = false
		tabStroke.Parent = tabButton
		ctx.ApplyTheme(tabStroke, "Outlines", "Color")

		local tbC = Instance.new("UICorner")
		tbC.Parent = tabButton
		ctx.RegisterCorner(tbC, "Element")

		local tabBtnPadding = Instance.new("UIPadding")
		tabBtnPadding.PaddingLeft = isCollapsed and UDim.new(0, 0) or UDim.new(0, 15)
		tabBtnPadding.PaddingRight = isCollapsed and UDim.new(0, 0) or UDim.new(0, 15)
		tabBtnPadding.Parent = tabButton

		local tabLayout = Instance.new("UIListLayout")
		tabLayout.FillDirection = Enum.FillDirection.Horizontal
		tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		tabLayout.HorizontalAlignment = isCollapsed and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left
		tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
		tabLayout.Padding = UDim.new(0, 10)
		tabLayout.Parent = tabButton

		local tabIconLabel, tabLetterLabel
		if hasIcon then
			tabIconLabel = Instance.new("ImageLabel")
			tabIconLabel.Size = isCollapsed and UDim2.new(0, 30, 0, 30) or UDim2.new(0, 18, 0, 18)
			tabIconLabel.BackgroundTransparency = 1
			tabIconLabel.Image = iconAsset
			tabIconLabel.LayoutOrder = 1
			tabIconLabel.Parent = tabButton
			ctx.ApplyTheme(tabIconLabel, "TextMuted", "ImageColor3")
		else
			tabLetterLabel = Instance.new("TextLabel")
			tabLetterLabel.Size = isCollapsed and UDim2.new(0, 30, 0, 30) or UDim2.new(0, 18, 0, 18)
			tabLetterLabel.BackgroundTransparency = 1
			tabLetterLabel.TextSize = isCollapsed and 24 or 14
			tabLetterLabel.Text = getFirstChar(name)
			tabLetterLabel.LayoutOrder = 1
			tabLetterLabel.Visible = isCollapsed
			tabLetterLabel.Parent = tabButton
			ctx.ApplyTheme(tabLetterLabel, "TextMuted", "TextColor3")
			ctx.ApplyTheme(tabLetterLabel, "TextFont", "Font")
		end

		local tabBtnTitle = Instance.new("TextLabel")
		tabBtnTitle.AutomaticSize = Enum.AutomaticSize.X
		tabBtnTitle.Size = UDim2.new(0, 0, 1, 0)
		tabBtnTitle.BackgroundTransparency = 1
		tabBtnTitle.TextSize = 12
		tabBtnTitle.TextXAlignment = Enum.TextXAlignment.Left
		tabBtnTitle.Text = name
		tabBtnTitle.TextTruncate = Enum.TextTruncate.AtEnd
		tabBtnTitle.Visible = not isCollapsed
		tabBtnTitle.LayoutOrder = 2
		tabBtnTitle.Parent = tabButton
		ctx.ApplyTheme(tabBtnTitle, "TextMuted", "TextColor3")
		ctx.ApplyTheme(tabBtnTitle, "TextFont", "Font")

		local page = Instance.new("Frame")
		page.Name = "Page_" .. name
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.Visible = false
		page.Parent = pagesFolder

		local _, leftColumn, rightColumn, syncTabColumns = createColumnsContainer(page)
		tabData._syncColumns = syncTabColumns

		tabData.Button, tabData.Stroke, tabData.Label = tabButton, tabStroke, tabBtnTitle
		tabData.Icon, tabData.LetterLabel, tabData.Page = tabIconLabel, tabLetterLabel, page
		tabData.Padding, tabData.Layout = tabBtnPadding, tabLayout

		function tabData:SetTitle(newTitle)
			tabData.Name = newTitle
			tabBtnTitle.Text = newTitle
			if tabLetterLabel then tabLetterLabel.Text = getFirstChar(newTitle) end
		end

		local function activateTab()
			if Window.CurrentTab == tabData then return end
			if searchInput and searchInput.Text ~= "" then searchInput.Text = "" end

			local prevTab = Window.CurrentTab
			Window.CurrentTab = tabData
			local isTopOrBottom = (ctx.SIDEBAR_STATE.Position == "Top" or ctx.SIDEBAR_STATE.Position == "Bottom")
			local collapsedNow = (ctx.CurrentSidebarWidth < 115) or isTopOrBottom

			if prevTab then
				local fadeStrokeOut = ctx.PlayTween(prevTab.Stroke, T_SMOOTH, { Transparency = 1 })
				fadeStrokeOut.Completed:Once(function()
					if Window.CurrentTab ~= prevTab and prevTab.Stroke and prevTab.Stroke.Parent then
						prevTab.Stroke.Enabled = false
					end
				end)
				ctx.TweenTheme(prevTab.Stroke, "Outlines", "Color", T_SMOOTH)
				ctx.TweenTheme(prevTab.Label, "TextMuted", "TextColor3", T_MED)
				if prevTab.Icon then ctx.TweenTheme(prevTab.Icon, "TextMuted", "ImageColor3", T_MED) end
				if prevTab.LetterLabel then ctx.TweenTheme(prevTab.LetterLabel, "TextMuted", "TextColor3", T_MED) end
				ctx.PlayTween(prevTab.Padding, T_SMOOTH, { PaddingLeft = UDim.new(0, collapsedNow and 0 or 15) })
				prevTab.Page.Visible = false
			end

			tabStroke.Enabled = true
			ctx.PlayTween(tabStroke, T_SMOOTH, { Transparency = 0 })
			ctx.TweenTheme(tabStroke, "Accent", "Color", T_SMOOTH)
			ctx.TweenTheme(tabBtnTitle, "Text", "TextColor3", T_MED)
			if tabIconLabel then ctx.TweenTheme(tabIconLabel, "Accent", "ImageColor3", T_MED) end
			if tabLetterLabel then ctx.TweenTheme(tabLetterLabel, "Accent", "TextColor3", T_MED) end
			ctx.PlayTween(tabBtnPadding, T_SMOOTH, { PaddingLeft = UDim.new(0, collapsedNow and 0 or 22) })

			page.Position = UDim2.new(0, 0, 0, 12)
			page.Visible = true
			tabData:_flushSync()
			task.defer(function()
				if page.Parent and page.Visible then
					tabData:_flushSync()
					ctx.SyncOpenPopups()
				end
			end)
			ctx.SyncOpenPopups()
			ctx.PlayTween(page, T_MED, { Position = UDim2.new(0, 0, 0, 0) })
		end

		ctx.TrackConnection(tabButton.MouseEnter:Connect(function()
			if ctx.IsDraggingWindow then return end
			if Window.CurrentTab ~= tabData then
				ctx.TweenTheme(tabBtnTitle, "Text", "TextColor3", T_FAST)
			end
		end))
		ctx.TrackConnection(tabButton.MouseLeave:Connect(function()
			if Window.CurrentTab ~= tabData then
				ctx.TweenTheme(tabBtnTitle, "TextMuted", "TextColor3", T_FAST)
			end
		end))
		ctx.TrackConnection(tabButton.MouseButton1Click:Connect(activateTab))

		function tabData:CreateBlock(blockConfig, overrideParent)
			local bName = blockConfig.Name or "Block"
			local bSide = blockConfig.Side or "Left"
			local bIcon = parseAsset(blockConfig.Icon)
			local variants = blockConfig.Variants
			local originalParent = overrideParent or ((bSide == "Right") and rightColumn or leftColumn)

			local blockKey = bName
			if variants and type(variants) == "table" and #variants > 0 then
				local parts = {}
				for _, vd in ipairs(variants) do table.insert(parts, tostring(vd.Name or "Tab")) end
				blockKey = table.concat(parts, "|")
			end
			local blockId = name .. "~" .. blockKey

			local blockAnchor = Instance.new("Frame")
			blockAnchor.Size = UDim2.new(1, 0, 0, 0)
			blockAnchor.AutomaticSize = Enum.AutomaticSize.Y
			blockAnchor.BackgroundTransparency = 1
			blockAnchor.Parent = originalParent

			local dummyCard = Instance.new("Frame")
			dummyCard.Size = UDim2.new(1, 0, 0, 24)
			dummyCard.Visible = false
			dummyCard.Parent = blockAnchor
			ctx.ApplyTheme(dummyCard, "Card", "BackgroundColor3")
			ctx.ApplyTheme(dummyCard, "CardTrans", "BackgroundTransparency")
			local dcC = Instance.new("UICorner")
			dcC.Parent = dummyCard
			ctx.RegisterCorner(dcC, "Element")
			ctx.AttachStroke(dummyCard, "Block", "Element")

			local dummyTitle = Instance.new("TextLabel")
			dummyTitle.Size = UDim2.new(1, -40, 1, 0)
			dummyTitle.Position = UDim2.new(0, 14, 0, 0)
			dummyTitle.BackgroundTransparency = 1
			dummyTitle.Text = bName
			dummyTitle.TextSize = 12
			dummyTitle.TextXAlignment = Enum.TextXAlignment.Left
			dummyTitle.Parent = dummyCard
			ctx.ApplyTheme(dummyTitle, "TextMuted", "TextColor3")
			ctx.ApplyTheme(dummyTitle, "TextFont", "Font")

			local dummyReturnBtn = Instance.new("ImageButton")
			dummyReturnBtn.Size = UDim2.new(0, 22, 0, 22)
			dummyReturnBtn.AnchorPoint = Vector2.new(1, 0.5)
			dummyReturnBtn.Position = UDim2.new(1, -10, 0.5, 0)
			dummyReturnBtn.BackgroundTransparency = 1
			dummyReturnBtn.Image = CHEVRON_DOWN_ICON_ID
			dummyReturnBtn.Rotation = 90
			dummyReturnBtn.Parent = dummyCard
			ctx.ApplyTheme(dummyReturnBtn, "TextMuted", "ImageColor3")
			ctx.TrackClickGuard(dummyReturnBtn)

			local isDetached = false
			local isInRadial = false
			local radialScaleOverride = uiScaleValue
			local onRadialBlockResized = nil
			local onRadialDragStart = nil
			local savedRadialState = nil

			local blockContainer = Instance.new("Frame")
			blockContainer.Name = bName .. "_Block"
			blockContainer.Size = UDim2.new(1, 0, 0, 40)
			blockContainer.ZIndex = 100
			blockContainer.Active = false
			blockContainer.Parent = blockAnchor
			ctx.ApplyTheme(blockContainer, "Card", "BackgroundColor3")
			ctx.ApplyTheme(blockContainer, "CardTrans", "BackgroundTransparency")
			local bcC = Instance.new("UICorner")
			bcC.Parent = blockContainer
			ctx.RegisterCorner(bcC, "Element")
			local blockStroke, blockDoubleItem = ctx.AttachStroke(blockContainer, "Block", "Element", true, function()
				return isDetached or isInRadial
			end)

			local blockInner = Instance.new("Frame")
			blockInner.Name = "BlockInner"
			blockInner.Size = UDim2.new(1, 0, 0, 0)
			blockInner.AutomaticSize = Enum.AutomaticSize.Y
			blockInner.BackgroundTransparency = 1
			blockInner.ZIndex = 101
			blockInner.Parent = blockContainer

			local blockPadding = Instance.new("UIPadding")
			blockPadding.PaddingTop, blockPadding.PaddingBottom, blockPadding.PaddingLeft, blockPadding.PaddingRight = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 8)
			blockPadding.Parent = blockInner

			local blockLayout = Instance.new("UIListLayout")
			blockLayout.FillDirection = Enum.FillDirection.Vertical
			blockLayout.SortOrder = Enum.SortOrder.LayoutOrder
			blockLayout.Padding = UDim.new(0, 4)
			blockLayout.Parent = blockInner

			local detachBtn = Instance.new("ImageButton")
			detachBtn.Size = UDim2.new(0, 22, 0, 22)
			detachBtn.AnchorPoint = Vector2.new(1, 0.5)
			detachBtn.Position = UDim2.new(1, 0, 0.5, 0)
			detachBtn.BackgroundTransparency = 1
			detachBtn.Image = CHEVRON_DOWN_ICON_ID
			detachBtn.Rotation = -90
			ctx.ApplyTheme(detachBtn, "Text", "ImageColor3")
			ctx.TrackClickGuard(detachBtn)

			local radialGrip = Instance.new("Frame")
			radialGrip.Name = "RadialDragGrip"
			radialGrip.Size = UDim2.new(0, 16, 0, 16)
			radialGrip.AnchorPoint = Vector2.new(1, 0.5)
			radialGrip.Position = UDim2.new(1, -2, 0.5, 0)
			radialGrip.BackgroundTransparency = 1
			radialGrip.Visible = false
			radialGrip.ZIndex = 104
			for gx = 0, 1 do
				for gy = 0, 2 do
					local dot = Instance.new("Frame")
					dot.Size = UDim2.fromOffset(2, 2)
					dot.Position = UDim2.fromOffset(4 + gx * 5, 3 + gy * 4)
					dot.BorderSizePixel = 0
					dot.ZIndex = 104
					dot.Parent = radialGrip
					ctx.ApplyTheme(dot, "TextMuted", "BackgroundColor3")
					local dc = Instance.new("UICorner")
					dc.CornerRadius = UDim.new(1, 0)
					dc.Parent = dot
				end
			end

			local radialDragTrigger = Instance.new("TextButton")
			radialDragTrigger.Name = "RadialHeaderDrag"
			radialDragTrigger.BackgroundTransparency = 1
			radialDragTrigger.Text = ""
			radialDragTrigger.AutoButtonColor = false
			radialDragTrigger.Visible = false
			radialDragTrigger.ZIndex = 105

			ctx.TrackConnection(radialDragTrigger.InputBegan:Connect(function(input)
				if not isInRadial or not onRadialDragStart then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					ctx.MarkClickGuarded()
					onRadialDragStart(input)
				end
			end))

			local function syncBlockSize(force)
				if ctx.IsZooming or not blockInner.Parent then return end
				if isInRadial then
					local h = math.max(30, math.round(blockInner.AbsoluteSize.Y / radialScaleOverride))
					if blockContainer.Size.X.Scale ~= 1 or blockContainer.Size.X.Offset ~= 0 or blockContainer.Size.Y.Scale ~= 0 or blockContainer.Size.Y.Offset ~= h then
						blockContainer.Size = UDim2.new(1, 0, 0, h)
						if onRadialBlockResized then
							onRadialBlockResized()
						end
					end
					return
				end
				if not force and not isDetached and not page.Visible then
					tabData._needsSync = true
					return
				end
				local activeScale = isDetached and 1 or uiScaleValue
				local h = math.max(30, math.round(blockInner.AbsoluteSize.Y / activeScale))
				if isDetached then
					blockContainer.Size = UDim2.new(0, blockContainer.Size.X.Offset, 0, h)
				else
					blockContainer.Size = UDim2.new(1, 0, 0, h)
					if tabData._syncColumns then
						tabData._syncColumns()
						task.defer(tabData._syncColumns)
					end
				end
			end
			tabData:_registerSync(function() syncBlockSize(true) end)
			ctx.TrackConnection(blockInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() syncBlockSize(false) end))
			task.defer(function() syncBlockSize(true) end)

			local function syncDetachedStroke()
				if isInRadial then
					blockStroke.Enabled = true
				elseif isDetached then
					blockStroke.Enabled = THEME.MainOutlineEnabled or (THEME.InternalOutlines == "Only Blocks" or THEME.InternalOutlines == "All")
				else
					blockStroke.Enabled = (THEME.InternalOutlines == "Only Blocks" or THEME.InternalOutlines == "All")
				end
				ctx.SyncDoubleOutline(blockDoubleItem)
			end

			local function setInRadialState(enable, newParent, newScale, resizeCb, dragStartCb)
				if enable then
					if not isInRadial then
						savedRadialState = {
							Parent = blockContainer.Parent,
							Position = blockContainer.Position,
							Size = blockContainer.Size,
							ZIndex = blockContainer.ZIndex,
							Active = blockContainer.Active,
							DetachVis = detachBtn.Visible
						}
					end
					isInRadial = true
					radialScaleOverride = newScale or uiScaleValue
					onRadialBlockResized = resizeCb
					onRadialDragStart = dragStartCb
					blockContainer:SetAttribute("IsInRadial", true)
					detachBtn.Visible = false
					radialGrip.Visible = true
					radialDragTrigger.Visible = true
					blockContainer.Active = true
					blockContainer.ZIndex = (newParent and newParent.ZIndex or 50020) + 1
					blockContainer.Position = UDim2.new(0, 0, 0, 0)
					blockContainer.Parent = newParent
					ctx.ApplyTheme(blockContainer, "Background", "BackgroundColor3")
					ctx.ApplyTheme(blockContainer, "BackgroundTrans", "BackgroundTransparency")
					if not isDetached then
						dummyCard.Visible = true
					end
					syncDetachedStroke()
					syncBlockSize(true)
				else
					if not isInRadial then return end
					isInRadial = false
					onRadialBlockResized = nil
					onRadialDragStart = nil
					blockContainer:SetAttribute("IsInRadial", nil)
					radialGrip.Visible = false
					radialDragTrigger.Visible = false
					blockStroke.Thickness = 1
					ctx.ApplyTheme(blockStroke, "Outlines", "Color")
					local st = savedRadialState
					savedRadialState = nil
					if st then
						detachBtn.Visible = st.DetachVis
						blockContainer.Active = st.Active
						blockContainer.ZIndex = st.ZIndex
						blockContainer.Parent = st.Parent
						blockContainer.Position = st.Position
						blockContainer.Size = st.Size
					else
						detachBtn.Visible = true
						blockContainer.Parent = blockAnchor
						blockContainer.Position = UDim2.new(0, 0, 0, 0)
					end
					if isDetached then
						ctx.ApplyTheme(blockContainer, "Background", "BackgroundColor3")
						ctx.ApplyTheme(blockContainer, "HUDTransparency", "BackgroundTransparency")
					else
						dummyCard.Visible = false
						ctx.ApplyTheme(blockContainer, "Card", "BackgroundColor3")
						ctx.ApplyTheme(blockContainer, "CardTrans", "BackgroundTransparency")
					end
					syncDetachedStroke()
					syncBlockSize(true)
				end
			end

			table.insert(tabData._blocks, {
				Name = bName,
				Side = bSide,
				Container = blockContainer,
				Inner = blockInner,
				Stroke = blockStroke,
				SetInRadial = setInRadialState,
				SyncStroke = syncDetachedStroke
			})

			local function setDetachedState(targetState, customPos)
				if isInRadial then return end
				if isDetached == targetState then
					if isDetached and customPos then
						blockContainer.Position = customPos
						if #Window._openPopups > 0 then ctx.SyncOpenPopups() end
					end
					return
				end
				isDetached = targetState
				blockContainer.Active = isDetached
				blockContainer:SetAttribute("IsDetached", isDetached)

				if isDetached then
					local absPos = blockContainer.AbsolutePosition
					local absW = blockContainer.AbsoluteSize.X
					if absW < 40 then
						absW = math.max(200, math.floor((wrapper.Size.X.Offset - ctx.CurrentSidebarWidth - 42) / 2))
					end
					blockContainer.Size = UDim2.new(0, math.round(absW), 0, math.max(40, math.round(blockInner.AbsoluteSize.Y / uiScaleValue)))
					blockContainer.Position = customPos or UDim2.new(0, math.round(absPos.X), 0, math.round(absPos.Y + 15))
					blockContainer.Parent = screenGui

					ctx.ApplyTheme(blockContainer, "Background", "BackgroundColor3")
					ctx.ApplyTheme(blockContainer, "HUDTransparency", "BackgroundTransparency")
					syncDetachedStroke()
					dummyCard.Visible = true
					ctx.TweenTheme(detachBtn, "TextMuted", "ImageColor3", T_FAST)
					ctx.PlayTween(detachBtn, T_FAST, { Rotation = 90 })
				else
					blockContainer.Size = UDim2.new(1, 0, 0, math.max(40, math.round(blockInner.AbsoluteSize.Y / uiScaleValue)))
					blockContainer.Position = UDim2.new(0, 0, 0, 0)
					blockContainer.Parent = blockAnchor
					ctx.ApplyTheme(blockContainer, "Card", "BackgroundColor3")
					ctx.ApplyTheme(blockContainer, "CardTrans", "BackgroundTransparency")
					syncDetachedStroke()
					dummyCard.Visible = false
					ctx.TweenTheme(detachBtn, "Text", "ImageColor3", T_FAST)
					ctx.PlayTween(detachBtn, T_FAST, { Rotation = -90 })
				end
				tabData:_flushSync()
				ctx.SyncOpenPopups()
			end

			local function attachDragTrigger(trigger)
				ctx.TrackConnection(trigger.InputBegan:Connect(function(input)
					if not isDetached or isInRadial then return end
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						ctx.MarkClickGuarded()
						local dragStart, startPos = input.Position, blockContainer.Position
						ctx.StartDrag(input.UserInputType, function(moveInput)
							local delta = moveInput.Position - dragStart
							blockContainer.Position = UDim2.new(startPos.X.Scale, math.round(startPos.X.Offset + delta.X), startPos.Y.Scale, math.round(startPos.Y.Offset + delta.Y))
							if #Window._openPopups > 0 then ctx.SyncOpenPopups() end
						end)
					end
				end))
			end

			ctx.TrackConnection(detachBtn.MouseButton1Click:Connect(function() setDetachedState(not isDetached) end))
			ctx.TrackConnection(dummyReturnBtn.MouseButton1Click:Connect(function() setDetachedState(false) end))

			if not isSettings then
				Window._detachedBlocks[blockId] = {
					GetState = function()
						local p = blockContainer.Position
						return {
							Detached = isDetached,
							Position = isDetached and { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset } or nil
						}
					end,
					SetState = function(st)
						if type(st) == "table" and st.Detached then
							local pos = (type(st.Position) == "table" and #st.Position == 4) and UDim2.new(st.Position[1], st.Position[2], st.Position[3], st.Position[4]) or nil
							setDetachedState(true, pos)
						else
							setDetachedState(false)
						end
					end,
					SyncStroke = syncDetachedStroke
				}
			end

			local blockOwnerInfo = {
				OwnerPage = page,
				IsEditor = false,
				IsDetachedCheck = function() return isDetached or isInRadial end,
				MarkDirty = function() tabData._needsSync = true end,
				RegisterSync = function(fn) tabData:_registerSync(fn) end
			}

			if variants and type(variants) == "table" and #variants > 1 then
				local headerWrapper = Instance.new("Frame")
				headerWrapper.Size = UDim2.new(1, 0, 0, 22)
				headerWrapper.BackgroundTransparency = 1
				headerWrapper.LayoutOrder = 0
				headerWrapper.Parent = blockInner
				attachDragTrigger(headerWrapper)
				detachBtn.Parent = headerWrapper
				radialGrip.Parent = headerWrapper
				radialDragTrigger.Size = UDim2.fromOffset(22, 22)
				radialDragTrigger.AnchorPoint = Vector2.new(1, 0.5)
				radialDragTrigger.Position = UDim2.new(1, 0, 0.5, 0)
				radialDragTrigger.Parent = headerWrapper

				local tabsContainer = Instance.new("Frame")
				tabsContainer.Size = UDim2.new(1, -28, 1, 0)
				tabsContainer.BackgroundTransparency = 1
				tabsContainer.Parent = headerWrapper

				local gap = 4
				local totalGaps = gap * (#variants - 1)
				local hl = Instance.new("UIListLayout")
				hl.FillDirection = Enum.FillDirection.Horizontal
				hl.SortOrder = Enum.SortOrder.LayoutOrder
				hl.Padding = UDim.new(0, gap)
				hl.Parent = tabsContainer

				local blockDivider = Instance.new("Frame")
				blockDivider.Size = UDim2.new(1, 0, 0, 1)
				blockDivider.BorderSizePixel = 0
				blockDivider.LayoutOrder = 1
				blockDivider.Parent = blockInner
				ctx.ApplyTheme(blockDivider, "Outlines", "BackgroundColor3")

				local activeIndex = 1
				local contentContainers, apis, tabs = {}, {}, {}

				local function updateVariantTabTexts()
					if ctx.IsZooming then return end
					if not isDetached and not isInRadial and not page.Visible then
						tabData._needsSync = true
						return
					end
					local sc = ((not isDetached or isInRadial) and isMobile) and 0.65 or 1
					for _, tData in ipairs(tabs) do
						local maxW = (tData.Btn.AbsoluteSize.X / sc) - (tData.HasIcon and 24 or 8) - 14
						local font = Enum.Font[THEME.TextFont] or Enum.Font.Gotham
						tData.Label.Text = truncateTwoDots(tData.RawName, font, tData.Label.TextSize, math.max(0, maxW))
					end
				end
				tabData:_registerSync(updateVariantTabTexts)

				for i, vData in ipairs(variants) do
					local vName = vData.Name or ("Tab " .. i)
					local vIcon = parseAsset(vData.Icon)

					local tabBtn = Instance.new("TextButton")
					tabBtn.Size = UDim2.new(1 / #variants, -(totalGaps / #variants), 1, 0)
					tabBtn.BackgroundTransparency = 1
					tabBtn.AutoButtonColor = false
					tabBtn.Text = ""
					tabBtn.LayoutOrder = i
					tabBtn.Parent = tabsContainer
					ctx.TrackClickGuard(tabBtn)
					attachDragTrigger(tabBtn)

					local suppressVariantClick = false
					ctx.TrackConnection(tabBtn.InputBegan:Connect(function(input)
						if not isInRadial or not onRadialDragStart then return end
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							local pressStart = input.Position
							local startedDrag = false
							suppressVariantClick = false
							local moveConn, endConn
							moveConn = UIS.InputChanged:Connect(function(moveInput)
								if not startedDrag and (moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch) then
									if (moveInput.Position - pressStart).Magnitude > 6 then
										startedDrag = true
										suppressVariantClick = true
										if moveConn then moveConn:Disconnect(); moveConn = nil end
										if onRadialDragStart then
											onRadialDragStart(input)
										end
									end
								end
							end)
							endConn = UIS.InputEnded:Connect(function(endInput)
								if endInput.UserInputType == input.UserInputType or endInput.UserInputType == Enum.UserInputType.Touch or endInput.UserInputType == Enum.UserInputType.MouseButton1 then
									if moveConn then moveConn:Disconnect(); moveConn = nil end
									if endConn then endConn:Disconnect(); endConn = nil end
									if startedDrag then
										task.defer(function()
											suppressVariantClick = false
										end)
									end
								end
							end)
						end
					end))

					local tbC2 = Instance.new("UICorner")
					tbC2.Parent = tabBtn
					ctx.RegisterCorner(tbC2, "Element")

					local tStroke = Instance.new("UIStroke")
					tStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					tStroke.Thickness = 1
					tStroke.Transparency = (i == 1) and 0 or 1
					tStroke.Enabled = (i == 1)
					tStroke.Parent = tabBtn
					ctx.ApplyTheme(tStroke, "Outlines", "Color")

					local tPad = Instance.new("UIPadding")
					tPad.PaddingLeft, tPad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6)
					tPad.Parent = tabBtn

					local bl = Instance.new("UIListLayout")
					bl.FillDirection = Enum.FillDirection.Horizontal
					bl.HorizontalAlignment = Enum.HorizontalAlignment.Center
					bl.VerticalAlignment = Enum.VerticalAlignment.Center
					bl.SortOrder = Enum.SortOrder.LayoutOrder
					bl.Padding = UDim.new(0, 6)
					bl.Parent = tabBtn

					local tIcon
					if vIcon and vIcon ~= "" then
						tIcon = Instance.new("ImageLabel")
						tIcon.Size = UDim2.new(0, 14, 0, 14)
						tIcon.BackgroundTransparency = 1
						tIcon.Image = vIcon
						tIcon.Parent = tabBtn
						ctx.ApplyTheme(tIcon, i == 1 and "Text" or "TextMuted", "ImageColor3")
					end

					local tLabel = Instance.new("TextLabel")
					tLabel.AutomaticSize = Enum.AutomaticSize.X
					tLabel.Size = UDim2.new(0, 0, 1, 0)
					tLabel.BackgroundTransparency = 1
					tLabel.TextSize = 12
					tLabel.TextTruncate = Enum.TextTruncate.AtEnd
					tLabel.Text = vName
					tLabel.Parent = tabBtn
					ctx.ApplyTheme(tLabel, i == 1 and "Text" or "TextMuted", "TextColor3")
					ctx.ApplyTheme(tLabel, i == 1 and "TextFont" or "SubtextFont", "Font")

					tabs[i] = { Btn = tabBtn, Stroke = tStroke, Label = tLabel, Icon = tIcon, RawName = vName, HasIcon = (vIcon and vIcon ~= "") }

					local contentFrame = Instance.new("Frame")
					contentFrame.Size = UDim2.new(1, 0, 0, 0)
					contentFrame.AutomaticSize = Enum.AutomaticSize.Y
					contentFrame.BackgroundTransparency = 1
					contentFrame.Visible = (i == 1)
					contentFrame.LayoutOrder = 2
					contentFrame.Parent = blockInner
					contentContainers[i] = contentFrame

					local cLayout = Instance.new("UIListLayout")
					cLayout.FillDirection = Enum.FillDirection.Vertical
					cLayout.SortOrder = Enum.SortOrder.LayoutOrder
					cLayout.Padding = UDim.new(0, 4)
					cLayout.Parent = contentFrame
					local cPad = Instance.new("UIPadding")
					cPad.PaddingTop = UDim.new(0, 4)
					cPad.Parent = contentFrame

					ctx.TrackConnection(tabBtn.MouseButton1Click:Connect(function()
						if suppressVariantClick then
							suppressVariantClick = false
							return
						end
						if activeIndex == i then return end
						Window.CloseAllPopups(false)

						local oldIdx = activeIndex
						local oldTab = tabs[oldIdx]
						if oldTab then
							local sOut = ctx.PlayTween(oldTab.Stroke, T_MED, { Transparency = 1 })
							sOut.Completed:Once(function()
								if activeIndex ~= oldIdx and oldTab.Stroke and oldTab.Stroke.Parent then
									oldTab.Stroke.Enabled = false
								end
							end)
							if oldTab.Icon then ctx.TweenTheme(oldTab.Icon, "TextMuted", "ImageColor3", T_FAST) end
							ctx.TweenTheme(oldTab.Label, "TextMuted", "TextColor3", T_FAST)
							ctx.ApplyTheme(oldTab.Label, "SubtextFont", "Font")
						end
						contentContainers[oldIdx].Visible = false

						activeIndex = i
						local newTab = tabs[i]
						if newTab then
							newTab.Stroke.Enabled = true
							ctx.PlayTween(newTab.Stroke, T_MED, { Transparency = 0 })
							if newTab.Icon then ctx.TweenTheme(newTab.Icon, "Text", "ImageColor3", T_FAST) end
							ctx.TweenTheme(newTab.Label, "Text", "TextColor3", T_FAST)
							ctx.ApplyTheme(newTab.Label, "TextFont", "Font")
						end
						local targetFrame = contentContainers[activeIndex]
						targetFrame.Visible = true
						tabData._needsSync = true
						tabData:_flushSync()
						syncBlockSize(true)
						ctx.SyncOpenPopups()
						task.defer(function()
							if targetFrame.Parent and targetFrame.Visible then
								tabData._needsSync = true
								tabData:_flushSync()
								syncBlockSize(true)
								if isInRadial and onRadialBlockResized then
									onRadialBlockResized()
								end
								ctx.SyncOpenPopups()
							end
						end)
						RS.Heartbeat:Once(function()
							if targetFrame.Parent and targetFrame.Visible then
								syncBlockSize(true)
								if isInRadial and onRadialBlockResized then
									onRadialBlockResized()
								end
							end
						end)
					end))

					local bObj = buildElementAPI(ctx, contentFrame, vName, vIcon, bSide, name, tabData.IsSettings, blockOwnerInfo)
					function bObj:SetTitle(newTitle) tabs[i].RawName = newTitle; updateVariantTabTexts() end
					apis[i] = bObj
				end

				ctx.TrackConnection(tabsContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateVariantTabTexts))
				task.defer(updateVariantTabTexts)
				return unpack(apis)
			else
				local header = Instance.new("Frame")
				header.Size = UDim2.new(1, 0, 0, 22)
				header.BackgroundTransparency = 1
				header.LayoutOrder = 0
				header.Parent = blockInner
				attachDragTrigger(header)
				detachBtn.Parent = header
				radialGrip.Parent = header
				radialDragTrigger.Size = UDim2.fromScale(1, 1)
				radialDragTrigger.AnchorPoint = Vector2.new(0, 0)
				radialDragTrigger.Position = UDim2.new(0, 0, 0, 0)
				radialDragTrigger.Parent = header

				local titleContainer = Instance.new("Frame")
				titleContainer.Size = UDim2.new(1, -22, 1, 0)
				titleContainer.BackgroundTransparency = 1
				titleContainer.Parent = header

				local hl = Instance.new("UIListLayout")
				hl.FillDirection = Enum.FillDirection.Horizontal
				hl.VerticalAlignment = Enum.VerticalAlignment.Center
				hl.SortOrder = Enum.SortOrder.LayoutOrder
				hl.Padding = UDim.new(0, 8)
				hl.Parent = titleContainer

				local blockIconLabel
				if bIcon and bIcon ~= "" then
					blockIconLabel = Instance.new("ImageLabel")
					blockIconLabel.Size = UDim2.new(0, 22, 0, 22)
					blockIconLabel.BackgroundTransparency = 1
					blockIconLabel.Image = bIcon
					blockIconLabel.Parent = titleContainer
					ctx.ApplyTheme(blockIconLabel, "Text", "ImageColor3")
				end

				local blockTitle = Instance.new("TextLabel")
				blockTitle.AutomaticSize = Enum.AutomaticSize.X
				blockTitle.Size = UDim2.new(0, 0, 1, 0)
				blockTitle.BackgroundTransparency = 1
				blockTitle.TextSize = 13
				blockTitle.TextTruncate = Enum.TextTruncate.AtEnd
				blockTitle.Text = bName
				blockTitle.Parent = titleContainer
				ctx.ApplyTheme(blockTitle, "Text", "TextColor3")
				ctx.ApplyTheme(blockTitle, "TextFont", "Font")

				local blockDivider = Instance.new("Frame")
				blockDivider.Size = UDim2.new(1, 0, 0, 1)
				blockDivider.BorderSizePixel = 0
				blockDivider.LayoutOrder = 1
				blockDivider.Parent = blockInner
				ctx.ApplyTheme(blockDivider, "Outlines", "BackgroundColor3")

				local bObj = buildElementAPI(ctx, blockInner, bName, bIcon, bSide, name, tabData.IsSettings, blockOwnerInfo)
				function bObj:SetTitle(newTitle) blockTitle.Text = newTitle end
				return bObj
			end
		end

		if not isSettings and not Window.CurrentTab then task.spawn(activateTab) end
		table.insert(Window.Tabs, tabData)
		ctx.FullUpdateLayout()
		return tabData
	end

	ctx.WatermarkHolder = createWatermarkSystem(ctx, initFlags.Watermark, logoIconId)
	createKeybindsHUD(ctx, initFlags.Keybinds)
	createEditModeSystem(ctx)
	createRadialMenuSystem(ctx, title, logoIconId)

	ctx.OnMainOutlineChanged = function(enabled)
		mainOutlineStroke.Enabled = enabled
		mainOutlineStroke.Transparency = 0
		sidebarOutlineStroke.Enabled = (enabled and ctx.SIDEBAR_STATE.Detached)
		sidebarOutlineStroke.Transparency = 0
		for _, b in pairs(Window._detachedBlocks) do
			if b.SyncStroke then b.SyncStroke() end
		end
	end

	function ctx.CaptureLayoutState()
		local detached = {}
		for id, entry in pairs(Window._detachedBlocks) do
			detached[id] = entry.GetState()
		end
		return {
			WindowSize = { wrapper.Size.X.Scale, wrapper.Size.X.Offset, wrapper.Size.Y.Scale, wrapper.Size.Y.Offset },
			WindowPos = { targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset },
			WatermarkPos = ctx.GetWatermarkPos(),
			DetachedBlocks = detached
		}
	end

	function ctx.ApplyLayoutState(st)
		if type(st) ~= "table" then return end
		if type(st.WindowSize) == "table" and #st.WindowSize == 4 then
			local sw, sh = screenGui.AbsoluteSize.X, screenGui.AbsoluteSize.Y
			local minW, minH = isMobile and 350 or 500, isMobile and 250 or 350
			local maxW = math.max(minW, (sw / uiScaleValue) - 40)
			local maxH = math.max(minH, (sh / uiScaleValue) - 40)
			wrapper.Size = UDim2.new(st.WindowSize[1], safeClamp(st.WindowSize[2], minW, maxW), st.WindowSize[3], safeClamp(st.WindowSize[4], minH, maxH))
		end
		if type(st.WindowPos) == "table" and #st.WindowPos == 4 then
			targetPos = UDim2.new(st.WindowPos[1], st.WindowPos[2], st.WindowPos[3], st.WindowPos[4])
			wrapper.Position = targetPos
			curPosX = targetPos.X.Offset
			curPosY = targetPos.Y.Offset
			lastSetX = curPosX
			lastSetY = curPosY
			ctx.SyncOpenPopups()
		end
		if st.WatermarkPos then
			ctx.SetWatermarkPos(st.WatermarkPos)
		end
		if type(st.DetachedBlocks) == "table" then
			for id, entry in pairs(Window._detachedBlocks) do
				entry.SetState(st.DetachedBlocks[id])
			end
		end
		if ctx.PositionEditorNearGUI then ctx.PositionEditorNearGUI() end
	end

	Window.SettingsTab = Window:CreateTab({ Name = "UI Settings", Icon = SETTINGS_ICON_ID, IsSettings = true })
	populateSettingsTab(ctx)

	function Window:SetOpenKeybind(key)
		local resolved = resolveKeycode(key)
		if not resolved then return false end
		ctx.OpenKeybind = resolved
		local control = self._themeControls["Layout & Styles~Open GUI Keybind"]
		if control then control.API:SetKeybind(resolved) end
		return true
	end

	function Window:GetOpenKeybind()
		return ctx.OpenKeybind
	end

	function Window:SetRadialKeybind(key)
		local resolved = resolveKeycode(key)
		if not resolved then return false end
		ctx.RadialKeybind = resolved
		local c1 = self._themeControls["Layout & Styles~Radial Menu Keybind"]
		if c1 then c1.API:SetKeybind(resolved) end
		
		return true
	end

	function Window:GetRadialKeybind()
		return ctx.RadialKeybind
	end

	function Window:SetRadialEnabled(state)
		local target = (state == true)
		ctx.RadialEnabled = target
		if not target and ctx.ForceCloseRadial then
			ctx.ForceCloseRadial(false)
		end
		if ctx.MobileRadialBtn then
			ctx.MobileRadialBtn.Visible = target
		end
		local c1 = self._themeControls["Layout & Styles~Radial Menu"]
		if c1 then c1.API:Set(target) end
		
		return true
	end

	function Window:SetRadialMenu(state)
		return self:SetRadialEnabled(state)
	end

	function Window:IsRadialEnabled()
		return ctx.RadialEnabled
	end

	function Window:GetRadialEnabled()
		return ctx.RadialEnabled
	end

	local controlBindings = {
		Accent = { "Colors~Accent Color", "Colorpicker" },
		Background = { "Colors~Background", "Colorpicker" },
		Sidebar = { "Colors~Sidebar", "Colorpicker" },
		Card = { "Colors~Cards & Panels", "Colorpicker" },
		Element = { "Colors~Elements", "Colorpicker" },
		Input = { "Colors~Inputs & Highlights", "Colorpicker" },
		Outlines = { "Colors~Outlines & Borders", "Colorpicker" },
		Text = { "Colors~Main Text", "Colorpicker" },
		TextMuted = { "Colors~Subtext", "Colorpicker" },
		BackgroundTrans = { "Transparency~Background", "Percent" },
		HUDTransparency = { "Transparency~HUD", "Percent" },
		BgImageTrans = { "Transparency~Bg Image", "Percent" },
		CardTrans = { "Transparency~Cards & Panels", "Percent" },
		ElementTrans = { "Transparency~Elements", "Percent" },
		InputTrans = { "Transparency~Inputs", "Percent" },
		BackgroundImage = { "Fonts & Extras~Bg Image ID", "Text" },
		TextFont = { "Fonts & Extras~Primary Font", "Dropdown" },
		SubtextFont = { "Fonts & Extras~Subtext Font", "Dropdown" },
		MainOutlineEnabled = { "Layout & Styles~Main GUI Outline", "Toggle" },
		DoubleOutline = { "Layout & Styles~Double Outline", "Toggle" },
		InternalOutlines = { "Layout & Styles~Internal Outlines", "Dropdown" },
		CloseAnimation = { "Layout & Styles~Close Animation", "Animation" },
		OpenCloseAnimation = { "Layout & Styles~Open/Close Animation", "Toggle" },
		ShowWatermark = { "Layout & Styles~Show Watermark", "Toggle" },
		ShowKeybindsHUD = { "Layout & Styles~Show Keybinds HUD", "Toggle" },
		TopbarAlign = { "Layout & Styles~Topbar Elements Pos", "Dropdown" },
		ShowSearchBar = { "Layout & Styles~Show Search Bar", "Toggle" },
		ShowProfile = { "Layout & Styles~Show Profile", "Toggle" },
		SidebarWidth = { "Layout & Styles~Sidebar Width", "Slider" },
		CornerRadius = { "Layout & Styles~Main Corner Radius", "Slider" },
		ElementsCornerRadius = { "Layout & Styles~Elements Corner Radius", "Slider" },
		HUDCornerRadius = { "Layout & Styles~HUD Corner Radius", "Slider" },
		SidebarPosition = { "Layout & Styles~Sidebar Position", "Dropdown" },
		DetachedSidebar = { "Layout & Styles~Detached Sidebar", "Toggle" },
		TogglePosition = { "Layout & Styles~Toggle Checkbox Pos", "Dropdown" }
	}

	local keyAliases = {
		Animations = "OpenCloseAnimation",
		CloseAnimationEnabled = "OpenCloseAnimation"
	}

	function Window:SetThemeOption(key, value)
		if key == "OpenKeybind" then return self:SetOpenKeybind(value) end
		if key == "RadialKeybind" then return self:SetRadialKeybind(value) end
		if key == "RadialMenu" or key == "RadialEnabled" then return self:SetRadialEnabled(value == true) end
		if key == "DropShadows" then return true end
		if key == "DisableAnimations" or key == "DisableCloseAnimation" or key == "DisableOpenCloseAnim" or key == "NoCloseAnimation" then
			return self:SetThemeOption("OpenCloseAnimation", not (value == true))
		end
		key = keyAliases[key] or key

		if key == "CloseAnimation" and (value == false or value == 0 or value == "None" or value == "Instant") then
			return self:SetThemeOption("OpenCloseAnimation", false)
		end

		local binding = controlBindings[key]
		if not binding then
			if THEME[key] ~= nil then
				ctx.UpdateTheme(key, value)
				return true
			end
			return false
		end
		local entry = self._themeControls[binding[1]]
		if not entry then return false end
		local kind = binding[2]
		if kind == "Percent" then
			if tonumber(value) == nil then return false end
			value = math.round(math.clamp(tonumber(value), 0, 1) * 100) / 100
			if THEME[key] ~= value then ctx.UpdateTheme(key, value) end
			entry.API:Set(math.round(value * 100))
		elseif kind == "Colorpicker" then
			if typeof(value) ~= "Color3" then return false end
			entry.API:SetColor(value)
		elseif kind == "Text" then
			entry.API:SetText(tostring(value))
		elseif kind == "Animation" then
			if type(value) == "number" then
				value = ({ "Fade Slide Down", "Fade Slide Up", "Zoom Fade", "Slide Right" })[value]
			end
			if not value then return false end
			entry.API:Set(value)
		elseif kind == "Toggle" then
			entry.API:Set(value == true)
		else
			entry.API:Set(value)
		end
		return true
	end

	function Window:SetTheme(options)
		if type(options) ~= "table" then return false end
		local allApplied = true
		for key, value in pairs(options) do
			if not self:SetThemeOption(key, value) then allApplied = false end
		end
		return allApplied
	end

	function Window:SetHUDTransparency(value)
		return self:SetThemeOption("HUDTransparency", value)
	end

	searchContainer.Visible = initFlags.SearchBar
	profileBlock.Visible = initFlags.Profile
	ctx.UpdateCorners("Element", elCornerNum)
	ctx.UpdateTopbarAlign(THEME.TopbarAlign)
	ctx.UpdateTogglePosition(THEME.TogglePosition)
	ctx.UpdateMainOutline(THEME.MainOutlineEnabled)
	ctx.UpdateDoubleOutlineMode(THEME.DoubleOutline)
	ctx.UpdateInternalOutlines(THEME.InternalOutlines)
	ctx.UpdateSidebarWidth(ctx.CurrentSidebarWidth)

	return Window
end

return Library
