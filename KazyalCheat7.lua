--// KazyalCheat v3 | Pulse Edition | Part 1/8
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local ParentGui = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")

-- Очистка старых копий при повторном инжекте
if ParentGui:FindFirstChild("KazyalCheat_PulseUI") then
    ParentGui:FindFirstChild("KazyalCheat_PulseUI"):Destroy()
end
if ParentGui:FindFirstChild("KazyalCheat_KeyUI") then
    ParentGui:FindFirstChild("KazyalCheat_KeyUI"):Destroy()
end

-- Основной конфиг
local Config = {
    -- Безопасность
    SafeMode = true,
    MaxLegitSpeed = 21,
    DesiredSpeed = 19,
    SpeedEnabled = false,
    -- Визуалы (Pulse ESP)
    ESPEnabled = true,
    WhiteOutline = true,
    HealthTags = true,
    FOVEnabled = true,
    FOVRadius = 110,
    TargetHUD = true,
    KillBanner = true,
    ArrayList = true,
    -- Бой
    AimAssist = false,
    AimSmooth = 0.22,
    -- Звуки
    KillSoundEnabled = true,
    HitSoundEnabled = true,
    SoundVolume = 1.0,
    -- Мастер-ключ и админ
    MasterKey = "KAZY-0001-2026-OWNER",
    AdminUserIds = { [LocalPlayer.UserId] = true },
    MenuOpen = true,
}

-- Хранилище ключей (в памяти + попытка сохранить в файл, если экзекутор поддерживает)
local KeyDB = {
    [Config.MasterKey] = { expires = 0, label = "OWNER (Навсегда)" } -- 0 = бессрочный
}
local KEY_FILE = "KazyalCheat_Keys.json"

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
            local data = HttpService:JSONDecode(readfile(KEY_FILE))
            if type(data) == "table" then
                for k, v in pairs(data) do
                    KeyDB[k] = v
                end
            end
        end)
    end
    KeyDB[Config.MasterKey] = { expires = 0, label = "OWNER (Навсегда)" }
end
LoadKeys()

-- Постоянные объекты звуков (исправляет отсутствие звука при убийстве)
local function GetOrCreateSound(name, soundId)
    local existing = SoundService:FindFirstChild(name)
    if existing then existing:Destroy() end
    local s = Instance.new("Sound")
    s.Name = name
    s.SoundId = soundId
    s.Volume = Config.SoundVolume
    s.PlayOnRemove = false
    s.Parent = SoundService
    return s
end

-- Рабочие rbxassetid для крита и килла (можно заменить на свои)
local KillSoundObj = GetOrCreateSound("Kazyal_KillSound", "rbxassetid://9120386436")
local HitSoundObj = GetOrCreateSound("Kazyal_HitSound", "rbxassetid://160432334")

local function PlayKillSound()
    if not Config.KillSoundEnabled then return end
    pcall(function()
        KillSoundObj.Volume = Config.SoundVolume
        KillSoundObj.TimePosition = 0
        KillSoundObj:Play()
    end)
end

local function PlayHitSound()
    if not Config.HitSoundEnabled then return end
    pcall(function()
        HitSoundObj.Volume = Config.SoundVolume * 0.8
        HitSoundObj.TimePosition = 0
        HitSoundObj:Play()
    end)
end
--// KazyalCheat v3 | Pulse Edition | Part 2/8
local function RandomDigits(n)
    local s = ""
    for i = 1, n do
        s = s .. tostring(math.random(0, 9))
    end
    return s
end

local function RandomLetters(n)
    local chars = "ABCDEFGHJKLMNPQRSTUVWXYZ"
    local s = ""
    for i = 1, n do
        local idx = math.random(1, #chars)
        s = s .. string.sub(chars, idx, idx)
    end
    return s
end

-- Формат: xxxx-1234-5678-91011
local function GenerateKey(durationValue, unit)
    local key = string.format("%s-%s-%s-%s",
        RandomLetters(4),
        RandomDigits(4),
        RandomDigits(4),
        RandomDigits(5)
    )
    local now = os.time()
    local seconds = 0
    local label = "Навсегда"
    if durationValue and durationValue > 0 then
        if unit == "hours" then
            seconds = durationValue * 3600
            label = tostring(durationValue) .. " ч."
        else
            seconds = durationValue * 86400
            label = tostring(durationValue) .. " дн."
        end
    end
    KeyDB[key] = {
        expires = (seconds > 0) and (now + seconds) or 0,
        label = label,
        created = now
    }
    SaveKeys()
    return key
end

local function IsKeyValid(key)
    key = tostring(key or ""):gsub("%s+", ""):upper()
    if key == Config.MasterKey then return true, "OWNER" end
    local info = KeyDB[key]
    if not info then return false, "Ключ не найден" end
    if info.expires ~= 0 and os.time() > info.expires then
        return false, "Срок действия ключа истёк"
    end
    return true, info.label or "Active"
end

-- Окно ввода ключа перед загрузкой меню
local AuthPassed = false
local KeyGui = Instance.new("ScreenGui")
KeyGui.Name = "KazyalCheat_KeyUI"
KeyGui.ResetOnSpawn = false
KeyGui.Parent = ParentGui

local KeyFrame = Instance.new("Frame")
KeyFrame.Size = UDim2.new(0, 340, 0, 200)
KeyFrame.Position = UDim2.new(0.5, -170, 0.5, -100)
KeyFrame.BackgroundColor3 = Color3.fromRGB(14, 12, 22)
KeyFrame.BorderSizePixel = 0
KeyFrame.Parent = KeyGui

local kfCorner = Instance.new("UICorner", KeyFrame)
kfCorner.CornerRadius = UDim.new(0, 12)
local kfStroke = Instance.new("UIStroke", KeyFrame)
kfStroke.Color = Color3.fromRGB(168, 85, 247)
kfStroke.Thickness = 2

local KeyTitle = Instance.new("TextLabel", KeyFrame)
KeyTitle.Size = UDim2.new(1, 0, 0, 42)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text = "KAZYALCHEAT | ВХОД ПО КЛЮЧУ"
KeyTitle.TextColor3 = Color3.fromRGB(230, 210, 255)
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.TextSize = 15

local KeyInput = Instance.new("TextBox", KeyFrame)
KeyInput.Size = UDim2.new(1, -40, 0, 38)
KeyInput.Position = UDim2.new(0, 20, 0, 56)
KeyInput.BackgroundColor3 = Color3.fromRGB(24, 20, 36)
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.PlaceholderText = "XXXX-1234-5678-91011"
KeyInput.PlaceholderColor3 = Color3.fromRGB(130, 120, 155)
KeyInput.Text = ""
KeyInput.Font = Enum.Font.Code
KeyInput.TextSize = 14
KeyInput.ClearTextOnFocus = false
Instance.new("UICorner", KeyInput).CornerRadius = UDim.new(0, 8)
local kiStroke = Instance.new("UIStroke", KeyInput)
kiStroke.Color = Color3.fromRGB(110, 60, 190)

local KeyStatus = Instance.new("TextLabel", KeyFrame)
KeyStatus.Size = UDim2.new(1, -40, 0, 22)
KeyStatus.Position = UDim2.new(0, 20, 0, 102)
KeyStatus.BackgroundTransparency = 1
KeyStatus.Text = "Введите ключ формата XXXX-1234-5678-91011"
KeyStatus.TextColor3 = Color3.fromRGB(170, 160, 195)
KeyStatus.Font = Enum.Font.Gotham
KeyStatus.TextSize = 11

local KeyBtn = Instance.new("TextButton", KeyFrame)
KeyBtn.Size = UDim2.new(1, -40, 0, 38)
KeyBtn.Position = UDim2.new(0, 20, 0, 134)
KeyBtn.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
KeyBtn.Text = "ВОЙТИ В СОФТ"
KeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBtn.Font = Enum.Font.GothamBold
KeyBtn.TextSize = 14
Instance.new("UICorner", KeyBtn).CornerRadius = UDim.new(0, 8)

KeyBtn.MouseButton1Click:Connect(function()
    local ok, msg = IsKeyValid(KeyInput.Text)
    if ok then
        KeyStatus.TextColor3 = Color3.fromRGB(74, 222, 128)
        KeyStatus.Text = "Успешно! Доступ: " .. msg
        task.wait(0.35)
        AuthPassed = true
        KeyGui:Destroy()
    else
        KeyStatus.TextColor3 = Color3.fromRGB(248, 113, 113)
        KeyStatus.Text = "Ошибка: " .. msg
    end
end)

repeat task.wait(0.1) until AuthPassed
--// KazyalCheat v3 | Pulse Edition | Part 3/8
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KazyalCheat_PulseUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 560, 0, 360)
MainFrame.Position = UDim2.new(0.5, -280, 0.5, -180)
MainFrame.BackgroundColor3 = Color3.fromRGB(13, 11, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", MainFrame)
mainStroke.Color = Color3.fromRGB(168, 85, 247)
mainStroke.Thickness = 1.8

-- Верхняя панель
local TopBar = Instance.new("Frame", MainFrame)
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(19, 15, 30)
TopBar.BorderSizePixel = 0
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(0, 260, 1, 0)
Title.Position = UDim2.new(0, 16, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "KAZYALCHEAT  •  PULSE v3"
Title.TextColor3 = Color3.fromRGB(220, 190, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left

local HintLbl = Instance.new("TextLabel", TopBar)
HintLbl.Size = UDim2.new(0, 200, 1, 0)
HintLbl.Position = UDim2.new(1, -214, 0, 0)
HintLbl.BackgroundTransparency = 1
HintLbl.Text = "RightShift — скрыть/показать"
HintLbl.TextColor3 = Color3.fromRGB(145, 130, 175)
HintLbl.Font = Enum.Font.Gotham
HintLbl.TextSize = 11
HintLbl.TextXAlignment = Enum.TextXAlignment.Right

-- Боковая панель вкладок
local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 135, 1, -54)
Sidebar.Position = UDim2.new(0, 10, 0, 48)
Sidebar.BackgroundColor3 = Color3.fromRGB(18, 15, 28)
Sidebar.BorderSizePixel = 0
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local SideList = Instance.new("UIListLayout", Sidebar)
SideList.Padding = UDim.new(0, 6)
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
local SidePad = Instance.new("UIPadding", Sidebar)
SidePad.PaddingTop = UDim.new(0, 8)

-- Контейнер страниц
local PagesFolder = Instance.new("Frame", MainFrame)
PagesFolder.Size = UDim2.new(1, -165, 1, -54)
PagesFolder.Position = UDim2.new(0, 155, 0, 48)
PagesFolder.BackgroundTransparency = 1

local Tabs = {}
local function CreateTab(name)
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(1, -14, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(26, 22, 40)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(200, 190, 220)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local page = Instance.new("ScrollingFrame", PagesFolder)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(168, 85, 247)
    page.Visible = false
    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 7)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)

    Tabs[name] = { Button = btn, Page = page }

    btn.MouseButton1Click:Connect(function()
        for tName, tObj in pairs(Tabs) do
            tObj.Page.Visible = (tName == name)
            tObj.Button.BackgroundColor3 = (tName == name)
                and Color3.fromRGB(147, 51, 234)
                or Color3.fromRGB(26, 22, 40)
            tObj.Button.TextColor3 = (tName == name)
                and Color3.fromRGB(255, 255, 255)
                or Color3.fromRGB(200, 190, 220)
        end
    end)
    return page
end

local TabCombat = CreateTab("Combat")
local TabVisuals = CreateTab("Visuals")
local TabMisc = CreateTab("Misc / Sound")
local TabPlayers = CreateTab("Players") -- Здесь будет Админ-панель ключей

-- Открываем первую вкладку
Tabs["Combat"].Page.Visible = true
Tabs["Combat"].Button.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
Tabs["Combat"].Button.TextColor3 = Color3.fromRGB(255, 255, 255)

-- Хелперы для кнопок и тогглов
local function AddToggle(page, text, default, callback)
    local row = Instance.new("TextButton", page)
    row.Size = UDim2.new(1, -8, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(22, 18, 34)
    row.Text = ""
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(235, 225, 255)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local state = default
    local pill = Instance.new("Frame", row)
    pill.Size = UDim2.new(0, 38, 0, 18)
    pill.Position = UDim2.new(1, -48, 0.5, -9)
    pill.BackgroundColor3 = state and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(55, 50, 75)
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local dot = Instance.new("Frame", pill)
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    row.MouseButton1Click:Connect(function()
        state = not state
        pill.BackgroundColor3 = state and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(55, 50, 75)
        dot:TweenPosition(
            state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
            Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.12, true
        )
        callback(state)
    end)
end

local function AddButton(page, text, callback)
    local btn = Instance.new("TextButton", page)
    btn.Size = UDim2.new(1, -8, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(126, 34, 206)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Config.MenuOpen = not Config.MenuOpen
        MainFrame.Visible = Config.MenuOpen
    end
end)
--// KazyalCheat v3 | Pulse Edition | Part 4/8
local AdminHeader = Instance.new("TextLabel", TabPlayers)
AdminHeader.Size = UDim2.new(1, -8, 0, 28)
AdminHeader.BackgroundTransparency = 1
AdminHeader.Text = "АДМИН-ПАНЕЛЬ КЛЮЧЕЙ (XXXX-1234-5678-91011)"
AdminHeader.TextColor3 = Color3.fromRGB(192, 132, 252)
AdminHeader.Font = Enum.Font.GothamBold
AdminHeader.TextSize = 12
AdminHeader.TextXAlignment = Enum.TextXAlignment.Left

local TimeInputRow = Instance.new("Frame", TabPlayers)
TimeInputRow.Size = UDim2.new(1, -8, 0, 36)
TimeInputRow.BackgroundTransparency = 1

local TimeBox = Instance.new("TextBox", TimeInputRow)
TimeBox.Size = UDim2.new(0.45, 0, 1, 0)
TimeBox.BackgroundColor3 = Color3.fromRGB(24, 20, 36)
TimeBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TimeBox.PlaceholderText = "Число (напр. 12 или 7)"
TimeBox.Text = "24"
TimeBox.Font = Enum.Font.Gotham
TimeBox.TextSize = 13
Instance.new("UICorner", TimeBox).CornerRadius = UDim.new(0, 8)

local SelectedUnit = "hours"
local UnitBtn = Instance.new("TextButton", TimeInputRow)
UnitBtn.Size = UDim2.new(0.52, 0, 1, 0)
UnitBtn.Position = UDim2.new(0.48, 0, 0, 0)
UnitBtn.BackgroundColor3 = Color3.fromRGB(38, 28, 58)
UnitBtn.Text = "Единица: ЧАСЫ"
UnitBtn.TextColor3 = Color3.fromRGB(235, 225, 255)
UnitBtn.Font = Enum.Font.GothamSemibold
UnitBtn.TextSize = 13
Instance.new("UICorner", UnitBtn).CornerRadius = UDim.new(0, 8)

UnitBtn.MouseButton1Click:Connect(function()
    if SelectedUnit == "hours" then
        SelectedUnit = "days"
        UnitBtn.Text = "Единица: ДНИ"
    else
        SelectedUnit = "hours"
        UnitBtn.Text = "Единица: ЧАСЫ"
    end
end)

local GeneratedKeyBox = Instance.new("TextBox", TabPlayers)
GeneratedKeyBox.Size = UDim2.new(1, -8, 0, 34)
GeneratedKeyBox.BackgroundColor3 = Color3.fromRGB(18, 15, 28)
GeneratedKeyBox.TextColor3 = Color3.fromRGB(134, 239, 172)
GeneratedKeyBox.Text = "Нажми «Создать ключ» ниже"
GeneratedKeyBox.Font = Enum.Font.Code
GeneratedKeyBox.TextSize = 13
GeneratedKeyBox.TextEditable = false
GeneratedKeyBox.ClearTextOnFocus = false
Instance.new("UICorner", GeneratedKeyBox).CornerRadius = UDim.new(0, 8)

local KeysListFrame = Instance.new("Frame", TabPlayers)
KeysListFrame.Size = UDim2.new(1, -8, 0, 120)
KeysListFrame.BackgroundColor3 = Color3.fromRGB(18, 15, 28)
Instance.new("UICorner", KeysListFrame).CornerRadius = UDim.new(0, 8)

local KeysListLayout = Instance.new("UIListLayout", KeysListFrame)
KeysListLayout.Padding = UDim.new(0, 3)
local klPad = Instance.new("UIPadding", KeysListFrame)
klPad.PaddingTop = UDim.new(0, 5)
klPad.PaddingLeft = UDim.new(0, 8)

local function RefreshKeysUI()
    for _, ch in ipairs(KeysListFrame:GetChildren()) do
        if ch:IsA("TextLabel") then ch:Destroy() end
    end
    local count = 0
    for key, info in pairs(KeyDB) do
        count = count + 1
        local remain = "Навсегда"
        if info.expires and info.expires > 0 then
            local diff = info.expires - os.time()
            if diff <= 0 then
                remain = "ИСТЁК"
            elseif diff >= 86400 then
                remain = math.floor(diff / 86400) .. "д " .. math.floor((diff % 86400) / 3600) .. "ч"
            else
                remain = math.floor(diff / 3600) .. "ч " .. math.floor((diff % 3600) / 60) .. "м"
            end
        end
        local item = Instance.new("TextLabel", KeysListFrame)
        item.Size = UDim2.new(1, -10, 0, 18)
        item.BackgroundTransparency = 1
        item.Text = key .. "  |  " .. remain
        item.TextColor3 = (remain == "ИСТЁК") and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(215, 200, 240)
        item.Font = Enum.Font.Code
        item.TextSize = 11
        item.TextXAlignment = Enum.TextXAlignment.Left
    end
    KeysListFrame.Size = UDim2.new(1, -8, 0, math.max(90, count * 21 + 14))
end

AddButton(TabPlayers, "СОЗДАТЬ КЛЮЧ И СКОПИРОВАТЬ", function()
    local val = tonumber(TimeBox.Text) or 1
    if val < 1 then val = 1 end
    local newKey = GenerateKey(val, SelectedUnit)
    GeneratedKeyBox.Text = newKey
    if setclipboard then
        pcall(setclipboard, newKey)
    end
    RefreshKeysUI()
end)

RefreshKeysUI()
--// KazyalCheat v3 | Pulse Edition | Part 5/8
-- 1. FOV-круг в центре экрана
local FOVFrame = Instance.new("Frame", ScreenGui)
FOVFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVFrame.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
FOVFrame.BackgroundTransparency = 1
Instance.new("UICorner", FOVFrame).CornerRadius = UDim.new(1, 0)
local FOVStroke = Instance.new("UIStroke", FOVFrame)
FOVStroke.Color = Color3.fromRGB(168, 85, 247)
FOVStroke.Thickness = 1.5
FOVStroke.Transparency = 0.25

-- 2. Target HUD
local TargetFrame = Instance.new("Frame", ScreenGui)
TargetFrame.Size = UDim2.new(0, 230, 0, 68)
TargetFrame.Position = UDim2.new(0.5, -115, 0.72, 0)
TargetFrame.BackgroundColor3 = Color3.fromRGB(14, 12, 22)
TargetFrame.Visible = false
Instance.new("UICorner", TargetFrame).CornerRadius = UDim.new(0, 10)
local tfStroke = Instance.new("UIStroke", TargetFrame)
tfStroke.Color = Color3.fromRGB(168, 85, 247)
tfStroke.Thickness = 1.5

local TargetName = Instance.new("TextLabel", TargetFrame)
TargetName.Size = UDim2.new(1, -18, 0, 22)
TargetName.Position = UDim2.new(0, 10, 0, 6)
TargetName.BackgroundTransparency = 1
TargetName.Text = "Target"
TargetName.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetName.Font = Enum.Font.GothamBold
TargetName.TextSize = 13
TargetName.TextXAlignment = Enum.TextXAlignment.Left

local TargetInfo = Instance.new("TextLabel", TargetFrame)
TargetInfo.Size = UDim2.new(1, -18, 0, 16)
TargetInfo.Position = UDim2.new(0, 10, 0, 26)
TargetInfo.BackgroundTransparency = 1
TargetInfo.Text = "HP: 100 | 10m | EVEN"
TargetInfo.TextColor3 = Color3.fromRGB(190, 175, 220)
TargetInfo.Font = Enum.Font.Gotham
TargetInfo.TextSize = 11
TargetInfo.TextXAlignment = Enum.TextXAlignment.Left

local HPBarBg = Instance.new("Frame", TargetFrame)
HPBarBg.Size = UDim2.new(1, -20, 0, 8)
HPBarBg.Position = UDim2.new(0, 10, 0, 48)
HPBarBg.BackgroundColor3 = Color3.fromRGB(35, 30, 50)
Instance.new("UICorner", HPBarBg).CornerRadius = UDim.new(1, 0)

local HPBarFill = Instance.new("Frame", HPBarBg)
HPBarFill.Size = UDim2.new(1, 0, 1, 0)
HPBarFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
Instance.new("UICorner", HPBarFill).CornerRadius = UDim.new(1, 0)

-- 3. Kill-баннер по центру экрана
local KillBannerFrame = Instance.new("Frame", ScreenGui)
KillBannerFrame.Size = UDim2.new(0, 280, 0, 44)
KillBannerFrame.Position = UDim2.new(0.5, -140, 0.22, 0)
KillBannerFrame.BackgroundColor3 = Color3.fromRGB(16, 12, 26)
KillBannerFrame.Visible = false
Instance.new("UICorner", KillBannerFrame).CornerRadius = UDim.new(0, 10)
local kbStroke = Instance.new("UIStroke", KillBannerFrame)
kbStroke.Color = Color3.fromRGB(216, 180, 254)
kbStroke.Thickness = 2

local KillBannerText = Instance.new("TextLabel", KillBannerFrame)
KillBannerText.Size = UDim2.new(1, 0, 1, 0)
KillBannerText.BackgroundTransparency = 1
KillBannerText.Text = "УБИТ: Игрок"
KillBannerText.TextColor3 = Color3.fromRGB(255, 255, 255)
KillBannerText.Font = Enum.Font.GothamBold
KillBannerText.TextSize = 15

local function ShowKillBanner(victimName)
    PlayKillSound()
    if not Config.KillBanner then return end
    KillBannerText.Text = "УБИТ: " .. victimName
    KillBannerFrame.Visible = true
    task.delay(2, function()
        KillBannerFrame.Visible = false
    end)
end

-- 4. ArrayList (список активных модулей)
local ArrayLabel = Instance.new("TextLabel", ScreenGui)
ArrayLabel.Size = UDim2.new(0, 160, 0, 160)
ArrayLabel.Position = UDim2.new(1, -172, 0, 16)
ArrayLabel.BackgroundTransparency = 1
ArrayLabel.TextColor3 = Color3.fromRGB(216, 180, 254)
ArrayLabel.Font = Enum.Font.GothamBold
ArrayLabel.TextSize = 13
ArrayLabel.TextXAlignment = Enum.TextXAlignment.Right
ArrayLabel.TextYAlignment = Enum.TextYAlignment.Top
--// KazyalCheat v3 | Pulse Edition | Part 6/8
local ESPObjects = {}

local function RemoveESP(player)
    if ESPObjects[player] then
        pcall(function()
            if ESPObjects[player].Highlight then ESPObjects[player].Highlight:Destroy() end
            if ESPObjects[player].Billboard then ESPObjects[player].Billboard:Destroy() end
        end)
        ESPObjects[player] = nil
    end
end

local function ApplyESP(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not head or not hum or not hrp then return end

    if not ESPObjects[player] then ESPObjects[player] = {} end

    -- Белая обводка персонажа
    if Config.ESPEnabled and Config.WhiteOutline then
        local hl = ESPObjects[player].Highlight
        if not hl or hl.Parent ~= char then
            if hl then hl:Destroy() end
            hl = Instance.new("Highlight")
            hl.Name = "Kazyal_WhiteOutline"
            hl.FillTransparency = 1
            hl.OutlineTransparency = 0
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = char
            ESPObjects[player].Highlight = hl
        end
    elseif ESPObjects[player].Highlight then
        ESPObjects[player].Highlight:Destroy()
        ESPObjects[player].Highlight = nil
    end

    -- Тег здоровья и дистанции
    if Config.ESPEnabled and Config.HealthTags then
        local bb = ESPObjects[player].Billboard
        if not bb or bb.Parent ~= head then
            if bb then bb:Destroy() end
            bb = Instance.new("BillboardGui")
            bb.Name = "Kazyal_HealthTag"
            bb.Adornee = head
            bb.Size = UDim2.new(0, 140, 0, 38)
            bb.StudsOffset = Vector3.new(0, 2.7, 0)
            bb.AlwaysOnTop = true
            bb.Parent = head

            local txt = Instance.new("TextLabel", bb)
            txt.Name = "Info"
            txt.Size = UDim2.new(1, 0, 0, 20)
            txt.BackgroundTransparency = 1
            txt.TextColor3 = Color3.fromRGB(255, 95, 115)
            txt.TextStrokeTransparency = 0.2
            txt.Font = Enum.Font.Code
            txt.TextSize = 12

            local distTxt = Instance.new("TextLabel", bb)
            distTxt.Name = "Dist"
            distTxt.Size = UDim2.new(1, 0, 0, 14)
            distTxt.Position = UDim2.new(0, 0, 0, 20)
            distTxt.BackgroundTransparency = 1
            distTxt.TextColor3 = Color3.fromRGB(115, 230, 255)
            distTxt.TextStrokeTransparency = 0.2
            distTxt.Font = Enum.Font.Code
            distTxt.TextSize = 11

            ESPObjects[player].Billboard = bb
        end

        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local dist = myHRP and math.floor((myHRP.Position - hrp.Position).Magnitude) or 0
        bb.Info.Text = string.format("Здоровье: %d / %d", math.floor(hum.Health), math.floor(hum.MaxHealth))
        bb.Dist.Text = tostring(dist) .. "m"
    elseif ESPObjects[player].Billboard then
        ESPObjects[player].Billboard:Destroy()
        ESPObjects[player].Billboard = nil
    end
end

Players.PlayerRemoving:Connect(RemoveESP)
--// KazyalCheat v3 | Pulse Edition | Part 7/8
-- Combat
AddToggle(TabCombat, "Safe / Legit Mode (анти-бан скорости)", Config.SafeMode, function(v)
    Config.SafeMode = v
end)
AddToggle(TabCombat, "Legit Speed (до 21)", Config.SpeedEnabled, function(v)
    Config.SpeedEnabled = v
end)
AddToggle(TabCombat, "Soft Aim Assist (внутри FOV)", Config.AimAssist, function(v)
    Config.AimAssist = v
end)

-- Visuals
AddToggle(TabVisuals, "ESP (Общий)", Config.ESPEnabled, function(v)
    Config.ESPEnabled = v
    if not v then
        for _, p in ipairs(Players:GetPlayers()) do RemoveESP(p) end
    end
end)
AddToggle(TabVisuals, "Белая обводка перса", Config.WhiteOutline, function(v)
    Config.WhiteOutline = v
end)
AddToggle(TabVisuals, "Тег здоровья и дистанции", Config.HealthTags, function(v)
    Config.HealthTags = v
end)
AddToggle(TabVisuals, "FOV-круг", Config.FOVEnabled, function(v)
    Config.FOVEnabled = v
end)
AddToggle(TabVisuals, "Target HUD", Config.TargetHUD, function(v)
    Config.TargetHUD = v
end)
AddToggle(TabVisuals, "Kill-баннер", Config.KillBanner, function(v)
    Config.KillBanner = v
end)
AddToggle(TabVisuals, "ArrayList (список модулей)", Config.ArrayList, function(v)
    Config.ArrayList = v
end)

-- Misc / Sound
AddToggle(TabMisc, "Звук при убийстве (Kill Sound)", Config.KillSoundEnabled, function(v)
    Config.KillSoundEnabled = v
end)
AddToggle(TabMisc, "Звук при попадании (Hit Sound)", Config.HitSoundEnabled, function(v)
    Config.HitSoundEnabled = v
end)
AddButton(TabMisc, "TEST KILL SOUND + BANNER", function()
    ShowKillBanner("TestPlayer")
end)
AddButton(TabMisc, "TEST HIT SOUND", function()
    PlayHitSound()
end)
--// KazyalCheat v3 | Pulse Edition | Part 8/8
local TrackedDeaths = {}

local function WatchCharacter(player, char)
    if player == LocalPlayer then return end
    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 3)
    if not hum then return end
    local lastHP = hum.Health
    TrackedDeaths[player] = false

    hum.HealthChanged:Connect(function(newHP)
        if newHP < lastHP and newHP > 0 then
            PlayHitSound()
        end
        if newHP <= 0 and not TrackedDeaths[player] then
            TrackedDeaths[player] = true
            local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local pHRP = char:FindFirstChild("HumanoidRootPart")
            -- Проигрываем звук и баннер, если враг умер рядом с тобой
            if myHRP and pHRP and (myHRP.Position - pHRP.Position).Magnitude <= 60 then
                ShowKillBanner(player.Name)
            end
        end
        lastHP = newHP
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then WatchCharacter(p, p.Character) end
    p.CharacterAdded:Connect(function(c) WatchCharacter(p, c) end)
end
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(c) WatchCharacter(p, c) end)
end)

local function GetClosestTargetInFOV()
    local best, bestDist = nil, Config.FOVRadius
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local mag = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if mag < bestDist then
                        bestDist = mag
                        best = p
                    end
                end
            end
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    -- Обновление FOV
    FOVFrame.Visible = Config.FOVEnabled
    FOVFrame.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)

    -- Обновление ArrayList
    ArrayLabel.Visible = Config.ArrayList
    if Config.ArrayList then
        local active = {}
        if Config.SafeMode then table.insert(active, "SafeMode") end
        if Config.SpeedEnabled then table.insert(active, "LegitSpeed") end
        if Config.AimAssist then table.insert(active, "SoftAim") end
        if Config.ESPEnabled then table.insert(active, "PulseESP") end
        if Config.TargetHUD then table.insert(active, "TargetHUD") end
        if Config.KillSoundEnabled then table.insert(active, "KillSound") end
        ArrayLabel.Text = table.concat(active, "\n")
    end

    -- Safe Legit Speed (защита от бана по дистанции в Voxels)
    local myChar = LocalPlayer.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if myHum and Config.SpeedEnabled then
        local targetSpd = Config.SafeMode
            and math.clamp(Config.DesiredSpeed, 16, Config.MaxLegitSpeed)
            or Config.DesiredSpeed
        myHum.WalkSpeed = myHum.WalkSpeed + (targetSpd - myHum.WalkSpeed) * 0.25
    end

    -- Обновление ESP
    for _, p in ipairs(Players:GetPlayers()) do
        ApplyESP(p)
    end

    -- Target HUD и Soft Aim
    local target = GetClosestTargetInFOV()
    if target and target.Character then
        local tHum = target.Character:FindFirstChildOfClass("Humanoid")
        local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
        local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if Config.TargetHUD and tHum and tHRP and myHRP then
            TargetFrame.Visible = true
            TargetName.Text = target.Name
            local dist = math.floor((myHRP.Position - tHRP.Position).Magnitude)
            local myHP = myHum and myHum.Health or 100
            local status = (myHP > tHum.Health) and "WIN" or ((myHP < tHum.Health) and "LOSE" or "EVEN")
            TargetInfo.Text = string.format("HP: %d/%d | %dm | %s", math.floor(tHum.Health), math.floor(tHum.MaxHealth), dist, status)
            HPBarFill.Size = UDim2.new(math.clamp(tHum.Health / math.max(tHum.MaxHealth, 1), 0, 1), 0, 1, 0)
        else
            TargetFrame.Visible = false
        end

        if Config.AimAssist and tHRP then
            local lookCF = CFrame.new(Camera.CFrame.Position, tHRP.Position)
            Camera.CFrame = Camera.CFrame:Lerp(lookCF, Config.AimSmooth)
        end
    else
        TargetFrame.Visible = false
    end
end)
