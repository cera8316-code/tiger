-- TigerHub v3.7 | Pure Instance.new Mobile Luau (Exact "Fruit" Match + Optimized)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("tigerHub_v2") then
    PlayerGui.tigerHub_v2:Destroy()
end

local REQUIRED_KEY = "FREE"
local FRUIT_UNLIMITED_METERS = 5000
local STUDS_PER_METER = 3.57

local Config = {
    MenuOpen = false,
    -- Aimbot & Skill Silent Aim
    AimbotEnabled = false,
    SkillSilentAim = false,
    StickyTarget = true,
    AimbotSmooth = 1,
    AimbotFOV = 150,
    AimbotShowFOV = true,
    AimbotGlow = true,
    AimbotMaxMeters = 140,
    AimbotColor = "Rainbow",
    AimbotPart = "Head",
    -- Combat
    FastAttackEnabled = false,
    FastAttackCPS = 18,
    SuperRangeEnabled = false,
    SuperRangeStuds = 65,
    -- Hitbox Expander
    HitboxEnabled = false,
    HitboxSize = 14,
    HitboxHideVisual = true,
    HitboxTarget = "Head",
    -- ESP & Center Tracer
    ESPEnabled = false,
    CenterTracer = true,
    ESPChams = true,
    ESPBoxes = true,
    ESPHealth = true,
    ESPSnaplines = false,
    ESPInfo = true,
    ESPMaxMeters = 180,
    -- Visuals
    StretchEnabled = false,
    StretchAmount = 120,
    CircleEnabled = false,
    CircleRadius = 95,
    NoShake = false,
    FOVEnabled = false,
    PlayerFOV = 90,
    NoFog = false,
    Fullbright = false,
    FPSBoost = false,
    -- Movement
    SpeedEnabled = false,
    WalkSpeed = 32,
    JumpEnabled = false,
    JumpPower = 75,
    -- Macro
    MacroEnabled = false,
    MacroDelayMs = 140,
    MacroKey1 = "E",
    MacroKey2 = "R",
    MacroKey3 = "F",
    MacroKey4 = "G",
    -- Auto Farm
    AutoFarmEnabled = false,
    AutoQuestEnabled = true,
    BringMobEnabled = true,
    AutoFarmSlot = 1,
    BringRadiusStuds = 55,
    AutoFarmMaxStuds = 450,
    -- Fruit Tab (Строго имя "Fruit", дистанция 10..5000м где 5000м = безлимит)
    FruitESPEnabled = false,
    FruitESPName = true,
    FruitESPGlow = true,
    FruitESPTracer = true,
    FruitMaxMeters = FRUIT_UNLIMITED_METERS,
    FruitFarmEnabled = false
}

local SerializableKeys = {
    "AimbotEnabled", "SkillSilentAim", "StickyTarget", "AimbotSmooth",
    "AimbotFOV", "AimbotShowFOV", "AimbotGlow", "AimbotMaxMeters",
    "AimbotColor", "AimbotPart", "FastAttackEnabled", "FastAttackCPS",
    "SuperRangeEnabled", "SuperRangeStuds", "HitboxEnabled", "HitboxSize",
    "HitboxHideVisual", "HitboxTarget", "ESPEnabled", "CenterTracer",
    "ESPChams", "ESPBoxes", "ESPHealth", "ESPSnaplines", "ESPInfo",
    "ESPMaxMeters", "StretchEnabled", "StretchAmount", "CircleEnabled",
    "CircleRadius", "NoShake", "FOVEnabled", "PlayerFOV", "NoFog",
    "Fullbright", "FPSBoost", "SpeedEnabled", "WalkSpeed",
    "JumpEnabled", "JumpPower", "MacroEnabled", "MacroDelayMs",
    "MacroKey1", "MacroKey2", "MacroKey3", "MacroKey4",
    "AutoFarmEnabled", "AutoQuestEnabled", "BringMobEnabled",
    "AutoFarmSlot", "BringRadiusStuds", "AutoFarmMaxStuds",
    "FruitESPEnabled", "FruitESPName", "FruitESPGlow",
    "FruitESPTracer", "FruitMaxMeters", "FruitFarmEnabled"
}

local SessionConfigSlots = {}
local SelectedSlot = "Slot 1"
local SyncAllUI = nil

local ColorMap = {
    Rainbow = nil,
    Tiger = Color3.fromRGB(255, 132, 0),
    Cyan = Color3.fromRGB(0, 225, 255),
    Crimson = Color3.fromRGB(255, 52, 86),
    Emerald = Color3.fromRGB(48, 248, 125),
    Violet = Color3.fromRGB(182, 82, 255)
}
local ColorList = {"Rainbow", "Tiger", "Cyan", "Crimson", "Emerald", "Violet"}
local ColorIndex = 1

local OriginalLighting = {
    GlobalShadows = Lighting.GlobalShadows,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

local OriginalPartSizes = {}

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

local function BuildIcon(parent, kind, sizePx, zIdx)
    local holder = New("Frame", {
        Size = UDim2.new(0, sizePx, 0, sizePx),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = zIdx or 14
    }, parent)

    if kind == "aim" then
        local ring = New("Frame", {
            Size = UDim2.new(0.76, 0, 0.76, 0),
            Position = UDim2.new(0.12, 0, 0.12, 0),
            BackgroundTransparency = 1,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
        New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1.6}, ring)
        local dot = New("Frame", {
            Size = UDim2.new(0.24, 0, 0.24, 0),
            Position = UDim2.new(0.38, 0, 0.38, 0),
            BackgroundColor3 = Color3.fromRGB(255, 145, 35),
            BorderSizePixel = 0,
            ZIndex = (zIdx or 14) + 1
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
    elseif kind == "esp" then
        local eye = New("Frame", {
            Size = UDim2.new(0.86, 0, 0.52, 0),
            Position = UDim2.new(0.07, 0, 0.24, 0),
            BackgroundTransparency = 1,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, eye)
        New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1.5}, eye)
        local pupil = New("Frame", {
            Size = UDim2.new(0.28, 0, 0.45, 0),
            Position = UDim2.new(0.36, 0, 0.275, 0),
            BackgroundColor3 = Color3.fromRGB(0, 225, 255),
            BorderSizePixel = 0,
            ZIndex = (zIdx or 14) + 1
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, pupil)
    elseif kind == "vis" then
        local b1 = New("Frame", {
            Size = UDim2.new(0.22, 0, 0.45, 0),
            Position = UDim2.new(0.14, 0, 0.40, 0),
            BackgroundColor3 = Color3.fromRGB(255, 145, 35),
            BorderSizePixel = 0,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(0, 2)}, b1)
        local b2 = New("Frame", {
            Size = UDim2.new(0.22, 0, 0.72, 0),
            Position = UDim2.new(0.42, 0, 0.14, 0),
            BackgroundColor3 = Color3.fromRGB(182, 82, 255),
            BorderSizePixel = 0,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(0, 2)}, b2)
        local b3 = New("Frame", {
            Size = UDim2.new(0.22, 0, 0.56, 0),
            Position = UDim2.new(0.70, 0, 0.30, 0),
            BackgroundColor3 = Color3.fromRGB(48, 248, 125),
            BorderSizePixel = 0,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(0, 2)}, b3)
    elseif kind == "move" then
        local a1 = New("Frame", {
            Size = UDim2.new(0.55, 0, 0.14, 0),
            Position = UDim2.new(0.15, 0, 0.43, 0),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, a1)
        local tip = New("Frame", {
            Size = UDim2.new(0.32, 0, 0.32, 0),
            Position = UDim2.new(0.56, 0, 0.34, 0),
            Rotation = 45,
            BackgroundColor3 = Color3.fromRGB(255, 145, 35),
            BorderSizePixel = 0,
            ZIndex = (zIdx or 14) + 1
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(0, 2)}, tip)
    elseif kind == "macro" then
        for idx = 0, 2 do
            local line = New("Frame", {
                Size = UDim2.new(0.76, 0, 0.14, 0),
                Position = UDim2.new(0.12, 0, 0.22 + idx * 0.26, 0),
                BackgroundColor3 = (idx == 0) and Color3.fromRGB(255, 145, 35) or Color3.fromRGB(225, 225, 245),
                BorderSizePixel = 0,
                ZIndex = zIdx or 14
            }, holder)
            New("UICorner", {CornerRadius = UDim.new(1, 0)}, line)
        end
    elseif kind == "farm" then
        local blade = New("Frame", {
            Size = UDim2.new(0.72, 0, 0.18, 0),
            Position = UDim2.new(0.14, 0, 0.41, 0),
            Rotation = -38,
            BackgroundColor3 = Color3.fromRGB(48, 248, 125),
            BorderSizePixel = 0,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, blade)
        local guard = New("Frame", {
            Size = UDim2.new(0.18, 0, 0.56, 0),
            Position = UDim2.new(0.41, 0, 0.22, 0),
            Rotation = -38,
            BackgroundColor3 = Color3.fromRGB(255, 145, 35),
            BorderSizePixel = 0,
            ZIndex = (zIdx or 14) + 1
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(0, 2)}, guard)
    elseif kind == "fruit" then
        local orb = New("Frame", {
            Size = UDim2.new(0.68, 0, 0.68, 0),
            Position = UDim2.new(0.16, 0, 0.22, 0),
            BackgroundColor3 = Color3.fromRGB(255, 65, 120),
            BorderSizePixel = 0,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, orb)
        local stem = New("Frame", {
            Size = UDim2.new(0.16, 0, 0.24, 0),
            Position = UDim2.new(0.44, 0, 0.04, 0),
            Rotation = 18,
            BackgroundColor3 = Color3.fromRGB(70, 255, 130),
            BorderSizePixel = 0,
            ZIndex = (zIdx or 14) + 1
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, stem)
    elseif kind == "cfg" then
        local gear = New("Frame", {
            Size = UDim2.new(0.68, 0, 0.68, 0),
            Position = UDim2.new(0.16, 0, 0.16, 0),
            BackgroundTransparency = 1,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(1, 0)}, gear)
        New("UIStroke", {Color = Color3.fromRGB(182, 82, 255), Thickness = 2}, gear)
    elseif kind == "tiger" then
        local head = New("Frame", {
            Size = UDim2.new(0.74, 0, 0.64, 0),
            Position = UDim2.new(0.13, 0, 0.20, 0),
            BackgroundColor3 = Color3.fromRGB(255, 132, 0),
            BorderSizePixel = 0,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(0, 7)}, head)
        New("UIStroke", {Color = Color3.fromRGB(255, 220, 150), Thickness = 1.5}, head)
        for _, xOff in ipairs({0.25, 0.57}) do
            local eye = New("Frame", {
                Size = UDim2.new(0.18, 0, 0.18, 0),
                Position = UDim2.new(xOff, 0, 0.30, 0),
                BackgroundColor3 = Color3.fromRGB(12, 12, 18),
                BorderSizePixel = 0,
                ZIndex = (zIdx or 14) + 1
            }, holder)
            New("UICorner", {CornerRadius = UDim.new(1, 0)}, eye)
        end
    elseif kind == "edit" then
        local bar = New("Frame", {
            Size = UDim2.new(0.68, 0, 0.24, 0),
            Position = UDim2.new(0.16, 0, 0.38, 0),
            Rotation = -45,
            BackgroundColor3 = Color3.fromRGB(255, 185, 70),
            BorderSizePixel = 0,
            ZIndex = zIdx or 14
        }, holder)
        New("UICorner", {CornerRadius = UDim.new(0, 2)}, bar)
    end

    return holder
end

local ScreenGui = New("ScreenGui", {
    Name = "tigerHub_v2",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local QuickButtonsFolder = New("Folder", {Name = "QuickActionButtons"}, ScreenGui)
local QuickButtons = {}
local QuickCount = 0

local function MakeDraggable(target, handle)
    handle = handle or target
    local dragging = false
    local activeInput = nil
    local startInput = Vector3.zero
    local startPos = target.Position

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            activeInput = input
            startInput = input.Position
            startPos = target.Position
        end
    end)

    handle.InputEnded:Connect(function(input)
        if input == activeInput then
            dragging = false
            activeInput = nil
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input == activeInput then
            dragging = false
            activeInput = nil
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ==========================================
-- СИСТЕМА КОНФИГОВ
-- ==========================================
local function ApplyLightingAndVisualFlags()
    if Config.NoFog then
        Lighting.FogEnd = 100000
        Lighting.FogStart = 100000
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Atmosphere") then
                child.Density = 0
            end
        end
    else
        Lighting.FogEnd = OriginalLighting.FogEnd
        Lighting.FogStart = OriginalLighting.FogStart
    end

    if Config.Fullbright then
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.GlobalShadows = false
    else
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        Lighting.GlobalShadows = Config.FPSBoost and false or OriginalLighting.GlobalShadows
    end
end

local function BuildConfigPayload()
    local data = {}
    for _, key in ipairs(SerializableKeys) do
        data[key] = Config[key]
    end
    return data
end

local function SaveConfigSlot(slotName)
    local payload = BuildConfigPayload()
    SessionConfigSlots[slotName] = payload

    pcall(function()
        if typeof(makefolder) == "function" and typeof(writefile) == "function" then
            if typeof(isfolder) ~= "function" or not isfolder("TigerHub_Configs") then
                makefolder("TigerHub_Configs")
            end
            local safeName = string.gsub(slotName, "%s+", "_") .. ".json"
            writefile("TigerHub_Configs/" .. safeName, HttpService:JSONEncode(payload))
        end
    end)
end

local function LoadConfigSlot(slotName)
    local loaded = SessionConfigSlots[slotName]

    if not loaded then
        pcall(function()
            if typeof(isfile) == "function" and typeof(readfile) == "function" then
                local safeName = string.gsub(slotName, "%s+", "_") .. ".json"
                local path = "TigerHub_Configs/" .. safeName
                if isfile(path) then
                    local decoded = HttpService:JSONDecode(readfile(path))
                    if type(decoded) == "table" then
                        loaded = decoded
                        SessionConfigSlots[slotName] = decoded
                    end
                end
            end
        end)
    end

    if not loaded then
        return false
    end

    for _, key in ipairs(SerializableKeys) do
        if loaded[key] ~= nil then
            Config[key] = loaded[key]
        end
    end

    for idx, cname in ipairs(ColorList) do
        if cname == Config.AimbotColor then
            ColorIndex = idx
            break
        end
    end

    ApplyLightingAndVisualFlags()
    if SyncAllUI then
        SyncAllUI()
    end
    return true
end

-- ==========================================
-- БОЛЬШАЯ КРАСИВАЯ ВАТЕРМАРКА
-- ==========================================
local WatermarkAura = New("Frame", {
    Name = "TigerWatermarkAura",
    Size = UDim2.new(0, 356, 0, 50),
    Position = UDim2.new(0, 12, 0, 12),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BackgroundTransparency = 0.86,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 24
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(0, 18)}, WatermarkAura)

local Watermark = New("Frame", {
    Name = "TigerWatermark",
    Size = UDim2.new(0, 344, 0, 38),
    Position = UDim2.new(0, 18, 0, 18),
    BackgroundColor3 = Color3.fromRGB(10, 10, 16),
    BackgroundTransparency = 0.04,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = 25
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(0, 14)}, Watermark)

New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 20, 74)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 12, 20)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 22, 8))
    },
    Rotation = 25
}, Watermark)

local WatermarkStroke = New("UIStroke", {
    Color = Color3.fromRGB(255, 255, 255),
    Thickness = 2,
    Transparency = 0.05
}, Watermark)

local WatermarkStrokeGrad = New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 132, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(182, 82, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 225, 255))
    }
}, WatermarkStroke)

local WmTagBox = New("Frame", {
    Size = UDim2.new(0, 118, 1, -8),
    Position = UDim2.new(0, 4, 0, 4),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BackgroundTransparency = 0.76,
    BorderSizePixel = 0,
    ZIndex = 26
}, Watermark)
New("UICorner", {CornerRadius = UDim.new(0, 10)}, WmTagBox)
New("UIStroke", {Color = Color3.fromRGB(255, 175, 70), Thickness = 1.1, Transparency = 0.45}, WmTagBox)

local wmIcon = BuildIcon(WmTagBox, "tiger", 18, 27)
wmIcon.Position = UDim2.new(0, 7, 0.5, -9)

New("TextLabel", {
    Size = UDim2.new(1, -28, 1, 0),
    Position = UDim2.new(0, 28, 0, 0),
    BackgroundTransparency = 1,
    Text = "TIGERHUB v3.7",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 11.5,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 27
}, WmTagBox)

local WmLivePill = New("Frame", {
    Size = UDim2.new(0, 56, 1, -10),
    Position = UDim2.new(0, 127, 0, 5),
    BackgroundColor3 = Color3.fromRGB(20, 42, 32),
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    ZIndex = 26
}, Watermark)
New("UICorner", {CornerRadius = UDim.new(0, 9)}, WmLivePill)
New("UIStroke", {Color = Color3.fromRGB(68, 255, 142), Thickness = 1.1, Transparency = 0.4}, WmLivePill)

local WmLiveDot = New("Frame", {
    Size = UDim2.new(0, 7, 0, 7),
    Position = UDim2.new(0, 7, 0.5, -3.5),
    BackgroundColor3 = Color3.fromRGB(68, 255, 142),
    BorderSizePixel = 0,
    ZIndex = 27
}, WmLivePill)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, WmLiveDot)

New("TextLabel", {
    Size = UDim2.new(1, -17, 1, 0),
    Position = UDim2.new(0, 17, 0, 0),
    BackgroundTransparency = 1,
    Text = "ACTIVE",
    TextColor3 = Color3.fromRGB(135, 255, 182),
    TextSize = 10,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 27
}, WmLivePill)

local WatermarkLabel = New("TextLabel", {
    Size = UDim2.new(1, -192, 1, 0),
    Position = UDim2.new(0, 188, 0, 0),
    BackgroundTransparency = 1,
    Text = "60 FPS • 0ms • Fruit",
    TextColor3 = Color3.fromRGB(246, 246, 255),
    TextSize = 11.5,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 26
}, Watermark)

MakeDraggable(Watermark, WatermarkLabel)

-- ==========================================
-- ЛЁГКАЯ ЗАГРУЗКА (БЕЗ ТЯЖЁЛЫХ СКАНОВ ВСЕГО WORKSPACE)
-- ==========================================
local LoaderOverlay = New("Frame", {
    Name = "TigerLoader",
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = Color3.fromRGB(7, 7, 12),
    BackgroundTransparency = 0.03,
    BorderSizePixel = 0,
    ZIndex = 60
}, ScreenGui)

New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 16, 62)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(8, 8, 13)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 18, 8))
    },
    Rotation = 135
}, LoaderOverlay)

local LoaderCard = New("Frame", {
    Size = UDim2.new(0, 366, 0, 198),
    Position = UDim2.new(0.5, -183, 0.5, -99),
    BackgroundColor3 = Color3.fromRGB(12, 12, 19),
    BackgroundTransparency = 0.04,
    BorderSizePixel = 0,
    ZIndex = 61
}, LoaderOverlay)
New("UICorner", {CornerRadius = UDim.new(0, 22)}, LoaderCard)
local LoaderStroke = New("UIStroke", {Color = Color3.fromRGB(255, 132, 0), Thickness = 2}, LoaderCard)
New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(46, 22, 70)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 19))
    },
    Rotation = 120
}, LoaderCard)

New("TextLabel", {
    Size = UDim2.new(1, -24, 0, 30),
    Position = UDim2.new(0, 12, 0, 16),
    BackgroundTransparency = 1,
    Text = "TigerHub v3.7",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 23,
    Font = Enum.Font.GothamBlack,
    ZIndex = 62
}, LoaderCard)

New("TextLabel", {
    Size = UDim2.new(1, -24, 0, 18),
    Position = UDim2.new(0, 12, 0, 46),
    BackgroundTransparency = 1,
    Text = "Exact Fruit Search • Fast Mobile UI",
    TextColor3 = Color3.fromRGB(190, 190, 214),
    TextSize = 11.5,
    Font = Enum.Font.GothamMedium,
    ZIndex = 62
}, LoaderCard)

local LoaderStatus = New("TextLabel", {
    Size = UDim2.new(1, -36, 0, 18),
    Position = UDim2.new(0, 18, 0, 96),
    BackgroundTransparency = 1,
    Text = "Инициализация...",
    TextColor3 = Color3.fromRGB(228, 228, 244),
    TextSize = 11.5,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 62
}, LoaderCard)

local LoaderPct = New("TextLabel", {
    Size = UDim2.new(0, 52, 0, 18),
    Position = UDim2.new(1, -70, 0, 96),
    BackgroundTransparency = 1,
    Text = "0%",
    TextColor3 = Color3.fromRGB(255, 148, 35),
    TextSize = 11.5,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 62
}, LoaderCard)

local ProgressBack = New("Frame", {
    Size = UDim2.new(1, -36, 0, 13),
    Position = UDim2.new(0, 18, 0, 126),
    BackgroundColor3 = Color3.fromRGB(24, 24, 36),
    BorderSizePixel = 0,
    ZIndex = 62
}, LoaderCard)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, ProgressBack)

local ProgressFill = New("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BorderSizePixel = 0,
    ZIndex = 63
}, ProgressBack)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, ProgressFill)
New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 95, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(182, 82, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 225, 255))
    }
}, ProgressFill)

-- ==========================================
-- ПРОКАЧАННАЯ KEY SYSTEM
-- ==========================================
local KeyOverlay = New("Frame", {
    Name = "TigerKeySystem",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(6, 6, 11),
    BackgroundTransparency = 0.18,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 50
}, ScreenGui)

local KeyGlow = New("Frame", {
    Size = UDim2.new(0, 394, 0, 266),
    Position = UDim2.new(0.5, -197, 0.5, -133),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BackgroundTransparency = 0.86,
    BorderSizePixel = 0,
    ZIndex = 50
}, KeyOverlay)
New("UICorner", {CornerRadius = UDim.new(0, 26)}, KeyGlow)

local KeyBox = New("Frame", {
    Size = UDim2.new(0, 378, 0, 250),
    Position = UDim2.new(0.5, -189, 0.5, -125),
    BackgroundColor3 = Color3.fromRGB(12, 12, 19),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 51
}, KeyOverlay)
New("UICorner", {CornerRadius = UDim.new(0, 22)}, KeyBox)
local KeyStroke = New("UIStroke", {Color = Color3.fromRGB(255, 132, 0), Thickness = 2}, KeyBox)
New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 22, 72)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 12, 19)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 20, 8))
    },
    Rotation = 125
}, KeyBox)

New("Frame", {
    Size = UDim2.new(1, 0, 0, 4),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BorderSizePixel = 0,
    ZIndex = 52
}, KeyBox)

local keyBadge = New("TextLabel", {
    Size = UDim2.new(0, 72, 0, 20),
    Position = UDim2.new(1, -86, 0, 16),
    BackgroundColor3 = Color3.fromRGB(45, 24, 68),
    BackgroundTransparency = 0.2,
    Text = "KEY • FREE",
    TextColor3 = Color3.fromRGB(245, 215, 255),
    TextSize = 9.5,
    Font = Enum.Font.GothamBlack,
    ZIndex = 52
}, KeyBox)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, keyBadge)
New("UIStroke", {Color = Color3.fromRGB(182, 82, 255), Thickness = 1, Transparency = 0.4}, keyBadge)

New("TextLabel", {
    Size = UDim2.new(1, -110, 0, 28),
    Position = UDim2.new(0, 16, 0, 14),
    BackgroundTransparency = 1,
    Text = "TigerHub Key System",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 18,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 52
}, KeyBox)

New("TextLabel", {
    Size = UDim2.new(1, -32, 0, 18),
    Position = UDim2.new(0, 16, 0, 42),
    BackgroundTransparency = 1,
    Text = "Ключ доступа: FREE • Быстрый вход в один тап",
    TextColor3 = Color3.fromRGB(190, 190, 214),
    TextSize = 11,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 52
}, KeyBox)

local KeyInput = New("TextBox", {
    Size = UDim2.new(1, -32, 0, 42),
    Position = UDim2.new(0, 16, 0, 74),
    BackgroundColor3 = Color3.fromRGB(21, 21, 31),
    Text = "",
    PlaceholderText = "Введите ключ: FREE",
    PlaceholderColor3 = Color3.fromRGB(122, 122, 146),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 13.5,
    Font = Enum.Font.GothamBold,
    ClearTextOnFocus = false,
    ZIndex = 52
}, KeyBox)
New("UICorner", {CornerRadius = UDim.new(0, 13)}, KeyInput)
New("UIStroke", {Color = Color3.fromRGB(255, 132, 0), Thickness = 1.35, Transparency = 0.25}, KeyInput)

local KeyStatus = New("TextLabel", {
    Size = UDim2.new(1, -32, 0, 20),
    Position = UDim2.new(0, 16, 0, 124),
    BackgroundTransparency = 1,
    Text = "Нажмите «Авто: FREE» или введите ключ вручную",
    TextColor3 = Color3.fromRGB(255, 186, 75),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 52
}, KeyBox)

local PasteFreeBtn = New("TextButton", {
    Size = UDim2.new(0.5, -21, 0, 42),
    Position = UDim2.new(0, 16, 0, 162),
    BackgroundColor3 = Color3.fromRGB(32, 22, 50),
    Text = "Авто: FREE",
    TextColor3 = Color3.fromRGB(246, 236, 255),
    TextSize = 12.5,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = false,
    ZIndex = 52
}, KeyBox)
New("UICorner", {CornerRadius = UDim.new(0, 13)}, PasteFreeBtn)
New("UIStroke", {Color = Color3.fromRGB(182, 82, 255), Thickness = 1.3, Transparency = 0.3}, PasteFreeBtn)

local CheckKeyBtn = New("TextButton", {
    Size = UDim2.new(0.5, -21, 0, 42),
    Position = UDim2.new(0.5, 5, 0, 162),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    Text = "Активировать",
    TextColor3 = Color3.fromRGB(14, 14, 18),
    TextSize = 12.5,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = false,
    ZIndex = 52
}, KeyBox)
New("UICorner", {CornerRadius = UDim.new(0, 13)}, CheckKeyBtn)

local ToggleOuter, ToggleBtn, ToggleStroke

local function UnlockHub()
    KeyStatus.TextColor3 = Color3.fromRGB(90, 255, 140)
    KeyStatus.Text = "Доступ подтверждён!"
    task.wait(0.16)
    local fade = TweenService:Create(KeyOverlay, TweenInfo.new(0.2), {BackgroundTransparency = 1})
    fade:Play()
    KeyBox.Visible = false
    KeyGlow.Visible = false
    Watermark.Visible = true
    WatermarkAura.Visible = true
    if ToggleOuter then ToggleOuter.Visible = true end
    fade.Completed:Connect(function()
        KeyOverlay.Visible = false
    end)
end

PasteFreeBtn.MouseButton1Click:Connect(function()
    KeyInput.Text = REQUIRED_KEY
    UnlockHub()
end)

CheckKeyBtn.MouseButton1Click:Connect(function()
    local entered = string.upper(string.gsub(KeyInput.Text, "%s+", ""))
    if entered == REQUIRED_KEY then
        UnlockHub()
    else
        KeyStatus.TextColor3 = Color3.fromRGB(255, 85, 105)
        KeyStatus.Text = "Неверный ключ! Введите FREE"
    end
end)

-- ==========================================
-- ЭКРАННЫЕ КНОПКИ (70x70, ПРИ ВКЛЮЧЕНИИ — КРАСНЫЕ)
-- ==========================================
local function GetShortTitle(labelText)
    local clean = string.gsub(labelText, "%s*%(.-%)", "")
    clean = string.gsub(clean, "^%s+", "")
    clean = string.gsub(clean, "%s+$", "")
    return string.upper(clean)
end

local function ToggleQuickButton(id, labelText, getState, setState)
    if QuickButtons[id] then
        if QuickButtons[id].Frame then
            QuickButtons[id].Frame:Destroy()
        end
        QuickButtons[id] = nil
        return
    end

    QuickCount += 1
    local offsetY = ((QuickCount - 1) % 3) * 80
    local offsetX = math.floor((QuickCount - 1) / 3) * 80

    local wrap = New("Frame", {
        Name = "Quick_" .. tostring(id),
        Size = UDim2.new(0, 70, 0, 70),
        Position = UDim2.new(0.72, offsetX, 0.16, offsetY),
        BackgroundColor3 = getState() and Color3.fromRGB(235, 38, 62) or Color3.fromRGB(16, 17, 23),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ZIndex = 18
    }, QuickButtonsFolder)
    New("UICorner", {CornerRadius = UDim.new(0, 15)}, wrap)

    local stroke = New("UIStroke", {
        Color = getState() and Color3.fromRGB(255, 110, 130) or Color3.fromRGB(54, 56, 72),
        Thickness = 1.8,
        Transparency = 0.1
    }, wrap)

    local actBtn = New("TextButton", {
        Size = UDim2.new(1, -8, 0, 38),
        Position = UDim2.new(0, 4, 0, 8),
        BackgroundTransparency = 1,
        Text = GetShortTitle(labelText),
        TextColor3 = getState() and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(178, 182, 198),
        TextSize = 11,
        Font = Enum.Font.GothamBlack,
        TextWrapped = true,
        AutoButtonColor = false,
        ZIndex = 19
    }, wrap)

    local statusRow = New("Frame", {
        Size = UDim2.new(1, -8, 0, 14),
        Position = UDim2.new(0, 4, 1, -18),
        BackgroundTransparency = 1,
        ZIndex = 19
    }, wrap)

    local statusDot = New("Frame", {
        Size = UDim2.new(0, 5, 0, 5),
        Position = UDim2.new(0.5, -18, 0.5, -2.5),
        BackgroundColor3 = getState() and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 124, 142),
        BorderSizePixel = 0,
        ZIndex = 20
    }, statusRow)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, statusDot)

    local statusText = New("TextLabel", {
        Size = UDim2.new(0, 26, 1, 0),
        Position = UDim2.new(0.5, -10, 0, 0),
        BackgroundTransparency = 1,
        Text = getState() and "ON" or "OFF",
        TextColor3 = getState() and Color3.fromRGB(255, 235, 238) or Color3.fromRGB(135, 138, 156),
        TextSize = 10,
        Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 20
    }, statusRow)

    local removeBtn = New("TextButton", {
        Size = UDim2.new(0, 15, 0, 15),
        Position = UDim2.new(1, -17, 0, 2),
        BackgroundColor3 = Color3.fromRGB(10, 10, 14),
        BackgroundTransparency = 0.35,
        Text = "✕",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 8,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        ZIndex = 21
    }, wrap)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, removeBtn)

    local function SyncVisual()
        if not wrap.Parent then return end
        local on = getState()
        TweenService:Create(wrap, TweenInfo.new(0.14), {
            BackgroundColor3 = on and Color3.fromRGB(235, 38, 62) or Color3.fromRGB(16, 17, 23)
        }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.14), {
            Color = on and Color3.fromRGB(255, 110, 130) or Color3.fromRGB(54, 56, 72)
        }):Play()
        actBtn.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(178, 182, 198)
        statusDot.BackgroundColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 124, 142)
        statusText.Text = on and "ON" or "OFF"
        statusText.TextColor3 = on and Color3.fromRGB(255, 235, 238) or Color3.fromRGB(135, 138, 156)
    end

    actBtn.MouseButton1Click:Connect(function()
        setState(not getState())
        SyncVisual()
    end)

    removeBtn.MouseButton1Click:Connect(function()
        wrap:Destroy()
        QuickButtons[id] = nil
    end)

    MakeDraggable(wrap, actBtn)

    QuickButtons[id] = {
        Frame = wrap,
        Sync = SyncVisual
    }
end

-- ==========================================
-- КНОПКА ОТКРЫТИЯ GUI
-- ==========================================
ToggleOuter = New("Frame", {
    Name = "TigerButtonWrap",
    Size = UDim2.new(0, 64, 0, 64),
    Position = UDim2.new(0, 16, 0.5, -32),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BackgroundTransparency = 0.72,
    Visible = false,
    ZIndex = 20
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, ToggleOuter)

ToggleBtn = New("TextButton", {
    Name = "TigerToggle",
    Size = UDim2.new(0, 52, 0, 52),
    Position = UDim2.new(0.5, -26, 0.5, -26),
    BackgroundColor3 = Color3.fromRGB(14, 14, 21),
    Text = "",
    AutoButtonColor = false,
    ZIndex = 21
}, ToggleOuter)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, ToggleBtn)
New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 22, 76)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 14, 8))
    },
    Rotation = 135
}, ToggleBtn)

ToggleStroke = New("UIStroke", {
    Color = Color3.fromRGB(255, 132, 0),
    Thickness = 2.5
}, ToggleBtn)

local tigerArt = BuildIcon(ToggleBtn, "tiger", 28, 22)
tigerArt.Position = UDim2.new(0.5, -14, 0.5, -14)

MakeDraggable(ToggleOuter, ToggleBtn)

-- ==========================================
-- КОМПАКТНОЕ КРАСИВОЕ МЕНЮ TigerHub
-- ==========================================
local MainGlow = New("Frame", {
    Name = "MainGlow",
    Size = UDim2.new(0, 476, 0, 302),
    Position = UDim2.new(0.5, -238, 0.5, -151),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BackgroundTransparency = 0.85,
    Visible = false,
    ZIndex = 9
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(0, 24)}, MainGlow)
local MainGlowScale = New("UIScale", {Scale = 0.85}, MainGlow)

local MainFrame = New("Frame", {
    Name = "MainFrame",
    Size = UDim2.new(0, 458, 0, 284),
    Position = UDim2.new(0.5, -229, 0.5, -142),
    BackgroundColor3 = Color3.fromRGB(10, 10, 16),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = 10
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(0, 20)}, MainFrame)
local MainScale = New("UIScale", {Scale = 0.85}, MainFrame)

local MainStroke = New("UIStroke", {
    Color = Color3.fromRGB(255, 255, 255),
    Thickness = 2,
    Transparency = 0.06
}, MainFrame)

local MainStrokeGrad = New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 132, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(182, 82, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 225, 255))
    }
}, MainStroke)

New("UIGradient", {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 22, 74)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 10, 16)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 20, 8))
    },
    Rotation = 35
}, MainFrame)

local BgFloatLayer = New("Frame", {
    Name = "FloatingBackdrop",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 10
}, MainFrame)

local FloatItems = {}
local floatPresets = {
    {w = 68, h = 68, x = 0.16, y = 0.24, rad = 1, col = Color3.fromRGB(255, 132, 0), tr = 0.88, spd = 1.0, amp = 7, rot = 15},
    {w = 82, h = 82, x = 0.78, y = 0.28, rad = 1, col = Color3.fromRGB(182, 82, 255), tr = 0.88, spd = 0.8, amp = 8, rot = -13},
    {w = 56, h = 56, x = 0.50, y = 0.74, rad = 0.35, col = Color3.fromRGB(0, 225, 255), tr = 0.90, spd = 1.15, amp = 7, rot = 20}
}

for idx, p in ipairs(floatPresets) do
    local orb = New("Frame", {
        Name = "FloatOrb_" .. tostring(idx),
        Size = UDim2.new(0, p.w, 0, p.h),
        Position = UDim2.new(p.x, -p.w * 0.5, p.y, -p.h * 0.5),
        BackgroundColor3 = p.col,
        BackgroundTransparency = p.tr,
        BorderSizePixel = 0,
        ZIndex = 10
    }, BgFloatLayer)
    New("UICorner", {CornerRadius = UDim.new(p.rad, 0)}, orb)
    New("UIStroke", {Color = p.col, Thickness = 1.1, Transparency = 0.65}, orb)
    table.insert(FloatItems, {
        Frame = orb,
        BaseX = p.x,
        BaseY = p.y,
        W = p.w,
        H = p.h,
        Speed = p.spd,
        Amp = p.amp,
        Rot = p.rot,
        Phase = idx * 1.15
    })
end

local TopBar = New("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(17, 17, 26),
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 12
}, MainFrame)

local TopShimmer = New("Frame", {
    Size = UDim2.new(0, 76, 1, 0),
    Position = UDim2.new(0, -80, 0, 0),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.92,
    BorderSizePixel = 0,
    ZIndex = 12
}, TopBar)
New("UIGradient", {
    Transparency = NumberSequence.new{
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.2),
        NumberSequenceKeypoint.new(1, 1)
    }
}, TopShimmer)

local AccentBar = New("Frame", {
    Size = UDim2.new(0, 4, 0, 22),
    Position = UDim2.new(0, 12, 0.5, -11),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BorderSizePixel = 0,
    ZIndex = 13
}, TopBar)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, AccentBar)

New("TextLabel", {
    Size = UDim2.new(0, 122, 1, 0),
    Position = UDim2.new(0, 22, 0, 0),
    BackgroundTransparency = 1,
    Text = "TigerHub",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 16.5,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 13
}, TopBar)

local Badge = New("TextLabel", {
    Size = UDim2.new(0, 68, 0, 19),
    Position = UDim2.new(0, 108, 0.5, -9.5),
    BackgroundColor3 = Color3.fromRGB(182, 82, 255),
    BackgroundTransparency = 0.72,
    Text = "FRUIT • v3.7",
    TextColor3 = Color3.fromRGB(246, 214, 255),
    TextSize = 9.5,
    Font = Enum.Font.GothamBlack,
    ZIndex = 13
}, TopBar)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, Badge)

local CloseBtn = New("TextButton", {
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -34, 0.5, -13),
    BackgroundColor3 = Color3.fromRGB(38, 22, 28),
    Text = "✕",
    TextColor3 = Color3.fromRGB(255, 120, 130),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 13
}, TopBar)
New("UICorner", {CornerRadius = UDim.new(0, 8)}, CloseBtn)

New("Frame", {
    Size = UDim2.new(1, -20, 0, 1),
    Position = UDim2.new(0, 10, 0, 42),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.87,
    BorderSizePixel = 0,
    ZIndex = 12
}, MainFrame)

MakeDraggable(MainFrame, TopBar)

local function SetMenuState(open)
    Config.MenuOpen = open
    if open then
        MainFrame.Visible = true
        MainGlow.Visible = true
        MainScale.Scale = 0.85
        MainGlowScale.Scale = 0.85
        TweenService:Create(MainScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        TweenService:Create(MainGlowScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    else
        local t1 = TweenService:Create(MainScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.85})
        local t2 = TweenService:Create(MainGlowScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.85})
        t1:Play()
        t2:Play()
        t1.Completed:Connect(function()
            if not Config.MenuOpen then
                MainFrame.Visible = false
                MainGlow.Visible = false
            end
        end)
    end
end

ToggleBtn.MouseButton1Click:Connect(function() SetMenuState(not Config.MenuOpen) end)
CloseBtn.MouseButton1Click:Connect(function() SetMenuState(false) end)

local NavPanel = New("Frame", {
    Size = UDim2.new(0, 118, 1, -52),
    Position = UDim2.new(0, 8, 0, 47),
    BackgroundColor3 = Color3.fromRGB(15, 15, 23),
    BackgroundTransparency = 0.22,
    BorderSizePixel = 0,
    ZIndex = 11
}, MainFrame)
New("UICorner", {CornerRadius = UDim.new(0, 12)}, NavPanel)
New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.91}, NavPanel)
New("UIListLayout", {Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center}, NavPanel)
New("UIPadding", {PaddingTop = UDim.new(0, 6)}, NavPanel)

local ContentPanel = New("Frame", {
    Size = UDim2.new(1, -138, 1, -52),
    Position = UDim2.new(0, 132, 0, 47),
    BackgroundTransparency = 1,
    ZIndex = 11
}, MainFrame)

local NavButtons = {}
local Pages = {}

local function AddTab(tabName, iconKind)
    local btn = New("TextButton", {
        Size = UDim2.new(1, -10, 0, 30),
        BackgroundColor3 = Color3.fromRGB(24, 24, 36),
        BackgroundTransparency = 0.14,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 12
    }, NavPanel)
    New("UICorner", {CornerRadius = UDim.new(0, 9)}, btn)

    local tabIcon = BuildIcon(btn, iconKind, 14, 13)
    tabIcon.Position = UDim2.new(0, 8, 0.5, -7)

    local lbl = New("TextLabel", {
        Size = UDim2.new(1, -28, 1, 0),
        Position = UDim2.new(0, 26, 0, 0),
        BackgroundTransparency = 1,
        Text = tabName,
        TextColor3 = Color3.fromRGB(178, 178, 196),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13
    }, btn)

    local page = New("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Color3.fromRGB(255, 132, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 12
    }, ContentPanel)
    New("UIListLayout", {Padding = UDim.new(0, 6)}, page)
    New("UIPadding", {PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 5)}, page)

    NavButtons[tabName] = {Btn = btn, Label = lbl}
    Pages[tabName] = page

    btn.MouseButton1Click:Connect(function()
        for name, item in pairs(NavButtons) do
            local active = (name == tabName)
            TweenService:Create(item.Btn, TweenInfo.new(0.14), {
                BackgroundColor3 = active and Color3.fromRGB(255, 132, 0) or Color3.fromRGB(24, 24, 36),
                BackgroundTransparency = active and 0.05 or 0.14
            }):Play()
            item.Label.TextColor3 = active and Color3.fromRGB(14, 14, 18) or Color3.fromRGB(178, 178, 196)
            Pages[name].Visible = active
        end
    end)

    return page
end

local UISyncList = {}

local function MakeToggle(parent, id, labelText, getVal, onToggle)
    local active = getVal()
    local card = New("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Color3.fromRGB(21, 21, 31),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 13
    }, parent)
    New("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
    New("UIGradient", {
        Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 24, 58)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 26))
        },
        Rotation = 90
    }, card)

    local cardStroke = New("UIStroke", {
        Color = active and Color3.fromRGB(255, 132, 0) or Color3.fromRGB(255, 255, 255),
        Thickness = active and 1.3 or 1,
        Transparency = active and 0.25 or 0.91
    }, card)

    local ledDot = New("Frame", {
        Size = UDim2.new(0, 6, 0, 6),
        Position = UDim2.new(0, 10, 0.5, -3),
        BackgroundColor3 = active and Color3.fromRGB(80, 255, 130) or Color3.fromRGB(90, 90, 115),
        BorderSizePixel = 0,
        ZIndex = 14
    }, card)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, ledDot)

    local labelBtn = New("TextButton", {
        Size = UDim2.new(1, -86, 1, 0),
        Position = UDim2.new(0, 21, 0, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = Color3.fromRGB(248, 248, 255),
        TextSize = 11.5,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutoButtonColor = false,
        ZIndex = 14
    }, card)

    local editBtn = New("TextButton", {
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(1, -74, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(38, 26, 54),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 15
    }, card)
    New("UICorner", {CornerRadius = UDim.new(0, 7)}, editBtn)
    New("UIStroke", {Color = Color3.fromRGB(255, 148, 35), Thickness = 1.1, Transparency = 0.45}, editBtn)
    local editArt = BuildIcon(editBtn, "edit", 13, 16)
    editArt.Position = UDim2.new(0.5, -6.5, 0.5, -6.5)

    local switchBtn = New("TextButton", {
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -44, 0.5, -10),
        BackgroundColor3 = active and Color3.fromRGB(255, 132, 0) or Color3.fromRGB(44, 44, 60),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 14
    }, card)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, switchBtn)
    New("UIStroke", {
        Color = active and Color3.fromRGB(255, 200, 110) or Color3.fromRGB(110, 110, 140),
        Thickness = 1.1,
        Transparency = 0.35
    }, switchBtn)

    local knob = New("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = active and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        ZIndex = 15
    }, switchBtn)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    local function RefreshVisual(state)
        active = state
        switchBtn.BackgroundColor3 = active and Color3.fromRGB(255, 132, 0) or Color3.fromRGB(44, 44, 60)
        knob.Position = active and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        ledDot.BackgroundColor3 = active and Color3.fromRGB(80, 255, 130) or Color3.fromRGB(90, 90, 115)
        cardStroke.Color = active and Color3.fromRGB(255, 132, 0) or Color3.fromRGB(255, 255, 255)
        cardStroke.Thickness = active and 1.3 or 1
        cardStroke.Transparency = active and 0.25 or 0.91
        if QuickButtons[id] then
            QuickButtons[id].Sync()
        end
    end

    local function ApplyState(newState)
        RefreshVisual(newState)
        onToggle(newState)
    end

    table.insert(UISyncList, function()
        RefreshVisual(getVal())
    end)

    labelBtn.MouseButton1Click:Connect(function() ApplyState(not active) end)
    switchBtn.MouseButton1Click:Connect(function() ApplyState(not active) end)
    editBtn.MouseButton1Click:Connect(function()
        ToggleQuickButton(id, labelText, function() return active end, ApplyState)
    end)
end

local function MakeSlider(parent, labelText, minV, maxV, getVal, suffix, onChange, formatFn)
    local value = getVal()
    local function FormatLabel(v)
        if formatFn then
            return formatFn(v)
        end
        return string.format("%s: %d%s", labelText, v, suffix or "")
    end

    local card = New("Frame", {
        Size = UDim2.new(1, 0, 0, 45),
        BackgroundColor3 = Color3.fromRGB(20, 20, 30),
        BackgroundTransparency = 0.14,
        ZIndex = 13
    }, parent)
    New("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
    New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.92}, card)

    local title = New("TextLabel", {
        Size = UDim2.new(1, -20, 0, 18),
        Position = UDim2.new(0, 10, 0, 3),
        BackgroundTransparency = 1,
        Text = FormatLabel(value),
        TextColor3 = Color3.fromRGB(244, 244, 252),
        TextSize = 11.5,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 14
    }, card)

    local bar = New("TextButton", {
        Size = UDim2.new(1, -20, 0, 14),
        Position = UDim2.new(0, 10, 0, 25),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 14
    }, card)

    local rail = New("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, -3),
        BackgroundColor3 = Color3.fromRGB(40, 40, 56),
        BorderSizePixel = 0,
        ZIndex = 14
    }, bar)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, rail)

    local fill = New("Frame", {
        Size = UDim2.new((value - minV) / math.max(maxV - minV, 1), 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(255, 132, 0),
        BorderSizePixel = 0,
        ZIndex = 15
    }, rail)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

    local function RefreshSlider(newV)
        value = math.clamp(newV, minV, maxV)
        local ratio = (value - minV) / math.max(maxV - minV, 1)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        title.Text = FormatLabel(value)
    end

    table.insert(UISyncList, function()
        RefreshSlider(getVal())
    end)

    local sliding = false
    local activeSlideInput = nil

    local function ApplyPos(input)
        local width = math.max(rail.AbsoluteSize.X, 1)
        local ratio = math.clamp((input.Position.X - rail.AbsolutePosition.X) / width, 0, 1)
        local v = math.floor(minV + (maxV - minV) * ratio)
        RefreshSlider(v)
        onChange(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            activeSlideInput = input
            ApplyPos(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input == activeSlideInput then
            sliding = false
            activeSlideInput = nil
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if sliding and input == activeSlideInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            ApplyPos(input)
        end
    end)
end

local function MakeActionButton(parent, text, syncTextFn, onClick)
    local btn = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Color3.fromRGB(30, 23, 44),
        Text = text,
        TextColor3 = Color3.fromRGB(255, 188, 78),
        TextSize = 11.5,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        ZIndex = 13
    }, parent)
    New("UICorner", {CornerRadius = UDim.new(0, 10)}, btn)
    New("UIStroke", {Color = Color3.fromRGB(255, 132, 0), Thickness = 1.2, Transparency = 0.4}, btn)
    New("UIGradient", {
        Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 28, 60)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 18, 32))
        },
        Rotation = 90
    }, btn)

    if syncTextFn then
        table.insert(UISyncList, function()
            btn.Text = syncTextFn()
        end)
    end

    btn.MouseButton1Click:Connect(function() onClick(btn) end)
    return btn
end

local function MakeMacroLetterBox(parent, labelText, getVal, onChanged)
    local card = New("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Color3.fromRGB(20, 20, 30),
        BackgroundTransparency = 0.14,
        ZIndex = 13
    }, parent)
    New("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
    New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.91}, card)

    New("TextLabel", {
        Size = UDim2.new(1, -68, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = Color3.fromRGB(240, 240, 252),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 14
    }, card)

    local box = New("TextBox", {
        Size = UDim2.new(0, 48, 0, 24),
        Position = UDim2.new(1, -56, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(13, 13, 20),
        Text = getVal(),
        PlaceholderText = "A-Z",
        PlaceholderColor3 = Color3.fromRGB(115, 115, 138),
        TextColor3 = Color3.fromRGB(255, 200, 105),
        TextSize = 11.5,
        Font = Enum.Font.GothamBlack,
        ClearTextOnFocus = false,
        ZIndex = 14
    }, card)
    New("UICorner", {CornerRadius = UDim.new(0, 7)}, box)
    New("UIStroke", {Color = Color3.fromRGB(255, 132, 0), Thickness = 1, Transparency = 0.55}, box)

    table.insert(UISyncList, function()
        box.Text = getVal()
    end)

    box.FocusLost:Connect(function()
        local cleaned = string.gsub(box.Text, "%s+", "")
        if cleaned == "" then
            cleaned = getVal()
        else
            cleaned = string.sub(string.upper(cleaned), 1, 1)
        end
        box.Text = cleaned
        onChanged(cleaned)
    end)
end

SyncAllUI = function()
    for _, fn in ipairs(UISyncList) do
        fn()
    end
end

-- ==========================================
-- ВКЛАДКИ
-- ==========================================
local AimPage = AddTab("Aimbot", "aim")
local EspPage = AddTab("ESP", "esp")
local VisPage = AddTab("Visuals", "vis")
local MovePage = AddTab("Movement", "move")
local MacroPage = AddTab("Macro", "macro")
local FarmPage = AddTab("Auto Farm", "farm")
local FruitPage = AddTab("Fruit", "fruit")
local CfgPage = AddTab("Configs", "cfg")

NavButtons["Aimbot"].Btn.BackgroundColor3 = Color3.fromRGB(255, 132, 0)
NavButtons["Aimbot"].Btn.BackgroundTransparency = 0.05
NavButtons["Aimbot"].Label.TextColor3 = Color3.fromRGB(14, 14, 18)
Pages["Aimbot"].Visible = true

-- AIMBOT
MakeToggle(AimPage, "aimbot", "Aimbot (Все)", function() return Config.AimbotEnabled end, function(v) Config.AimbotEnabled = v end)
MakeToggle(AimPage, "fastattack", "Fast Attack", function() return Config.FastAttackEnabled end, function(v) Config.FastAttackEnabled = v end)
MakeSlider(AimPage, "Скорость Fast Attack", 5, 40, function() return Config.FastAttackCPS end, " CPS", function(v) Config.FastAttackCPS = v end)
MakeToggle(AimPage, "superrange", "Super Range Attack", function() return Config.SuperRangeEnabled end, function(v) Config.SuperRangeEnabled = v end)
MakeSlider(AimPage, "Дист. Super Range", 15, 150, function() return Config.SuperRangeStuds end, "st", function(v) Config.SuperRangeStuds = v end)
MakeToggle(AimPage, "skillaim", "Skill Silent Aim", function() return Config.SkillSilentAim end, function(v) Config.SkillSilentAim = v end)
MakeToggle(AimPage, "sticky", "Sticky Target", function() return Config.StickyTarget end, function(v) Config.StickyTarget = v end)
MakeToggle(AimPage, "showfov", "Круг FOV", function() return Config.AimbotShowFOV end, function(v) Config.AimbotShowFOV = v end)
MakeToggle(AimPage, "glowfov", "Свечение FOV", function() return Config.AimbotGlow end, function(v) Config.AimbotGlow = v end)
MakeSlider(AimPage, "Макс. дист. Aim", 50, 200, function() return Config.AimbotMaxMeters end, "м", function(v) Config.AimbotMaxMeters = v end)
MakeSlider(AimPage, "Радиус FOV", 45, 340, function() return Config.AimbotFOV end, "px", function(v) Config.AimbotFOV = v end)
MakeSlider(AimPage, "Плавность", 1, 10, function() return Config.AimbotSmooth end, "", function(v) Config.AimbotSmooth = v end)

MakeToggle(AimPage, "hitbox", "Hitbox Expander (Все)", function() return Config.HitboxEnabled end, function(v) Config.HitboxEnabled = v end)
MakeToggle(AimPage, "hidehitbox", "Скрыть красную голову", function() return Config.HitboxHideVisual end, function(v) Config.HitboxHideVisual = v end)
MakeSlider(AimPage, "Размер Hitbox", 2, 50, function() return Config.HitboxSize end, "", function(v) Config.HitboxSize = v end)

MakeActionButton(AimPage, "Hitbox Цель: Head (Голова)", function()
    return "Hitbox Цель: " .. (Config.HitboxTarget == "Head" and "Head (Голова)" or "Body (Тело)")
end, function(btn)
    Config.HitboxTarget = (Config.HitboxTarget == "Head") and "Root" or "Head"
    btn.Text = "Hitbox Цель: " .. (Config.HitboxTarget == "Head" and "Head (Голова)" or "Body (Тело)")
end)

MakeActionButton(AimPage, "Цвет: Rainbow", function()
    return "Цвет: " .. Config.AimbotColor
end, function(btn)
    ColorIndex = (ColorIndex % #ColorList) + 1
    Config.AimbotColor = ColorList[ColorIndex]
    btn.Text = "Цвет: " .. Config.AimbotColor
end)

MakeActionButton(AimPage, "Цель Aim: Head (Голова)", function()
    return "Цель Aim: " .. (Config.AimbotPart == "Head" and "Head (Голова)" or "Body (Тело)")
end, function(btn)
    Config.AimbotPart = (Config.AimbotPart == "Head") and "HumanoidRootPart" or "Head"
    btn.Text = "Цель Aim: " .. (Config.AimbotPart == "Head" and "Head (Голова)" or "Body (Тело)")
end)

-- ESP
MakeToggle(EspPage, "espall", "ESP All (Игроки / NPC)", function() return Config.ESPEnabled end, function(v) Config.ESPEnabled = v end)
MakeToggle(EspPage, "centertracer", "Линия от центра к ближнему", function() return Config.CenterTracer end, function(v) Config.CenterTracer = v end)
MakeToggle(EspPage, "espboxes", "ESP Boxes", function() return Config.ESPBoxes end, function(v) Config.ESPBoxes = v end)
MakeToggle(EspPage, "espchams", "ESP Chams", function() return Config.ESPChams end, function(v) Config.ESPChams = v end)
MakeToggle(EspPage, "esphp", "Health Bar", function() return Config.ESPHealth end, function(v) Config.ESPHealth = v end)
MakeToggle(EspPage, "espline", "Snaplines (Снизу)", function() return Config.ESPSnaplines end, function(v) Config.ESPSnaplines = v end)
MakeToggle(EspPage, "espinfo", "Name & Dist", function() return Config.ESPInfo end, function(v) Config.ESPInfo = v end)
MakeSlider(EspPage, "Дистанция ESP", 50, 300, function() return Config.ESPMaxMeters end, "м", function(v) Config.ESPMaxMeters = v end)

-- VISUALS
MakeToggle(VisPage, "stretch", "Растяг CFrame", function() return Config.StretchEnabled end, function(v) Config.StretchEnabled = v end)
MakeSlider(VisPage, "Растяжение", 100, 160, function() return Config.StretchAmount end, "%", function(v) Config.StretchAmount = v end)

MakeToggle(VisPage, "circle", "Обычный круг", function() return Config.CircleEnabled end, function(v) Config.CircleEnabled = v end)
MakeSlider(VisPage, "Размер круга", 20, 260, function() return Config.CircleRadius end, "px", function(v) Config.CircleRadius = v end)

MakeToggle(VisPage, "noshake", "No Shake", function() return Config.NoShake end, function(v) Config.NoShake = v end)
MakeToggle(VisPage, "fov", "Custom FOV", function() return Config.FOVEnabled end, function(v) Config.FOVEnabled = v end)
MakeSlider(VisPage, "FOV камеры", 70, 120, function() return Config.PlayerFOV end, "", function(v) Config.PlayerFOV = v end)
MakeToggle(VisPage, "nofog", "No Fog", function() return Config.NoFog end, function(v)
    Config.NoFog = v
    ApplyLightingAndVisualFlags()
end)
MakeToggle(VisPage, "fullbright", "Fullbright", function() return Config.Fullbright end, function(v)
    Config.Fullbright = v
    ApplyLightingAndVisualFlags()
end)
MakeToggle(VisPage, "fpsboost", "FPS Boost", function() return Config.FPSBoost end, function(v)
    Config.FPSBoost = v
    ApplyLightingAndVisualFlags()
    task.spawn(function()
        for _, desc in ipairs(Workspace:GetDescendants()) do
            if v and desc:IsA("BasePart") then
                desc.Material = Enum.Material.SmoothPlastic
            elseif v and (desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Fire") or desc:IsA("Smoke")) then
                desc.Enabled = false
            end
        end
    end)
end)

-- MOVEMENT
MakeToggle(MovePage, "speed", "SpeedHack", function() return Config.SpeedEnabled end, function(v) Config.SpeedEnabled = v end)
MakeSlider(MovePage, "Скорость бега", 16, 160, function() return Config.WalkSpeed end, "", function(v) Config.WalkSpeed = v end)
MakeToggle(MovePage, "jump", "High Jump", function() return Config.JumpEnabled end, function(v) Config.JumpEnabled = v end)
MakeSlider(MovePage, "Сила прыжка", 50, 220, function() return Config.JumpPower end, "", function(v) Config.JumpPower = v end)

-- MACRO
local MacroStatusLabel = New("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "Цикл: [1 -> буква] -> [2 -> буква] -> [3 -> буква] -> [4 -> буква]",
    TextColor3 = Color3.fromRGB(255, 195, 95),
    TextSize = 10.5,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 13
}, MacroPage)

MakeToggle(MacroPage, "macrorun", "Macro", function() return Config.MacroEnabled end, function(v)
    Config.MacroEnabled = v
    MacroStatusLabel.Text = v and "Macro: запуск через VirtualInputManager..." or "Macro: остановлен"
end)
MakeSlider(MacroPage, "Задержка", 40, 600, function() return Config.MacroDelayMs end, "мс", function(v) Config.MacroDelayMs = v end)
MakeMacroLetterBox(MacroPage, "Шаг 1: нажать 1, затем буква", function() return Config.MacroKey1 end, function(ch) Config.MacroKey1 = ch end)
MakeMacroLetterBox(MacroPage, "Шаг 2: нажать 2, затем буква", function() return Config.MacroKey2 end, function(ch) Config.MacroKey2 = ch end)
MakeMacroLetterBox(MacroPage, "Шаг 3: нажать 3, затем буква", function() return Config.MacroKey3 end, function(ch) Config.MacroKey3 = ch end)
MakeMacroLetterBox(MacroPage, "Шаг 4: нажать 4, затем буква", function() return Config.MacroKey4 end, function(ch) Config.MacroKey4 = ch end)

-- AUTO FARM
local FarmStatusLabel = New("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "Lvl: -- | Quest: ожидание...",
    TextColor3 = Color3.fromRGB(95, 255, 165),
    TextSize = 10.5,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 13
}, FarmPage)

MakeToggle(FarmPage, "autofarm", "Auto Farm", function() return Config.AutoFarmEnabled end, function(v)
    Config.AutoFarmEnabled = v
    FarmStatusLabel.Text = v and "Auto Farm: старт..." or "Auto Farm: выключен"
end)
MakeToggle(FarmPage, "autoquest", "Auto Quest (По уровню)", function() return Config.AutoQuestEnabled end, function(v)
    Config.AutoQuestEnabled = v
end)
MakeToggle(FarmPage, "bringmob", "Собрать мобов в кучу", function() return Config.BringMobEnabled end, function(v)
    Config.BringMobEnabled = v
end)
MakeSlider(FarmPage, "Слот скилла", 1, 4, function() return Config.AutoFarmSlot end, "", function(v)
    Config.AutoFarmSlot = v
end)
MakeSlider(FarmPage, "Радиус стягивания", 15, 120, function() return Config.BringRadiusStuds end, "st", function(v)
    Config.BringRadiusStuds = v
end)
MakeSlider(FarmPage, "Дист. поиска мобов", 100, 1200, function() return Config.AutoFarmMaxStuds end, "st", function(v)
    Config.AutoFarmMaxStuds = v
end)

-- FRUIT TAB (ТОЛЬКО ТОЧНОЕ ИМЯ "Fruit")
local FruitStatusLabel = New("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "Fruit (exact): ∞м | Ожидание...",
    TextColor3 = Color3.fromRGB(255, 125, 185),
    TextSize = 10.5,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 13
}, FruitPage)

MakeToggle(FruitPage, "fruitesp", "ESP Fruit", function() return Config.FruitESPEnabled end, function(v)
    Config.FruitESPEnabled = v
end)
MakeToggle(FruitPage, "fruitname", "Название Fruit", function() return Config.FruitESPName end, function(v)
    Config.FruitESPName = v
end)
MakeToggle(FruitPage, "fruitglow", "Подсветка Fruit", function() return Config.FruitESPGlow end, function(v)
    Config.FruitESPGlow = v
end)
MakeToggle(FruitPage, "fruittracer", "Трейсер к Fruit", function() return Config.FruitESPTracer end, function(v)
    Config.FruitESPTracer = v
end)
MakeSlider(FruitPage, "Дистанция Fruit", 10, FRUIT_UNLIMITED_METERS, function() return Config.FruitMaxMeters end, "м", function(v)
    Config.FruitMaxMeters = v
end, function(v)
    if v >= FRUIT_UNLIMITED_METERS then
        return "Дистанция Fruit: Безлимит (5000м)"
    end
    return string.format("Дистанция Fruit: %dм", v)
end)
MakeToggle(FruitPage, "fruitfarm", "Fruit Farm (Полёт)", function() return Config.FruitFarmEnabled end, function(v)
    Config.FruitFarmEnabled = v
    FruitStatusLabel.Text = v and "Fruit Farm: полёт к Fruit..." or "Fruit Farm: выключен"
end)

-- CONFIGS TAB
local Slots = {"Slot 1", "Slot 2", "Slot 3"}
local SlotIdx = 1

local CfgInfoLabel = New("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "Слот: Slot 1 • Конфиг готов",
    TextColor3 = Color3.fromRGB(255, 195, 95),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 13
}, CfgPage)

MakeActionButton(CfgPage, "Слот конфига: Slot 1", function()
    return "Слот конфига: " .. SelectedSlot
end, function(btn)
    SlotIdx = (SlotIdx % #Slots) + 1
    SelectedSlot = Slots[SlotIdx]
    btn.Text = "Слот конфига: " .. SelectedSlot
    CfgInfoLabel.Text = "Выбран слот: " .. SelectedSlot
end)

MakeActionButton(CfgPage, "Сохранить конфиг", nil, function()
    SaveConfigSlot(SelectedSlot)
    CfgInfoLabel.TextColor3 = Color3.fromRGB(95, 255, 145)
    CfgInfoLabel.Text = "Сохранено в " .. SelectedSlot
end)

MakeActionButton(CfgPage, "Загрузить конфиг", nil, function()
    local ok = LoadConfigSlot(SelectedSlot)
    if ok then
        CfgInfoLabel.TextColor3 = Color3.fromRGB(95, 255, 145)
        CfgInfoLabel.Text = "Загружен " .. SelectedSlot
    else
        CfgInfoLabel.TextColor3 = Color3.fromRGB(255, 120, 130)
        CfgInfoLabel.Text = SelectedSlot .. " пуст — сначала сохраните"
    end
end)

-- ==========================================
-- КРУГ VISUALS, FOV КРУГ И ЦЕНТРАЛЬНАЯ ЛИНИЯ
-- ==========================================
local CustomCircle = New("Frame", {
    Name = "VisualCustomCircle",
    Size = UDim2.new(0, Config.CircleRadius * 2, 0, Config.CircleRadius * 2),
    Position = UDim2.new(0.5, -Config.CircleRadius, 0.5, -Config.CircleRadius),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BackgroundTransparency = 0.94,
    Visible = false,
    ZIndex = 2
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, CustomCircle)
local CustomCircleStroke = New("UIStroke", {
    Color = Color3.fromRGB(255, 132, 0),
    Thickness = 2,
    Transparency = 0.12
}, CustomCircle)

local FovFrame = New("Frame", {
    Name = "FovRing",
    Size = UDim2.new(0, Config.AimbotFOV * 2, 0, Config.AimbotFOV * 2),
    Position = UDim2.new(0.5, -Config.AimbotFOV, 0.5, -Config.AimbotFOV),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 3
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, FovFrame)
local FovStroke = New("UIStroke", {Color = Color3.fromRGB(255, 132, 0), Thickness = 2}, FovFrame)

local FovHalo = New("Frame", {
    Size = UDim2.new(1, 12, 1, 12),
    Position = UDim2.new(0, -6, 0, -6),
    BackgroundTransparency = 1,
    ZIndex = 2
}, FovFrame)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, FovHalo)
local FovHaloStroke = New("UIStroke", {
    Color = Color3.fromRGB(255, 132, 0),
    Thickness = 7,
    Transparency = 0.68
}, FovHalo)

local CenterTracerLine = New("Frame", {
    Name = "CenterNearestTracer",
    Size = UDim2.new(0, 2.5, 0, 10),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 6
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, CenterTracerLine)

local CenterOriginDot = New("Frame", {
    Name = "CenterOriginDot",
    Size = UDim2.new(0, 8, 0, 8),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 7
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, CenterOriginDot)
New("UIStroke", {Color = Color3.fromRGB(255, 132, 0), Thickness = 2}, CenterOriginDot)

local CenterTargetDot = New("Frame", {
    Name = "CenterTargetDot",
    Size = UDim2.new(0, 10, 0, 10),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(255, 132, 0),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 7
}, ScreenGui)
New("UICorner", {CornerRadius = UDim.new(1, 0)}, CenterTargetDot)
New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1.6}, CenterTargetDot)

-- ==========================================
-- ПОИСК ЦЕЛЕЙ (ОПТИМИЗИРОВАНО: ТОЛЬКО КОГДА ВКЛЮЧЕНО)
-- ==========================================
local Targets = {}
local ActiveSilentPart = nil

local function GetBestParts(char)
    local hum = char:FindFirstChildWhichIsA("Humanoid")
    if not hum or hum.Health <= 0 then return nil end

    local root = char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("Torso")
        or char:FindFirstChildWhichIsA("BasePart")

    if not root then return nil end
    local head = char:FindFirstChild("Head") or root
    return hum, root, head
end

local function AddCandidate(char, map)
    if not char or not char:IsA("Model") then return end
    if LocalPlayer.Character and (char == LocalPlayer.Character or char:IsDescendantOf(LocalPlayer.Character)) then return end
    if map[char] then return end

    local hum, root, head = GetBestParts(char)
    if hum and root then
        map[char] = {
            Player = Players:GetPlayerFromCharacter(char),
            Root = root,
            Head = head,
            Hum = hum
        }
    end
end

local function NeedsTargets()
    return Config.AimbotEnabled
        or Config.SkillSilentAim
        or Config.ESPEnabled
        or Config.CenterTracer
        or Config.HitboxEnabled
        or Config.AutoFarmEnabled
        or Config.SuperRangeEnabled
end

local function RefreshTargets()
    if not NeedsTargets() then
        if next(Targets) ~= nil then
            Targets = {}
        end
        return
    end

    local map = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            AddCandidate(plr.Character, map)
        end
    end

    local enemyFolders = {"Enemies", "Enemy", "NPC", "NPCs", "Mobs", "Mob", "Monsters", "Bandits", "Pirates", "Bots"}
    for _, folderName in ipairs(enemyFolders) do
        local folder = Workspace:FindFirstChild(folderName, true)
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                if child:IsA("Model") then
                    AddCandidate(child, map)
                end
            end
        end
    end

    for _, child in ipairs(Workspace:GetChildren()) do
        if child:IsA("Model") and child:FindFirstChildWhichIsA("Humanoid") then
            AddCandidate(child, map)
        end
    end

    Targets = map
end

-- ==========================================
-- ПОИСК ТОЛЬКО "Fruit" (СТРОГО ИМЯ "fruit" БЕЗ ЛИШНИХ СЛОВ)
-- ==========================================
local Fruits = {}

local function IsExactFruitName(inst)
    if not inst then return false end
    if LocalPlayer.Character and inst:IsDescendantOf(LocalPlayer.Character) then return false end
    if LocalPlayer.Backpack and inst:IsDescendantOf(LocalPlayer.Backpack) then return false end
    return string.lower(tostring(inst.Name or "")) == "fruit"
end

local function GetFruitAnchor(inst)
    if inst:IsA("BasePart") then return inst end
    if inst:IsA("Model") then
        return inst.PrimaryPart or inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart", true)
    end
    if inst:IsA("Tool") then
        return inst:FindFirstChild("Handle") or inst:FindFirstChildWhichIsA("BasePart", true)
    end
    return inst:FindFirstChildWhichIsA("BasePart", true)
end

local function IsWithinFruitDistance(partPos)
    if Config.FruitMaxMeters >= FRUIT_UNLIMITED_METERS then
        return true
    end
    local origin = (Camera and Camera.CFrame.Position) or Vector3.zero
    if LocalPlayer.Character then
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            origin = hrp.Position
        end
    end
    local distMeters = (partPos - origin).Magnitude / STUDS_PER_METER
    return distMeters <= Config.FruitMaxMeters
end

local function RefreshFruits()
    if not Config.FruitESPEnabled and not Config.FruitFarmEnabled then
        if #Fruits > 0 then
            Fruits = {}
        end
        return
    end

    local list = {}
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if IsExactFruitName(inst) then
            local part = GetFruitAnchor(inst)
            if part and part:IsA("BasePart") and part.Parent then
                table.insert(list, {
                    Obj = inst,
                    Part = part,
                    Name = "Fruit"
                })
            end
        end
    end

    Fruits = list
end

-- ==========================================
-- FAST ATTACK & SUPER RANGE ATTACK
-- ==========================================
local function TriggerToolAttack()
    local char = LocalPlayer.Character
    if not char then return end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Tool") then
            pcall(function() child:Activate() end)
        end
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        if Config.FastAttackEnabled then
            TriggerToolAttack()
            task.wait(1 / math.max(Config.FastAttackCPS, 1))
        else
            task.wait(0.15)
        end
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        if Config.SuperRangeEnabled and LocalPlayer.Character then
            local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myRoot then
                for _, info in pairs(Targets) do
                    local root = info.Root
                    local hum = info.Hum
                    if root and root.Parent and hum and hum.Health > 0 then
                        local dist = (root.Position - myRoot.Position).Magnitude
                        if dist <= Config.SuperRangeStuds then
                            pcall(function()
                                root.CFrame = myRoot.CFrame * CFrame.new(0, 0, -4.5)
                            end)
                        end
                    end
                end
            end
            task.wait(0.08)
        else
            task.wait(0.2)
        end
    end
end)

-- ==========================================
-- МАКРОС ЧЕРЕЗ VIRTUALINPUTMANAGER
-- ==========================================
local DigitToKeyCode = {
    ["1"] = Enum.KeyCode.One,
    ["2"] = Enum.KeyCode.Two,
    ["3"] = Enum.KeyCode.Three,
    ["4"] = Enum.KeyCode.Four
}

local function SendVirtualKey(keyLabel)
    if not keyLabel or keyLabel == "" then return end
    local upper = string.upper(string.sub(keyLabel, 1, 1))
    local code = DigitToKeyCode[upper] or Enum.KeyCode[upper]

    pcall(function()
        if code then
            VirtualInputManager:SendKeyEvent(true, code, false, game)
            task.wait(0.02)
            VirtualInputManager:SendKeyEvent(false, code, false, game)
        elseif typeof(keypress) == "function" and typeof(keyrelease) == "function" then
            local b = string.byte(upper)
            if b then
                keypress(b)
                task.wait(0.02)
                keyrelease(b)
            end
        end
    end)
end

local function SendVirtualMouseClick(x, y)
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x or 500, y or 300, 0, true, game, 1)
        task.wait(0.02)
        VirtualInputManager:SendMouseButtonEvent(x or 500, y or 300, 0, false, game, 1)
    end)
end

local function RunDigitThenLetter(digitChar, letterChar, delaySec)
    if not Config.MacroEnabled then return end
    MacroStatusLabel.Text = "Macro: " .. digitChar .. " -> " .. tostring(letterChar)
    SendVirtualKey(digitChar)
    task.wait(delaySec)
    if not Config.MacroEnabled then return end
    SendVirtualKey(letterChar)
    task.wait(delaySec)
end

task.spawn(function()
    while ScreenGui.Parent do
        if Config.MacroEnabled then
            local d = math.max(Config.MacroDelayMs, 30) / 1000
            RunDigitThenLetter("1", Config.MacroKey1, d)
            RunDigitThenLetter("2", Config.MacroKey2, d)
            RunDigitThenLetter("3", Config.MacroKey3, d)
            RunDigitThenLetter("4", Config.MacroKey4, d)
        else
            task.wait(0.18)
        end
    end
end)

-- ==========================================
-- AUTO FARM
-- ==========================================
local QuestTable = {
    {minLvl = 1, maxLvl = 9, questNum = 1, mob = "Bandit", npc = "Bandit Quest Giver"},
    {minLvl = 10, maxLvl = 14, questNum = 1, mob = "Monkey", npc = "Quest Giver"},
    {minLvl = 15, maxLvl = 29, questNum = 1, mob = "Gorilla", npc = "Quest Giver"},
    {minLvl = 30, maxLvl = 39, questNum = 1, mob = "Pirate", npc = "Quest Giver"},
    {minLvl = 40, maxLvl = 59, questNum = 2, mob = "Brute", npc = "Quest Giver"},
    {minLvl = 60, maxLvl = 74, questNum = 1, mob = "Desert Bandit", npc = "Desert Adventurer"},
    {minLvl = 75, maxLvl = 89, questNum = 2, mob = "Desert Officer", npc = "Desert Adventurer"},
    {minLvl = 90, maxLvl = 99, questNum = 1, mob = "Snow Bandit", npc = "Villager"},
    {minLvl = 100, maxLvl = 119, questNum = 2, mob = "Snowman", npc = "Villager"},
    {minLvl = 120, maxLvl = 149, questNum = 1, mob = "Chief Petty Officer", npc = "Marine"},
    {minLvl = 150, maxLvl = 174, questNum = 1, mob = "Sky Bandit", npc = "Sky Adventurer"},
    {minLvl = 175, maxLvl = 199, questNum = 2, mob = "Dark Master", npc = "Sky Adventurer"},
    {minLvl = 200, maxLvl = 249, questNum = 1, mob = "Prisoner", npc = "Prisoner"},
    {minLvl = 250, maxLvl = 299, questNum = 1, mob = "Toga Warrior", npc = "Colosseum Quest Giver"},
    {minLvl = 300, maxLvl = 324, questNum = 1, mob = "Military Soldier", npc = "Marine"},
    {minLvl = 325, maxLvl = 374, questNum = 2, mob = "Military Spy", npc = "Marine"},
    {minLvl = 375, maxLvl = 399, questNum = 1, mob = "Fishman Warrior", npc = "Fishman"},
    {minLvl = 400, maxLvl = 449, questNum = 2, mob = "Fishman Commando", npc = "Fishman"},
    {minLvl = 450, maxLvl = 474, questNum = 1, mob = "God's Guard", npc = "God"},
    {minLvl = 475, maxLvl = 524, questNum = 2, mob = "Shanda", npc = "God"},
    {minLvl = 525, maxLvl = 549, questNum = 1, mob = "Royal Squad", npc = "Royal Soldier"},
    {minLvl = 550, maxLvl = 624, questNum = 2, mob = "Royal Soldier", npc = "Royal Soldier"},
    {minLvl = 625, maxLvl = 649, questNum = 1, mob = "Galley Pirate", npc = "Galley Captain"},
    {minLvl = 650, maxLvl = 699, questNum = 2, mob = "Galley Captain", npc = "Galley Captain"},
    {minLvl = 700, maxLvl = 774, questNum = 1, mob = "Raider", npc = "Raider"},
    {minLvl = 775, maxLvl = 799, questNum = 2, mob = "Mercenary", npc = "Raider"},
    {minLvl = 800, maxLvl = 874, questNum = 1, mob = "Swan Pirate", npc = "Swan"},
    {minLvl = 875, maxLvl = 924, questNum = 2, mob = "Factory Staff", npc = "Swan"},
    {minLvl = 925, maxLvl = 949, questNum = 1, mob = "Marine Lieutenant", npc = "Marine"},
    {minLvl = 950, maxLvl = 999, questNum = 2, mob = "Marine Captain", npc = "Marine"},
    {minLvl = 1000, maxLvl = 1099, questNum = 1, mob = "Zombie", npc = "Gravekeeper"},
    {minLvl = 1100, maxLvl = 1199, questNum = 1, mob = "Snow Trooper", npc = "Snow"},
    {minLvl = 1200, maxLvl = 1249, questNum = 1, mob = "Lab Subordinate", npc = "Lab"},
    {minLvl = 1250, maxLvl = 1299, questNum = 2, mob = "Horned Warrior", npc = "Lab"},
    {minLvl = 1350, maxLvl = 1424, questNum = 1, mob = "Magma Ninja", npc = "Magma"},
    {minLvl = 1425, maxLvl = 1499, questNum = 2, mob = "Lava Pirate", npc = "Magma"},
    {minLvl = 1500, maxLvl = 1574, questNum = 1, mob = "Ship Deckhand", npc = "Ship"},
    {minLvl = 1575, maxLvl = 1624, questNum = 2, mob = "Ship Engineer", npc = "Ship"},
    {minLvl = 1625, maxLvl = 1699, questNum = 1, mob = "Ship Steward", npc = "Ship"},
    {minLvl = 1700, maxLvl = 1774, questNum = 2, mob = "Ship Officer", npc = "Ship"},
    {minLvl = 1775, maxLvl = 1824, questNum = 1, mob = "Arctic Warrior", npc = "Arctic"},
    {minLvl = 1825, maxLvl = 1899, questNum = 2, mob = "Snow Lurker", npc = "Arctic"},
    {minLvl = 1900, maxLvl = 1974, questNum = 1, mob = "Custom Crew", npc = "Custom"},
    {minLvl = 1975, maxLvl = 2074, questNum = 2, mob = "Bone Warrior", npc = "Bone"},
    {minLvl = 2075, maxLvl = 2124, questNum = 1, mob = "Living Zombie", npc = "Zombie"},
    {minLvl = 2125, maxLvl = 2199, questNum = 2, mob = "Demonic Soul", npc = "Zombie"},
    {minLvl = 2200, maxLvl = 2249, questNum = 1, mob = "Posessed Mummy", npc = "Mummy"},
    {minLvl = 2250, maxLvl = 2299, questNum = 1, mob = "Peanut Scout", npc = "Peanut"},
    {minLvl = 2300, maxLvl = 2349, questNum = 2, mob = "Peanut President", npc = "Peanut"},
    {minLvl = 2350, maxLvl = 2399, questNum = 1, mob = "Ice Cream Chef", npc = "Ice Cream"},
    {minLvl = 2400, maxLvl = 2449, questNum = 2, mob = "Ice Cream Commander", npc = "Ice Cream"},
    {minLvl = 2450, maxLvl = 2499, questNum = 1, mob = "Cookie Crafter", npc = "Cookie"},
    {minLvl = 2500, maxLvl = 2549, questNum = 2, mob = "Cake Guard", npc = "Cookie"},
    {minLvl = 2550, maxLvl = 2800, questNum = 1, mob = "Baking Staff", npc = "Cake"}
}

local function GetPlayerLevel()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        local lvl = ls:FindFirstChild("Level") or ls:FindFirstChild("Lvl")
        if lvl and (lvl:IsA("IntValue") or lvl:IsA("NumberValue")) then
            return tonumber(lvl.Value) or 1
        end
    end
    local data = LocalPlayer:FindFirstChild("Data")
    if data then
        local lvl = data:FindFirstChild("Level")
        if lvl and (lvl:IsA("IntValue") or lvl:IsA("NumberValue")) then
            return tonumber(lvl.Value) or 1
        end
    end
    return 1
end

local function ResolveQuestForLevel(lvl)
    for _, entry in ipairs(QuestTable) do
        if lvl >= entry.minLvl and lvl <= entry.maxLvl then
            return entry
        end
    end
    return QuestTable[#QuestTable]
end

local function HasActiveQuest()
    local gui = LocalPlayer:FindFirstChild("PlayerGui")
    if not gui then return false end
    local main = gui:FindFirstChild("Main")
    local qFrame = main and main:FindFirstChild("Quest")
    if qFrame and qFrame:IsA("GuiObject") and qFrame.Visible then
        return true
    end
    return false
end

local function FindNpcPart(npcName)
    for _, inst in ipairs(Workspace:GetChildren()) do
        if inst:IsA("Model") or inst:IsA("BasePart") then
            if string.find(string.lower(inst.Name), string.lower(npcName), 1, true) then
                if inst:IsA("BasePart") then return inst end
                local hrp = inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChild("Head") or inst:FindFirstChildWhichIsA("BasePart")
                if hrp then return hrp end
            end
        end
    end
    return nil
end

local function TakeQuest(questEntry)
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotes and remotes:FindFirstChild("CommF_")
        if commF then
            commF:InvokeServer("StartQuest", questEntry.mob, questEntry.questNum)
        end
    end)

    task.wait(0.25)
    if HasActiveQuest() then return end

    local npcPart = FindNpcPart(questEntry.npc)
    if npcPart then
        myRoot.CFrame = npcPart.CFrame * CFrame.new(0, 0, 4.5)
        task.wait(0.2)
        local vp = Camera and Camera.ViewportSize or Vector2.new(800, 450)
        SendVirtualMouseClick(vp.X * 0.5, vp.Y * 0.5)
    end
end

local function FindBestFarmMob(preferredName, myRoot)
    local bestInfo = nil
    local bestDist = Config.AutoFarmMaxStuds

    for _, info in pairs(Targets) do
        if not info.Player and info.Root and info.Root.Parent and info.Hum and info.Hum.Health > 0 then
            local dist = (info.Root.Position - myRoot.Position).Magnitude
            if dist <= bestDist then
                local nameMatch = preferredName and string.find(string.lower(info.Root.Parent.Name), string.lower(preferredName), 1, true)
                local score = nameMatch and (dist * 0.45) or dist
                if score < bestDist then
                    bestDist = score
                    bestInfo = info
                end
            end
        end
    end

    if not bestInfo then
        for _, info in pairs(Targets) do
            if not info.Player and info.Root and info.Root.Parent and info.Hum and info.Hum.Health > 0 then
                local dist = (info.Root.Position - myRoot.Position).Magnitude
                if dist <= Config.AutoFarmMaxStuds then
                    bestInfo = info
                    break
                end
            end
        end
    end

    return bestInfo
end

local function BringNearbyMobsToAnchor(anchorPos, preferredName)
    if not Config.BringMobEnabled then return end
    for _, info in pairs(Targets) do
        if not info.Player and info.Root and info.Root.Parent and info.Hum and info.Hum.Health > 0 then
            local dist = (info.Root.Position - anchorPos).Magnitude
            if dist <= Config.BringRadiusStuds then
                local match = (not preferredName) or string.find(string.lower(info.Root.Parent.Name), string.lower(preferredName), 1, true)
                if match then
                    pcall(function()
                        info.Root.Anchored = false
                        info.Root.CanCollide = false
                        info.Root.CFrame = CFrame.new(anchorPos + Vector3.new(0, 0, -4))
                    end)
                end
            end
        end
    end
end

task.spawn(function()
    local equippedSlot = nil
    while ScreenGui.Parent do
        if Config.AutoFarmEnabled then
            local char = LocalPlayer.Character
            local myRoot = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildWhichIsA("Humanoid")

            if myRoot and hum and hum.Health > 0 then
                local lvl = GetPlayerLevel()
                local qEntry = ResolveQuestForLevel(lvl)

                if Config.AutoQuestEnabled and not HasActiveQuest() then
                    FarmStatusLabel.Text = string.format("Lvl %d | Квест: %s", lvl, qEntry.mob)
                    TakeQuest(qEntry)
                end

                local targetMob = FindBestFarmMob(qEntry.mob, myRoot)
                if targetMob and targetMob.Root and targetMob.Root.Parent and targetMob.Hum.Health > 0 then
                    local mobPos = targetMob.Root.Position
                    local farmPos = mobPos + Vector3.new(0, 7.5, 0)
                    myRoot.CFrame = CFrame.lookAt(farmPos, mobPos)

                    if Config.BringMobEnabled then
                        BringNearbyMobsToAnchor(mobPos, qEntry.mob)
                    end

                    local slotStr = tostring(Config.AutoFarmSlot or 1)
                    if equippedSlot ~= slotStr then
                        SendVirtualKey(slotStr)
                        equippedSlot = slotStr
                        task.wait(0.08)
                    end

                    TriggerToolAttack()
                    local vp = Camera and Camera.ViewportSize or Vector2.new(800, 450)
                    SendVirtualMouseClick(vp.X * 0.5, vp.Y * 0.5)

                    local qState = HasActiveQuest() and "Quest ON" or "Quest --"
                    FarmStatusLabel.Text = string.format("Lvl %d | %s | [%s] + ЛКМ", lvl, qState, slotStr)
                else
                    equippedSlot = nil
                    FarmStatusLabel.Text = string.format("Lvl %d | Поиск: %s...", lvl, qEntry.mob)
                end
            else
                equippedSlot = nil
            end
            task.wait(0.10)
        else
            equippedSlot = nil
            task.wait(0.2)
        end
    end
end)

-- ==========================================
-- FRUIT FARM (ТОЛЬКО "Fruit" В РАДИУСЕ ДИСТАНЦИИ)
-- ==========================================
task.spawn(function()
    while ScreenGui.Parent do
        if Config.FruitFarmEnabled then
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myRoot then
                local nearestFruit = nil
                local nearestDist = math.huge

                for _, f in ipairs(Fruits) do
                    if f.Part and f.Part.Parent and IsWithinFruitDistance(f.Part.Position) then
                        local d = (f.Part.Position - myRoot.Position).Magnitude
                        if d < nearestDist then
                            nearestDist = d
                            nearestFruit = f
                        end
                    end
                end

                if nearestFruit and nearestFruit.Part and nearestFruit.Part.Parent then
                    local goalPos = nearestFruit.Part.Position + Vector3.new(0, 2.5, 0)
                    while Config.FruitFarmEnabled and nearestFruit.Part and nearestFruit.Part.Parent and LocalPlayer.Character do
                        local rootNow = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if not rootNow then break end
                        if not IsWithinFruitDistance(nearestFruit.Part.Position) then break end
                        local toGoal = goalPos - rootNow.Position
                        local dist = toGoal.Magnitude
                        if dist <= 4.5 then
                            rootNow.CFrame = CFrame.new(nearestFruit.Part.Position + Vector3.new(0, 1.5, 0))
                            break
                        end
                        local step = math.min(dist, 32)
                        rootNow.CFrame = CFrame.new(rootNow.Position + toGoal.Unit * step)
                        FruitStatusLabel.Text = string.format("Полёт к Fruit (%dм)", math.floor(dist / STUDS_PER_METER))
                        RunService.Heartbeat:Wait()
                    end

                    pcall(function()
                        if typeof(firetouchinterest) == "function" and LocalPlayer.Character and nearestFruit.Part and nearestFruit.Part.Parent then
                            local rootNow = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if rootNow then
                                firetouchinterest(rootNow, nearestFruit.Part, 0)
                                task.wait(0.03)
                                firetouchinterest(rootNow, nearestFruit.Part, 1)
                            end
                        end
                    end)
                    FruitStatusLabel.Text = "Fruit подобран"
                else
                    FruitStatusLabel.Text = "Fruit в дистанции не найден"
                end
            end
            task.wait(0.3)
        else
            task.wait(0.2)
        end
    end
end)

-- ==========================================
-- HITBOX EXPANDER
-- ==========================================
local function RestorePart(part)
    local saved = OriginalPartSizes[part]
    if saved and part and part.Parent then
        part.Size = saved.Size
        part.Transparency = saved.Transparency
        part.CanCollide = saved.CanCollide
    end
    OriginalPartSizes[part] = nil
end

local function UpdateHitboxes()
    for part, _ in pairs(OriginalPartSizes) do
        if not part or not part.Parent then
            OriginalPartSizes[part] = nil
        end
    end

    if not Config.HitboxEnabled then
        for part, _ in pairs(OriginalPartSizes) do
            RestorePart(part)
        end
        return
    end

    local activeParts = {}
    for _, info in pairs(Targets) do
        local targetPart = (Config.HitboxTarget == "Head") and info.Head or info.Root
        if targetPart and targetPart:IsA("BasePart") and targetPart.Parent then
            if not OriginalPartSizes[targetPart] then
                OriginalPartSizes[targetPart] = {
                    Size = targetPart.Size,
                    Transparency = targetPart.Transparency,
                    CanCollide = targetPart.CanCollide
                }
            end
            local s = Config.HitboxSize
            targetPart.Size = Vector3.new(s, s, s)
            targetPart.Transparency = Config.HitboxHideVisual and 1 or 0.65
            targetPart.CanCollide = false
            activeParts[targetPart] = true
        end
    end

    for part, _ in pairs(OriginalPartSizes) do
        if not activeParts[part] then
            RestorePart(part)
        end
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        RefreshTargets()
        RefreshFruits()
        UpdateHitboxes()
        task.wait(0.85)
    end
end)

-- ==========================================
-- SKILL SILENT AIM
-- ==========================================
local function GetNearestEnemyForSkill(maxStuds)
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)

    local bestPart = nil
    local bestScore = math.huge

    for _, info in pairs(Targets) do
        local hum = info.Hum
        local root = info.Root
        if hum and hum.Parent and root and root.Parent and hum.Health > 0 then
            local dist3D = (root.Position - cam.CFrame.Position).Magnitude
            if dist3D <= maxStuds then
                local part = (Config.AimbotPart == "Head") and info.Head or root
                if part and part.Parent then
                    local screenPt, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local screenDist = (Vector2.new(screenPt.X, screenPt.Y) - center).Magnitude
                        if screenDist <= Config.AimbotFOV then
                            local score = screenDist + (dist3D * 0.35)
                            if score < bestScore then
                                bestScore = score
                                bestPart = part
                            end
                        end
                    end
                end
            end
        end
    end

    return bestPart
end

local Mouse = LocalPlayer:GetMouse()

pcall(function()
    if typeof(hookmetamethod) == "function" and typeof(getnamecallmethod) == "function" then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if Config.SkillSilentAim and ActiveSilentPart and ActiveSilentPart.Parent then
                if method == "FireServer" or method == "InvokeServer" then
                    local args = {...}
                    local changed = false
                    for i, v in ipairs(args) do
                        if typeof(v) == "Vector3" then
                            args[i] = ActiveSilentPart.Position
                            changed = true
                        elseif typeof(v) == "CFrame" then
                            args[i] = CFrame.new(ActiveSilentPart.Position)
                            changed = true
                        end
                    end
                    if changed then
                        return oldNamecall(self, table.unpack(args))
                    end
                elseif method == "Raycast" and self == Workspace then
                    local args = {...}
                    if typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
                        local dir = (ActiveSilentPart.Position - args[1])
                        args[2] = dir.Unit * math.max(dir.Magnitude + 5, args[2].Magnitude)
                        return oldNamecall(self, table.unpack(args))
                    end
                elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" then
                    local args = {...}
                    if typeof(args[1]) == "Ray" then
                        local origin = args[1].Origin
                        local dir = (ActiveSilentPart.Position - origin)
                        args[1] = Ray.new(origin, dir.Unit * math.max(dir.Magnitude + 5, args[1].Direction.Magnitude))
                        return oldNamecall(self, table.unpack(args))
                    end
                end
            end
            return oldNamecall(self, ...)
        end)
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        if Config.SkillSilentAim then
            ActiveSilentPart = GetNearestEnemyForSkill(Config.AimbotMaxMeters * STUDS_PER_METER)
            if ActiveSilentPart and ActiveSilentPart.Parent then
                pcall(function()
                    if Mouse then
                        Mouse.Target = ActiveSilentPart
                    end
                end)
            end
            task.wait(0.05)
        else
            ActiveSilentPart = nil
            task.wait(0.15)
        end
    end
end)

local function HookCharacterTools(char)
    if not char then return end
    char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            child.Activated:Connect(function()
                if Config.SkillSilentAim then
                    local target = GetNearestEnemyForSkill(Config.AimbotMaxMeters * STUDS_PER_METER)
                    if target and target.Parent and LocalPlayer.Character then
                        local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if root then
                            local lookPos = Vector3.new(target.Position.X, root.Position.Y, target.Position.Z)
                            root.CFrame = CFrame.lookAt(root.Position, lookPos)
                        end
                    end
                end
            end)
        end
    end)
end

if LocalPlayer.Character then
    HookCharacterTools(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(HookCharacterTools)

-- ==========================================
-- ESP НА ЧИСТОМ INSTANCE.NEW
-- ==========================================
local EspFolder = New("Folder", {Name = "PureInstanceESP"}, ScreenGui)
local EspMap = {}

local function ClearEsp(char)
    local entry = EspMap[char]
    if entry then
        if entry.BoxFrame then entry.BoxFrame:Destroy() end
        if entry.Tag then entry.Tag:Destroy() end
        if entry.Line then entry.Line:Destroy() end
        if entry.Chams then entry.Chams:Destroy() end
        EspMap[char] = nil
    end
end

local function InitEsp(char, plr)
    local boxFrame = New("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 132, 0),
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 4
    }, EspFolder)
    New("UICorner", {CornerRadius = UDim.new(0, 8)}, boxFrame)
    local boxStroke = New("UIStroke", {
        Color = Color3.fromRGB(255, 132, 0),
        Thickness = 1.9,
        Transparency = 0.06
    }, boxFrame)

    local sideHpBg = New("Frame", {
        Size = UDim2.new(0, 6, 1, 0),
        Position = UDim2.new(0, -10, 0, 0),
        BackgroundColor3 = Color3.fromRGB(10, 10, 16),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 5
    }, boxFrame)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, sideHpBg)
    New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.85}, sideHpBg)

    local sideHpFill = New("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(60, 255, 115),
        BorderSizePixel = 0,
        ZIndex = 6
    }, sideHpBg)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, sideHpFill)

    local tag = New("Frame", {
        Size = UDim2.new(0, 192, 0, 50),
        BackgroundColor3 = Color3.fromRGB(11, 11, 18),
        BackgroundTransparency = 0.08,
        Visible = false,
        ZIndex = 5
    }, EspFolder)
    New("UICorner", {CornerRadius = UDim.new(0, 12)}, tag)
    local tagStroke = New("UIStroke", {Color = Color3.fromRGB(255, 132, 0), Thickness = 1.7, Transparency = 0.08}, tag)

    local tagAccentBar = New("Frame", {
        Size = UDim2.new(0, 4, 1, -10),
        Position = UDim2.new(0, 6, 0, 5),
        BackgroundColor3 = Color3.fromRGB(255, 132, 0),
        BorderSizePixel = 0,
        ZIndex = 6
    }, tag)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, tagAccentBar)

    local roleTag = New("TextLabel", {
        Size = UDim2.new(0, 34, 0, 15),
        Position = UDim2.new(0, 14, 0, 5),
        BackgroundColor3 = plr and Color3.fromRGB(182, 82, 255) or Color3.fromRGB(255, 132, 0),
        BackgroundTransparency = 0.72,
        Text = plr and "PLR" or "NPC",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 8.5,
        Font = Enum.Font.GothamBlack,
        ZIndex = 6
    }, tag)
    New("UICorner", {CornerRadius = UDim.new(0, 5)}, roleTag)

    local nameText = New("TextLabel", {
        Size = UDim2.new(1, -106, 0, 18),
        Position = UDim2.new(0, 52, 0, 4),
        BackgroundTransparency = 1,
        Text = plr and plr.DisplayName or char.Name,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 11,
        Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6
    }, tag)

    local distBadge = New("TextLabel", {
        Size = UDim2.new(0, 50, 0, 16),
        Position = UDim2.new(1, -56, 0, 5),
        BackgroundColor3 = Color3.fromRGB(255, 132, 0),
        BackgroundTransparency = 0.76,
        Text = "0м",
        TextColor3 = Color3.fromRGB(255, 210, 110),
        TextSize = 10,
        Font = Enum.Font.GothamBlack,
        ZIndex = 6
    }, tag)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, distBadge)

    local hpTrack = New("Frame", {
        Size = UDim2.new(1, -24, 0, 13),
        Position = UDim2.new(0, 15, 1, -18),
        BackgroundColor3 = Color3.fromRGB(22, 22, 32),
        BorderSizePixel = 0,
        ZIndex = 6
    }, tag)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, hpTrack)

    local hpBar = New("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(60, 255, 115),
        BorderSizePixel = 0,
        ZIndex = 7
    }, hpTrack)
    New("UICorner", {CornerRadius = UDim.new(1, 0)}, hpBar)

    local hpPctText = New("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "100 HP",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 9,
        Font = Enum.Font.GothamBlack,
        ZIndex = 8
    }, hpTrack)

    local line = New("Frame", {
        Size = UDim2.new(0, 2, 0, 10),
        Position = UDim2.new(0.5, 0, 1, 0),
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundColor3 = Color3.fromRGB(255, 132, 0),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 4
    }, EspFolder)

    local chams = Instance.new("Highlight")
    chams.Name = "TigerChams"
    chams.FillColor = Color3.fromRGB(255, 132, 0)
    chams.OutlineColor = Color3.fromRGB(255, 255, 255)
    chams.FillTransparency = 0.48
    chams.OutlineTransparency = 0.05
    chams.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    chams.Enabled = false
    chams.Parent = char

    EspMap[char] = {
        BoxFrame = boxFrame,
        BoxStroke = boxStroke,
        SideHpBg = sideHpBg,
        SideHpFill = sideHpFill,
        Tag = tag,
        TagStroke = tagStroke,
        TagAccentBar = tagAccentBar,
        RoleTag = roleTag,
        NameText = nameText,
        DistBadge = distBadge,
        HpTrack = hpTrack,
        HpBar = hpBar,
        HpPctText = hpPctText,
        Line = line,
        Chams = chams
    }
end

-- ==========================================
-- FRUIT ESP (ТОЛЬКО "Fruit")
-- ==========================================
local FruitEspFolder = New("Folder", {Name = "FruitESP"}, ScreenGui)
local FruitVisualMap = {}

local function ClearFruitVisual(obj)
    local v = FruitVisualMap[obj]
    if v then
        if v.Tag then v.Tag:Destroy() end
        if v.Line then v.Line:Destroy() end
        if v.Glow then v.Glow:Destroy() end
        FruitVisualMap[obj] = nil
    end
end

local function InitFruitVisual(obj)
    local tag = New("Frame", {
        Size = UDim2.new(0, 140, 0, 26),
        BackgroundColor3 = Color3.fromRGB(16, 11, 26),
        BackgroundTransparency = 0.1,
        Visible = false,
        ZIndex = 6
    }, FruitEspFolder)
    New("UICorner", {CornerRadius = UDim.new(0, 9)}, tag)
    local tagStroke = New("UIStroke", {Color = Color3.fromRGB(255, 65, 130), Thickness = 1.5}, tag)

    local lbl = New("TextLabel", {
        Size = UDim2.new(1, -10, 1, 0),
        Position = UDim2.new(0, 5, 0, 0),
        BackgroundTransparency = 1,
        Text = "Fruit • 0м",
        TextColor3 = Color3.fromRGB(255, 225, 240),
        TextSize = 11,
        Font = Enum.Font.GothamBlack,
        ZIndex = 7
    }, tag)

    local line = New("Frame", {
        Size = UDim2.new(0, 2, 0, 10),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundColor3 = Color3.fromRGB(255, 65, 130),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 5
    }, FruitEspFolder)

    local glow = Instance.new("Highlight")
    glow.Name = "TigerFruitGlow"
    glow.FillColor = Color3.fromRGB(255, 65, 130)
    glow.OutlineColor = Color3.fromRGB(255, 240, 120)
    glow.FillTransparency = 0.35
    glow.OutlineTransparency = 0.05
    glow.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    glow.Enabled = false
    glow.Parent = obj

    FruitVisualMap[obj] = {
        Tag = tag,
        TagStroke = tagStroke,
        Label = lbl,
        Line = line,
        Glow = glow
    }
end

-- ==========================================
-- ЗАГРУЗКА -> KEY SYSTEM
-- ==========================================
task.spawn(function()
    LoaderStatus.Text = "Проверка клиента и камеры..."
    LoaderPct.Text = "35%"
    TweenService:Create(ProgressFill, TweenInfo.new(0.18), {Size = UDim2.new(0.35, 0, 1, 0)}):Play()
    task.wait(0.15)

    pcall(function()
        if not Workspace.CurrentCamera then
            Workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
        end
        Camera = Workspace.CurrentCamera
    end)

    LoaderStatus.Text = "Загрузка интерфейса..."
    LoaderPct.Text = "75%"
    TweenService:Create(ProgressFill, TweenInfo.new(0.18), {Size = UDim2.new(0.75, 0, 1, 0)}):Play()
    task.wait(0.15)

    LoaderStatus.Text = "Готово"
    LoaderPct.Text = "100%"
    TweenService:Create(ProgressFill, TweenInfo.new(0.15), {Size = UDim2.new(1, 0, 1, 0)}):Play()
    task.wait(0.12)

    local hideTween = TweenService:Create(LoaderOverlay, TweenInfo.new(0.18), {BackgroundTransparency = 1})
    hideTween:Play()
    LoaderCard.Visible = false
    hideTween.Completed:Connect(function()
        LoaderOverlay.Visible = false
        KeyOverlay.Visible = true
    end)
end)

-- ==========================================
-- ОСНОВНОЙ ЦИКЛ RENDERSTEPPED (ОПТИМИЗИРОВАН)
-- ==========================================
local frames = 0
local lastTick = tick()
local LockedTargetPart = nil

RunService.RenderStepped:Connect(function()
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    local now = tick()
    local accent = (Config.AimbotColor == "Rainbow")
        and Color3.fromHSV((now * 0.42) % 1, 0.92, 1)
        or ColorMap[Config.AimbotColor]

    frames += 1
    if now - lastTick >= 0.5 then
        local fps = math.floor(frames / (now - lastTick))
        local ping = 0
        pcall(function()
            local pingStat = Stats.Network.ServerStatsItem["Data Ping"]
            if pingStat then
                ping = math.floor(pingStat:GetValue())
            end
        end)
        WatermarkLabel.Text = string.format("%d FPS • %dms", fps, ping)
        frames = 0
        lastTick = now
    end

    if Watermark.Visible then
        local pulse = 0.5 + 0.5 * math.sin(now * 4.2)
        WatermarkAura.Position = UDim2.new(0, Watermark.Position.X.Offset - 6, 0, Watermark.Position.Y.Offset - 6)
        WatermarkAura.BackgroundColor3 = accent
        WatermarkAura.BackgroundTransparency = 0.90 - (pulse * 0.04)
        WatermarkStrokeGrad.Rotation = (now * 90) % 360
        WmLiveDot.BackgroundTransparency = 0.15 + (pulse * 0.35)
    end

    ToggleStroke.Color = accent
    MainStrokeGrad.Rotation = (now * 75) % 360
    AccentBar.BackgroundColor3 = accent
    WmTagBox.BackgroundColor3 = accent
    LoaderStroke.Color = accent
    KeyStroke.Color = accent
    CenterTracerLine.BackgroundColor3 = accent
    CenterTargetDot.BackgroundColor3 = accent

    if Config.MenuOpen then
        local shimmerX = ((now * 160) % 560) - 80
        TopShimmer.Position = UDim2.new(0, shimmerX, 0, 0)
        for _, item in ipairs(FloatItems) do
            local dx = math.sin(now * item.Speed + item.Phase) * item.Amp
            local dy = math.cos(now * item.Speed * 0.85 + item.Phase) * item.Amp
            item.Frame.Position = UDim2.new(item.BaseX, -item.W * 0.5 + dx, item.BaseY, -item.H * 0.5 + dy)
            item.Frame.Rotation = math.sin(now * item.Speed * 0.6 + item.Phase) * item.Rot
        end
    end

    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local originBottom = Vector2.new(vp.X * 0.5, vp.Y)

    CustomCircle.Visible = Config.CircleEnabled
    if Config.CircleEnabled then
        CustomCircle.Size = UDim2.new(0, Config.CircleRadius * 2, 0, Config.CircleRadius * 2)
        CustomCircle.Position = UDim2.new(0, center.X - Config.CircleRadius, 0, center.Y - Config.CircleRadius)
        CustomCircleStroke.Color = accent
    end

    FovFrame.Visible = Config.AimbotEnabled and Config.AimbotShowFOV
    if FovFrame.Visible then
        FovFrame.Size = UDim2.new(0, Config.AimbotFOV * 2, 0, Config.AimbotFOV * 2)
        FovFrame.Position = UDim2.new(0, center.X - Config.AimbotFOV, 0, center.Y - Config.AimbotFOV)
        FovStroke.Color = accent
        FovHalo.Visible = Config.AimbotGlow
        FovHaloStroke.Color = accent
    end

    if LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then
            if Config.SpeedEnabled then hum.WalkSpeed = Config.WalkSpeed end
            if Config.JumpEnabled then
                hum.UseJumpPower = true
                hum.JumpPower = Config.JumpPower
            end
            if Config.NoShake then
                hum.CameraOffset = Vector3.zero
            end
        end
    end

    if Config.FOVEnabled then
        Camera.FieldOfView = Config.PlayerFOV
    end

    if Config.StretchEnabled and Config.StretchAmount > 100 then
        local ratio = Config.StretchAmount / 100
        local xScale = ratio
        local yScale = 1 / math.sqrt(ratio)
        Camera.CFrame = Camera.CFrame * CFrame.fromMatrix(Vector3.zero, Vector3.new(xScale, 0, 0), Vector3.new(0, yScale, 0))
    end

    for char, _ in pairs(EspMap) do
        if not char or not char.Parent or not Targets[char] then
            ClearEsp(char)
        end
    end

    local bestPart = nil
    local bestDist = Config.AimbotFOV
    local maxAimStuds = Config.AimbotMaxMeters * STUDS_PER_METER
    local maxEspStuds = Config.ESPMaxMeters * STUDS_PER_METER

    local nearestScreenPt = nil
    local nearest3DDist = math.huge

    if Config.AimbotEnabled and Config.StickyTarget and LockedTargetPart and LockedTargetPart.Parent then
        local char = LockedTargetPart.Parent
        local info = Targets[char]
        if info and info.Hum and info.Hum.Health > 0 and info.Root and info.Root.Parent then
            if (info.Root.Position - Camera.CFrame.Position).Magnitude <= maxAimStuds then
                local pt, vis = Camera:WorldToViewportPoint(LockedTargetPart.Position)
                if vis and (Vector2.new(pt.X, pt.Y) - center).Magnitude <= Config.AimbotFOV * 1.25 then
                    bestPart = LockedTargetPart
                else
                    LockedTargetPart = nil
                end
            else
                LockedTargetPart = nil
            end
        else
            LockedTargetPart = nil
        end
    end

    for char, info in pairs(Targets) do
        local hum = info.Hum
        local root = info.Root

        if hum and hum.Parent and root and root.Parent and hum.Health > 0 then
            local distStuds = (root.Position - Camera.CFrame.Position).Magnitude
            local distMeters = math.floor(distStuds / STUDS_PER_METER)

            local aimPart = (Config.AimbotPart == "Head") and info.Head or root
            local screenPt, visible = Camera:WorldToViewportPoint(aimPart and aimPart.Position or root.Position)

            if Config.CenterTracer and visible and distStuds <= maxEspStuds and distStuds < nearest3DDist then
                nearest3DDist = distStuds
                nearestScreenPt = Vector2.new(screenPt.X, screenPt.Y)
            end

            if Config.AimbotEnabled and not bestPart and distStuds <= maxAimStuds and aimPart and aimPart.Parent then
                if visible then
                    local d = (Vector2.new(screenPt.X, screenPt.Y) - center).Magnitude
                    if d <= bestDist then
                        bestDist = d
                        bestPart = aimPart
                    end
                end
            end

            if Config.ESPEnabled and distStuds <= maxEspStuds then
                if not EspMap[char] then
                    InitEsp(char, info.Player)
                end
                local esp = EspMap[char]

                esp.Chams.Enabled = Config.ESPChams
                esp.Chams.FillColor = accent

                local topWorld = root.Position + Vector3.new(0, 3.1, 0)
                local botWorld = root.Position - Vector3.new(0, 3.3, 0)
                local topScreen, topVis = Camera:WorldToViewportPoint(topWorld)
                local botScreen, botVis = Camera:WorldToViewportPoint(botWorld)
                local rootScreen, rootVis = Camera:WorldToViewportPoint(root.Position)

                local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                local hpColor = Color3.fromHSV(ratio * 0.33, 0.92, 1)

                if topVis or botVis then
                    local boxH = math.clamp(math.abs(botScreen.Y - topScreen.Y), 18, 500)
                    local boxW = math.clamp(boxH * 0.58, 12, 320)
                    local boxX = topScreen.X - boxW * 0.5
                    local boxY = topScreen.Y

                    esp.BoxFrame.Visible = Config.ESPBoxes
                    esp.BoxFrame.Position = UDim2.new(0, boxX, 0, boxY)
                    esp.BoxFrame.Size = UDim2.new(0, boxW, 0, boxH)
                    esp.BoxStroke.Color = accent

                    esp.SideHpBg.Visible = Config.ESPBoxes and Config.ESPHealth
                    esp.SideHpFill.Size = UDim2.new(1, 0, ratio, 0)
                    esp.SideHpFill.Position = UDim2.new(0, 0, 1 - ratio, 0)
                    esp.SideHpFill.BackgroundColor3 = hpColor

                    esp.Tag.Visible = Config.ESPInfo or Config.ESPHealth
                    esp.Tag.Position = UDim2.new(0, topScreen.X - 96, 0, boxY - 54)
                    esp.TagStroke.Color = accent
                    esp.TagAccentBar.BackgroundColor3 = accent

                    esp.NameText.Text = info.Player and info.Player.DisplayName or char.Name
                    esp.NameText.Visible = Config.ESPInfo

                    esp.DistBadge.Text = tostring(distMeters) .. "м"
                    esp.DistBadge.Visible = Config.ESPInfo

                    esp.HpTrack.Visible = Config.ESPHealth
                    esp.HpBar.Size = UDim2.new(ratio, 0, 1, 0)
                    esp.HpBar.BackgroundColor3 = hpColor
                    esp.HpPctText.Text = string.format("%d HP", math.floor(hum.Health))
                else
                    esp.BoxFrame.Visible = false
                    esp.Tag.Visible = false
                end

                if Config.ESPSnaplines and rootVis then
                    local targetPt = Vector2.new(rootScreen.X, rootScreen.Y)
                    local delta = targetPt - originBottom
                    local length = delta.Magnitude
                    local angle = math.deg(math.atan2(delta.Y, delta.X)) + 90

                    esp.Line.Visible = true
                    esp.Line.BackgroundColor3 = accent
                    esp.Line.Size = UDim2.new(0, 2, 0, length)
                    esp.Line.Position = UDim2.new(0, originBottom.X, 0, originBottom.Y)
                    esp.Line.Rotation = angle
                else
                    esp.Line.Visible = false
                end
            elseif EspMap[char] then
                EspMap[char].BoxFrame.Visible = false
                EspMap[char].Tag.Visible = false
                EspMap[char].Line.Visible = false
                EspMap[char].Chams.Enabled = false
            end
        else
            ClearEsp(char)
        end
    end

    -- Fruit ESP (только объекты с точным именем "Fruit")
    local activeFruitObjs = {}
    local visibleFruitCount = 0
    for _, f in ipairs(Fruits) do
        if f.Obj and f.Obj.Parent and f.Part and f.Part.Parent then
            activeFruitObjs[f.Obj] = true
            local distM = math.floor((f.Part.Position - Camera.CFrame.Position).Magnitude / STUDS_PER_METER)
            local inRange = IsWithinFruitDistance(f.Part.Position)

            if Config.FruitESPEnabled and inRange then
                if not FruitVisualMap[f.Obj] then
                    InitFruitVisual(f.Obj)
                end
                local fv = FruitVisualMap[f.Obj]
                visibleFruitCount += 1
                local pt, vis = Camera:WorldToViewportPoint(f.Part.Position)

                fv.Glow.Enabled = Config.FruitESPGlow
                fv.Glow.FillColor = accent

                if vis and Config.FruitESPName then
                    fv.Tag.Visible = true
                    fv.Tag.Position = UDim2.new(0, pt.X - 70, 0, pt.Y - 34)
                    fv.TagStroke.Color = accent
                    fv.Label.Text = string.format("Fruit • %dм", distM)
                else
                    fv.Tag.Visible = false
                end

                if vis and Config.FruitESPTracer then
                    local delta = Vector2.new(pt.X, pt.Y) - center
                    fv.Line.Visible = true
                    fv.Line.BackgroundColor3 = accent
                    fv.Line.Size = UDim2.new(0, 2, 0, delta.Magnitude)
                    fv.Line.Position = UDim2.new(0, center.X, 0, center.Y)
                    fv.Line.Rotation = math.deg(math.atan2(delta.Y, delta.X)) - 90
                else
                    fv.Line.Visible = false
                end
            elseif FruitVisualMap[f.Obj] then
                FruitVisualMap[f.Obj].Tag.Visible = false
                FruitVisualMap[f.Obj].Line.Visible = false
                FruitVisualMap[f.Obj].Glow.Enabled = false
            end
        end
    end

    for obj, _ in pairs(FruitVisualMap) do
        if not activeFruitObjs[obj] then
            ClearFruitVisual(obj)
        end
    end

    if not Config.FruitFarmEnabled then
        local distLabel = (Config.FruitMaxMeters >= FRUIT_UNLIMITED_METERS) and "∞м" or (tostring(Config.FruitMaxMeters) .. "м")
        FruitStatusLabel.Text = string.format("Fruit: %s | Найдено: %d", distLabel, visibleFruitCount)
    end

    if Config.CenterTracer and nearestScreenPt then
        local delta = nearestScreenPt - center
        local length = delta.Magnitude
        local angle = math.deg(math.atan2(delta.Y, delta.X)) - 90

        CenterTracerLine.Visible = true
        CenterTracerLine.Size = UDim2.new(0, 2.5, 0, length)
        CenterTracerLine.Position = UDim2.new(0, center.X, 0, center.Y)
        CenterTracerLine.Rotation = angle

        CenterOriginDot.Visible = true
        CenterOriginDot.Position = UDim2.new(0, center.X, 0, center.Y)

        CenterTargetDot.Visible = true
        CenterTargetDot.Position = UDim2.new(0, nearestScreenPt.X, 0, nearestScreenPt.Y)
    else
        CenterTracerLine.Visible = false
        CenterOriginDot.Visible = false
        CenterTargetDot.Visible = false
    end

    if Config.AimbotEnabled and bestPart then
        if Config.StickyTarget then
            LockedTargetPart = bestPart
        end
        local desired = CFrame.new(Camera.CFrame.Position, bestPart.Position)
        if Config.AimbotSmooth <= 1 or Config.NoShake then
            Camera.CFrame = desired
        else
            Camera.CFrame = Camera.CFrame:Lerp(desired, 1 / Config.AimbotSmooth)
        end
    end
end)