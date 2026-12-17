--// KazyalCheat | Pulse+ Paid Edition | Part 1/8
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local ParentGui = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")

for _, name in ipairs({ "KazyalCheat_PulseUI", "KazyalCheat_KeyUI" }) do
    if ParentGui:FindFirstChild(name) then
        ParentGui:FindFirstChild(name):Destroy()
    end
end

local Config = {
    -- Безопасность и движение
    SafeMode = true,
    MaxLegitSpeed = 21,
    DesiredSpeed = 19,
    SpeedEnabled = false,
    KeepSprint = true,
    LegitVelocity = true,
    VelocityReduction = 0.4,
    AntiVoid = true,
    VoidHeight = -25,

    -- Бой (Pulse PvP+)
    AimAssist = false,
    AimSmooth = 0.22,
    TriggerBot = false,
    TriggerMinDelay = 0.08,
    TriggerMaxDelay = 0.14,
    TargetStrafe = false,
    StrafeRadius = 5.5,
    StrafeSpeed = 2.4,

    -- Визуалы и Pulse HUD
    ESPEnabled = true,
    WhiteOutline = true,
    HealthTags = true,
    FOVEnabled = true,
    FOVRadius = 115,
    TargetHUD = true,
    KillBanner = true,
    ArrayList = true,
    RadarEnabled = true,
    ArrowsEnabled = true,
    HitMarkers = true,

    -- Звуки
    KillSoundEnabled = true,
    HitSoundEnabled = true,
    IntroSoundEnabled = true,
    SoundVolume = 1.0,

    -- Ключи и админка
    MasterKey = "KAZY-0001-2026-OWNER",
    AdminUserIds = { [LocalPlayer.UserId] = true },
    MenuOpen = true,
}

local KeyDB = {
    [Config.MasterKey] = { expires = 0, label = "OWNER (Навсегда)" }
}
local KEY_FILE = "KazyalCheat_PulseKeys.json"

local function SaveKeys()
    if writefile then
        pcall(function()
            writefile(KEY_FILE, HttpService:JSONEncode(KeyDB))
        end)
    end
end

local function LoadKeys()
    if isfile and readfile and isfile(KEY_FILE) then
        pcall(function()
            local decoded = HttpService:JSONDecode(readfile(KEY_FILE))
            if type(decoded) == "table" then
                for k, v in pairs(decoded) do
                    KeyDB[k] = v
                end
            end
        end)
    end
    KeyDB[Config.MasterKey] = { expires = 0, label = "OWNER (Навсегда)" }
end
LoadKeys()

local function CreateSound(name, soundId)
    local old = SoundService:FindFirstChild(name)
    if old then old:Destroy() end
    local s = Instance.new("Sound")
    s.Name = name
    s.SoundId = soundId
    s.Volume = Config.SoundVolume
    s.PlayOnRemove = false
    s.Parent = SoundService
    return s
end

local KillSoundObj = CreateSound("Kazyal_KillSound", "rbxassetid://9120386436")
local HitSoundObj = CreateSound("Kazyal_HitSound", "rbxassetid://160432334")
local IntroSoundObj = CreateSound("Kazyal_IntroSound", "rbxassetid://4590662766")

local function PlaySoundSafe(soundObj, volMult)
    pcall(function()
        soundObj.Volume = Config.SoundVolume * (volMult or 1)
        soundObj.TimePosition = 0
        soundObj:Play()
    end)
end

local function PlayKillSound()
    if Config.KillSoundEnabled then PlaySoundSafe(KillSoundObj, 1.0) end
end

local function PlayHitSound()
    if Config.HitSoundEnabled then PlaySoundSafe(HitSoundObj, 0.8) end
end

if Config.IntroSoundEnabled then
    task.delay(0.2, function()
        PlaySoundSafe(IntroSoundObj, 0.9)
    end)
end
--// KazyalCheat | Pulse+ Paid Edition | Part 2/8
local function RandomDigits(n)
    local out = ""
    for _ = 1, n do
        out = out .. tostring(math.random(0, 9))
    end
    return out
end

local function RandomLetters(n)
    local alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ"
    local out = ""
    for _ = 1, n do
        local idx = math.random(1, #alphabet)
        out = out .. string.sub(alphabet, idx, idx)
    end
    return out
end

local function GenerateKey(amount, unit)
    local key = string.format("%s-%s-%s-%s",
        RandomLetters(4),
        RandomDigits(4),
        RandomDigits(4),
        RandomDigits(5)
    )
    local now = os.time()
    local sec = 0
    local label = "Навсегда"
    if amount and amount > 0 then
        if unit == "hours" then
            sec = amount * 3600
            label = tostring(amount) .. " ч."
        else
            sec = amount * 86400
            label = tostring(amount) .. " дн."
        end
    end
    KeyDB[key] = {
        expires = (sec > 0) and (now + sec) or 0,
        label = label,
        created = now
    }
    SaveKeys()
    return key
end

local function IsKeyValid(rawKey)
    local k = tostring(rawKey or ""):gsub("%s+", ""):upper()
    if k == Config.MasterKey then return true, "OWNER" end
    local entry = KeyDB[k]
    if not entry then return false, "Ключ не найден" end
    if entry.expires and entry.expires > 0 and os.time() > entry.expires then
        return false, "Срок ключа истёк"
    end
    return true, entry.label or "Paid"
end

local AuthOk = false
local KeyGui = Instance.new("ScreenGui")
KeyGui.Name = "KazyalCheat_KeyUI"
KeyGui.ResetOnSpawn = false
KeyGui.Parent = ParentGui

local KeyBox = Instance.new("Frame", KeyGui)
KeyBox.Size = UDim2.new(0, 350, 0, 206)
KeyBox.Position = UDim2.new(0.5, -175, 0.5, -103)
KeyBox.BackgroundColor3 = Color3.fromRGB(14, 11, 22)
Instance.new("UICorner", KeyBox).CornerRadius = UDim2.new(0, 12)
local kbStroke = Instance.new("UIStroke", KeyBox)
kbStroke.Color = Color3.fromRGB(168, 85, 247)
kbStroke.Thickness = 2

local KTitle = Instance.new("TextLabel", KeyBox)
KTitle.Size = UDim2.new(1, 0, 0, 42)
KTitle.BackgroundTransparency = 1
KTitle.Text = "KAZYALCHEAT PULSE+  |  KEY SYSTEM"
KTitle.TextColor3 = Color3.fromRGB(224, 194, 255)
KTitle.Font = Enum.Font.GothamBold
KTitle.TextSize = 14

local KInput = Instance.new("TextBox", KeyBox)
KInput.Size = UDim2.new(1, -36, 0, 38)
KInput.Position = UDim2.new(0, 18, 0, 54)
KInput.BackgroundColor3 = Color3.fromRGB(25, 20, 38)
KInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KInput.PlaceholderText = "XXXX-1234-5678-91011"
KInput.PlaceholderColor3 = Color3.fromRGB(135, 122, 162)
KInput.Text = ""
KInput.Font = Enum.Font.Code
KInput.TextSize = 14
KInput.ClearTextOnFocus = false
Instance.new("UICorner", KInput).CornerRadius = UDim2.new(0, 8)

local KStatus = Instance.new("TextLabel", KeyBox)
KStatus.Size = UDim2.new(1, -36, 0, 24)
KStatus.Position = UDim2.new(0, 18, 0, 102)
KStatus.BackgroundTransparency = 1
KStatus.Text = "Введите лицензионный ключ для запуска Pulse+"
KStatus.TextColor3 = Color3.fromRGB(175, 162, 200)
KStatus.Font = Enum.Font.Gotham
KStatus.TextSize = 11

local KBtn = Instance.new("TextButton", KeyBox)
KBtn.Size = UDim2.new(1, -36, 0, 40)
KBtn.Position = UDim2.new(0, 18, 0, 138)
KBtn.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
KBtn.Text = "АКТИВИРОВАТЬ"
KBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
KBtn.Font = Enum.Font.GothamBold
KBtn.TextSize = 13
Instance.new("UICorner", KBtn).CornerRadius = UDim2.new(0, 8)

KBtn.MouseButton1Click:Connect(function()
    local valid, info = IsKeyValid(KInput.Text)
    if valid then
        KStatus.TextColor3 = Color3.fromRGB(74, 222, 128)
        KStatus.Text = "Доступ разрешён (" .. info .. ")"
        task.wait(0.3)
        AuthOk = true
        KeyGui:Destroy()
    else
        KStatus.TextColor3 = Color3.fromRGB(248, 113, 113)
        KStatus.Text = info
    end
end)

repeat task.wait(0.1) until AuthOk
--// KazyalCheat | Pulse+ Paid Edition | Part 3/8
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KazyalCheat_PulseUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 580, 0, 380)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 10, 19)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim2.new(0, 12)
local mStroke = Instance.new("UIStroke", MainFrame)
mStroke.Color = Color3.fromRGB(168, 85, 247)
mStroke.Thickness = 1.8

local TopBar = Instance.new("Frame", MainFrame)
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(20, 15, 32)
TopBar.BorderSizePixel = 0
Instance.new("UICorner", TopBar).CornerRadius = UDim2.new(0, 12)

local TitleLbl = Instance.new("TextLabel", TopBar)
TitleLbl.Size = UDim2.new(0, 300, 1, 0)
TitleLbl.Position = UDim2.new(0, 16, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "KAZYALCHEAT  •  PULSE+ (PAID)"
TitleLbl.TextColor3 = Color3.fromRGB(224, 194, 255)
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 15
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left

local KeybindHint = Instance.new("TextLabel", TopBar)
KeybindHint.Size = UDim2.new(0, 210, 1, 0)
KeybindHint.Position = UDim2.new(1, -224, 0, 0)
KeybindHint.BackgroundTransparency = 1
KeybindHint.Text = "RightShift — скрыть меню"
KeybindHint.TextColor3 = Color3.fromRGB(150, 136, 180)
KeybindHint.Font = Enum.Font.Gotham
KeybindHint.TextSize = 11
KeybindHint.TextXAlignment = Enum.TextXAlignment.Right

local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 138, 1, -54)
Sidebar.Position = UDim2.new(0, 10, 0, 48)
Sidebar.BackgroundColor3 = Color3.fromRGB(17, 14, 27)
Instance.new("UICorner", Sidebar).CornerRadius = UDim2.new(0, 10)

local SideList = Instance.new("UIListLayout", Sidebar)
SideList.Padding = UDim2.new(0, 6)
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
local SidePad = Instance.new("UIPadding", Sidebar)
SidePad.PaddingTop = UDim2.new(0, 8)

local PageHost = Instance.new("Frame", MainFrame)
PageHost.Size = UDim2.new(1, -166, 1, -54)
PageHost.Position = UDim2.new(0, 156, 0, 48)
PageHost.BackgroundTransparency = 1

local Tabs = {}
local function MakeTab(tabName)
    local tabBtn = Instance.new("TextButton", Sidebar)
    tabBtn.Size = UDim2.new(1, -14, 0, 34)
    tabBtn.BackgroundColor3 = Color3.fromRGB(26, 21, 40)
    tabBtn.Text = tabName
    tabBtn.TextColor3 = Color3.fromRGB(205, 192, 228)
    tabBtn.Font = Enum.Font.GothamSemibold
    tabBtn.TextSize = 13
    Instance.new("UICorner", tabBtn).CornerRadius = UDim2.new(0, 8)

    local page = Instance.new("ScrollingFrame", PageHost)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(168, 85, 247)
    page.Visible = false

    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim2.new(0, 6)
    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 12)
    end)

    Tabs[tabName] = { Button = tabBtn, Page = page }
    tabBtn.MouseButton1Click:Connect(function()
        for n, obj in pairs(Tabs) do
            local active = (n == tabName)
            obj.Page.Visible = active
            obj.Button.BackgroundColor3 = active and Color3.fromRGB(147, 51, 234) or Color3.fromRGB(26, 21, 40)
            obj.Button.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 192, 228)
        end
    end)
    return page
end

local TabCombat = MakeTab("Combat")
local TabVisuals = MakeTab("Visuals")
local TabMisc = MakeTab("Misc / Sound")
local TabPlayers = MakeTab("Players")

Tabs["Combat"].Page.Visible = true
Tabs["Combat"].Button.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
Tabs["Combat"].Button.TextColor3 = Color3.fromRGB(255, 255, 255)

local function AddToggle(page, labelText, initialState, onToggle)
    local btn = Instance.new("TextButton", page)
    btn.Size = UDim2.new(1, -8, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(22, 18, 35)
    btn.Text = ""
    Instance.new("UICorner", btn).CornerRadius = UDim2.new(0, 8)

    local txt = Instance.new("TextLabel", btn)
    txt.Size = UDim2.new(1, -60, 1, 0)
    txt.Position = UDim2.new(0, 12, 0, 0)
    txt.BackgroundTransparency = 1
    txt.Text = labelText
    txt.TextColor3 = Color3.fromRGB(238, 228, 255)
    txt.Font = Enum.Font.Gotham
    txt.TextSize = 13
    txt.TextXAlignment = Enum.TextXAlignment.Left

    local state = initialState
    local pill = Instance.new("Frame", btn)
    pill.Size = UDim2.new(0, 38, 0, 18)
    pill.Position = UDim2.new(1, -48, 0.5, -9)
    pill.BackgroundColor3 = state and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(58, 52, 78)
    Instance.new("UICorner", pill).CornerRadius = UDim2.new(1, 0)

    local knob = Instance.new("Frame", pill)
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", knob).CornerRadius = UDim2.new(1, 0)

    btn.MouseButton1Click:Connect(function()
        state = not state
        pill.BackgroundColor3 = state and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(58, 52, 78)
        knob:TweenPosition(
            state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
            Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.12, true
        )
        onToggle(state)
    end)
end

local function AddButton(page, text, onClick)
    local b = Instance.new("TextButton", page)
    b.Size = UDim2.new(1, -8, 0, 34)
    b.BackgroundColor3 = Color3.fromRGB(126, 34, 206)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 13
    Instance.new("UICorner", b).CornerRadius = UDim2.new(0, 8)
    b.MouseButton1Click:Connect(onClick)
    return b
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Config.MenuOpen = not Config.MenuOpen
        MainFrame.Visible = Config.MenuOpen
    end
end)
--// KazyalCheat | Pulse+ Paid Edition | Part 4/8
local AdminTitle = Instance.new("TextLabel", TabPlayers)
AdminTitle.Size = UDim2.new(1, -8, 0, 26)
AdminTitle.BackgroundTransparency = 1
AdminTitle.Text = "АДМИН-ПАНЕЛЬ КЛЮЧЕЙ (XXXX-1234-5678-91011)"
AdminTitle.TextColor3 = Color3.fromRGB(196, 138, 255)
AdminTitle.Font = Enum.Font.GothamBold
AdminTitle.TextSize = 12
AdminTitle.TextXAlignment = Enum.TextXAlignment.Left

local DurRow = Instance.new("Frame", TabPlayers)
DurRow.Size = UDim2.new(1, -8, 0, 36)
DurRow.BackgroundTransparency = 1

local DurBox = Instance.new("TextBox", DurRow)
DurBox.Size = UDim2.new(0.45, 0, 1, 0)
DurBox.BackgroundColor3 = Color3.fromRGB(24, 20, 36)
DurBox.TextColor3 = Color3.fromRGB(255, 255, 255)
DurBox.Text = "12"
DurBox.PlaceholderText = "Кол-во"
DurBox.Font = Enum.Font.Gotham
DurBox.TextSize = 13
Instance.new("UICorner", DurBox).CornerRadius = UDim2.new(0, 8)

local UnitMode = "hours"
local UnitToggleBtn = Instance.new("TextButton", DurRow)
UnitToggleBtn.Size = UDim2.new(0.52, 0, 1, 0)
UnitToggleBtn.Position = UDim2.new(0.48, 0, 0, 0)
UnitToggleBtn.BackgroundColor3 = Color3.fromRGB(38, 28, 58)
UnitToggleBtn.Text = "Режим: ЧАСЫ"
UnitToggleBtn.TextColor3 = Color3.fromRGB(238, 228, 255)
UnitToggleBtn.Font = Enum.Font.GothamSemibold
UnitToggleBtn.TextSize = 13
Instance.new("UICorner", UnitToggleBtn).CornerRadius = UDim2.new(0, 8)

UnitToggleBtn.MouseButton1Click:Connect(function()
    if UnitMode == "hours" then
        UnitMode = "days"
        UnitToggleBtn.Text = "Режим: ДНИ"
    else
        UnitMode = "hours"
        UnitToggleBtn.Text = "Режим: ЧАСЫ"
    end
end)

local OutKeyBox = Instance.new("TextBox", TabPlayers)
OutKeyBox.Size = UDim2.new(1, -8, 0, 34)
OutKeyBox.BackgroundColor3 = Color3.fromRGB(18, 15, 28)
OutKeyBox.TextColor3 = Color3.fromRGB(134, 239, 172)
OutKeyBox.Text = "Ключ появится здесь после генерации"
OutKeyBox.Font = Enum.Font.Code
OutKeyBox.TextSize = 13
OutKeyBox.TextEditable = false
OutKeyBox.ClearTextOnFocus = false
Instance.new("UICorner", OutKeyBox).CornerRadius = UDim2.new(0, 8)

local KeyListHolder = Instance.new("Frame", TabPlayers)
KeyListHolder.Size = UDim2.new(1, -8, 0, 100)
KeyListHolder.BackgroundColor3 = Color3.fromRGB(18, 15, 28)
Instance.new("UICorner", KeyListHolder).CornerRadius = UDim2.new(0, 8)

local KeyListLayout = Instance.new("UIListLayout", KeyListHolder)
KeyListLayout.Padding = UDim2.new(0, 3)
local klPad = Instance.new("UIPadding", KeyListHolder)
klPad.PaddingTop = UDim2.new(0, 6)
klPad.PaddingLeft = UDim2.new(0, 8)

local function RebuildKeysList()
    for _, child in ipairs(KeyListHolder:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end
    local total = 0
    for k, meta in pairs(KeyDB) do
        total = total + 1
        local leftStr = "Навсегда"
        if meta.expires and meta.expires > 0 then
            local diff = meta.expires - os.time()
            if diff <= 0 then
                leftStr = "ИСТЁК"
            elseif diff >= 86400 then
                leftStr = math.floor(diff / 86400) .. "д " .. math.floor((diff % 86400) / 3600) .. "ч"
            else
                leftStr = math.floor(diff / 3600) .. "ч " .. math.floor((diff % 3600) / 60) .. "м"
            end
        end
        local row = Instance.new("TextLabel", KeyListHolder)
        row.Size = UDim2.new(1, -12, 0, 18)
        row.BackgroundTransparency = 1
        row.Text = k .. "  •  " .. leftStr
        row.TextColor3 = (leftStr == "ИСТЁК") and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(218, 204, 245)
        row.Font = Enum.Font.Code
        row.TextSize = 11
        row.TextXAlignment = Enum.TextXAlignment.Left
    end
    KeyListHolder.Size = UDim2.new(1, -8, 0, math.max(80, total * 21 + 14))
end

AddButton(TabPlayers, "СГЕНЕРИРОВАТЬ КЛЮЧ И СКОПИРОВАТЬ", function()
    local num = tonumber(DurBox.Text) or 1
    if num < 1 then num = 1 end
    local createdKey = GenerateKey(num, UnitMode)
    OutKeyBox.Text = createdKey
    if setclipboard then
        pcall(setclipboard, createdKey)
    end
    RebuildKeysList()
end)

RebuildKeysList()
--// KazyalCheat | Pulse+ Paid Edition | Part 5/8
-- FOV-круг
local FOVCircle = Instance.new("Frame", ScreenGui)
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
FOVCircle.BackgroundTransparency = 1
Instance.new("UICorner", FOVCircle).CornerRadius = UDim2.new(1, 0)
local FOVStroke = Instance.new("UIStroke", FOVCircle)
FOVStroke.Color = Color3.fromRGB(168, 85, 247)
FOVStroke.Thickness = 1.6
FOVStroke.Transparency = 0.2

-- HitMarker по центру прицела
local HitMark = Instance.new("TextLabel", ScreenGui)
HitMark.AnchorPoint = Vector2.new(0.5, 0.5)
HitMark.Position = UDim2.new(0.5, 0, 0.5, 0)
HitMark.Size = UDim2.new(0, 32, 0, 32)
HitMark.BackgroundTransparency = 1
HitMark.Text = "✕"
HitMark.TextColor3 = Color3.fromRGB(232, 121, 249)
HitMark.Font = Enum.Font.GothamBold
HitMark.TextSize = 18
HitMark.Visible = false

local function TriggerHitMarker()
    PlayHitSound()
    if not Config.HitMarkers then return end
    HitMark.Visible = true
    task.delay(0.14, function()
        HitMark.Visible = false
    end)
end

-- Target HUD
local TargetHUDFrame = Instance.new("Frame", ScreenGui)
TargetHUDFrame.Size = UDim2.new(0, 248, 0, 76)
TargetHUDFrame.Position = UDim2.new(0.5, -124, 0.72, 0)
TargetHUDFrame.BackgroundColor3 = Color3.fromRGB(14, 11, 22)
TargetHUDFrame.Visible = false
Instance.new("UICorner", TargetHUDFrame).CornerRadius = UDim2.new(0, 10)
local thStroke = Instance.new("UIStroke", TargetHUDFrame)
thStroke.Color = Color3.fromRGB(168, 85, 247)
thStroke.Thickness = 1.6

local THName = Instance.new("TextLabel", TargetHUDFrame)
THName.Size = UDim2.new(1, -18, 0, 22)
THName.Position = UDim2.new(0, 10, 0, 6)
THName.BackgroundTransparency = 1
THName.Text = "Target"
THName.TextColor3 = Color3.fromRGB(255, 255, 255)
THName.Font = Enum.Font.GothamBold
THName.TextSize = 13
THName.TextXAlignment = Enum.TextXAlignment.Left

local THStats = Instance.new("TextLabel", TargetHUDFrame)
THStats.Size = UDim2.new(1, -18, 0, 18)
THStats.Position = UDim2.new(0, 10, 0, 28)
THStats.BackgroundTransparency = 1
THStats.Text = "HP: 100/100 | 8m | EVEN"
THStats.TextColor3 = Color3.fromRGB(196, 178, 232)
THStats.Font = Enum.Font.Gotham
THStats.TextSize = 11
THStats.TextXAlignment = Enum.TextXAlignment.Left

local THBarBg = Instance.new("Frame", TargetHUDFrame)
THBarBg.Size = UDim2.new(1, -20, 0, 9)
THBarBg.Position = UDim2.new(0, 10, 0, 54)
THBarBg.BackgroundColor3 = Color3.fromRGB(36, 30, 54)
Instance.new("UICorner", THBarBg).CornerRadius = UDim2.new(1, 0)

local THBarFill = Instance.new("Frame", THBarBg)
THBarFill.Size = UDim2.new(1, 0, 1, 0)
THBarFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
Instance.new("UICorner", THBarFill).CornerRadius = UDim2.new(1, 0)

-- Kill-баннер
local KillBanner = Instance.new("Frame", ScreenGui)
KillBanner.Size = UDim2.new(0, 290, 0, 44)
KillBanner.Position = UDim2.new(0.5, -145, 0.21, 0)
KillBanner.BackgroundColor3 = Color3.fromRGB(17, 12, 28)
KillBanner.Visible = false
Instance.new("UICorner", KillBanner).CornerRadius = UDim2.new(0, 10)
local kbStroke = Instance.new("UIStroke", KillBanner)
kbStroke.Color = Color3.fromRGB(216, 180, 254)
kbStroke.Thickness = 2

local KillBannerLbl = Instance.new("TextLabel", KillBanner)
KillBannerLbl.Size = UDim2.new(1, 0, 1, 0)
KillBannerLbl.BackgroundTransparency = 1
KillBannerLbl.Text = "УБИТ: Игрок"
KillBannerLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
KillBannerLbl.Font = Enum.Font.GothamBold
KillBannerLbl.TextSize = 15

local function ShowKillAlert(victimName)
    PlayKillSound()
    if not Config.KillBanner then return end
    KillBannerLbl.Text = "УБИТ: " .. victimName
    KillBanner.Visible = true
    task.delay(2, function()
        KillBanner.Visible = false
    end)
end

-- ArrayList (145px)
local ArrayBox = Instance.new("TextLabel", ScreenGui)
ArrayBox.Size = UDim2.new(0, 145, 0, 240)
ArrayBox.Position = UDim2.new(1, -157, 0, 14)
ArrayBox.BackgroundTransparency = 1
ArrayBox.TextColor3 = Color3.fromRGB(216, 180, 254)
ArrayBox.Font = Enum.Font.GothamBold
ArrayBox.TextSize = 12
ArrayBox.TextXAlignment = Enum.TextXAlignment.Right
ArrayBox.TextYAlignment = Enum.TextYAlignment.Top

-- Мини-радар
local RadarBox = Instance.new("Frame", ScreenGui)
RadarBox.Size = UDim2.new(0, 120, 0, 120)
RadarBox.Position = UDim2.new(0, 16, 0, 16)
RadarBox.BackgroundColor3 = Color3.fromRGB(14, 11, 22)
RadarBox.BackgroundTransparency = 0.2
Instance.new("UICorner", RadarBox).CornerRadius = UDim2.new(1, 0)
local rStroke = Instance.new("UIStroke", RadarBox)
rStroke.Color = Color3.fromRGB(168, 85, 247)
rStroke.Thickness = 1.5

local RadarCenter = Instance.new("Frame", RadarBox)
RadarCenter.Size = UDim2.new(0, 6, 0, 6)
RadarCenter.Position = UDim2.new(0.5, -3, 0.5, -3)
RadarCenter.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", RadarCenter).CornerRadius = UDim2.new(1, 0)

local RadarDots = Instance.new("Frame", RadarBox)
RadarDots.Size = UDim2.new(1, 0, 1, 0)
RadarDots.BackgroundTransparency = 1

-- Стрелка на ближайшего врага
local ArrowIndicator = Instance.new("TextLabel", ScreenGui)
ArrowIndicator.AnchorPoint = Vector2.new(0.5, 0.5)
ArrowIndicator.Position = UDim2.new(0.5, 0, 0.5, -75)
ArrowIndicator.Size = UDim2.new(0, 28, 0, 28)
ArrowIndicator.BackgroundTransparency = 1
ArrowIndicator.Text = "▲"
ArrowIndicator.TextColor3 = Color3.fromRGB(216, 180, 254)
ArrowIndicator.Font = Enum.Font.GothamBold
ArrowIndicator.TextSize = 16
ArrowIndicator.Visible = false
--// KazyalCheat | Pulse+ Paid Edition | Part 6/8
local ESPCache = {}

local function ClearPlayerESP(plr)
    if ESPCache[plr] then
        pcall(function()
            if ESPCache[plr].Highlight then ESPCache[plr].Highlight:Destroy() end
            if ESPCache[plr].Tag then ESPCache[plr].Tag:Destroy() end
        end)
        ESPCache[plr] = nil
    end
end

local function UpdatePlayerESP(plr)
    if plr == LocalPlayer then return end
    local char = plr.Character
    local head = char and char:FindFirstChild("Head")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not head or not hum or not hrp then return end

    if not ESPCache[plr] then ESPCache[plr] = {} end

    if Config.ESPEnabled and Config.WhiteOutline then
        local hl = ESPCache[plr].Highlight
        if not hl or hl.Parent ~= char then
            if hl then hl:Destroy() end
            hl = Instance.new("Highlight")
            hl.Name = "Kazyal_PulseOutline"
            hl.FillTransparency = 1
            hl.OutlineTransparency = 0
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = char
            ESPCache[plr].Highlight = hl
        end
    elseif ESPCache[plr].Highlight then
        ESPCache[plr].Highlight:Destroy()
        ESPCache[plr].Highlight = nil
    end

    if Config.ESPEnabled and Config.HealthTags then
        local tag = ESPCache[plr].Tag
        if not tag or tag.Parent ~= head then
            if tag then tag:Destroy() end
            tag = Instance.new("BillboardGui")
            tag.Name = "Kazyal_HealthTag"
            tag.Adornee = head
            tag.Size = UDim2.new(0, 150, 0, 38)
            tag.StudsOffset = Vector3.new(0, 2.7, 0)
            tag.AlwaysOnTop = true
            tag.Parent = head

            local hpLbl = Instance.new("TextLabel", tag)
            hpLbl.Name = "HPText"
            hpLbl.Size = UDim2.new(1, 0, 0, 20)
            hpLbl.BackgroundTransparency = 1
            hpLbl.TextColor3 = Color3.fromRGB(255, 95, 115)
            hpLbl.TextStrokeTransparency = 0.2
            hpLbl.Font = Enum.Font.Code
            hpLbl.TextSize = 12

            local distLbl = Instance.new("TextLabel", tag)
            distLbl.Name = "DistText"
            distLbl.Size = UDim2.new(1, 0, 0, 14)
            distLbl.Position = UDim2.new(0, 0, 0, 20)
            distLbl.BackgroundTransparency = 1
            distLbl.TextColor3 = Color3.fromRGB(120, 232, 255)
            distLbl.TextStrokeTransparency = 0.2
            distLbl.Font = Enum.Font.Code
            distLbl.TextSize = 11

            ESPCache[plr].Tag = tag
        end

        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local dist = myHRP and math.floor((myHRP.Position - hrp.Position).Magnitude) or 0
        tag.HPText.Text = string.format("Здоровье: %d / %d", math.floor(hum.Health), math.floor(hum.MaxHealth))
        tag.DistText.Text = tostring(dist) .. "m"
    elseif ESPCache[plr].Tag then
        ESPCache[plr].Tag:Destroy()
        ESPCache[plr].Tag = nil
    end
end

Players.PlayerRemoving:Connect(ClearPlayerESP)
--// KazyalCheat | Pulse+ Paid Edition | Part 7/8
-- Combat
AddToggle(TabCombat, "Safe / Legit Mode (анти-бан)", Config.SafeMode, function(v) Config.SafeMode = v end)
AddToggle(TabCombat, "Legit Speed (до 21)", Config.SpeedEnabled, function(v) Config.SpeedEnabled = v end)
AddToggle(TabCombat, "KeepSprint (сохранение темпа)", Config.KeepSprint, function(v) Config.KeepSprint = v end)
AddToggle(TabCombat, "Legit Velocity (гашение откида)", Config.LegitVelocity, function(v) Config.LegitVelocity = v end)
AddToggle(TabCombat, "Anti-Void (страховка от падения)", Config.AntiVoid, function(v) Config.AntiVoid = v end)
AddToggle(TabCombat, "Soft Aim Assist (внутри FOV)", Config.AimAssist, function(v) Config.AimAssist = v end)
AddToggle(TabCombat, "TriggerBot (рандом CPS)", Config.TriggerBot, function(v) Config.TriggerBot = v end)
AddToggle(TabCombat, "Target Strafe (кружение вокруг цели)", Config.TargetStrafe, function(v) Config.TargetStrafe = v end)

-- Visuals
AddToggle(TabVisuals, "ESP (Общий)", Config.ESPEnabled, function(v)
    Config.ESPEnabled = v
    if not v then
        for _, p in ipairs(Players:GetPlayers()) do ClearPlayerESP(p) end
    end
end)
AddToggle(TabVisuals, "Белая обводка перса", Config.WhiteOutline, function(v) Config.WhiteOutline = v end)
AddToggle(TabVisuals, "Тег здоровья и дистанции", Config.HealthTags, function(v) Config.HealthTags = v end)
AddToggle(TabVisuals, "FOV-круг", Config.FOVEnabled, function(v) Config.FOVEnabled = v end)
AddToggle(TabVisuals, "Target HUD", Config.TargetHUD, function(v) Config.TargetHUD = v end)
AddToggle(TabVisuals, "Kill-баннер", Config.KillBanner, function(v) Config.KillBanner = v end)
AddToggle(TabVisuals, "ArrayList (145px)", Config.ArrayList, function(v) Config.ArrayList = v end)
AddToggle(TabVisuals, "Radar (радар)", Config.RadarEnabled, function(v) Config.RadarEnabled = v end)
AddToggle(TabVisuals, "Arrows (стрелки на врагов)", Config.ArrowsEnabled, function(v) Config.ArrowsEnabled = v end)
AddToggle(TabVisuals, "HitMarkers (крестик удара)", Config.HitMarkers, function(v) Config.HitMarkers = v end)

-- Misc / Sound
AddToggle(TabMisc, "Звук при убийстве (Kill Sound)", Config.KillSoundEnabled, function(v) Config.KillSoundEnabled = v end)
AddToggle(TabMisc, "Звук при попадании (Hit Sound)", Config.HitSoundEnabled, function(v) Config.HitSoundEnabled = v end)
AddButton(TabMisc, "TEST KILL SOUND + BANNER", function() ShowKillAlert("TestTarget") end)
AddButton(TabMisc, "TEST HIT SOUND + MARKER", function() TriggerHitMarker() end)
--// KazyalCheat | Pulse+ Paid Edition | Part 8/8
local LastSafePos = nil
local LastClickTick = 0
local DeathFlag = {}

local function HookKillWatcher(plr, char)
    if plr == LocalPlayer then return end
    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 3)
    if not hum then return end
    local prevHP = hum.Health
    DeathFlag[plr] = false

    hum.HealthChanged:Connect(function(currHP)
        if currHP < prevHP and currHP > 0 then
            TriggerHitMarker()
        end
        if currHP <= 0 and not DeathFlag[plr] then
            DeathFlag[plr] = true
            local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local pHRP = char:FindFirstChild("HumanoidRootPart")
            if myHRP and pHRP and (myHRP.Position - pHRP.Position).Magnitude <= 65 then
                ShowKillAlert(plr.Name)
            end
        end
        prevHP = currHP
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then HookKillWatcher(p, p.Character) end
    p.CharacterAdded:Connect(function(c) HookKillWatcher(p, c) end)
end
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(c) HookKillWatcher(p, c) end)
end)

local function FindBestInFOV()
    local chosen, minDist = nil, Config.FOVRadius
    local mid = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local screenPos, visible = Camera:WorldToViewportPoint(hrp.Position)
                if visible then
                    local d = (Vector2.new(screenPos.X, screenPos.Y) - mid).Magnitude
                    if d < minDist then
                        minDist = d
                        chosen = p
                    end
                end
            end
        end
    end
    return chosen
end

RunService.RenderStepped:Connect(function(dt)
    FOVCircle.Visible = Config.FOVEnabled
    FOVCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)

    local myChar = LocalPlayer.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

    -- Anti-Void и Legit Velocity
    if myHRP and myHum and myHum.FloorMaterial ~= Enum.Material.Air and myHRP.Position.Y > Config.VoidHeight + 10 then
        LastSafePos = myHRP.CFrame + Vector3.new(0, 2, 0)
    end
    if Config.AntiVoid and myHRP and LastSafePos and myHRP.Position.Y < Config.VoidHeight then
        myHRP.AssemblyLinearVelocity = Vector3.zero
        myHRP.CFrame = LastSafePos
    end
    if Config.LegitVelocity and myHRP then
        local v = myHRP.AssemblyLinearVelocity
        if math.abs(v.Y) > 45 then
            myHRP.AssemblyLinearVelocity = Vector3.new(
                v.X * (1 - Config.VelocityReduction),
                v.Y * (1 - Config.VelocityReduction),
                v.Z * (1 - Config.VelocityReduction)
            )
        end
    end

    -- Legit Speed
    if myHum and Config.SpeedEnabled then
        local goalSpeed = Config.SafeMode
            and math.clamp(Config.DesiredSpeed, 16, Config.MaxLegitSpeed)
            or Config.DesiredSpeed
        myHum.WalkSpeed = myHum.WalkSpeed + (goalSpeed - myHum.WalkSpeed) * 0.25
    end

    -- ESP и Radar
    for _, dot in ipairs(RadarDots:GetChildren()) do dot:Destroy() end
    RadarBox.Visible = Config.RadarEnabled

    local nearestPlr, nearestWorldDist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        UpdatePlayerESP(p)
        if p ~= LocalPlayer and p.Character and myHRP then
            local pHRP = p.Character:FindFirstChild("HumanoidRootPart")
            local pHum = p.Character:FindFirstChildOfClass("Humanoid")
            if pHRP and pHum and pHum.Health > 0 then
                local offset = pHRP.Position - myHRP.Position
                local dist3D = offset.Magnitude
                if dist3D < nearestWorldDist then
                    nearestWorldDist = dist3D
                    nearestPlr = p
                end
                if Config.RadarEnabled and dist3D <= 80 then
                    local rx = math.clamp((offset.X / 80) * 48, -48, 48)
                    local rz = math.clamp((offset.Z / 80) * 48, -48, 48)
                    local blip = Instance.new("Frame", RadarDots)
                    blip.Size = UDim2.new(0, 5, 0, 5)
                    blip.Position = UDim2.new(0.5, rx - 2.5, 0.5, rz - 2.5)
                    blip.BackgroundColor3 = Color3.fromRGB(255, 85, 115)
                    Instance.new("UICorner", blip).CornerRadius = UDim2.new(1, 0)
                end
            end
        end
    end

    -- Стрелка на ближайшего врага
    if Config.ArrowsEnabled and nearestPlr and nearestPlr.Character and myHRP then
        local tHRP = nearestPlr.Character:FindFirstChild("HumanoidRootPart")
        if tHRP then
            local lookVec = Camera.CFrame.LookVector
            local toTarget = Vector3.new(tHRP.Position.X - myHRP.Position.X, 0, tHRP.Position.Z - myHRP.Position.Z)
            if toTarget.Magnitude > 0.1 then
                local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z).Unit
                local flatDir = toTarget.Unit
                local angleDeg = math.deg(math.atan2(flatLook.X * flatDir.Z - flatLook.Z * flatDir.X, flatLook:Dot(flatDir)))
                ArrowIndicator.Rotation = -angleDeg
                ArrowIndicator.Visible = true
            end
        end
    else
        ArrowIndicator.Visible = false
    end

    -- Target HUD + Soft Aim + TriggerBot + Target Strafe
    local target = FindBestInFOV()
    if target and target.Character then
        local tHum = target.Character:FindFirstChildOfClass("Humanoid")
        local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
        if Config.TargetHUD and tHum and tHRP and myHRP then
            TargetHUDFrame.Visible = true
            THName.Text = target.Name
            local d = math.floor((myHRP.Position - tHRP.Position).Magnitude)
            local myHP = myHum and myHum.Health or 100
            local verdict = (myHP > tHum.Health) and "WIN" or ((myHP < tHum.Health) and "LOSE" or "EVEN")
            THStats.Text = string.format("HP: %d/%d | %dm | %s", math.floor(tHum.Health), math.floor(tHum.MaxHealth), d, verdict)
            THBarFill.Size = UDim2.new(math.clamp(tHum.Health / math.max(tHum.MaxHealth, 1), 0, 1), 0, 1, 0)
        else
            TargetHUDFrame.Visible = false
        end

        if tHRP then
            if Config.AimAssist then
                local aimCF = CFrame.new(Camera.CFrame.Position, tHRP.Position)
                Camera.CFrame = Camera.CFrame:Lerp(aimCF, Config.AimSmooth)
            end

            if Config.TargetStrafe and myHRP then
                local angle = os.clock() * Config.StrafeSpeed
                local orbitPos = tHRP.Position + Vector3.new(math.cos(angle) * Config.StrafeRadius, 0, math.sin(angle) * Config.StrafeRadius)
                local dir = (orbitPos - myHRP.Position) * Vector3.new(1, 0, 1)
                if dir.Magnitude > 0.5 then
                    local spd = Config.SafeMode and math.min(19, Config.MaxLegitSpeed) or 19
                    myHRP.AssemblyLinearVelocity = Vector3.new(dir.Unit.X * spd, myHRP.AssemblyLinearVelocity.Y, dir.Unit.Z * spd)
                end
            end

            if Config.TriggerBot and myHRP and (myHRP.Position - tHRP.Position).Magnitude <= 10 then
                local nowTick = os.clock()
                local nextGap = Config.TriggerMinDelay + math.random() * (Config.TriggerMaxDelay - Config.TriggerMinDelay)
                if nowTick - LastClickTick >= nextGap then
                    LastClickTick = nowTick
                    local tool = myChar and myChar:FindFirstChildOfClass("Tool")
                    if tool and tool.Activate then
                        pcall(function() tool:Activate() end)
                    end
                end
            end
        end
    else
        TargetHUDFrame.Visible = false
    end

    -- ArrayList
    ArrayBox.Visible = Config.ArrayList
    if Config.ArrayList then
        local list = {}
        if Config.SafeMode then table.insert(list, "SafeMode") end
        if Config.SpeedEnabled then table.insert(list, "LegitSpeed") end
        if Config.KeepSprint then table.insert(list, "KeepSprint") end
        if Config.LegitVelocity then table.insert(list, "LegitVelocity") end
        if Config.AntiVoid then table.insert(list, "AntiVoid") end
        if Config.AimAssist then table.insert(list, "SoftAim") end
        if Config.TriggerBot then table.insert(list, "TriggerBot") end
        if Config.TargetStrafe then table.insert(list, "TargetStrafe") end
        if Config.ESPEnabled then table.insert(list, "PulseESP") end
        if Config.TargetHUD then table.insert(list, "TargetHUD") end
        if Config.RadarEnabled then table.insert(list, "Radar") end
        if Config.KillSoundEnabled then table.insert(list, "KillSound") end
        ArrayBox.Text = table.concat(list, "\n")
    end
end)
