--// KazyalCheat | Pulse+ Complete Edition | Part 1/8
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local function GetUiParent()
    local ok, gui = pcall(function()
        if gethui then
            return gethui()
        end
        return CoreGui
    end)
    if ok and gui then
        return gui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local UiParent = GetUiParent()

for _, oldName in ipairs({ "KazyalPulse_KeyGui", "KazyalPulse_MainGui" }) do
    local existing = UiParent:FindFirstChild(oldName)
    if existing then
        pcall(function() existing:Destroy() end)
    end
end

local Config = {
    -- Combat & Movement
    SafeMode = true,
    MaxLegitSpeed = 21,
    DesiredSpeed = 19,
    SpeedEnabled = false,
    KeepSprint = true,
    LegitVelocity = true,
    VelocityReduction = 0.4,
    AntiVoid = true,
    VoidHeight = -25,

    AimAssist = false,
    AimSmooth = 0.22,
    TriggerBot = false,
    TriggerMinDelay = 0.08,
    TriggerMaxDelay = 0.14,
    TargetStrafe = false,
    StrafeRadius = 5.5,
    StrafeSpeed = 2.4,

    -- Visuals & Pulse HUD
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

    -- Audio
    KillSoundEnabled = true,
    HitSoundEnabled = true,
    IntroSoundEnabled = true,
    SoundVolume = 1.0,
    -- Подставь сюда ID загруженного звука "Казял чит бустит"
    CustomKillSoundId = "rbxassetid://9120386436",

    -- Auth & Menu
    OwnerKey = "ZXCV-7718-1791",
    MenuOpen = true,
}

--// Key Database
local KeyStorage = {
    [Config.OwnerKey] = {
        expires = 0,
        mode = "forever",
        label = "ADMIN / НАВСЕГДА"
    }
}
local KEY_SAVE_FILE = "KazyalPulse_KeysDB.json"

local function NormalizeKey(raw)
    return tostring(raw or ""):gsub("%s+", ""):upper()
end

local function SaveKeyStorage()
    if writefile then
        pcall(function()
            writefile(KEY_SAVE_FILE, HttpService:JSONEncode(KeyStorage))
        end)
    end
end

local function LoadKeyStorage()
    if isfile and readfile and isfile(KEY_SAVE_FILE) then
        pcall(function()
            local rawData = readfile(KEY_SAVE_FILE)
            local decoded = HttpService:JSONDecode(rawData)
            if type(decoded) == "table" then
                for k, v in pairs(decoded) do
                    if type(k) == "string" and type(v) == "table" then
                        KeyStorage[NormalizeKey(k)] = v
                    end
                end
            end
        end)
    end
    KeyStorage[Config.OwnerKey] = {
        expires = 0,
        mode = "forever",
        label = "ADMIN / НАВСЕГДА"
    }
end
LoadKeyStorage()
--// KazyalCheat | Pulse+ Complete Edition | Part 2/8
local function RandomPart(length, chars)
    local result = {}
    for i = 1, length do
        local idx = math.random(1, #chars)
        result[i] = string.sub(chars, idx, idx)
    end
    return table.concat(result)
end

local function CreateCustomKey(durationValue, durationMode)
    local generated = string.format(
        "%s-%s-%s-%s",
        RandomPart(4, "ABCDEFGHJKLMNPQRSTUVWXYZ"),
        RandomPart(4, "0123456789"),
        RandomPart(4, "0123456789"),
        RandomPart(5, "0123456789")
    )

    local now = os.time()
    local expiresAt = 0
    local labelText = "НАВСЕГДА"

    if durationMode == "hours" then
        local hrs = math.max(1, math.floor(tonumber(durationValue) or 1))
        expiresAt = now + (hrs * 3600)
        labelText = tostring(hrs) .. " ч."
    elseif durationMode == "days" then
        local days = math.max(1, math.floor(tonumber(durationValue) or 1))
        expiresAt = now + (days * 86400)
        labelText = tostring(days) .. " дн."
    else
        expiresAt = 0
        labelText = "НАВСЕГДА"
    end

    KeyStorage[generated] = {
        expires = expiresAt,
        mode = durationMode or "forever",
        label = labelText,
        created = now
    }
    SaveKeyStorage()
    return generated
end

local function ValidateKey(rawInput)
    local key = NormalizeKey(rawInput)
    if key == "" then
        return false, "Введите ключ доступа"
    end
    if key == Config.OwnerKey then
        return true, "ADMIN (Навсегда)"
    end

    local record = KeyStorage[key]
    if not record then
        return false, "Ключ не найден"
    end

    if record.expires and record.expires > 0 and os.time() > record.expires then
        return false, "Срок действия ключа истёк"
    end

    return true, record.label or "Активен"
end

--// Audio Setup
local function SetupSound(name, soundId)
    local ok, snd = pcall(function()
        local old = SoundService:FindFirstChild(name)
        if old then old:Destroy() end
        local s = Instance.new("Sound")
        s.Name = name
        s.SoundId = soundId
        s.Volume = Config.SoundVolume
        s.Parent = SoundService
        return s
    end)
    return ok and snd or nil
end

local KillSound = SetupSound("KazyalPulse_KillSound", Config.CustomKillSoundId)
local HitSound = SetupSound("KazyalPulse_HitSound", "rbxassetid://160432334")
local IntroSound = SetupSound("KazyalPulse_IntroSound", "rbxassetid://4590662766")

local function PlayAudio(snd, multiplier)
    if not snd then return end
    pcall(function()
        snd.Volume = math.clamp(Config.SoundVolume * (multiplier or 1), 0, 5)
        snd.TimePosition = 0
        snd:Play()
    end)
end

local function PlayKillAudio()
    if Config.KillSoundEnabled then
        PlayAudio(KillSound, 1.0)
    end
end

local function PlayHitAudio()
    if Config.HitSoundEnabled then
        PlayAudio(HitSound, 0.8)
    end
end

if Config.IntroSoundEnabled then
    task.delay(0.2, function()
        PlayAudio(IntroSound, 0.9)
    end)
end
--// KazyalCheat | Pulse+ Complete Edition | Part 3/8
local AccessGranted = false
local KeyGui = Instance.new("ScreenGui")
KeyGui.Name = "KazyalPulse_KeyGui"
KeyGui.ResetOnSpawn = false
KeyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
KeyGui.Parent = UiParent

local KeyCard = Instance.new("Frame")
KeyCard.Size = UDim2.new(0, 356, 0, 212)
KeyCard.Position = UDim2.new(0.5, -178, 0.5, -106)
KeyCard.BackgroundColor3 = Color3.fromRGB(16, 13, 26)
KeyCard.BorderSizePixel = 0
KeyCard.Active = true
KeyCard.Draggable = true
KeyCard.Parent = KeyGui
Instance.new("UICorner", KeyCard).CornerRadius = UDim.new(0, 12)

local KeyStroke = Instance.new("UIStroke", KeyCard)
KeyStroke.Color = Color3.fromRGB(168, 85, 247)
KeyStroke.Thickness = 2

local KeyHeader = Instance.new("TextLabel")
KeyHeader.Size = UDim2.new(1, -24, 0, 38)
KeyHeader.Position = UDim2.new(0, 12, 0, 8)
KeyHeader.BackgroundTransparency = 1
KeyHeader.Text = "KAZYALCHEAT PULSE+  |  ВХОД ПО КЛЮЧУ"
KeyHeader.TextColor3 = Color3.fromRGB(228, 198, 255)
KeyHeader.Font = Enum.Font.GothamBold
KeyHeader.TextSize = 14
KeyHeader.Parent = KeyCard

local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -32, 0, 38)
KeyBox.Position = UDim2.new(0, 16, 0, 54)
KeyBox.BackgroundColor3 = Color3.fromRGB(28, 22, 44)
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.PlaceholderText = "Введите ключ (или zxcv-7718-1791)"
KeyBox.PlaceholderColor3 = Color3.fromRGB(145, 132, 172)
KeyBox.Text = ""
KeyBox.Font = Enum.Font.Code
KeyBox.TextSize = 13
KeyBox.ClearTextOnFocus = false
KeyBox.Parent = KeyCard
Instance.new("UICorner", KeyBox).CornerRadius = UDim.new(0, 8)

local KeyInfo = Instance.new("TextLabel")
KeyInfo.Size = UDim2.new(1, -32, 0, 24)
KeyInfo.Position = UDim2.new(0, 16, 0, 100)
KeyInfo.BackgroundTransparency = 1
KeyInfo.Text = "Ожидается ввод ключа активации"
KeyInfo.TextColor3 = Color3.fromRGB(185, 172, 214)
KeyInfo.Font = Enum.Font.Gotham
KeyInfo.TextSize = 11
KeyInfo.Parent = KeyCard

local KeySubmit = Instance.new("TextButton")
KeySubmit.Size = UDim2.new(1, -32, 0, 40)
KeySubmit.Position = UDim2.new(0, 16, 0, 136)
KeySubmit.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
KeySubmit.Text = "ВОЙТИ В МЕНЮ"
KeySubmit.TextColor3 = Color3.fromRGB(255, 255, 255)
KeySubmit.Font = Enum.Font.GothamBold
KeySubmit.TextSize = 13
KeySubmit.Parent = KeyCard
Instance.new("UICorner", KeySubmit).CornerRadius = UDim.new(0, 8)

KeySubmit.MouseButton1Click:Connect(function()
    local ok, statusText = ValidateKey(KeyBox.Text)
    if ok then
        KeyInfo.TextColor3 = Color3.fromRGB(74, 222, 128)
        KeyInfo.Text = "Успешно: " .. statusText
        task.wait(0.2)
        AccessGranted = true
        pcall(function() KeyGui:Destroy() end)
    else
        KeyInfo.TextColor3 = Color3.fromRGB(248, 113, 113)
        KeyInfo.Text = statusText
    end
end)

repeat task.wait(0.1) until AccessGranted
--// KazyalCheat | Pulse+ Complete Edition | Part 4/8
local MainGui = Instance.new("ScreenGui")
MainGui.Name = "KazyalPulse_MainGui"
MainGui.ResetOnSpawn = false
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MainGui.Parent = UiParent

local MainWindow = Instance.new("Frame")
MainWindow.Size = UDim2.new(0, 560, 0, 350)
MainWindow.Position = UDim2.new(0.5, -280, 0.5, -175)
MainWindow.BackgroundColor3 = Color3.fromRGB(15, 12, 24)
MainWindow.BorderSizePixel = 0
MainWindow.Active = true
MainWindow.Draggable = true
MainWindow.Parent = MainGui
Instance.new("UICorner", MainWindow).CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke", MainWindow)
MainStroke.Color = Color3.fromRGB(168, 85, 247)
MainStroke.Thickness = 1.8

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 18, 38)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainWindow
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local BrandLabel = Instance.new("TextLabel")
BrandLabel.Size = UDim2.new(0, 300, 1, 0)
BrandLabel.Position = UDim2.new(0, 14, 0, 0)
BrandLabel.BackgroundTransparency = 1
BrandLabel.Text = "KAZYALCHEAT  •  PULSE+"
BrandLabel.TextColor3 = Color3.fromRGB(228, 200, 255)
BrandLabel.Font = Enum.Font.GothamBold
BrandLabel.TextSize = 14
BrandLabel.TextXAlignment = Enum.TextXAlignment.Left
BrandLabel.Parent = TopBar

local HintLabel = Instance.new("TextLabel")
HintLabel.Size = UDim2.new(0, 200, 1, 0)
HintLabel.Position = UDim2.new(1, -214, 0, 0)
HintLabel.BackgroundTransparency = 1
HintLabel.Text = "RightShift — скрыть меню"
HintLabel.TextColor3 = Color3.fromRGB(160, 145, 190)
HintLabel.Font = Enum.Font.Gotham
HintLabel.TextSize = 11
HintLabel.TextXAlignment = Enum.TextXAlignment.Right
HintLabel.Parent = TopBar

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 134, 1, -50)
Sidebar.Position = UDim2.new(0, 10, 0, 44)
Sidebar.BackgroundColor3 = Color3.fromRGB(20, 16, 32)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainWindow
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local SidebarLayout = Instance.new("UIListLayout", Sidebar)
SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local SidebarPad = Instance.new("UIPadding", Sidebar)
SidebarPad.PaddingTop = UDim.new(0, 8)

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -160, 1, -50)
ContentArea.Position = UDim2.new(0, 150, 0, 44)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainWindow

local TabRegistry = {}
local function CreateTabPage(title)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -14, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(30, 24, 46)
    btn.Text = title
    btn.TextColor3 = Color3.fromRGB(215, 202, 238)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.Parent = Sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(168, 85, 247)
    page.BorderSizePixel = 0
    page.Visible = false
    page.Parent = ContentArea

    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 6)
    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 14)
    end)

    TabRegistry[title] = { Button = btn, Page = page }
    btn.MouseButton1Click:Connect(function()
        for tabName, entry in pairs(TabRegistry) do
            local active = (tabName == title)
            entry.Page.Visible = active
            entry.Button.BackgroundColor3 = active and Color3.fromRGB(147, 51, 234) or Color3.fromRGB(30, 24, 46)
            entry.Button.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(215, 202, 238)
        end
    end)

    return page
end

local CombatPage = CreateTabPage("Combat")
local VisualsPage = CreateTabPage("Visuals")
local MiscPage = CreateTabPage("Misc / Sound")
local PlayersPage = CreateTabPage("Players")

TabRegistry["Combat"].Page.Visible = true
TabRegistry["Combat"].Button.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
TabRegistry["Combat"].Button.TextColor3 = Color3.fromRGB(255, 255, 255)

local function AddFeatureToggle(page, label, defaultValue, callback)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -8, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(26, 21, 40)
    row.Text = ""
    row.BorderSizePixel = 0
    row.Parent = page
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local caption = Instance.new("TextLabel")
    caption.Size = UDim2.new(1, -60, 1, 0)
    caption.Position = UDim2.new(0, 12, 0, 0)
    caption.BackgroundTransparency = 1
    caption.Text = label
    caption.TextColor3 = Color3.fromRGB(240, 232, 255)
    caption.Font = Enum.Font.Gotham
    caption.TextSize = 13
    caption.TextXAlignment = Enum.TextXAlignment.Left
    caption.Parent = row

    local state = defaultValue
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 38, 0, 18)
    pill.Position = UDim2.new(1, -48, 0.5, -9)
    pill.BackgroundColor3 = state and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(62, 56, 84)
    pill.BorderSizePixel = 0
    pill.Parent = row
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    row.MouseButton1Click:Connect(function()
        state = not state
        pill.BackgroundColor3 = state and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(62, 56, 84)
        knob:TweenPosition(
            state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
            Enum.EasingDirection.Out,
            Enum.EasingStyle.Quad,
            0.12,
            true
        )
        callback(state)
    end)
end

local function AddActionButton(page, text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -8, 0, 34)
    button.BackgroundColor3 = Color3.fromRGB(126, 34, 206)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 13
    button.BorderSizePixel = 0
    button.Parent = page
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    button.MouseButton1Click:Connect(callback)
    return button
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Config.MenuOpen = not Config.MenuOpen
        MainWindow.Visible = Config.MenuOpen
    end
end)
--// KazyalCheat | Pulse+ Complete Edition | Part 5/8
local AdminHeader = Instance.new("TextLabel")
AdminHeader.Size = UDim2.new(1, -8, 0, 26)
AdminHeader.BackgroundTransparency = 1
AdminHeader.Text = "АДМИН-ПАНЕЛЬ КЛЮЧЕЙ  |  НАВСЕГДА / ВРЕМЯ / ДНИ"
AdminHeader.TextColor3 = Color3.fromRGB(205, 155, 255)
AdminHeader.Font = Enum.Font.GothamBold
AdminHeader.TextSize = 12
AdminHeader.TextXAlignment = Enum.TextXAlignment.Left
AdminHeader.Parent = PlayersPage

local TimeRow = Instance.new("Frame")
TimeRow.Size = UDim2.new(1, -8, 0, 36)
TimeRow.BackgroundTransparency = 1
TimeRow.Parent = PlayersPage

local AmountInput = Instance.new("TextBox")
AmountInput.Size = UDim2.new(0.42, 0, 1, 0)
AmountInput.BackgroundColor3 = Color3.fromRGB(26, 21, 40)
AmountInput.TextColor3 = Color3.fromRGB(255, 255, 255)
AmountInput.Text = "7"
AmountInput.PlaceholderText = "Число"
AmountInput.Font = Enum.Font.GothamBold
AmountInput.TextSize = 13
AmountInput.Parent = TimeRow
Instance.new("UICorner", AmountInput).CornerRadius = UDim.new(0, 8)

local Modes = { "forever", "hours", "days" }
local ModeLabels = {
    forever = "Срок: НАВСЕГДА",
    hours = "Срок: ЧАСЫ",
    days = "Срок: ДНИ"
}
local modeIndex = 1
local CurrentMode = Modes[modeIndex]

local ModeButton = Instance.new("TextButton")
ModeButton.Size = UDim2.new(1, 0, 1, 0)
ModeButton.Position = UDim2.new(0, 0, 0, 0)
ModeButton.BackgroundColor3 = Color3.fromRGB(45, 32, 70)
ModeButton.Text = ModeLabels[CurrentMode]
ModeButton.TextColor3 = Color3.fromRGB(245, 238, 255)
ModeButton.Font = Enum.Font.GothamSemibold
ModeButton.TextSize = 12
ModeButton.BorderSizePixel = 0
ModeButton.Parent = TimeRow
Instance.new("UICorner", ModeButton).CornerRadius = UDim.new(0, 8)

AmountInput.Visible = false

ModeButton.MouseButton1Click:Connect(function()
    modeIndex = (modeIndex % #Modes) + 1
    CurrentMode = Modes[modeIndex]
    ModeButton.Text = ModeLabels[CurrentMode]
    AmountInput.Visible = (CurrentMode ~= "forever")
    if CurrentMode ~= "forever" then
        ModeButton.Size = UDim2.new(0.55, 0, 1, 0)
        ModeButton.Position = UDim2.new(0.45, 0, 0, 0)
    else
        ModeButton.Size = UDim2.new(1, 0, 1, 0)
        ModeButton.Position = UDim2.new(0, 0, 0, 0)
    end
end)

local GeneratedBox = Instance.new("TextBox")
GeneratedBox.Size = UDim2.new(1, -8, 0, 34)
GeneratedBox.BackgroundColor3 = Color3.fromRGB(20, 16, 32)
GeneratedBox.TextColor3 = Color3.fromRGB(134, 239, 172)
GeneratedBox.Text = "Нажмите кнопку ниже для создания ключа"
GeneratedBox.Font = Enum.Font.Code
GeneratedBox.TextSize = 12
GeneratedBox.TextEditable = false
GeneratedBox.ClearTextOnFocus = false
GeneratedBox.Parent = PlayersPage
Instance.new("UICorner", GeneratedBox).CornerRadius = UDim.new(0, 8)

local KeyListFrame = Instance.new("Frame")
KeyListFrame.Size = UDim2.new(1, -8, 0, 84)
KeyListFrame.BackgroundColor3 = Color3.fromRGB(20, 16, 32)
KeyListFrame.BorderSizePixel = 0
KeyListFrame.Parent = PlayersPage
Instance.new("UICorner", KeyListFrame).CornerRadius = UDim.new(0, 8)

local KeyListLayout = Instance.new("UIListLayout", KeyListFrame)
KeyListLayout.Padding = UDim.new(0, 3)

local KeyListPad = Instance.new("UIPadding", KeyListFrame)
KeyListPad.PaddingTop = UDim.new(0, 6)
KeyListPad.PaddingLeft = UDim.new(0, 8)

local function RefreshKeyList()
    for _, child in ipairs(KeyListFrame:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    local count = 0
    for k, meta in pairs(KeyStorage) do
        count += 1
        local remaining = "НАВСЕГДА"
        if meta.expires and meta.expires > 0 then
            local leftSec = meta.expires - os.time()
            if leftSec <= 0 then
                remaining = "ИСТЁК"
            elseif leftSec >= 86400 then
                remaining = math.floor(leftSec / 86400) .. "д " .. math.floor((leftSec % 86400) / 3600) .. "ч"
            else
                remaining = math.floor(leftSec / 3600) .. "ч " .. math.floor((leftSec % 3600) / 60) .. "м"
            end
        end

        local item = Instance.new("TextLabel")
        item.Size = UDim2.new(1, -12, 0, 18)
        item.BackgroundTransparency = 1
        item.Text = k .. "  •  " .. remaining
        item.TextColor3 = (remaining == "ИСТЁК") and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(220, 206, 248)
        item.Font = Enum.Font.Code
        item.TextSize = 11
        item.TextXAlignment = Enum.TextXAlignment.Left
        item.Parent = KeyListFrame
    end

    KeyListFrame.Size = UDim2.new(1, -8, 0, math.max(76, count * 21 + 14))
end

AddActionButton(PlayersPage, "СОЗДАТЬ КЛЮЧ И СКОПИРОВАТЬ", function()
    local newKey = CreateCustomKey(AmountInput.Text, CurrentMode)
    GeneratedBox.Text = newKey
    if setclipboard then
        pcall(setclipboard, newKey)
    end
    RefreshKeyList()
end)

RefreshKeyList()
--// KazyalCheat | Pulse+ Complete Edition | Part 6/8
local FOVCircle = Instance.new("Frame")
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Parent = MainGui
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1, 0)

local FOVOutline = Instance.new("UIStroke", FOVCircle)
FOVOutline.Color = Color3.fromRGB(168, 85, 247)
FOVOutline.Thickness = 1.6
FOVOutline.Transparency = 0.2

local HitMarkerLabel = Instance.new("TextLabel")
HitMarkerLabel.AnchorPoint = Vector2.new(0.5, 0.5)
HitMarkerLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
HitMarkerLabel.Size = UDim2.new(0, 32, 0, 32)
HitMarkerLabel.BackgroundTransparency = 1
HitMarkerLabel.Text = "✕"
HitMarkerLabel.TextColor3 = Color3.fromRGB(232, 121, 249)
HitMarkerLabel.Font = Enum.Font.GothamBold
HitMarkerLabel.TextSize = 18
HitMarkerLabel.Visible = false
HitMarkerLabel.Parent = MainGui

local function ShowHitMarker()
    PlayHitAudio()
    if not Config.HitMarkers then return end
    HitMarkerLabel.Visible = true
    task.delay(0.14, function()
        pcall(function() HitMarkerLabel.Visible = false end)
    end)
end

local TargetHudBox = Instance.new("Frame")
TargetHudBox.Size = UDim2.new(0, 248, 0, 76)
TargetHudBox.Position = UDim2.new(0.5, -124, 0.72, 0)
TargetHudBox.BackgroundColor3 = Color3.fromRGB(15, 12, 24)
TargetHudBox.BorderSizePixel = 0
TargetHudBox.Visible = false
TargetHudBox.Parent = MainGui
Instance.new("UICorner", TargetHudBox).CornerRadius = UDim.new(0, 10)

local TargetHudStroke = Instance.new("UIStroke", TargetHudBox)
TargetHudStroke.Color = Color3.fromRGB(168, 85, 247)
TargetHudStroke.Thickness = 1.6

local TargetNameLbl = Instance.new("TextLabel")
TargetNameLbl.Size = UDim2.new(1, -18, 0, 22)
TargetNameLbl.Position = UDim2.new(0, 10, 0, 6)
TargetNameLbl.BackgroundTransparency = 1
TargetNameLbl.Text = "Target"
TargetNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetNameLbl.Font = Enum.Font.GothamBold
TargetNameLbl.TextSize = 13
TargetNameLbl.TextXAlignment = Enum.TextXAlignment.Left
TargetNameLbl.Parent = TargetHudBox

local TargetMetaLbl = Instance.new("TextLabel")
TargetMetaLbl.Size = UDim2.new(1, -18, 0, 18)
TargetMetaLbl.Position = UDim2.new(0, 10, 0, 28)
TargetMetaLbl.BackgroundTransparency = 1
TargetMetaLbl.Text = "HP: 100/100 | 8m | EVEN"
TargetMetaLbl.TextColor3 = Color3.fromRGB(196, 178, 232)
TargetMetaLbl.Font = Enum.Font.Gotham
TargetMetaLbl.TextSize = 11
TargetMetaLbl.TextXAlignment = Enum.TextXAlignment.Left
TargetMetaLbl.Parent = TargetHudBox

local TargetHpBg = Instance.new("Frame")
TargetHpBg.Size = UDim2.new(1, -20, 0, 9)
TargetHpBg.Position = UDim2.new(0, 10, 0, 54)
TargetHpBg.BackgroundColor3 = Color3.fromRGB(36, 30, 54)
TargetHpBg.BorderSizePixel = 0
TargetHpBg.Parent = TargetHudBox
Instance.new("UICorner", TargetHpBg).CornerRadius = UDim.new(1, 0)

local TargetHpFill = Instance.new("Frame")
TargetHpFill.Size = UDim2.new(1, 0, 1, 0)
TargetHpFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
TargetHpFill.BorderSizePixel = 0
TargetHpFill.Parent = TargetHpBg
Instance.new("UICorner", TargetHpFill).CornerRadius = UDim.new(1, 0)

local KillAlertFrame = Instance.new("Frame")
KillAlertFrame.Size = UDim2.new(0, 290, 0, 44)
KillAlertFrame.Position = UDim2.new(0.5, -145, 0.21, 0)
KillAlertFrame.BackgroundColor3 = Color3.fromRGB(18, 13, 30)
KillAlertFrame.BorderSizePixel = 0
KillAlertFrame.Visible = false
KillAlertFrame.Parent = MainGui
Instance.new("UICorner", KillAlertFrame).CornerRadius = UDim.new(0, 10)

local KillAlertStroke = Instance.new("UIStroke", KillAlertFrame)
KillAlertStroke.Color = Color3.fromRGB(216, 180, 254)
KillAlertStroke.Thickness = 2

local KillAlertText = Instance.new("TextLabel")
KillAlertText.Size = UDim2.new(1, 0, 1, 0)
KillAlertText.BackgroundTransparency = 1
KillAlertText.Text = "УБИТ: Игрок"
KillAlertText.TextColor3 = Color3.fromRGB(255, 255, 255)
KillAlertText.Font = Enum.Font.GothamBold
KillAlertText.TextSize = 15
KillAlertText.Parent = KillAlertFrame

local function TriggerKillAlert(victimName)
    PlayKillAudio()
    if not Config.KillBanner then return end
    KillAlertText.Text = "УБИТ: " .. tostring(victimName)
    KillAlertFrame.Visible = true
    task.delay(2, function()
        pcall(function() KillAlertFrame.Visible = false end)
    end)
end

local ArrayListLabel = Instance.new("TextLabel")
ArrayListLabel.Size = UDim2.new(0, 145, 0, 240)
ArrayListLabel.Position = UDim2.new(1, -157, 0, 14)
ArrayListLabel.BackgroundTransparency = 1
ArrayListLabel.TextColor3 = Color3.fromRGB(216, 180, 254)
ArrayListLabel.Font = Enum.Font.GothamBold
ArrayListLabel.TextSize = 12
ArrayListLabel.TextXAlignment = Enum.TextXAlignment.Right
ArrayListLabel.TextYAlignment = Enum.TextYAlignment.Top
ArrayListLabel.Parent = MainGui

local RadarFrame = Instance.new("Frame")
RadarFrame.Size = UDim2.new(0, 120, 0, 120)
RadarFrame.Position = UDim2.new(0, 16, 0, 16)
RadarFrame.BackgroundColor3 = Color3.fromRGB(15, 12, 24)
RadarFrame.BackgroundTransparency = 0.2
RadarFrame.BorderSizePixel = 0
RadarFrame.Parent = MainGui
Instance.new("UICorner", RadarFrame).CornerRadius = UDim.new(1, 0)

local RadarStroke = Instance.new("UIStroke", RadarFrame)
RadarStroke.Color = Color3.fromRGB(168, 85, 247)
RadarStroke.Thickness = 1.5

local RadarSelfDot = Instance.new("Frame")
RadarSelfDot.Size = UDim2.new(0, 6, 0, 6)
RadarSelfDot.Position = UDim2.new(0.5, -3, 0.5, -3)
RadarSelfDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
RadarSelfDot.BorderSizePixel = 0
RadarSelfDot.Parent = RadarFrame
Instance.new("UICorner", RadarSelfDot).CornerRadius = UDim.new(1, 0)

local RadarBlips = Instance.new("Frame")
RadarBlips.Size = UDim2.new(1, 0, 1, 0)
RadarBlips.BackgroundTransparency = 1
RadarBlips.Parent = RadarFrame

local DirectionArrow = Instance.new("TextLabel")
DirectionArrow.AnchorPoint = Vector2.new(0.5, 0.5)
DirectionArrow.Position = UDim2.new(0.5, 0, 0.5, -75)
DirectionArrow.Size = UDim2.new(0, 28, 0, 28)
DirectionArrow.BackgroundTransparency = 1
DirectionArrow.Text = "▲"
DirectionArrow.TextColor3 = Color3.fromRGB(216, 180, 254)
DirectionArrow.Font = Enum.Font.GothamBold
DirectionArrow.TextSize = 16
DirectionArrow.Visible = false
DirectionArrow.Parent = MainGui
--// KazyalCheat | Pulse+ Complete Edition | Part 7/8
local EspStore = {}

local function RemovePlayerEsp(plr)
    local entry = EspStore[plr]
    if entry then
        pcall(function()
            if entry.Highlight then entry.Highlight:Destroy() end
            if entry.Tag then entry.Tag:Destroy() end
        end)
        EspStore[plr] = nil
    end
end

local function SyncPlayerEsp(plr)
    if plr == LocalPlayer then return end
    local char = plr.Character
    local head = char and char:FindFirstChild("Head")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not head or not hum or not hrp then return end

    if not EspStore[plr] then
        EspStore[plr] = {}
    end

    if Config.ESPEnabled and Config.WhiteOutline then
        local hl = EspStore[plr].Highlight
        if not hl or hl.Parent ~= char then
            if hl then hl:Destroy() end
            hl = Instance.new("Highlight")
            hl.Name = "KazyalPulse_Outline"
            hl.FillTransparency = 1
            hl.OutlineTransparency = 0
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = char
            EspStore[plr].Highlight = hl
        end
    elseif EspStore[plr].Highlight then
        EspStore[plr].Highlight:Destroy()
        EspStore[plr].Highlight = nil
    end

    if Config.ESPEnabled and Config.HealthTags then
        local tag = EspStore[plr].Tag
        if not tag or tag.Parent ~= head then
            if tag then tag:Destroy() end
            tag = Instance.new("BillboardGui")
            tag.Name = "KazyalPulse_Tag"
            tag.Adornee = head
            tag.Size = UDim2.new(0, 150, 0, 38)
            tag.StudsOffset = Vector3.new(0, 2.7, 0)
            tag.AlwaysOnTop = true
            tag.Parent = head

            local hpLbl = Instance.new("TextLabel")
            hpLbl.Name = "HPText"
            hpLbl.Size = UDim2.new(1, 0, 0, 20)
            hpLbl.BackgroundTransparency = 1
            hpLbl.TextColor3 = Color3.fromRGB(255, 95, 115)
            hpLbl.TextStrokeTransparency = 0.2
            hpLbl.Font = Enum.Font.Code
            hpLbl.TextSize = 12
            hpLbl.Parent = tag

            local distLbl = Instance.new("TextLabel")
            distLbl.Name = "DistText"
            distLbl.Size = UDim2.new(1, 0, 0, 14)
            distLbl.Position = UDim2.new(0, 0, 0, 20)
            distLbl.BackgroundTransparency = 1
            distLbl.TextColor3 = Color3.fromRGB(120, 232, 255)
            distLbl.TextStrokeTransparency = 0.2
            distLbl.Font = Enum.Font.Code
            distLbl.TextSize = 11
            distLbl.Parent = tag

            EspStore[plr].Tag = tag
        end

        local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local dist = myHrp and math.floor((myHrp.Position - hrp.Position).Magnitude) or 0
        tag.HPText.Text = string.format("Здоровье: %d / %d", math.floor(hum.Health), math.floor(hum.MaxHealth))
        tag.DistText.Text = tostring(dist) .. "m"
    elseif EspStore[plr].Tag then
        EspStore[plr].Tag:Destroy()
        EspStore[plr].Tag = nil
    end
end

Players.PlayerRemoving:Connect(RemovePlayerEsp)

AddFeatureToggle(CombatPage, "Safe / Legit Mode (анти-бан)", Config.SafeMode, function(v) Config.SafeMode = v end)
AddFeatureToggle(CombatPage, "Legit Speed (до 21)", Config.SpeedEnabled, function(v) Config.SpeedEnabled = v end)
AddFeatureToggle(CombatPage, "KeepSprint (сохранение темпа)", Config.KeepSprint, function(v) Config.KeepSprint = v end)
AddFeatureToggle(CombatPage, "Legit Velocity (гашение откида)", Config.LegitVelocity, function(v) Config.LegitVelocity = v end)
AddFeatureToggle(CombatPage, "Anti-Void (страховка от падения)", Config.AntiVoid, function(v) Config.AntiVoid = v end)
AddFeatureToggle(CombatPage, "Soft Aim Assist (внутри FOV)", Config.AimAssist, function(v) Config.AimAssist = v end)
AddFeatureToggle(CombatPage, "TriggerBot (рандом CPS)", Config.TriggerBot, function(v) Config.TriggerBot = v end)
AddFeatureToggle(CombatPage, "Target Strafe (кружение вокруг цели)", Config.TargetStrafe, function(v) Config.TargetStrafe = v end)

AddFeatureToggle(VisualsPage, "ESP (Общий)", Config.ESPEnabled, function(v)
    Config.ESPEnabled = v
    if not v then
        for _, p in ipairs(Players:GetPlayers()) do RemovePlayerEsp(p) end
    end
end)
AddFeatureToggle(VisualsPage, "Белая обводка перса", Config.WhiteOutline, function(v) Config.WhiteOutline = v end)
AddFeatureToggle(VisualsPage, "Тег здоровья и дистанции", Config.HealthTags, function(v) Config.HealthTags = v end)
AddFeatureToggle(VisualsPage, "FOV-круг", Config.FOVEnabled, function(v) Config.FOVEnabled = v end)
AddFeatureToggle(VisualsPage, "Target HUD", Config.TargetHUD, function(v) Config.TargetHUD = v end)
AddFeatureToggle(VisualsPage, "Kill-баннер", Config.KillBanner, function(v) Config.KillBanner = v end)
AddFeatureToggle(VisualsPage, "ArrayList", Config.ArrayList, function(v) Config.ArrayList = v end)
AddFeatureToggle(VisualsPage, "Radar (радар)", Config.RadarEnabled, function(v) Config.RadarEnabled = v end)
AddFeatureToggle(VisualsPage, "Arrows (стрелки на врагов)", Config.ArrowsEnabled, function(v) Config.ArrowsEnabled = v end)
AddFeatureToggle(VisualsPage, "HitMarkers (крестик удара)", Config.HitMarkers, function(v) Config.HitMarkers = v end)

AddFeatureToggle(MiscPage, "Звук при убийстве (Kill Sound)", Config.KillSoundEnabled, function(v) Config.KillSoundEnabled = v end)
AddFeatureToggle(MiscPage, "Звук при попадании (Hit Sound)", Config.HitSoundEnabled, function(v) Config.HitSoundEnabled = v end)
AddActionButton(MiscPage, "TEST KILL SOUND + BANNER", function() TriggerKillAlert("TestTarget") end)
AddActionButton(MiscPage, "TEST HIT SOUND + MARKER", function() ShowHitMarker() end)
--// KazyalCheat | Pulse+ Complete Edition | Part 8/8
local KillTriggered = {}
local function AttachCombatWatcher(plr, char)
    if plr == LocalPlayer then return end
    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 3)
    if not hum then return end
    local prevHealth = hum.Health
    KillTriggered[plr] = false

    hum.HealthChanged:Connect(function(newHealth)
        if newHealth < prevHealth and newHealth > 0 then
            ShowHitMarker()
        end
        if newHealth <= 0 and not KillTriggered[plr] then
            KillTriggered[plr] = true
            local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local targetHrp = char:FindFirstChild("HumanoidRootPart")
            if myHrp and targetHrp and (myHrp.Position - targetHrp.Position).Magnitude <= 65 then
                TriggerKillAlert(plr.Name)
            end
        end
        prevHealth = newHealth
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do
    if plr.Character then AttachCombatWatcher(plr, plr.Character) end
    plr.CharacterAdded:Connect(function(c) AttachCombatWatcher(plr, c) end)
end
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function(c) AttachCombatWatcher(plr, c) end)
end)

local function GetClosestTargetInFov()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local bestPlayer, bestDist = nil, Config.FOVRadius
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local screenPos, onScreen = cam:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist2D < bestDist then
                        bestDist = dist2D
                        bestPlayer = plr
                    end
                end
            end
        end
    end

    return bestPlayer
end

local SafeAnchorPos = nil
local LastSwingClock = 0

RunService.RenderStepped:Connect(function()
    pcall(function()
        Camera = workspace.CurrentCamera or Camera
        FOVCircle.Visible = Config.FOVEnabled
        FOVCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)

        local myChar = LocalPlayer.Character
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")

        if myHrp and myHum and myHum.FloorMaterial ~= Enum.Material.Air and myHrp.Position.Y > Config.VoidHeight + 10 then
            SafeAnchorPos = myHrp.CFrame + Vector3.new(0, 2, 0)
        end
        if Config.AntiVoid and myHrp and SafeAnchorPos and myHrp.Position.Y < Config.VoidHeight then
            myHrp.AssemblyLinearVelocity = Vector3.zero
            myHrp.CFrame = SafeAnchorPos
        end

        if Config.LegitVelocity and myHrp then
            local vel = myHrp.AssemblyLinearVelocity
            if math.abs(vel.Y) > 45 then
                myHrp.AssemblyLinearVelocity = Vector3.new(
                    vel.X * (1 - Config.VelocityReduction),
                    vel.Y * (1 - Config.VelocityReduction),
                    vel.Z * (1 - Config.VelocityReduction)
                )
            end
        end

        if myHum and Config.SpeedEnabled then
            local targetSpeed = Config.SafeMode
                and math.clamp(Config.DesiredSpeed, 16, Config.MaxLegitSpeed)
                or Config.DesiredSpeed
            myHum.WalkSpeed = myHum.WalkSpeed + (targetSpeed - myHum.WalkSpeed) * 0.25
        end

        for _, blip in ipairs(RadarBlips:GetChildren()) do
            blip:Destroy()
        end
        RadarFrame.Visible = Config.RadarEnabled

        local closestPlr, closestWorldDist = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            SyncPlayerEsp(plr)
            if plr ~= LocalPlayer and plr.Character and myHrp then
                local pHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
                if pHrp and pHum and pHum.Health > 0 then
                    local delta = pHrp.Position - myHrp.Position
                    local dist3D = delta.Magnitude
                    if dist3D < closestWorldDist then
                        closestWorldDist = dist3D
                        closestPlr = plr
                    end
                    if Config.RadarEnabled and dist3D <= 80 then
                        local rx = math.clamp((delta.X / 80) * 48, -48, 48)
                        local rz = math.clamp((delta.Z / 80) * 48, -48, 48)
                        local dot = Instance.new("Frame")
                        dot.Size = UDim2.new(0, 5, 0, 5)
                        dot.Position = UDim2.new(0.5, rx - 2.5, 0.5, rz - 2.5)
                        dot.BackgroundColor3 = Color3.fromRGB(255, 85, 115)
                        dot.BorderSizePixel = 0
                        dot.Parent = RadarBlips
                        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
                    end
                end
            end
        end

        if Config.ArrowsEnabled and closestPlr and closestPlr.Character and myHrp and Camera then
            local tHrp = closestPlr.Character:FindFirstChild("HumanoidRootPart")
            if tHrp then
                local look = Camera.CFrame.LookVector
                local toEnemy = Vector3.new(tHrp.Position.X - myHrp.Position.X, 0, tHrp.Position.Z - myHrp.Position.Z)
                if toEnemy.Magnitude > 0.1 then
                    local flatLook = Vector3.new(look.X, 0, look.Z).Unit
                    local flatDir = toEnemy.Unit
                    local deg = math.deg(math.atan2(flatLook.X * flatDir.Z - flatLook.Z * flatDir.X, flatLook:Dot(flatDir)))
                    DirectionArrow.Rotation = -deg
                    DirectionArrow.Visible = true
                end
            end
        else
            DirectionArrow.Visible = false
        end

        local target = GetClosestTargetInFov()
        if target and target.Character then
            local tHum = target.Character:FindFirstChildOfClass("Humanoid")
            local tHrp = target.Character:FindFirstChild("HumanoidRootPart")
            if Config.TargetHUD and tHum and tHrp and myHrp then
                TargetHudBox.Visible = true
                TargetNameLbl.Text = target.Name
                local distMeters = math.floor((myHrp.Position - tHrp.Position).Magnitude)
                local myHp = myHum and myHum.Health or 100
                local verdict = (myHp > tHum.Health) and "WIN" or ((myHp < tHum.Health) and "LOSE" or "EVEN")
                TargetMetaLbl.Text = string.format("HP: %d/%d | %dm | %s", math.floor(tHum.Health), math.floor(tHum.MaxHealth), distMeters, verdict)
                TargetHpFill.Size = UDim2.new(math.clamp(tHum.Health / math.max(tHum.MaxHealth, 1), 0, 1), 0, 1, 0)
            else
                TargetHudBox.Visible = false
            end

            if tHrp and Camera then
                if Config.AimAssist then
                    local desiredCf = CFrame.new(Camera.CFrame.Position, tHrp.Position)
                    Camera.CFrame = Camera.CFrame:Lerp(desiredCf, Config.AimSmooth)
                end

                if Config.TargetStrafe and myHrp then
                    local angle = os.clock() * Config.StrafeSpeed
                    local orbitPoint = tHrp.Position + Vector3.new(math.cos(angle) * Config.StrafeRadius, 0, math.sin(angle) * Config.StrafeRadius)
                    local moveVec = (orbitPoint - myHrp.Position) * Vector3.new(1, 0, 1)
                    if moveVec.Magnitude > 0.5 then
                        local spd = Config.SafeMode and math.min(19, Config.MaxLegitSpeed) or 19
                        myHrp.AssemblyLinearVelocity = Vector3.new(moveVec.Unit.X * spd, myHrp.AssemblyLinearVelocity.Y, moveVec.Unit.Z * spd)
                    end
                end

                if Config.TriggerBot and myHrp and (myHrp.Position - tHrp.Position).Magnitude <= 10 then
                    local nowClock = os.clock()
                    local delayGap = Config.TriggerMinDelay + math.random() * (Config.TriggerMaxDelay - Config.TriggerMinDelay)
                    if nowClock - LastSwingClock >= delayGap then
                        LastSwingClock = nowClock
                        local equipped = myChar and myChar:FindFirstChildOfClass("Tool")
                        if equipped and equipped.Activate then
                            pcall(function() equipped:Activate() end)
                        end
                    end
                end
            end
        else
            TargetHudBox.Visible = false
        end

        ArrayListLabel.Visible = Config.ArrayList
        if Config.ArrayList then
            local activeModules = {}
            if Config.SafeMode then table.insert(activeModules, "SafeMode") end
            if Config.SpeedEnabled then table.insert(activeModules, "LegitSpeed") end
            if Config.KeepSprint then table.insert(activeModules, "KeepSprint") end
            if Config.LegitVelocity then table.insert(activeModules, "LegitVelocity") end
            if Config.AntiVoid then table.insert(activeModules, "AntiVoid") end
            if Config.AimAssist then table.insert(activeModules, "SoftAim") end
            if Config.TriggerBot then table.insert(activeModules, "TriggerBot") end
            if Config.TargetStrafe then table.insert(activeModules, "TargetStrafe") end
            if Config.ESPEnabled then table.insert(activeModules, "PulseESP") end
            if Config.TargetHUD then table.insert(activeModules, "TargetHUD") end
            if Config.RadarEnabled then table.insert(activeModules, "Radar") end
            if Config.KillSoundEnabled then table.insert(activeModules, "KillSound") end
            ArrayListLabel.Text = table.concat(activeModules, "\n")
        end
    end)
end)
