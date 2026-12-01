# AxiomUI
AxiomUI is a Roblox UI library built around a simple idea:
**powerful interfaces should be easy to create and pleasant to use.**

## Installation

``` lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/katnaa-debug/AxiomUI/refs/heads/main/Library.lua"))()
```

## Quick Start

``` lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/katnaa-debug/AxiomUI/refs/heads/main/Library.lua"))()

local Window = Library:CreateWindow({
    Title = "My Hub",
    Description = "Powered by AxiomUI"
})

local Tab = Window:CreateTab({Name = "Main"})
local Block = Tab:CreateBlock({Name = "Settings", Side = "Left"})

Block:CreateToggle({
    Name = "Enabled",
    Default = false,
    Callback = function(state)
        print("Enabled:", state)
    end
})
```

## Window

``` lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/katnaa-debug/AxiomUI/refs/heads/main/Library.lua"))()

--//====================================================
--// WINDOW
--//====================================================


local Window = Library.CreateWindow({
  Title = "Axiom",                  -- String (Any text for the hub name)
  Logo = "rbxassetid://118685771787843", -- Number or String (Asset/Decal ID like 123456 or Texture ID like "rbxassetid://...")
  Description = "v1.2.0 Showcase",    -- String (Description text below the sidebar)
  Collapsed = false,                  -- Boolean (true / false) - Whether to start the menu in a compact (collapsed) state
  NotificationPosition = "TopRight",  -- String ("TopRight", "TopLeft", "BottomRight", "BottomLeft") - Corner for notifications
  ConfigFolder = "AXIOM_CFG",       -- String (Name of the workspace folder for saving configs)
  Watermark = true,                   -- Boolean (true / false) - Enable watermark by default
  Keybinds = true,
  WindowSize = Vector2.new(650, 600),
  OpenKeybind = Enum.KeyCode.RightShift,
  AutoDropdownWidth = false,          -- Boolean (true / false) - Auto-stretch dropdowns up to the end of their name (full width if unnamed)
  IndependentScroll = false,          -- Boolean (true / false) - Scroll left and right block columns independently
  OpenCloseAnimation = true,          -- Boolean (true / false) - Enable/disable open & close animations (false or DisableAnimations = true = instant toggle)
  Theme = {
    Accent = Color3.fromRGB(110, 100, 255),    -- Accent color
    Background = Color3.fromRGB(24, 23, 35),   -- Background color
    Sidebar = Color3.fromRGB(20, 19, 30),      -- Sidebar color
    Card = Color3.fromRGB(34, 32, 48),         -- Card/Panel color
    Element = Color3.fromRGB(24, 23, 35),      -- Element color
    Input = Color3.fromRGB(16, 15, 23),        -- Input/Highlight color
    Outlines = Color3.fromRGB(50, 48, 68),     -- Outline color borders
    Text = Color3.fromRGB(245, 245, 250), -- Color of the main text
    TextMuted = Color3.fromRGB(145, 142, 165), -- Subtext color
    BackgroundTrans = 0, -- Background
    BgImageTrans = 1, -- Bg Image
    CardTrans = 0, -- Cards & Panels
    ElementTrans = 0, -- Elements
    InputTrans = 0, -- Inputs
    HUDTransparency = 0.45, -- HUD
    BackgroundImage = "", -- Bg Image ID (Asset ID or Texture ID, e.g. "rbxassetid://123456")
    TextFont = "Gotham", -- Primary Font (Font from Enum.Font)
    SubtextFont = "Gotham", -- Subtext Font (Font from Enum.Font)
    MainOutlineEnabled = false, -- Main GUI Outline (true / false)
    DoubleOutline = false, -- Double Outline mode: Outlines + Background border (true / false)
    InternalOutlines = "Off", -- Internal Outlines ("Off", "Only Blocks", "Only Elements", "All")
    ElementStyle = 1, -- GUI Style (1, 2, 3, 4)
    OpenCloseAnimation = true, -- Open/Close Animation (true / false)
    CloseAnimation = 4, -- Close Animation (1 = Fade Slide Down, 2 = Fade Slide Up, 3 = Zoom Fade, 4 = Slide Right, "None" / 0 / false = Disable)
    AutoDropdownWidth = false, -- Auto Adapt Dropdowns (true / false)
    IndependentScroll = false, -- Independent Column Scroll (true / false)
    TopbarAlign = "Right", -- Topbar Elements Pos ("Right", "Left")
    ShowSearchBar = true, -- Show Search Bar (true / false)
    ShowProfile = true, -- Show Profile (true / false)
    CornerRadius = 20, -- Main Corner Radius (0 - 30)
    ElementsCornerRadius = 20, -- Elements Corner Radius (0 - 30)
    HUDCornerRadius = 10, -- HUD (Watermark, Keybinds, Notify) (0 - 30)
    SidebarPosition = "Left", -- Sidebar Position ("Left", "Right", "Top", "Bottom")
    DetachedSidebar = false, -- Detached Sidebar (true / false)
    TogglePosition = "Right", -- Toggle Checkbox Pos ("Right", "Left")
  }
})
```

### Runtime Window & Theme API

``` lua
Window:SetOpenKeybind(Enum.KeyCode.Insert)
local currentKey = Window:GetOpenKeybind()

Window:SetThemeOption("DoubleOutline", true)
Window:SetThemeOption("AutoDropdownWidth", true)
Window:SetThemeOption("IndependentScroll", true)
Window:SetThemeOption("OpenCloseAnimation", false)

Window:SetTheme({
    Accent = Color3.fromRGB(255, 95, 110),
    MainOutlineEnabled = true,
    DoubleOutline = true,
    ElementStyle = 2,
    AutoDropdownWidth = true,
    IndependentScroll = true,
    OpenCloseAnimation = true
})
Window:SetHUDTransparency(0.25)
```

## Tabs and Blocks

``` lua
local Tab = Window:CreateTab({
    Name = "Elements Showcase",
    Icon = "118685771787843"
})

local Block = Tab:CreateBlock({
    Name = "Basic Components",
    Side = "Left",
    Icon = "rbxassetid://118685771787843"
})

local Section = Block:CreateSection("Interactive")
```

``` lua
Tab:SetTitle("Updated Tab")
Block:SetTitle("Updated Block")
Section:SetText("Updated Section")
```

Detached blocks, their positions, main window size/position, and watermark position are automatically saved and restored by the Config System.
When `IndependentScroll` is enabled (via `CreateWindow` or **GUI Edit → Independent Column Scroll**), left and right columns scroll independently on every tab.

## Buttons

``` lua
local Button = Block:CreateButton({
    Name = "Show Notification",
    Callback = function()
        print("Clicked!")
    end
})

Button:SetText("New Text")
Button:SetCallback(function()
    print("New callback!")
end)
```

### Button with keybind

``` lua
local Button = Block:CreateButtonKeybind({
    Name = "Kill All Entities",
    Default = Enum.KeyCode.K,
    Callback = function()
        print("Button or bind activated!")
    end
})

Button:SetKeybind(Enum.KeyCode.G)
```

## Toggles

### Basic

``` lua
local Toggle = Block:CreateToggle({
    Name = "God Mode",
    Default = true,
    Callback = function(state)
        print("Toggle State:", state)
    end
})

Toggle:Set(false)
```

### Toggle + keybind

``` lua
local Aura = Block:CreateToggle({
    Name = "Aura",
    Default = false,
    Keybind = Enum.KeyCode.T,
    Callback = function(state, bind)
        print("Aura:", state, bind)
    end
})

Aura:SetKeybind(Enum.KeyCode.J)
```

### Toggle + color (1–4 colorpickers)

``` lua
local ESP = Block:CreateToggle({
    Name = "ESP",
    Default = true,
    Color = Color3.fromRGB(110, 100, 255),
    Color2 = Color3.fromRGB(0, 255, 0),
    Color3 = Color3.fromRGB(255, 80, 80),
    Color4 = Color3.fromRGB(255, 255, 0),
    Callback = function(state, color, color2, color3, color4)
        print("ESP:", state, color, color2, color3, color4)
    end
})

-- Or using the Colors table shorthand:
local Glow = Block:CreateToggle({
    Name = "Glow",
    Default = false,
    Colors = {
        Color3.fromRGB(255, 0, 0),
        Color3.fromRGB(0, 255, 0),
        Color3.fromRGB(0, 0, 255),
        Color3.fromRGB(255, 255, 255)
    },
    Callback = function(state, c1, c2, c3, c4)
        print("Glow:", state, c1, c2, c3, c4)
    end
})

ESP:SetColor(Color3.fromRGB(0, 255, 0))
ESP:SetColor2(Color3.fromRGB(255, 255, 0))
ESP:SetColor3(Color3.fromRGB(0, 255, 255))
ESP:SetColor4(Color3.fromRGB(255, 0, 255))
ESP:SetColorAt(3, Color3.fromRGB(120, 200, 255))
ESP:SetColors(Color3.new(1, 0, 0), Color3.new(0, 1, 0), Color3.new(0, 0, 1), Color3.new(1, 1, 0))
local c1, c2, c3, c4 = ESP:GetColors()
```

### Toggle + keybind + color (up to 4)

``` lua
local Chams = Block:CreateToggle({
    Name = "Chams",
    Default = false,
    Keybind = Enum.KeyCode.C,
    Color = Color3.fromRGB(255, 100, 100),
    Color2 = Color3.fromRGB(0, 255, 0),
    Color3 = Color3.fromRGB(0, 170, 255),
    Color4 = Color3.fromRGB(255, 255, 255),
    Callback = function(state, color, color2, color3, color4, bind)
        print("Chams:", state, color, color2, color3, color4, bind)
    end
})

Chams:Set(true)
Chams:SetColor(Color3.fromRGB(0, 255, 255))
Chams:SetColor2(Color3.fromRGB(255, 0, 255))
Chams:SetColor3(Color3.fromRGB(255, 180, 0))
Chams:SetColor4(Color3.fromRGB(200, 200, 255))
Chams:SetKeybind(Enum.KeyCode.Z)
```

## Label

``` lua
local Label = Block:CreateLabel("This is a label.")
Label:SetText("Updated text!")
```

## Picture

``` lua
local Picture = Block:CreatePicture({
    Name = "Target Avatar",
    Image = "118685771787843",
    Size = 100,
    Description = "Example image description."
})

Picture:SetImage("rbxassetid://7059346373")
Picture:SetSize(40)
Picture:SetDescription("Updated description.")
```

## Dropdowns

Multiple dropdowns can be opened at the same time and remain open while dragging the window or scrolling. Open dropdowns close only when clicked again, when an item is selected in single-select mode, or when clicking empty space (the window drag strip is excluded).
Every dropdown can be stretched via its left handle up to the end of its name (minimum width is the default width).

### Single selection

``` lua
local Target = Block:CreateDropdown({
    Name = "Aimbot Target",
    Options = {"Head", "Torso", "Random", "Closest"},
    Default = "Head",
    Callback = function(selected)
        print("Selected:", selected)
    end
})

Target:SetOptions({"Chest", "Feet", "Hands"})
Target:Set("Chest")
```

### Nameless (full-width stretchable) dropdown

``` lua
local Mode = Block:CreateDropdown({
    Name = "", -- or false
    Options = {"Legit", "Semi-Rage", "Rage"},
    Default = "Legit",
    Callback = function(selected)
        print("Mode:", selected)
    end
})
```

### Dropdown with item icons

``` lua
local Weapon = Block:CreateDropdown({
    Name = "Weapon",
    Options = {
        {Name = "Sword", Icon = "rbxassetid://118685771787843"},
        {Name = "Bow", Icon = "7059346373"},
        "Fists"
    },
    Default = "Sword",
    Callback = function(selected)
        print("Weapon:", selected)
    end
})

local Tool = Block:CreateDropdown({
    Name = "Tool",
    Options = {"Hammer", "Wrench"},
    Icons = {
        Hammer = "rbxassetid://118685771787843",
        Wrench = 7059346373
    },
    Default = "Hammer",
    Callback = function(selected)
        print("Tool:", selected)
    end
})
```

### Multi selection

``` lua
local Hitboxes = Block:CreateDropdown({
    Name = "Target Hitboxes",
    Options = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"},
    Default = {"Head", "Torso"},
    Multi = true,
    MaxSelections = 4,
    Callback = function(selected)
        for i, value in ipairs(selected) do
            print(i, value)
        end
    end
})

Hitboxes:Set({"Left Arm", "Right Arm"})
```

### Search

``` lua
local Player = Block:CreateDropdown({
    Name = "Target Player",
    Options = {"Player1", "Player2", "NoobMaster69", "ProGamer", "Robloxian", "Guest_1234"},
    Search = true,
    Callback = function(selected)
        print("Target:", selected)
    end
})
```

### Search + Multi

``` lua
local Whitelist = Block:CreateDropdown({
    Name = "Whitelist Friends",
    Options = {"Player1", "Player2", "NoobMaster69", "ProGamer", "Robloxian", "Guest_1234"},
    Multi = true,
    Search = true,
    MaxSelections = 5,
    Callback = function(selected)
        for _, value in ipairs(selected) do
            print("Whitelisted:", value)
        end
    end
})
```

## Slider

``` lua
local WalkSpeed = Block:CreateSlider({
    Name = "WalkSpeed",
    Min = 16,
    Max = 500,
    Step = 1,
    Default = 16,
    Callback = function(value)
        print("WalkSpeed:", value)
    end
})

WalkSpeed:Set(250)
```

## Range Slider

``` lua
local DelayRange = Block:CreateRangeSlider({
    Name = "Reaction Delay",
    Min = 0,
    Max = 10,
    Step = 0.1,
    Default = {1.5, 4.0}, -- Also supports {Min = 1.5, Max = 4.0}
    Callback = function(minVal, maxVal)
        print("Range:", minVal, "to", maxVal)
    end
})

DelayRange:Set(2.0, 6.5)
local curMin, curMax = DelayRange:Get()
```

## Input

``` lua
local PlayerName = Block:CreateInput({
    Name = "Player Name",
    Placeholder = "Enter name...",
    Callback = function(text)
        print("Input:", text)
    end
})

PlayerName:SetText("Updated Player!")
```

## Keybind

``` lua
local MenuKey = Block:CreateKeybind({
    Name = "Hide Menu Key",
    Default = Enum.KeyCode.RightShift,
    Callback = function(key)
        print("Menu bind:", key.Name)
    end
})

MenuKey:SetKeybind(Enum.KeyCode.X)
```

## Colorpicker

### Single colorpicker

``` lua
local Color = Block:CreateColorpicker({
    Name = "Ambient Color",
    Default = Color3.fromRGB(100, 100, 255),
    Callback = function(color)
        print("Color:", color)
    end
})

Color:SetColor(Color3.fromRGB(100, 255, 100))
```

### Multi colorpicker (1–4 colors)

``` lua
-- Using Colors / Defaults / Default table
local Palette = Block:CreateColorpicker({
    Name = "Chams Palette",
    Colors = {
        Color3.fromRGB(255, 80, 80),
        Color3.fromRGB(80, 255, 80),
        Color3.fromRGB(80, 140, 255),
        Color3.fromRGB(255, 220, 80)
    },
    Callback = function(c1, c2, c3, c4)
        print("Colors:", c1, c2, c3, c4)
    end
})

-- Using Default..Default4 (also supports Color..Color4 or Count = 1..4)
local TeamColors = Block:CreateColorpicker({
    Name = "Team Colors",
    Default = Color3.fromRGB(255, 255, 255),
    Default2 = Color3.fromRGB(0, 255, 0),
    Default3 = Color3.fromRGB(255, 0, 0),
    Default4 = Color3.fromRGB(0, 170, 255),
    Callback = function(c1, c2, c3, c4)
        print("Team Colors:", c1, c2, c3, c4)
    end
})

Palette:SetColor(Color3.fromRGB(255, 0, 0))
Palette:SetColor2(Color3.fromRGB(0, 255, 0))
Palette:SetColor3(Color3.fromRGB(0, 0, 255))
Palette:SetColor4(Color3.fromRGB(255, 255, 0))
Palette:SetColorAt(2, Color3.fromRGB(0, 255, 200))
Palette:SetColors({Color3.new(1, 1, 1), Color3.new(0, 0, 0), Color3.new(1, 0, 0), Color3.new(0, 1, 0)})
local firstColor = Palette:GetColor()
local c1, c2, c3, c4 = Palette:GetColors()
```

## 3D Object

``` lua
local Preview = Block:CreateObject({
    Name = "Character 3D",
    Object = "game.Players.LocalPlayer", -- or another path like "game.Workspace.Part"
    Size = 45,
    Description = "Hold RMB to rotate the model."
})

Preview:SetObject(workspace.Part)
Preview:SetDescription("Updated description")
Preview:SetSize(60)
Preview:ResetRotation()
```

## Notifications

``` lua
local Notification = Window:Notify({
    Title = "AxiomUI",
    Description = "This is a notification.",
    Duration = 5,
    Icon = "118685771787843"
})

Notification:SetTitle("Updated Title")
Notification:SetDescription("Updated description")
Notification:SetIcon("rbxassetid://7059346373")
Notification:Close()
```

## Multi-Variant Blocks

Create multiple internal variants inside one block:

``` lua
local Combat, Movement = Tab:CreateBlock({
    Side = "Left",
    Variants = {
        {Name = "Combat", Icon = "118685771787843"},
        {Name = "Movement", Icon = "7059346373"}
    }
})
```

``` lua
Combat:CreateToggle({
    Name = "Silent Aim",
    Default = true,
    Keybind = Enum.KeyCode.P
})

Combat:CreateSlider({
    Name = "FOV Size",
    Min = 10,
    Max = 360,
    Default = 90
})

Combat:CreateDropdown({
    Name = "Hitbox",
    Options = {"Head", "Torso", "Legs"},
    Default = "Head"
})

Movement:CreateToggle({Name = "Bunny Hop", Default = false})

Movement:CreateRangeSlider({
    Name = "Speed Range",
    Min = 16,
    Max = 150,
    Default = {16, 65}
})

Movement:CreateKeybind({
    Name = "Fly Key",
    Default = Enum.KeyCode.F
})
```

Three variants work the same way:

``` lua
local ESP, Chams, World = Tab:CreateBlock({
    Side = "Right",
    Variants = {
        {Name = "ESP", Icon = "7059346373"},
        {Name = "Chams", Icon = "118685771787843"},
        {Name = "World", Icon = "7059346373"}
    }
})

ESP:CreateToggle({Name = "Show Boxes", Color = Color3.fromRGB(255, 255, 255)})
ESP:CreateToggle({Name = "Show Names"})
ESP:CreateToggle({Name = "Show Health"})

Chams:CreateToggle({Name = "Enable Chams", Color = Color3.fromRGB(255, 50, 50)})
Chams:CreateSlider({Name = "Fill Transparency", Min = 0, Max = 100, Default = 50})
Chams:CreateToggle({Name = "Wallhack (X-Ray)"})

World:CreateToggle({Name = "Night Mode"})
World:CreateColorpicker({Name = "Ambient Color", Default = Color3.fromRGB(100, 100, 255)})
World:CreateButton({
    Name = "Trigger Action",
    Callback = function()
        print("Action triggered!")
    end
})
```

## Dynamic UI Example

The returned component objects can be kept and updated later. A single
action can change many existing elements without recreating them:

``` lua
UpdateButton:CreateButton({
    Name = "UPDATE ALL ELEMENTS DYNAMICALLY!",
    Callback = function()
        Picture:SetSize(40)
        Picture:SetDescription("Updated picture description.")
        Picture:SetImage("7059346373")

        Button:SetText("New Button Text")
        Button:SetKeybind(Enum.KeyCode.Q)

        Toggle:Set(false)
        Aura:Set(true)
        ESP:SetColor(Color3.fromRGB(0, 255, 0))

        Chams:Set(true)
        Chams:SetColors(
            Color3.fromRGB(0, 255, 255),
            Color3.fromRGB(255, 0, 255),
            Color3.fromRGB(255, 180, 0),
            Color3.fromRGB(200, 200, 255)
        )
        Chams:SetKeybind(Enum.KeyCode.Z)

        Palette:SetColorAt(1, Color3.fromRGB(255, 90, 90))
        Palette:SetColor3(Color3.fromRGB(90, 255, 140))

        Label:SetText("TEXT SUCCESSFULLY UPDATED!")
        Section:SetText("UPDATED SECTION NAME")

        Target:SetOptions({"Chest", "Feet", "Hands"})
        Target:Set("Chest")
        Hitboxes:Set({"Left Arm", "Right Arm"})
        WalkSpeed:Set(250)
        DelayRange:Set(1.0, 5.0)
        PlayerName:SetText("Updated Player!")
        Block:SetTitle("UPDATED BLOCK")
        Tab:SetTitle("Updated Tab!")
    end
})
```

## HUD & Editor

### Watermark

``` lua
Window.Watermark:SetVisible(true)
Window.Watermark:SetVisible(false)
Window.Watermark:SetLogo("123456")
```

### Active keybinds HUD

``` lua
Window.Keybinds:SetVisible(true)
Window.Keybinds:SetVisible(false)
```

### UI edit mode

``` lua
Window.ToggleEditMode(true)
Window.ToggleEditMode(false)
```

### Popups

``` lua
Window.CloseAllPopups()
```

## Complete API Cheat Sheet

``` text
Library
└─ CreateWindow
   ├─ CreateTab
   │  ├─ CreateBlock
   │  │  ├─ CreateSection
   │  │  ├─ CreateLabel
   │  │  ├─ CreateButton
   │  │  ├─ CreateButtonKeybind
   │  │  ├─ CreateToggle
   │  │  ├─ CreateInput
   │  │  ├─ CreateSlider
   │  │  ├─ CreateRangeSlider
   │  │  ├─ CreateDropdown
   │  │  ├─ CreateColorpicker
   │  │  ├─ CreateKeybind
   │  │  ├─ CreatePicture
   │  │  └─ CreateObject
   │  └─ SetTitle
   ├─ Notify
   ├─ SetOpenKeybind
   ├─ GetOpenKeybind
   ├─ SetThemeOption
   ├─ SetTheme
   ├─ SetHUDTransparency
   ├─ ToggleEditMode
   ├─ CloseAllPopups
   ├─ Watermark
   │  ├─ SetVisible
   │  └─ SetLogo
   └─ Keybinds
      └─ SetVisible
```

## Component Runtime API

``` text
Section       → SetText
Label         → SetText
Button        → SetText, SetCallback
ButtonKeybind → SetText, SetCallback, SetKeybind
Toggle        → Set, SetColor, SetColor2, SetColor3, SetColor4, SetColorAt, SetColors, GetColors, SetKeybind
Input         → SetText
Slider        → Set
RangeSlider   → Set, Get
Dropdown      → SetOptions, Set
Colorpicker   → SetColor, SetColor2, SetColor3, SetColor4, SetColorAt, SetColors, GetColor, GetColors
Keybind       → SetKeybind
Picture       → SetImage, SetSize, SetDescription
Object        → SetObject, SetDescription, SetSize, ResetRotation
Notification  → SetTitle, SetDescription, SetIcon, Close
Block         → SetTitle
Tab           → SetTitle
```

## Design Philosophy

**Simple.** Common interfaces should take only a few lines.

**Flexible.** Components can be combined to build anything from a small
settings panel to a large multi-page hub.

**Dynamic.** Created elements remain controllable at runtime.

**Polished.** Themes, spacing, cards, HUD elements, notifications and
variants are designed to work as one visual system.

------------------------------------------------------------------------

AxiomUI: Build clean. Build fast. Build with AxiomUI.
