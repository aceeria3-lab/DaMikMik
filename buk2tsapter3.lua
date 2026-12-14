-- V1

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() or Players.LocalPlayer

local Players = game:GetService("Players")
local Player = Players.LocalPlayer

local ICONS_URL = "https://raw.githubusercontent.com/Footagesus/Icons/main/gravity/dist/Icons.lua"
local ICON_TABLE = {}

local function loadIconTable()
    if next(ICON_TABLE) then return end
    local ok, source = pcall(game.HttpGet, game, ICONS_URL)
    if not ok or not source then return end
    local loader = loadstring or load
    local chunk = loader(source)
    if chunk then
        local success, tbl = pcall(chunk)
        if success and type(tbl) == "table" then
            ICON_TABLE = tbl
        end
    end
end

local function getIcon(name)
    loadIconTable()
    local id = ICON_TABLE[name]
    if not id then return "rbxassetid://10723345479" end
    return id
end


local screenGui = Instance.new("ScreenGui")
screenGui.Name = "UniversalMenuGui_Delta"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if gethui then
    screenGui.Parent = gethui()
elseif syn and syn.protect_gui then
    syn.protect_gui(screenGui)
    screenGui.Parent = CoreGui
else
    screenGui.Parent = CoreGui
end


local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 480, 0, 350)
mainFrame.Position = UDim2.new(0.5, -240, 0.5, -175)
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- [BINAGO] Puti para lumabas nang tama ang gradient
mainFrame.BackgroundTransparency = 0
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true
mainFrame.Visible = false
mainFrame.Parent = screenGui



local mainGradient = Instance.new("UIGradient")

mainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 15, 15)), -- Mas madilim
    ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 5, 5))
})

mainGradient.Rotation = 90
mainGradient.Parent = mainFrame

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 16)
mainCorner.Parent = mainFrame


local toggleButton = Instance.new("ImageButton")
toggleButton.Name = "MenuToggleButton"
toggleButton.Size = UDim2.new(0, 68, 0, 68)
toggleButton.Position = UDim2.new(0, 20, 0.5, -34)
toggleButton.BackgroundTransparency = 1
toggleButton.Image = "rbxassetid://139934599708171"
toggleButton.ImageColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Active = true
toggleButton.Parent = screenGui


local function makeDraggable(frame)
    local dragging, dragInput, dragStart, startPos
    local function update(input)
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then update(input) end
    end)
end


local controlsFrame = Instance.new("Frame")
controlsFrame.Name = "Controls"
controlsFrame.Size = UDim2.new(0, 72, 0, 20)
controlsFrame.Position = UDim2.new(1, -87, 0, 12)
controlsFrame.BackgroundTransparency = 1
controlsFrame.Parent = mainFrame

local colors = {Color3.fromRGB(255, 95, 87), Color3.fromRGB(254, 188, 46), Color3.fromRGB(40, 200, 64)}
for i, color in ipairs(colors) do
    local dot = Instance.new("TextButton")
    dot.Name = "ControlDot" .. i
    dot.Size = UDim2.new(0, 16, 0, 16)
    dot.Position = UDim2.new(0, (i - 1) * 24, 0, 2)
    dot.BackgroundColor3 = color
    dot.BorderSizePixel = 0
    dot.Text = ""
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot
    dot.Parent = controlsFrame
end

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.Position = UDim2.new(0, 0, 0, 5)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "IOHUB"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.Parent = mainFrame

local logo = Instance.new("ImageLabel")
logo.Name = "Logo"
logo.Size = UDim2.new(0, 24, 0, 24)
logo.Position = UDim2.new(0, 15, 0, 12)
logo.BackgroundTransparency = 1
logo.Image = "rbxassetid://10840244199"
logo.ImageColor3 = Color3.fromRGB(255, 30, 30)
logo.Parent = mainFrame


----------------------------------------------------
-- TOGGLE LOGIC & MOUSE UNLOCK (PC)
----------------------------------------------------
local isMenuOpen = false
local isTweening = false

local function minimizeToButton()
    if isTweening then return end
    isTweening = true

    -- Kapag isinara ang menu, ibalik sa lock ang mouse (para makapaglaro)
    UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
    UserInputService.MouseIconEnabled = false

    local fadeInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    TweenService:Create(titleLabel, fadeInfo, {TextTransparency = 1}):Play()
    TweenService:Create(logo, fadeInfo, {ImageTransparency = 1}):Play()
    TweenService:Create(mainCorner, fadeInfo, {CornerRadius = UDim.new(0, 0)}):Play()

    local closeTween = TweenService:Create(mainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
        Size = UDim2.new(0, 480, 0, 0),
        Position = UDim2.new(0.5, -240, 0.5, 0)
    })
    closeTween:Play()
    closeTween.Completed:Connect(function()
        mainFrame.Visible = false
        titleLabel.TextTransparency = 0
        logo.ImageTransparency = 0
        mainCorner.CornerRadius = UDim.new(0, 16)
        isMenuOpen = false
        isTweening = false
    end)
end

local function openMenu()
    if isTweening then return end
    isTweening = true

    mainFrame.Visible = true
    mainFrame.Size = UDim2.new(0, 480, 0, 0)
    mainFrame.Position = UDim2.new(0.5, -240, 0.5, 0)

    -- Ipapakita ang mouse pagbukas ng menu
    UserInputService.MouseIconEnabled = true

    titleLabel.TextTransparency = 1
    logo.ImageTransparency = 1
    mainCorner.CornerRadius = UDim.new(0, 0)

    local openTween = TweenService:Create(mainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 480, 0, 350),
        Position = UDim2.new(0.5, -240, 0.5, -175)
    })
    openTween:Play()

    task.delay(0.15, function()
        local fadeInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        TweenService:Create(titleLabel, fadeInfo, {TextTransparency = 0}):Play()
        TweenService:Create(logo, fadeInfo, {ImageTransparency = 0}):Play()
        TweenService:Create(mainCorner, fadeInfo, {CornerRadius = UDim.new(0, 16)}):Play()
    end)

    openTween.Completed:Connect(function()
        isMenuOpen = true
        isTweening = false
    end)
end

local function toggleMenu()
    if isTweening then return end
    if isMenuOpen then 
        minimizeToButton() 
    else 
        openMenu() 
    end
end

-- [MAHALAGANG DAGDAG] Loop para pwersahin ang mouse na lumabas kahit i-lock ng game (Shift Lock)
RunService.RenderStepped:Connect(function()
    if isMenuOpen then
        -- Kung nakabukas ang menu, pilitin ang mouse na maging free (Default)
        if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
    end
end)

-- Mouse click sa floating button
toggleButton.MouseButton1Click:Connect(toggleMenu)

-- Keyboard Shortcut (Z key para sa Menu at Mouse)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end 
    
    if input.KeyCode == Enum.KeyCode.Z then
        if not UserInputService:GetFocusedTextBox() then
            toggleMenu() -- Ito na ang bahala mag-open/close at mag-unlock/lock ng mouse
        end
    end
end)

-- Window control dots (red, yellow, green)
for _, dot in ipairs(controlsFrame:GetChildren()) do
    if dot:IsA("TextButton") then
        dot.MouseButton1Click:Connect(minimizeToButton)
    end
end

makeDraggable(mainFrame)
makeDraggable(toggleButton)


----------------------------------------------------
-- NAVIGATION & PAGES SETUP
----------------------------------------------------
-- BINAGO: Height ng sidebar (-130) para may space sa bottom panel
local sidebar = Instance.new("ScrollingFrame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 160, 1, -130) 
sidebar.Position = UDim2.new(0, 10, 0, 50)
sidebar.BackgroundTransparency = 1
sidebar.BorderSizePixel = 0
sidebar.ScrollBarThickness = 0
sidebar.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
sidebar.Parent = mainFrame

local uiListSide = Instance.new("UIListLayout")
uiListSide.Padding = UDim.new(0, 8)
uiListSide.SortOrder = Enum.SortOrder.LayoutOrder
uiListSide.Parent = sidebar

uiListSide:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    sidebar.CanvasSize = UDim2.new(0, 0, 0, uiListSide.AbsoluteContentSize.Y)
end)

-- BAGONG DAGDAG: Bottom Panel para sa Icon Buttons
local bottomPanel = Instance.new("Frame")
bottomPanel.Name = "BottomPanel"
bottomPanel.Size = UDim2.new(0, 160, 0, 50)
bottomPanel.Position = UDim2.new(0, 10, 1, -60) -- Nasa pinaka-ilalim
bottomPanel.BackgroundTransparency = 1
bottomPanel.Parent = mainFrame

local bottomLayout = Instance.new("UIListLayout")
bottomLayout.FillDirection = Enum.FillDirection.Horizontal
bottomLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
bottomLayout.VerticalAlignment = Enum.VerticalAlignment.Center
bottomLayout.Padding = UDim.new(0, 10)
bottomLayout.Parent = bottomPanel


local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -190, 1, -70)
contentFrame.Position = UDim2.new(0, 180, 0, 50)
contentFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255) 
contentFrame.BackgroundTransparency = 0 
contentFrame.Parent = mainFrame


local contentGradient = Instance.new("UIGradient")

contentGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 24, 24)), 
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 12))
})

contentGradient.Rotation = 90
contentGradient.Parent = contentFrame

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 12)
contentCorner.Parent = contentFrame

local tabs = {}
local pages = {}
local activeTab = nil

local function createPageContainer()
    local scrollPage = Instance.new("ScrollingFrame")
    scrollPage.Size = UDim2.new(1, 0, 1, 0)
    scrollPage.Position = UDim2.new(0, 0, 0, 0)
    scrollPage.BackgroundTransparency = 1
    scrollPage.BorderSizePixel = 0
    scrollPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollPage.ScrollBarThickness = 0
    scrollPage.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
    scrollPage.Visible = false
    scrollPage.Parent = contentFrame

    local scrollPadding = Instance.new("UIPadding")
    scrollPadding.PaddingLeft = UDim.new(0, 10)
    scrollPadding.PaddingRight = UDim.new(0, 10)
    scrollPadding.PaddingTop = UDim.new(0, 10)
    scrollPadding.PaddingBottom = UDim.new(0, 10)
    scrollPadding.Parent = scrollPage

    local uiListContent = Instance.new("UIListLayout")
    uiListContent.Padding = UDim.new(0, 10)
    uiListContent.SortOrder = Enum.SortOrder.LayoutOrder
    uiListContent.HorizontalAlignment = Enum.HorizontalAlignment.Center
    uiListContent.Parent = scrollPage

    uiListContent:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scrollPage.CanvasSize = UDim2.new(0, 0, 0, uiListContent.AbsoluteContentSize.Y + 20)
    end)

    return scrollPage
end

local function switchTab(tabName)
    for name, btnElements in pairs(tabs) do
        if name == tabName then
            btnElements.Button.BackgroundTransparency = 0.9
            btnElements.Icon.ImageColor3 = Color3.fromRGB(255, 100, 120)
            if btnElements.Label then btnElements.Label.TextColor3 = Color3.fromRGB(255, 255, 255) end
            if btnElements.Stroke then btnElements.Stroke.Enabled = true end
            pages[name].Visible = true

            -- [BAGONG DAGDAG] Kapag pinindot yung Global Chat, i-reset yung badge
            if name == "GlobalChat" and btnElements.Badge then
                _G.GlobalChatUnread = 0
                btnElements.Badge.Visible = false
                btnElements.Badge.Text = "0"
            end

        else
            btnElements.Button.BackgroundTransparency = 1
            btnElements.Icon.ImageColor3 = Color3.fromRGB(180, 180, 180)
            if btnElements.Label then btnElements.Label.TextColor3 = Color3.fromRGB(180, 180, 180) end
            if btnElements.Stroke then btnElements.Stroke.Enabled = false end
            pages[name].Visible = false

            -- [BAGONG DAGDAG] Kapag lumipat sa ibang tab, ibalik yung badge kung may unread
            if name == "GlobalChat" and btnElements.Badge and _G.GlobalChatUnread > 0 then
                btnElements.Badge.Text = tostring(_G.GlobalChatUnread)
                btnElements.Badge.Visible = true
            end
        end
    end
    activeTab = tabName
end

_G.GlobalChatUnread = 0

local function AddUnreadMessage()
    -- Magdadagdag lang kung HINDI naka-open yung Global Chat
    if activeTab ~= "GlobalChat" then
        _G.GlobalChatUnread = _G.GlobalChatUnread + 1
        
        local chatTab = tabs["GlobalChat"]
        if chatTab and chatTab.Badge then
            chatTab.Badge.Text = tostring(_G.GlobalChatUnread)
            chatTab.Badge.Visible = true
        end
    end
end


-- BAGONG FUNCTION: Para sa Icon-only Buttons sa ilalim (Walang 'local' para global)
function createLeftUnderPanel(name, iconSource)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 45, 0, 45)
    btn.BackgroundTransparency = 1
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = ""

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 10)
    btnCorner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(150, 20, 40)
    stroke.Thickness = 1
    stroke.Transparency = 0.5
    stroke.Enabled = false
    stroke.Parent = btn

    local iconId = iconSource
    if not iconSource:match("^rbxasset") and not iconSource:match("^rbxthumb") then
        iconId = getIcon(iconSource)
    end

    local icon = Instance.new("ImageLabel")
    icon.Size = UDim2.new(0, 26, 0, 26)
    icon.Position = UDim2.new(0.5, -13, 0.5, -13)
    icon.BackgroundTransparency = 1
    icon.Image = iconId
    icon.ImageColor3 = Color3.fromRGB(180, 180, 180)
    icon.Parent = btn

    -- Notification Badge
    local badge = Instance.new("TextLabel")
    badge.Name = "NotificationBadge"
    badge.Size = UDim2.new(0, 18, 0, 18)
    badge.Position = UDim2.new(1, -9, 0, -9)
    badge.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    badge.TextColor3 = Color3.fromRGB(255, 255, 255)
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 10
    badge.Text = "0"
    badge.Visible = false
    badge.ZIndex = 2
    badge.Parent = btn

    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(1, 0)
    badgeCorner.Parent = badge

    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    btn.Parent = bottomPanel

    -- Isama natin yung Badge sa tabs table
    tabs[name] = {Button = btn, Icon = icon, Label = nil, Stroke = stroke, Badge = badge}
    pages[name] = createPageContainer()
end

local function createSidebarTab(name, iconSource)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundTransparency = 1
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = ""

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(150, 20, 40)
    stroke.Thickness = 1
    stroke.Transparency = 0.5
    stroke.Enabled = false
    stroke.Parent = btn

    local iconId = iconSource
    if not iconSource:match("^rbxasset") and not iconSource:match("^rbxthumb") then
        iconId = getIcon(iconSource)
    end

    local icon = Instance.new("ImageLabel")
    icon.Size = UDim2.new(0, 16, 0, 16)
    icon.Position = UDim2.new(0, 12, 0.5, -8)
    icon.BackgroundTransparency = 1
    icon.Image = iconId
    icon.ImageColor3 = Color3.fromRGB(180, 180, 180)
    icon.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -40, 1, 0)
    lbl.Position = UDim2.new(0, 36, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 15
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    btn.Parent = sidebar

    tabs[name] = {Button = btn, Icon = icon, Label = lbl, Stroke = stroke}
    pages[name] = createPageContainer()
end


local TweenService = TweenService or game:GetService("TweenService")


local ICON_PRESETS = {
    success = {
        image     = getIcon("check") or "rbxassetid://10723345479",
        iconColor = Color3.fromRGB(100, 220, 150),
        boxColor  = Color3.fromRGB(25, 35, 30),
        barColor  = Color3.fromRGB(100, 220, 150),
    },
    error = {
        image     = getIcon("xmark") or "rbxassetid://10747384394",
        iconColor = Color3.fromRGB(255, 100, 100),
        boxColor  = Color3.fromRGB(45, 20, 20),
        barColor  = Color3.fromRGB(255, 100, 100),
    },
    alarm = {
        image     = getIcon("alarm") or "rbxassetid://103714651740365",
        iconColor = Color3.fromRGB(255, 200, 80),
        boxColor  = Color3.fromRGB(45, 38, 20),
        barColor  = Color3.fromRGB(255, 200, 80),
    },
    info = {
        image     = getIcon("bell") or "rbxassetid://78246583582436",
        iconColor = Color3.fromRGB(100, 180, 255),
        boxColor  = Color3.fromRGB(20, 30, 45),
        barColor  = Color3.fromRGB(100, 180, 255),
    },
}


local function detectType(title, subtitle, explicit)
    if explicit and ICON_PRESETS[explicit] then return explicit end
    local s = string.lower(tostring(title or "") .. " | " .. tostring(subtitle or ""))
    if s:find("success") then return "success" end
    if s:find("error") or s:find("fail") or s:find("not found") or s:find("invalid") then return "error" end
    if s:find("warning") or s:find("warn") or s:find("alert") then return "warning" end
    return "info"
end

local notifContainer = Instance.new("Frame")
notifContainer.Name = "NotifContainer"
notifContainer.Size = UDim2.new(0, 300, 1, 0)
notifContainer.Position = UDim2.new(1, -320, 0, 20)
notifContainer.BackgroundTransparency = 1
notifContainer.Active = false
notifContainer.Parent = screenGui

local notifLayout = Instance.new("UIListLayout")
notifLayout.SortOrder = Enum.SortOrder.LayoutOrder
notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
notifLayout.Padding = UDim.new(0, 8)
notifLayout.Parent = notifContainer

local function showCustomNotification(titleText, subtitleText, duration, iconType)
    duration = duration or 3
    local ntype  = detectType(titleText, subtitleText, iconType)
    local preset = ICON_PRESETS[ntype]

    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0, 280, 0, 60)
    notif.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    notif.BorderSizePixel = 0
    notif.ZIndex = 999
    notif.Parent = notifContainer

    local nCorner = Instance.new("UICorner")
    nCorner.CornerRadius = UDim.new(0, 10)
    nCorner.Parent = notif

    local nStroke = Instance.new("UIStroke")
    nStroke.Color = Color3.fromRGB(45, 45, 45)
    nStroke.Thickness = 1
    nStroke.Parent = notif


    local iconBox = Instance.new("Frame")
    iconBox.Size = UDim2.new(0, 32, 0, 32)
    iconBox.Position = UDim2.new(0, 12, 0.5, -16)
    iconBox.BackgroundColor3 = preset.boxColor
    iconBox.Parent = notif

    local iCorner = Instance.new("UICorner")
    iCorner.CornerRadius = UDim.new(0, 8)
    iCorner.Parent = iconBox

    local iconImg = Instance.new("ImageLabel")
    iconImg.Size = UDim2.new(0, 16, 0, 16)
    iconImg.Position = UDim2.new(0.5, -8, 0.5, -8)
    iconImg.BackgroundTransparency = 1
    iconImg.Image = preset.image
    iconImg.ImageColor3 = preset.iconColor
    iconImg.Parent = iconBox


    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -55, 0, 16)
    titleLbl.Position = UDim2.new(0, 52, 0, 10)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = titleText
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = notif


    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -55, 0, 14)
    subLbl.Position = UDim2.new(0, 52, 0, 26)
    subLbl.BackgroundTransparency = 1
    subLbl.Text = subtitleText
    subLbl.TextColor3 = Color3.fromRGB(160, 160, 160)
    subLbl.Font = Enum.Font.Gotham
    subLbl.TextSize = 11
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.TextTruncate = Enum.TextTruncate.AtEnd
    subLbl.Parent = notif


    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -24, 0, 3)
    barBg.Position = UDim2.new(0, 12, 1, -7)
    barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    barBg.BorderSizePixel = 0
    barBg.Parent = notif

    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(1, 0)
    bgCorner.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(1, 0, 1, 0)
    barFill.BackgroundColor3 = preset.barColor
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = barFill


    notif.Position = UDim2.new(0, 300, 0, 0)
    TweenService:Create(notif, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()

    TweenService:Create(barFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 1, 0)
    }):Play()


    task.delay(duration, function()
        local fadeOut = TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 300, 0, 0)
        })
        TweenService:Create(nStroke,   TweenInfo.new(0.3), {Transparency = 1}):Play()
        TweenService:Create(titleLbl,  TweenInfo.new(0.3), {TextTransparency = 1}):Play()
        TweenService:Create(subLbl,    TweenInfo.new(0.3), {TextTransparency = 1}):Play()
        TweenService:Create(iconBox,   TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
        TweenService:Create(iconImg,   TweenInfo.new(0.3), {ImageTransparency = 1}):Play()
        TweenService:Create(barBg,     TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
        TweenService:Create(barFill,   TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()

        fadeOut:Play()
        fadeOut.Completed:Connect(function()
            notif:Destroy()
        end)
    end)
end

local function notify(title, text, duration, notifType)
    showCustomNotification(title, text, duration, notifType)
end


local function createToggle(pageName, title, description, callback, customParent)
    local targetPage = customParent or pages[pageName]
    if not targetPage then return end

    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 40) 
    row.BackgroundColor3 = Color3.fromRGB(28, 28, 28) 
    row.BackgroundTransparency = 1 
    row.Text = ""
    row.AutoButtonColor = false
    
    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 8)
    rowCorner.Parent = row
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -60, 1, 0) 
    titleLabel.Position = UDim2.new(0, 0, 0, 0) 
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
    titleLabel.Font = Enum.Font.GothamMedium
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.Parent = row
    
    local toggleBtn = Instance.new("Frame")
    toggleBtn.Size = UDim2.new(0, 42, 0, 22)
    toggleBtn.Position = UDim2.new(1, -42, 0.5, -11)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60) -- Gray toggle off
    
    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = toggleBtn
    
    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 18, 0, 18)
    indicator.Position = UDim2.new(0, 2, 0.5, -9)
    indicator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    
    local iCorner = Instance.new("UICorner")
    iCorner.CornerRadius = UDim.new(1, 0)
    iCorner.Parent = indicator
    indicator.Parent = toggleBtn
    
    local enabled = false
    local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    
    local function toggleState()
        enabled = not enabled
        if enabled then
            TweenService:Create(toggleBtn, tweenInfo, {BackgroundColor3 = Color3.fromRGB(0, 170, 255)}):Play() -- Accent Blue
            TweenService:Create(indicator, tweenInfo, {Position = UDim2.new(1, -20, 0.5, -9), BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        else
            TweenService:Create(toggleBtn, tweenInfo, {BackgroundColor3 = Color3.fromRGB(60, 60, 60)}):Play()
            TweenService:Create(indicator, tweenInfo, {Position = UDim2.new(0, 2, 0.5, -9), BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        end
        if callback then callback(enabled) end
    end

    row.MouseButton1Click:Connect(toggleState)
    
    row.MouseEnter:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.2), {BackgroundTransparency = 0.8}):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(row, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
    end)
    
    toggleBtn.Parent = row
    row.Parent = targetPage
end


local function createSlider(pageName, title, minValue, maxValue, defaultVal, callback, customParent)
    local targetPage = customParent or pages[pageName]
    if not targetPage then return end

    local currentVal = defaultVal or minValue

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 40)
    row.BackgroundTransparency = 1
    row.Parent = targetPage

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(0, 95, 1, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = title
    titleLbl.TextColor3 = Color3.fromRGB(240, 240, 240)
    titleLbl.Font = Enum.Font.GothamMedium
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = row

    local trackFrame = Instance.new("Frame")
    trackFrame.Size = UDim2.new(1, -165, 0, 6)
    trackFrame.Position = UDim2.new(0, 95, 0.5, -3)
    trackFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50) -- Darker gray track
    trackFrame.BorderSizePixel = 0
    trackFrame.Parent = row
    
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = trackFrame

    local fillFrame = Instance.new("Frame")
    fillFrame.Size = UDim2.new(0, 0, 1, 0)
    fillFrame.BackgroundColor3 = Color3.fromRGB(100, 150, 255) -- Accent Blue
    fillFrame.BorderSizePixel = 0
    fillFrame.Parent = trackFrame
    
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fillFrame

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 0, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = trackFrame
    
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local valBtn = Instance.new("TextButton")
    valBtn.Size = UDim2.new(0, 55, 0, 28) 
    valBtn.Position = UDim2.new(1, -55, 0.5, -14)
    valBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28) -- Dark gray button
    valBtn.Text = (currentVal == minValue) and "Off" or tostring(currentVal)
    valBtn.TextColor3 = (currentVal == minValue) and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(255, 255, 255)
    valBtn.Font = Enum.Font.GothamBold
    valBtn.TextSize = 13
    valBtn.Parent = row

    local valCorner = Instance.new("UICorner")
    valCorner.CornerRadius = UDim.new(0, 8)
    valCorner.Parent = valBtn
    
    local valStroke = Instance.new("UIStroke")
    valStroke.Color = Color3.fromRGB(45, 45, 45) -- Darker stroke
    valStroke.Parent = valBtn

    local dragging = false
    
    local function updateSlider(inputX)
        local trackPos = trackFrame.AbsolutePosition.X
        local trackSize = trackFrame.AbsoluteSize.X
        local percentage = math.clamp((inputX - trackPos) / trackSize, 0, 1)
        
        local newVal = math.floor(minValue + (maxValue - minValue) * percentage)
        
        knob.Position = UDim2.new(percentage, -8, 0.5, -8)
        fillFrame.Size = UDim2.new(percentage, 0, 1, 0)
        
        if newVal == minValue then
            valBtn.Text = "Off"
            valBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        else
            valBtn.Text = tostring(newVal)
            valBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
        
        currentVal = newVal
        if callback then callback(currentVal) end
    end

    trackFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateSlider(input.Position.X)
        end
    end)
    
    knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end




local function createCustomButton(pageName, title, description, callback, isLocked, customParent)
    local targetPage = customParent or pages[pageName]
    if not targetPage then return end
    if isLocked == nil then isLocked = false end

    local actionBtn = Instance.new("TextButton")
    actionBtn.Name = title .. "_CustomRectangle"
    actionBtn.Size = UDim2.new(1, 0, 0, 40) 
    actionBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28) -- Dark gray button
    actionBtn.BackgroundTransparency = 1 
    actionBtn.Text = ""
    actionBtn.AutoButtonColor = false
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -35, 1, 0)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = isLocked and Color3.fromRGB(120, 120, 120) or Color3.fromRGB(240, 240, 240)
    titleLabel.Font = Enum.Font.GothamMedium
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.Parent = actionBtn

    if isLocked then
        local lockIcon = Instance.new("ImageLabel")
        lockIcon.Size = UDim2.new(0, 14, 0, 14)
        lockIcon.Position = UDim2.new(1, -20, 0.5, -7)
        lockIcon.BackgroundTransparency = 1
        lockIcon.Image = "rbxassetid://114748615465548"
        lockIcon.ImageColor3 = Color3.fromRGB(200, 50, 50)
        lockIcon.Parent = actionBtn
        actionBtn.MouseButton1Click:Connect(function() notify("Failed", "This Feature is Locked", 2) end)
    else
        local arrowIcon = Instance.new("ImageLabel")
        arrowIcon.Size = UDim2.new(0, 14, 0, 14)
        arrowIcon.Position = UDim2.new(1, -20, 0.5, -7)
        arrowIcon.BackgroundTransparency = 1
        arrowIcon.Image = getIcon("circle-play")
        arrowIcon.ImageColor3 = Color3.fromRGB(100, 100, 100)
        arrowIcon.Parent = actionBtn

        actionBtn.MouseButton1Click:Connect(function()
            if callback then callback() end
        end)
    end
    
    
    actionBtn.MouseEnter:Connect(function()
        TweenService:Create(actionBtn, TweenInfo.new(0.2), {BackgroundTransparency = 0.8}):Play()
    end)
    actionBtn.MouseLeave:Connect(function()
        TweenService:Create(actionBtn, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
    end)

    actionBtn.Parent = targetPage
    return actionBtn
end


local function createSlider(pageName, title, minValue, maxValue, defaultVal, callback, customParent)
    local targetPage = customParent or pages[pageName]
    if not targetPage then return end

    local currentVal = defaultVal or minValue

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 40)
    row.BackgroundTransparency = 1
    row.Parent = targetPage

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(0, 95, 1, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = title
    titleLbl.TextColor3 = Color3.fromRGB(240, 240, 240)
    titleLbl.Font = Enum.Font.GothamMedium
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = row

    local trackFrame = Instance.new("Frame")
    trackFrame.Size = UDim2.new(1, -165, 0, 6)
    trackFrame.Position = UDim2.new(0, 95, 0.5, -3)
    trackFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50) -- Darker gray track
    trackFrame.BorderSizePixel = 0
    trackFrame.Parent = row
    
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = trackFrame

    local fillFrame = Instance.new("Frame")
    fillFrame.Size = UDim2.new(0, 0, 1, 0)
    fillFrame.BackgroundColor3 = Color3.fromRGB(100, 150, 255) -- Accent Blue
    fillFrame.BorderSizePixel = 0
    fillFrame.Parent = trackFrame
    
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fillFrame

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 0, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = trackFrame
    
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local valBtn = Instance.new("TextButton")
    valBtn.Size = UDim2.new(0, 55, 0, 28) 
    valBtn.Position = UDim2.new(1, -55, 0.5, -14)
    valBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28) -- Dark gray button
    valBtn.Text = (currentVal == minValue) and "Off" or tostring(currentVal)
    valBtn.TextColor3 = (currentVal == minValue) and Color3.fromRGB(200, 200, 200) or Color3.fromRGB(255, 255, 255)
    valBtn.Font = Enum.Font.GothamBold
    valBtn.TextSize = 13
    valBtn.Parent = row

    local valCorner = Instance.new("UICorner")
    valCorner.CornerRadius = UDim.new(0, 8)
    valCorner.Parent = valBtn
    
    local valStroke = Instance.new("UIStroke")
    valStroke.Color = Color3.fromRGB(45, 45, 45) -- Darker stroke
    valStroke.Parent = valBtn

    local dragging = false
    
    local function updateSlider(inputX)
        local trackPos = trackFrame.AbsolutePosition.X
        local trackSize = trackFrame.AbsoluteSize.X
        local percentage = math.clamp((inputX - trackPos) / trackSize, 0, 1)
        
        local newVal = math.floor(minValue + (maxValue - minValue) * percentage)
        
        knob.Position = UDim2.new(percentage, -8, 0.5, -8)
        fillFrame.Size = UDim2.new(percentage, 0, 1, 0)
        
        if newVal == minValue then
            valBtn.Text = "Off"
            valBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        else
            valBtn.Text = tostring(newVal)
            valBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
        
        currentVal = newVal
        if callback then callback(currentVal) end
    end

    trackFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateSlider(input.Position.X)
        end
    end)
    
    knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ==================== CANDY CONFIG & FORMATTING ====================
local CONFIG_PATH = "CandyTracker3_Config.txt"
local collectedCandy = 0
local collectedLbl = nil

local function loadCandyConfig()
    if isfile and isfile(CONFIG_PATH) then
        local success, data = pcall(readfile, CONFIG_PATH)
        if success and tonumber(data) then
            collectedCandy = tonumber(data)
        end
    end
end

local function saveCandyConfig()
    if writefile then
        pcall(writefile, CONFIG_PATH, tostring(collectedCandy))
    end
end

local function formatNumber(n)
    -- Kung "MAX" o may letters, ibalik lang agad nang hindi ginagawang number
    if type(n) == "string" and not tonumber(n) then
        return n 
    end
    
    local formatted = tostring(math.floor(tonumber(n) or 0))
    while true do
        formatted, k = string.gsub(formatted, "^(%-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return formatted
end

loadCandyConfig()

local function createDoubleCubeUI(parent, opts)
    opts = opts or {}
    local refreshRate = opts.RefreshRate or 1

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 60)
    container.BackgroundTransparency = 1 
    container.Parent = parent

    local function createCube(posX, cfg)
        local cube = Instance.new("Frame")
        cube.Size = UDim2.new(0.485, 0, 1, 0)
        cube.Position = UDim2.new(posX, 0, 0, 0)
        cube.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- Base white para sa gradient
        cube.BorderSizePixel = 0
        cube.Parent = container
        
        local cCorner = Instance.new("UICorner", cube)
        cCorner.CornerRadius = UDim.new(0, 8)
        
        -- INayos: Sobrang subtle nalang ng gradient para hindi magmukhang umbok
        local cGradient = Instance.new("UIGradient", cube)
        cGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 40)), -- Light gray
            ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 34, 34))  -- Slightly darker gray
        })
        cGradient.Rotation = 90
        
        -- BAGONG DAGDAG: Faint stroke para magkaroon ng outline pero hindi halata
        local cStroke = Instance.new("UIStroke", cube)
        cStroke.Color = Color3.fromRGB(60, 60, 60)
        cStroke.Thickness = 1
        cStroke.Transparency = 0.6 -- Halos hindi kita, pero nagbibigay ng crisp edge
        
        local ic = Instance.new("ImageLabel")
        ic.Size = UDim2.new(0, 28, 0, 28)
        ic.Position = UDim2.new(0, 12, 0.5, -14)
        ic.BackgroundTransparency = 1
        ic.Image = cfg.Icon or ""
        ic.Parent = cube
        
        local tl = Instance.new("TextLabel")
        tl.Size = UDim2.new(1, -50, 0, 14)
        tl.Position = UDim2.new(0, 48, 0, 12) 
        tl.BackgroundTransparency = 1
        tl.Text = string.upper(cfg.Label or "") -- Ginawang uppercase tulad ng venyx
        tl.TextColor3 = Color3.fromRGB(160, 160, 160)
        tl.Font = Enum.Font.GothamBold
        tl.TextSize = 11
        tl.TextXAlignment = Enum.TextXAlignment.Left
        tl.Parent = cube
        
        local vl = Instance.new("TextLabel")
        vl.Size = UDim2.new(1, -50, 0, 20)
        vl.Position = UDim2.new(0, 48, 0, 28) 
        vl.BackgroundTransparency = 1
        vl.Text = "0"
        vl.TextColor3 = cfg.TextColor or Color3.fromRGB(255, 255, 255)
        vl.Font = Enum.Font.GothamBold
        vl.TextSize = 16
        vl.TextXAlignment = Enum.TextXAlignment.Left
        vl.Parent = cube
        return vl
    end

    local leftVal = createCube(0, opts.Left or {})
    local rightVal = createCube(0.515, opts.Right or {})

    if opts.Right and opts.Right.Label == "COLLECTED" then
        collectedLbl = rightVal 
    end

    task.spawn(function()
        while container.Parent do
            if opts.Left and opts.Left.GetValue then
                local ok, v = pcall(opts.Left.GetValue)
                if ok and v ~= nil then leftVal.Text = formatNumber(v) end
            end
            if opts.Right and opts.Right.GetValue then
                local ok, v = pcall(opts.Right.GetValue)
                if ok and v ~= nil then rightVal.Text = formatNumber(v) end
            end
            task.wait(refreshRate)
        end
    end)

    return container
end

local function createOneRectangleUI(parent, opts)
    opts = opts or {}

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 60) 
    container.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- Base white para sa gradient
    container.BackgroundTransparency = 0
    container.Parent = parent
    
    local cCorner = Instance.new("UICorner", container)
    cCorner.CornerRadius = UDim.new(0, 8) -- Ginawang 8 para pantay sa Double UI
    
    -- Kaparehong subtle gradient ng Double UI
    local cGradient = Instance.new("UIGradient", container)
    cGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 40)), 
        ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 34, 34))  
    })
    cGradient.Rotation = 90
    
    -- Kaparehong faint outline
    local cStroke = Instance.new("UIStroke", container)
    cStroke.Color = Color3.fromRGB(60, 60, 60)
    cStroke.Thickness = 1
    cStroke.Transparency = 0.6 

    local ic = Instance.new("ImageLabel")
    ic.Size = UDim2.new(0, 28, 0, 28)
    ic.Position = UDim2.new(0, 12, 0.5, -14)
    ic.BackgroundTransparency = 1
    ic.Image = opts.Icon or "rbxassetid://10840244199"
    ic.Parent = container
    
    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.new(1, -50, 0, 14)
    tl.Position = UDim2.new(0, 48, 0, 12) 
    tl.BackgroundTransparency = 1
    tl.Text = string.upper(opts.Title or "TITLE") -- Ginawang UPPERCASE
    tl.TextColor3 = Color3.fromRGB(160, 160, 160) -- Kaparehong kulay ng label sa Double UI
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 11
    tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.Parent = container
    
    local vl = Instance.new("TextLabel")
    vl.Size = UDim2.new(1, -50, 0, 20)
    vl.Position = UDim2.new(0, 48, 0, 28) 
    vl.BackgroundTransparency = 1
    vl.Text = "Checking..."
    vl.TextColor3 = Color3.fromRGB(255, 255, 255)
    vl.Font = Enum.Font.GothamBold
    vl.TextSize = 14 
    vl.TextXAlignment = Enum.TextXAlignment.Left
    vl.TextTruncate = Enum.TextTruncate.AtEnd
    vl.Parent = container

    if opts.GetValue then
        task.spawn(function()
            while container.Parent do
                local ok, text, color = pcall(opts.GetValue)
                if ok and text then
                    vl.Text = text
                    if color then vl.TextColor3 = color end
                end
                task.wait(0.5)
            end
        end)
    end

    return container
end

local function CreateHeaderDropdown(pageName, title, iconName)
    return function(HD)
        local targetPage = pages[pageName]
        if not targetPage then return end

        local container = Instance.new("Frame")
        container.Name = title .. "DropdownGroup"
        container.Size = UDim2.new(1, 0, 0, 0)
        container.AutomaticSize = Enum.AutomaticSize.Y
        container.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- [BINAGO] Puti para sa gradient
        container.BackgroundTransparency = 0
        container.Parent = targetPage

        -- [BAGONG DAGDAG] Closed Header Gradient
        local headerGradient = Instance.new("UIGradient")
        headerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 35, 35)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 18))
        })
        headerGradient.Rotation = 90
        headerGradient.Parent = container

        local containerCorner = Instance.new("UICorner")
        containerCorner.CornerRadius = UDim.new(0, 8)
        containerCorner.Parent = container

        local containerStroke = Instance.new("UIStroke")
        containerStroke.Color = Color3.fromRGB(45, 45, 45) -- Dark gray stroke
        containerStroke.Thickness = 1
        containerStroke.Transparency = 0.2
        containerStroke.Parent = container

        local containerLayout = Instance.new("UIListLayout")
        containerLayout.SortOrder = Enum.SortOrder.LayoutOrder
        containerLayout.Padding = UDim.new(0, 0)
        containerLayout.Parent = container

        local headerBtn = Instance.new("TextButton")
        headerBtn.Size = UDim2.new(1, 0, 0, 46)
        headerBtn.BackgroundTransparency = 1
        headerBtn.Text = ""
        headerBtn.LayoutOrder = 1
        headerBtn.Parent = container

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -70, 1, 0)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = string.upper(title)
        titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextSize = 12
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = headerBtn

        if iconName and iconName ~= "" then
            titleLbl.Position = UDim2.new(0, 40, 0, 0)
            local headerIcon = Instance.new("ImageLabel")
            headerIcon.Size = UDim2.new(0, 16, 0, 16)
            headerIcon.Position = UDim2.new(0, 15, 0.5, -8)
            headerIcon.BackgroundTransparency = 1
            headerIcon.Image = getIcon(iconName)
            headerIcon.ImageColor3 = Color3.fromRGB(200, 150, 255) -- Purple accent
            headerIcon.Parent = headerBtn
        else
            titleLbl.Position = UDim2.new(0, 15, 0, 0)
        end

        local arrow = Instance.new("ImageLabel")
        arrow.Size = UDim2.new(0, 18, 0, 18)
        arrow.Position = UDim2.new(1, -30, 0.5, -9)
        arrow.BackgroundTransparency = 1
        arrow.Image = getIcon("chevron-down")
        arrow.ImageColor3 = Color3.fromRGB(100, 120, 150)
        arrow.Parent = headerBtn

        local contentArea = Instance.new("Frame")
        contentArea.Size = UDim2.new(1, 0, 0, 0)
        contentArea.AutomaticSize = Enum.AutomaticSize.Y
        contentArea.BackgroundTransparency = 1
        contentArea.LayoutOrder = 2
        contentArea.Parent = container

        local contentLayout = Instance.new("UIListLayout")
        contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
        contentLayout.Padding = UDim.new(0, 0) 
        contentLayout.Parent = contentArea

        local contentPadding = Instance.new("UIPadding")
        contentPadding.PaddingLeft = UDim.new(0, 10)
        contentPadding.PaddingRight = UDim.new(0, 10)
        contentPadding.PaddingBottom = UDim.new(0, 10)
        contentPadding.Parent = contentArea

        local isOpen = true
        headerBtn.MouseButton1Click:Connect(function()
            isOpen = not isOpen
            contentArea.Visible = isOpen
            local targetRot = isOpen and 0 or -90
            TweenService:Create(arrow, TweenInfo.new(0.2), {Rotation = targetRot}):Play()
            
      -- Opened / Closed Header Gradient switching
if isOpen then
    -- Kapag Bukas (Medyo mas maliwanag ng konti)
    headerGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 32, 32)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 18))
    })
else
    -- Kapag Sarado (Mas madilim)
    headerGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 22, 22)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 12))
    })
end
        end)

        local function createDivider()
    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, 0, 0, 1)
    div.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- Puti
    div.BackgroundTransparency = 0.9 -- 90% transparent (Magiging manipis na gray line)
    div.BorderSizePixel = 0
    div.Parent = contentArea
end

        local function createRow(labelText)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 40) 
            row.BackgroundTransparency = 1
            row.Parent = contentArea

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0.5, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = labelText
            lbl.TextColor3 = Color3.fromRGB(240, 240, 240)
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 14
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row
            
            return row, lbl
        end

        HD.createTextBox = function(labelText, placeholderText, callback)
            createDivider()
            local row, lbl = createRow(labelText)
            
            local txtBox = Instance.new("TextBox")
            txtBox.Size = UDim2.new(0, 130, 0, 32)
            txtBox.Position = UDim2.new(1, -130, 0.5, -16) 
            txtBox.BackgroundColor3 = Color3.fromRGB(28, 28, 28) -- Dark gray textbox
            txtBox.TextColor3 = Color3.fromRGB(255, 255, 255)
            txtBox.Font = Enum.Font.Gotham
            txtBox.TextSize = 13
            txtBox.PlaceholderText = placeholderText
            txtBox.PlaceholderColor3 = Color3.fromRGB(120, 130, 140)
            txtBox.Text = ""
            txtBox.ClearTextOnFocus = false
            txtBox.Parent = row

            local tbCorner = Instance.new("UICorner")
            tbCorner.CornerRadius = UDim.new(0, 8)
            tbCorner.Parent = txtBox
            
            local tbStroke = Instance.new("UIStroke")
            tbStroke.Color = Color3.fromRGB(45, 45, 45) -- Dark stroke
            tbStroke.Thickness = 1
            tbStroke.Parent = txtBox

            local padding = Instance.new("UIPadding")
            padding.PaddingLeft = UDim.new(0, 10)
            padding.Parent = txtBox

            txtBox.FocusLost:Connect(function()
                if callback then callback(txtBox.Text) end
            end)
        end

        HD.createStyledButton = function(labelText, buttonText, style, callback)
            createDivider()
            local row, lbl = createRow(labelText)

            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0, 100, 0, 32)
            btn.Position = UDim2.new(1, -100, 0.5, -16)
            btn.BackgroundColor3 = Color3.fromRGB(28, 28, 28) -- Dark gray button
            btn.Text = buttonText
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 13
            btn.Parent = row

            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 8)
            btnCorner.Parent = btn

            local btnStroke = Instance.new("UIStroke")
            btnStroke.Thickness = 1
            btnStroke.Parent = btn

            if style == "gold" then
                btn.TextColor3 = Color3.fromRGB(200, 180, 120)
                btnStroke.Color = Color3.fromRGB(200, 180, 120)
                btnStroke.Transparency = 0.5
            elseif style == "red" then
                btn.TextColor3 = Color3.fromRGB(255, 100, 100)
                btnStroke.Color = Color3.fromRGB(255, 100, 100)
                btnStroke.Transparency = 0.5
            end

            btn.MouseButton1Click:Connect(function()
                if callback then callback() end
            end)
        end

        -- 3. OVERLAY DROPDOWN CREATOR (Dark Theme, Click-Blocker, Fixed Search Icon)
        HD.createDropdown = function(labelText, options, defaultOptions, callback)
            local selectedOptions = {}
            if type(defaultOptions) == "table" then
                for _, v in ipairs(defaultOptions) do selectedOptions[v] = true end
            elseif type(defaultOptions) == "string" then
                selectedOptions[defaultOptions] = true
            end

            createDivider()
            local row, lbl = createRow(labelText)
            
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0, 130, 0, 32)
            btn.Position = UDim2.new(1, -130, 0.5, -16)
            btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25) -- Pure dark button
            btn.Text = ""
            btn.Parent = row

            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 8)
            btnCorner.Parent = btn
            
            local btnStroke = Instance.new("UIStroke")
            btnStroke.Color = Color3.fromRGB(45, 45, 45)
            btnStroke.Thickness = 1
            btnStroke.Parent = btn

            local valLbl = Instance.new("TextLabel")
            valLbl.Size = UDim2.new(1, -30, 1, 0)
            valLbl.Position = UDim2.new(0, 10, 0, 0)
            valLbl.BackgroundTransparency = 1
            valLbl.Text = "None"
            valLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            valLbl.Font = Enum.Font.GothamBold
            valLbl.TextSize = 13
            valLbl.TextXAlignment = Enum.TextXAlignment.Left
            valLbl.TextTruncate = Enum.TextTruncate.AtEnd
            valLbl.Parent = btn

            local function updateValText()
                local count = 0
                local firstItem = nil
                for k, v in pairs(selectedOptions) do
                    if v then
                        count = count + 1
                        if not firstItem then firstItem = k end
                    end
                end

                if count == 0 then
                    valLbl.Text = "None"
                    valLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
                elseif count == 1 then
                    valLbl.Text = firstItem
                    valLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                else
                    valLbl.Text = count .. " Selected"
                    valLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
            end

            updateValText()

            local dropArrow = Instance.new("ImageLabel")
            dropArrow.Size = UDim2.new(0, 14, 0, 14)
            dropArrow.Position = UDim2.new(1, -24, 0.5, -7)
            dropArrow.BackgroundTransparency = 1
            dropArrow.Image = getIcon("chevron-down")
            dropArrow.ImageColor3 = Color3.fromRGB(150, 150, 150)
            dropArrow.Parent = btn

            btn.MouseButton1Click:Connect(function()
                local existing = mainFrame:FindFirstChild("DropdownOverlay")
                if existing then
                    existing:Destroy()
                    return
                end

                local overlay = Instance.new("TextButton")
                overlay.Name = "DropdownOverlay"
                overlay.Size = UDim2.new(1, -190, 1, -70) 
                overlay.Position = UDim2.new(0, 480, 0, 50) -- Magsisimula sa labas ng kanan

                overlay.BackgroundColor3 = Color3.fromRGB(15, 15, 15) 
                overlay.Text = ""
                overlay.AutoButtonColor = false
                overlay.BorderSizePixel = 0
                overlay.ZIndex = 100 
                overlay.Parent = mainFrame

                local ovCorner = Instance.new("UICorner")
                ovCorner.CornerRadius = UDim.new(0, 12)
                ovCorner.Parent = overlay

                TweenService:Create(overlay, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(0, 180, 0, 50)}):Play()

                -- HEADER
                local headerFrame = Instance.new("Frame")
                headerFrame.Size = UDim2.new(1, -20, 0, 50)
                headerFrame.Position = UDim2.new(0, 10, 0, 10)
                headerFrame.BackgroundTransparency = 1
                headerFrame.ZIndex = 101
                headerFrame.Parent = overlay

                local ovTitle = Instance.new("TextLabel")
                ovTitle.Size = UDim2.new(1, -40, 0, 24)
                ovTitle.Position = UDim2.new(0, 5, 0, 0)
                ovTitle.BackgroundTransparency = 1
                ovTitle.Text = labelText
                ovTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
                ovTitle.Font = Enum.Font.GothamBold
                ovTitle.TextSize = 16
                ovTitle.TextXAlignment = Enum.TextXAlignment.Left
                ovTitle.ZIndex = 101
                ovTitle.Parent = headerFrame

                local ovSubtitle = Instance.new("TextLabel")
                ovSubtitle.Size = UDim2.new(1, -40, 0, 14)
                ovSubtitle.Position = UDim2.new(0, 5, 0, 24)
                ovSubtitle.BackgroundTransparency = 1
                ovSubtitle.Text = "Pick any"
                ovSubtitle.TextColor3 = Color3.fromRGB(150, 150, 150)
                ovSubtitle.Font = Enum.Font.Gotham
                ovSubtitle.TextSize = 12
                ovSubtitle.TextXAlignment = Enum.TextXAlignment.Left
                ovSubtitle.ZIndex = 101
                ovSubtitle.Parent = headerFrame

                local closeBtn = Instance.new("TextButton")
                closeBtn.Size = UDim2.new(0, 32, 0, 32)
                closeBtn.Position = UDim2.new(1, -32, 0, 0)
                closeBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35) -- Dark button
                closeBtn.Text = "X"
                closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                closeBtn.Font = Enum.Font.GothamBold
                closeBtn.TextSize = 14
                closeBtn.ZIndex = 101
                closeBtn.Parent = headerFrame
                
                local closeCorner = Instance.new("UICorner")
                closeCorner.CornerRadius = UDim.new(0, 8)
                closeCorner.Parent = closeBtn

                -- SEARCH BAR
                local searchFrame = Instance.new("Frame")
                searchFrame.Size = UDim2.new(1, -20, 0, 36)
                searchFrame.Position = UDim2.new(0, 10, 0, 60)
                searchFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                searchFrame.ZIndex = 101
                searchFrame.Parent = overlay
                
                local searchCorner = Instance.new("UICorner")
                searchCorner.CornerRadius = UDim.new(0, 8)
                searchCorner.Parent = searchFrame
                
                local searchStroke = Instance.new("UIStroke")
                searchStroke.Color = Color3.fromRGB(45, 45, 45)
                searchStroke.Thickness = 1
                searchStroke.Parent = searchFrame

                -- SEARCH ICON (Hardcoded fallback para siguradong lumabas)
                local searchIcon = Instance.new("ImageLabel")
                searchIcon.Size = UDim2.new(0, 16, 0, 16)
                searchIcon.Position = UDim2.new(0, 10, 0.5, -8)
                searchIcon.BackgroundTransparency = 1
                searchIcon.Image = "rbxassetid://129452776496055" -- Magnifying Glass Icon
                searchIcon.ImageColor3 = Color3.fromRGB(150, 150, 150)
                searchIcon.ZIndex = 101
                searchIcon.Parent = searchFrame

                local searchBox = Instance.new("TextBox")
                searchBox.Size = UDim2.new(1, -40, 1, 0)
                searchBox.Position = UDim2.new(0, 32, 0, 0)
                searchBox.BackgroundTransparency = 1
                searchBox.Text = ""
                searchBox.PlaceholderText = "Filter"
                searchBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
                searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
                searchBox.Font = Enum.Font.Gotham
                searchBox.TextSize = 13
                searchBox.TextXAlignment = Enum.TextXAlignment.Left
                searchBox.ClearTextOnFocus = false
                searchBox.ZIndex = 101
                searchBox.Parent = searchFrame

                -- OPTIONS GRID
                local scroll = Instance.new("ScrollingFrame")
                scroll.Size = UDim2.new(1, -20, 1, -165) 
                scroll.Position = UDim2.new(0, 10, 0, 105)
                scroll.BackgroundTransparency = 1
                scroll.BorderSizePixel = 0
                scroll.ScrollBarThickness = 0
                scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
                scroll.ZIndex = 101
                scroll.Parent = overlay

                local gridLayout = Instance.new("UIGridLayout")
                gridLayout.CellSize = UDim2.new(0.48, 0, 0, 36)
                gridLayout.CellPadding = UDim2.new(0.04, 0, 0, 8)
                gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
                gridLayout.Parent = scroll
                
                gridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    scroll.CanvasSize = UDim2.new(0, 0, 0, gridLayout.AbsoluteContentSize.Y + 10)
                end)

                -- FOOTER BUTTONS
                local footerFrame = Instance.new("Frame")
                footerFrame.Size = UDim2.new(1, -20, 0, 40)
                footerFrame.Position = UDim2.new(0, 10, 1, -50)
                footerFrame.BackgroundTransparency = 1
                footerFrame.ZIndex = 101
                footerFrame.Parent = overlay

                local footerLayout = Instance.new("UIListLayout")
                footerLayout.FillDirection = Enum.FillDirection.Horizontal
                footerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                footerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
                footerLayout.Padding = UDim.new(0, 6)
                footerLayout.Parent = footerFrame

                local function createFooterBtn(text, bgColor, textColor)
                    local fBtn = Instance.new("TextButton")
                    fBtn.Size = UDim2.new(0.31, 0, 1, 0)
                    fBtn.BackgroundColor3 = bgColor
                    fBtn.Text = text
                    fBtn.TextColor3 = textColor
                    fBtn.Font = Enum.Font.GothamBold
                    fBtn.TextSize = 13
                    fBtn.ZIndex = 101
                    fBtn.Parent = footerFrame
                    local fCorner = Instance.new("UICorner")
                    fCorner.CornerRadius = UDim.new(0, 8)
                    fCorner.Parent = fBtn
                    return fBtn
                end

                local btnDefault = createFooterBtn("Default", Color3.fromRGB(35, 35, 35), Color3.fromRGB(255, 255, 255))
                local btnClear = createFooterBtn("Clear", Color3.fromRGB(35, 35, 35), Color3.fromRGB(255, 255, 255))
                local btnSelectAll = createFooterBtn("Select all", Color3.fromRGB(80, 180, 255), Color3.fromRGB(15, 15, 15)) -- Cyan button

                local optionButtons = {}

                local function refreshOptionUI()
                    for optText, data in pairs(optionButtons) do
                        if selectedOptions[optText] then
                            data.Button.BackgroundColor3 = Color3.fromRGB(40, 60, 80) -- Dark blue selected
                            data.Button.UIStroke.Color = Color3.fromRGB(80, 180, 255)
                            data.Check.Visible = true
                        else
                            data.Button.BackgroundColor3 = Color3.fromRGB(25, 25, 25) -- Dark unselected
                            data.Button.UIStroke.Color = Color3.fromRGB(45, 45, 45)
                            data.Check.Visible = false
                        end
                    end
                    updateValText()
                    if callback then
                        local selectedList = {}
                        for k, v in pairs(selectedOptions) do
                            if v then table.insert(selectedList, k) end
                        end
                        callback(selectedList)
                    end
                end

                -- Generate Options
                for _, opt in ipairs(options) do
                    local optBtn = Instance.new("TextButton")
                    optBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                    optBtn.Text = ""
                    optBtn.ZIndex = 101
                    optBtn.Parent = scroll

                    local obCorner = Instance.new("UICorner")
                    obCorner.CornerRadius = UDim.new(0, 8)
                    obCorner.Parent = optBtn
                    
                    local obStroke = Instance.new("UIStroke")
                    obStroke.Color = Color3.fromRGB(45, 45, 45)
                    obStroke.Thickness = 1
                    obStroke.Parent = optBtn

                    local optTxt = Instance.new("TextLabel")
                    optTxt.Size = UDim2.new(1, -30, 1, 0)
                    optTxt.Position = UDim2.new(0, 10, 0, 0)
                    optTxt.BackgroundTransparency = 1
                    optTxt.Text = opt
                    optTxt.TextColor3 = Color3.fromRGB(240, 240, 240)
                    optTxt.Font = Enum.Font.GothamBold
                    optTxt.TextSize = 12
                    optTxt.TextXAlignment = Enum.TextXAlignment.Left
                    optTxt.TextTruncate = Enum.TextTruncate.AtEnd
                    optTxt.ZIndex = 101
                    optTxt.Parent = optBtn

                    local checkIcon = Instance.new("ImageLabel")
                    checkIcon.Size = UDim2.new(0, 14, 0, 14)
                    checkIcon.Position = UDim2.new(1, -22, 0.5, -7)
                    checkIcon.BackgroundTransparency = 1
                    checkIcon.Image = "rbxassetid://10723358141" -- Standard Check Icon
                    checkIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                    checkIcon.Visible = false
                    checkIcon.ZIndex = 101
                    checkIcon.Parent = optBtn

                    optionButtons[opt] = {Button = optBtn, Text = optTxt, Check = checkIcon, UIStroke = obStroke}

                    optBtn.MouseButton1Click:Connect(function()
                        selectedOptions[opt] = not selectedOptions[opt]
                        refreshOptionUI()
                    end)
                end

                searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local query = string.lower(searchBox.Text)
                    for optText, data in pairs(optionButtons) do
                        if string.find(string.lower(optText), query) then
                            data.Button.Visible = true
                        else
                            data.Button.Visible = false
                        end
                    end
                end)

                btnSelectAll.MouseButton1Click:Connect(function()
                    for optText, data in pairs(optionButtons) do
                        if data.Button.Visible then selectedOptions[optText] = true end
                    end
                    refreshOptionUI()
                end)

                btnClear.MouseButton1Click:Connect(function()
                    for optText, data in pairs(optionButtons) do
                        if data.Button.Visible then selectedOptions[optText] = false end
                    end
                    refreshOptionUI()
                end)

                btnDefault.MouseButton1Click:Connect(function()
                    for optText, data in pairs(optionButtons) do selectedOptions[optText] = false end
                    if type(defaultOptions) == "table" then
                        for _, v in ipairs(defaultOptions) do selectedOptions[v] = true end
                    elseif type(defaultOptions) == "string" then
                        selectedOptions[defaultOptions] = true
                    end
                    refreshOptionUI()
                end)

                local function closeOverlay()
                    local tw = TweenService:Create(overlay, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Position = UDim2.new(0, 480, 0, 40)})
                    tw:Play()
                    tw.Completed:Connect(function() overlay:Destroy() end)
                end
                
                closeBtn.MouseButton1Click:Connect(closeOverlay)
                refreshOptionUI()
            end)
        end

        HD.createToggle = function(t, d, c)
            createDivider()
            createToggle(pageName, t, d, c, contentArea)
            end
        
        HD.createCustomButton = function(t, d, c, isLocked)
            createDivider()
            createCustomButton(pageName, t, d, c, isLocked, contentArea)
        end
        
HD.createDoubleCube = function(opts)

    local topSpace = Instance.new("Frame")
    topSpace.Size = UDim2.new(1, 0, 0, 5) 
    topSpace.BackgroundTransparency = 1
    topSpace.Parent = contentArea


    createDoubleCubeUI(contentArea, opts)


    local bottomSpace = Instance.new("Frame")
    bottomSpace.Size = UDim2.new(1, 0, 0, 5) 
    bottomSpace.BackgroundTransparency = 1
    bottomSpace.Parent = contentArea
end
        
HD.createOneRectangle = function(opts)
    local topSpace = Instance.new("Frame")
    topSpace.Size = UDim2.new(1, 0, 0, 5) 
    topSpace.BackgroundTransparency = 1
    topSpace.Parent = contentArea


    createOneRectangleUI(contentArea, opts)


    local bottomSpace = Instance.new("Frame")
    bottomSpace.Size = UDim2.new(1, 0, 0, 5)
    bottomSpace.BackgroundTransparency = 1
    bottomSpace.Parent = contentArea
end
        
        HD.createSlider = function(t, min, max, default, callback)
            createDivider()
            createSlider(pageName, t, min, max, default, callback, contentArea)
        end
    end
end

local RS = game:GetService("ReplicatedStorage")



local function fireReliable(remoteName, label, ...)
    local modules  = RS:FindFirstChild("modules")
    local packet   = modules and modules:FindFirstChild("Packet")
    local reliable = packet and packet:FindFirstChild("Reliable")

    if not reliable then
        notify("IOHUB", "Reliable remote not found!", 3)
        return false
    end

    local args = {...}
    local ok, err = pcall(function()
        if #args > 0 then
            reliable:FireServer(remoteName, table.unpack(args))
        else
            reliable:FireServer(remoteName)
        end
    end)

    if ok then
        return true
    else
        notify("IOHUB", "FireServer error: " .. tostring(err), 3)
        return false
    end
end

local function getObjectPos(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then
        return obj.Position
    end
    if obj:IsA("Model") then
        local ok, cf = pcall(function() return obj:GetPivot() end)
        if ok and cf then return cf.Position end
        local ok2, cf2 = pcall(function()
            local c = obj:GetBoundingBox()
            return c
        end)
        if ok2 and cf2 then return cf2.Position end
    end
    return nil
end

-- Helper para sa proximity prompt fire
local function firePrompt(prompt, label)
    if not prompt then
        notify("Error", (label or "Prompt") .. " not found!", 3, "error")
        return false
    end

    local oldLOS  = prompt.RequiresLineOfSight
    local oldDist = prompt.MaxActivationDistance
    pcall(function()
        prompt.RequiresLineOfSight   = false
        prompt.MaxActivationDistance = 100
    end)

    local ok, err = pcall(function()
        if typeof(fireproximityprompt) == "function" then
            fireproximityprompt(prompt)
        else
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration > 0 and prompt.HoldDuration or 0.5)
            prompt:InputHoldEnd()
        end
    end)

    pcall(function()
        if prompt and prompt.Parent then
            prompt.RequiresLineOfSight   = oldLOS
            prompt.MaxActivationDistance = oldDist
        end
    end)

    if ok then
        return true
    else
        notify("Prompt Error", tostring(err), 3, "error")
        return false
    end
end


local CoreGui   = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local function getContainer(name)
    local c = CoreGui:FindFirstChild(name)
    if not c then
        c = Instance.new("Folder")
        c.Name = name
        c.Parent = CoreGui
    end
    return c
end

local function addESPModel(model, container, color)
    if not model or not container then return end
    color = color or Color3.fromRGB(255, 100, 100)

    if not (model:IsA("Model") or model:IsA("BasePart")) then return end


    if not model:FindFirstChild("IOHUB_ESP_HL") then
        local hl = Instance.new("Highlight")
        hl.Name = "IOHUB_ESP_HL"
        hl.FillColor = color
        hl.FillTransparency = 0.5
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.OutlineTransparency = 0
        hl.Parent = model
    end


    local anchor
    if model:IsA("BasePart") then
        anchor = model
    else
        anchor = model.PrimaryPart
            or model:FindFirstChild("Hitbox")
            or model:FindFirstChild("HumanoidRootPart")
            or model:FindFirstChildWhichIsA("BasePart")
    end

    if anchor then

        local exists = false
        for _, bb in ipairs(container:GetChildren()) do
            if bb:IsA("BillboardGui") and bb.Adornee == anchor then
                exists = true
                break
            end
        end

        if not exists then
            local bb = Instance.new("BillboardGui")
            bb.Size = UDim2.new(0, 200, 0, 26)
            bb.AlwaysOnTop = true
            bb.ExtentsOffset = Vector3.new(0, 2.5, 0)
            bb.Adornee = anchor
            bb.Parent = container

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = model.Name
            lbl.TextColor3 = color
            lbl.TextSize = 14
            lbl.Font = Enum.Font.SourceSansBold
            lbl.TextStrokeTransparency = 0
            lbl.Parent = bb
        end
    end
end

local function addESPFolder(folder, container, color)
    if not folder or not container then return end
    for _, child in ipairs(folder:GetChildren()) do
        if child:IsA("Folder") then
            addESPFolder(child, container, color)
        else
            addESPModel(child, container, color)
        end
    end
end

local function removeESPFromModel(model)
    if not model then return end
    local hl = model:FindFirstChild("IOHUB_ESP_HL")
    if hl then pcall(function() hl:Destroy() end) end
    for _, d in ipairs(model:GetDescendants()) do
        if d.Name == "IOHUB_ESP_HL" then
            pcall(function() d:Destroy() end)
        end
    end
end

local function removeESPFromFolder(folder)
    if not folder then return end
    for _, child in ipairs(folder:GetChildren()) do
        if child:IsA("Folder") then
            removeESPFromFolder(child)
        else
            removeESPFromModel(child)
        end
    end
end


createSidebarTab("Main", "shield")
createSidebarTab("Section 1", "house")
createSidebarTab("Section 2", "house")
createSidebarTab("Section 3", "house")
createSidebarTab("Section 4", "house")
createSidebarTab("Section 5", "house")
createSidebarTab("Section 6", "house")
createLeftUnderPanel("Setting", "wrench") 
createLeftUnderPanel("Global Chat", "rbxassetid://83881670383280") -- Palitan mo ng tamang chat icon name






local MainTab = {}
CreateHeaderDropdown("Main", "Safety", "shield")(MainTab)

local YenTab = {}
CreateHeaderDropdown("Main", "Yen", "circle-dollar")(YenTab)

local S1Tab = {}
CreateHeaderDropdown("Section 1", "Heart & Chase", "layout")(S1Tab)

local S11Tab = {}
CreateHeaderDropdown("Section 1", "Twisted Labyrinth", "layout")(S11Tab)

local S2Tab = {}
CreateHeaderDropdown("Section 2", "Cave", "layout")(S2Tab)

local S22Tab = {}
CreateHeaderDropdown("Section 2", "Dodomeki Chase", "layout")(S22Tab)

local S3Tab = {}
CreateHeaderDropdown("Section 3", "Twisted Lake", "layout")(S3Tab)

local S33Tab = {}
CreateHeaderDropdown("Section 3", "Uchiumi Residence", "layout")(S33Tab)

local S4Tab = {}
CreateHeaderDropdown("Section 4", "The Train Station", "layout")(S4Tab)

local S44Tab = {}
CreateHeaderDropdown("Section 4", "Abandoned Village", "layout")(S44Tab)

local S444Tab = {}
CreateHeaderDropdown("Section 4", "Rotten and Forgotten", "layout")(S444Tab)

local S5Tab = {}
CreateHeaderDropdown("Section 5", "Yurei's Morie", "layout")(S5Tab)

local S55Tab = {}
CreateHeaderDropdown("Section 5", "Yurei's Arena", "layout")(S55Tab)

local S6Tab = {}
CreateHeaderDropdown("Section 6", "Throne Of Jigoku", "layout")(S6Tab)





local GamePlayTab = {}
CreateHeaderDropdown("Setting", "Game Play", "")(GamePlayTab)

local GraphicsTab = {}
CreateHeaderDropdown("Setting", "Graphics", "")(GraphicsTab)

local GlobalChatTab = {}
CreateHeaderDropdown("Global Chat", "Global Chat", "message-square")(GlobalChatTab)


switchTab("Main")

-- ====================================================================
-- YEN PATH RESOLVER (Bagong path: MimicCurrencySpawns | Old: Yen)
-- ====================================================================
local function getYenItems()
    local items = {}
    local seen = {}

    -- 🔍 Priority 1: Bagong path (MimicCurrencySpawns)
    local mcs = workspace:FindFirstChild("MimicCurrencySpawns")
    if mcs then
        -- Baka may "Yen" subfolder sa loob, o direkta ang YenCoin
        local yenSub = mcs:FindFirstChild("Yen")
        local scanContainer = yenSub or mcs
        for _, child in ipairs(scanContainer:GetChildren()) do
            if not seen[child] and (child.Name == "YenCoin" or string.find(string.lower(child.Name), "yen")) then
                seen[child] = true
                table.insert(items, child)
            end
        end
    end

    -- 🔍 Priority 2 (Fallback): Lumang path (Yen folder)
    local yenFolder = workspace:FindFirstChild("Yen")
    if yenFolder then
        for _, child in ipairs(yenFolder:GetChildren()) do
            if not seen[child] and (child.Name == "YenCoin" or string.find(string.lower(child.Name), "yen")) then
                seen[child] = true
                table.insert(items, child)
            end
        end
    end

    return items
end
-- ====================================================================
-- 1. DECLARE VARIABLE (Para hindi mag-error sa simula)
-- ====================================================================
_G.YenDetectActive = false

-- ====================================================================
-- 2. YEN DOUBLE CUBE (With MAX Support & Lag Prevention)
-- ====================================================================
YenTab.createDoubleCube({
    Left = {
        Icon     = "rbxassetid://87106715212007", 
        Label    = "MY YEN",
        TextColor = Color3.fromRGB(255, 197, 116),
        GetValue = function()
            -- 🛑 KAPAG NAKA-OFF, WAG MAG-SCAN
            if not _G.YenDetectActive then return "-" end 

            local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
            local yenGui = pg and pg:FindFirstChild("Yen")
            local popout = yenGui and yenGui:FindFirstChild("Popout")
            local container = popout and popout:FindFirstChild("Container")
            local textContainer = container and container:FindFirstChild("TextContainer")
            local textLabel = textContainer and textContainer:FindFirstChild("Text")

            if textLabel and (textLabel:IsA("TextLabel") or textLabel:IsA("TextButton")) then
                if string.find(string.upper(textLabel.Text), "MAX") then
                    return "MAX"
                end
                return tonumber((textLabel.Text:gsub("[^%d]", ""))) or 0
            end
            return 0
        end
    },
    Right = {
    Icon     = "rbxassetid://87106715212007", 
    Label    = "SEC YEN",
    TextColor = Color3.fromRGB(255, 197, 116),
    GetValue = function()
        if not _G.YenDetectActive then return "-" end 
        return #getYenItems()   -- ✅ Gagamit na ng bagong path
    end
}
})

-- ====================================================================
-- 3. DETECT YEN STATS TOGGLE (Nasa ibaba na ng DoubleCube)
-- ====================================================================
YenTab.createToggle("Show Yen Count", "Enable to show Yen count & Wallet (prevents lag)", function(state)
    _G.YenDetectActive = state
    
    if not state then
        notify("Info", "Show Yen : OFF", 2, "info")
        return
    end
    
    notify("Success", "Show Yen : ON", 2, "success")
    
end)


-- ====================================================================
-- 4. ESP YEN (Gold Highlight + Name + Distance Tracker)
-- ====================================================================
local YenContainerName = "IOHUB_Yen_ESP"

local function addYenESPModel(yenItem, container, color)
    if not yenItem or not container then return end
    if not (yenItem:IsA("Model") or yenItem:IsA("BasePart")) then return end

    -- 1. Highlight
    if not yenItem:FindFirstChild("IOHUB_ESP_HL") then
        local hl = Instance.new("Highlight")
        hl.Name = "IOHUB_ESP_HL"
        hl.FillColor = color
        hl.FillTransparency = 0.4
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.OutlineTransparency = 0
        hl.Parent = yenItem
    end

    -- 2. Billboard + Name Label
    local anchor = yenItem:IsA("BasePart") and yenItem or yenItem.PrimaryPart or yenItem:FindFirstChildWhichIsA("BasePart")
    if anchor then
        local exists = false
        for _, bb in ipairs(container:GetChildren()) do
            if bb:IsA("BillboardGui") and bb.Adornee == anchor then
                exists = true
                break
            end
        end

        if not exists then
            local bb = Instance.new("BillboardGui")
            bb.Name = "YenESP_" .. yenItem.Name
            bb.Size = UDim2.new(0, 150, 0, 40)
            bb.AlwaysOnTop = true
            bb.ExtentsOffset = Vector3.new(0, 2, 0)
            bb.Adornee = anchor
            bb.Parent = container
            bb.MaxDistance = 10000

            local lbl = Instance.new("TextLabel")
            lbl.Name = "YenLabel"
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = "💰 Yen" 
            lbl.TextColor3 = color
            lbl.TextSize = 14
            lbl.Font = Enum.Font.SourceSansBold
            lbl.TextStrokeTransparency = 0
            lbl.Parent = bb
        end
    end
end

YenTab.createToggle("Yen ESP", "Highlights scattered Yen items", function(state)
    _G.YenESP_Active = state
    local container = getContainer(YenContainerName)
    local COLOR = Color3.fromRGB(255, 215, 0)

    if state then
        for _, yen in ipairs(getYenItems()) do   -- ✅ Bagong path
            addYenESPModel(yen, container, COLOR)
        end

        task.spawn(function()
            while _G.YenESP_Active do
                task.wait(1)
                if not _G.YenESP_Active then break end
                for _, yen in ipairs(getYenItems()) do   -- ✅ Bagong path
                    addYenESPModel(yen, container, COLOR)
                end
            end
        end)

        notify("Success", "Yen ESP: ON", 2, "success")
    else
        -- Linisin ang HL kahit saan man naka-parent ang Yen
        for _, yen in ipairs(getYenItems()) do
            local hl = yen:FindFirstChild("IOHUB_ESP_HL")
            if hl then pcall(function() hl:Destroy() end) end
        end
        -- Fallback clean sa old folder kung may natira
        local oldFolder = workspace:FindFirstChild("Yen")
        if oldFolder then
            for _, yen in ipairs(oldFolder:GetChildren()) do
                local hl = yen:FindFirstChild("IOHUB_ESP_HL")
                if hl then pcall(function() hl:Destroy() end) end
            end
        end
        container:ClearAllChildren()
        notify("Info", "Yen ESP: OFF", 2, "info")
    end
end)


YenTab.createToggle("Yen Show Studs", "Shows live distance (studs) for every Yen", function(state)
    _G.YenDistance_Active = state
    local container = getContainer(YenContainerName)

    if state then
        notify("Success", "Yen Studs Tracker: ON", 2, "success")

        task.spawn(function()
            while _G.YenDistance_Active do
                task.wait(0.1)
                if not _G.YenDistance_Active then break end
                
                if not _G.YenESP_Active then continue end 

                -- [INAYOS] Ginawang Player imbes na player
                local myChar = Player.Character or localPlayer.Character
                local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
                
                if myRoot then
                    for _, gui in ipairs(container:GetChildren()) do
                        if gui:IsA("BillboardGui") then
                            local lbl = gui:FindFirstChild("YenLabel")
                            local adornee = gui.Adornee
                            
                            if lbl and adornee and adornee.Parent then
                                local distance = math.floor((myRoot.Position - adornee.Position).Magnitude)
                                lbl.Text = "💰 Yen [" .. distance .. "s]"
                            end
                        end
                    end
                end
            end
        end)
    else
        for _, gui in ipairs(container:GetChildren()) do
            if gui:IsA("BillboardGui") then
                local lbl = gui:FindFirstChild("YenLabel")
                if lbl then
                    lbl.Text = "💰 Yen"
                end
            end
        end
        notify("Info", "Yen Studs Tracker: OFF", 2, "info")
    end
end)






_G.IsCollectingYen = false 


YenTab.createCustomButton("Auto Collect Yen", "", function()

    if _G.IsCollectingYen then
        _G.IsCollectingYen = false
        notify("IOHUB", "Auto Collect Yen: STOPPED", 2, "info")
        return
    end
    

    _G.IsCollectingYen = true
    notify("IOHUB", "Auto Collect Yen: STARTED", 2, "success")

    task.spawn(function()
    local emptyScans = 0

    while _G.IsCollectingYen do
        local found = false
        local char = Player.Character or localPlayer.Character
        local rootPart = char and char:FindFirstChild("HumanoidRootPart")

        if rootPart then
            for _, child in ipairs(getYenItems()) do   -- ✅ Bagong path
                if not _G.IsCollectingYen then break end

                local prompt = child:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt and prompt.Enabled then
                    found = true
                    emptyScans = 0

                    local basePart = child:IsA("BasePart") and child or child:FindFirstChildWhichIsA("BasePart")
                    if basePart then
                        rootPart.CFrame = basePart.CFrame + Vector3.new(0, 3, 0)
                        task.wait(0.2)
                        prompt.HoldDuration = 0
                        fireproximityprompt(prompt)
                        task.wait(0.4)
                    end
                    break
                end
            end
        end

        if not found then
            emptyScans = emptyScans + 1
            if emptyScans >= 2 then
                _G.IsCollectingYen = false
                notify("IOHUB", "Auto Collect: Stopped (No Yen Found)", 2, "warning")
                break
            else
                task.wait(1)
            end
        end
    end
end)
end)







-- ============================================================
-- MAIN TAB → GRIN DEMON ESP & AUTO FREE
-- ============================================================

-- Helper 1: Create Highlight Effect
local function createHighlightOnInstance(target)
    if not target then return end
    if target:FindFirstChild("CustomDemonESP") or (target.Parent and target.Parent:FindFirstChild("CustomDemonESP")) then 
        return 
    end
    local highlight = Instance.new("Highlight")
    highlight.Name = "CustomDemonESP"
    highlight.FillColor = Color3.fromRGB(255, 0, 0)
    highlight.FillTransparency = 0.4
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    
    if target:IsA("Model") then
        highlight.Parent = target
    else
        highlight.Parent = target.Parent or target
    end
end

-- Helper 2: Simultaneous ESP Scanner
local function updateSimultaneousESP(enable)
    local maze = workspace:FindFirstChild("Section1") and workspace.Section1:FindFirstChild("Maze")
    
    if not enable then
        if maze then
            for _, v in ipairs(maze:GetDescendants()) do
                if v.Name == "CustomDemonESP" then v:Destroy() end
            end
        end
        return
    end
    
    if maze then
        local normalDemon = maze:FindFirstChild("GrinDemon")
        if normalDemon then
            local hitbox = normalDemon:FindFirstChild("Hitbox")
            if hitbox then createHighlightOnInstance(hitbox) else createHighlightOnInstance(normalDemon) end
        end
        
        local nmDemon = maze:FindFirstChild("GrinDemonNM")
        if nmDemon then
            local hitbox = nmDemon:FindFirstChild("Hitbox")
            if hitbox then createHighlightOnInstance(hitbox) else createHighlightOnInstance(nmDemon) end
        end
    end
end

-- Toggle 1: Esp GrinDemon
local espConnection = nil

S11Tab.createToggle("Esp GrinDemon", "Show Highlights for GrinDemon & GrinDemonNM", function(state)
    if state then
        if espConnection then espConnection:Disconnect() end
        espConnection = RunService.RenderStepped:Connect(function()
            updateSimultaneousESP(true)
        end)
        notify("ESP GrinDemon", "Enabled", 2, "success")
    else
        if espConnection then
            espConnection:Disconnect()
            espConnection = nil
        end
        updateSimultaneousESP(false)
        notify("ESP GrinDemon", "Disabled", 2, "info")
    end
end)

-- Toggle 2: Auto Free Yourself
local autoFreeActive = false
local freeTask = nil

MainTab.createToggle("Auto Free Yourself", "Automatically Click Free Yourself (QTE)", function(state)
    autoFreeActive = state
    
    if autoFreeActive then
        notify("Auto Free", "Enabled", 2, "success")
        
        freeTask = task.spawn(function()
            while autoFreeActive do
                local replicatedStorage = game:GetService("ReplicatedStorage")
                local packages = replicatedStorage:FindFirstChild("Packages")
                local packet = packages and packages:FindFirstChild("Packet")
                local packetFunc = packet and packet:FindFirstChild("PacketFunction")
                
                if packetFunc and packetFunc:IsA("RemoteFunction") then
                    pcall(function()
                        packetFunc:InvokeServer(
                            0,
                            {
                                ["__args"] = {},
                                ["__tree"] = {
                                    [1] = "QuickTimeService",
                                    [2] = "Clicked"
                                },
                                ["__callType"] = 0
                            }
                        )
                    end)
                end
                
                task.wait(0.1) -- Bilis ng click loop
            end
        end)
    else
        notify("Auto Free", "Disabled", 2, "info")
        autoFreeActive = false
        if freeTask then
            task.cancel(freeTask)
            freeTask = nil
        end
    end
end)


-- ============================================================
-- SECTION 1 → PUZZLE & CHASE BUTTONS
-- ============================================================

S1Tab.createCustomButton("Auto Spin (Bypass Heart Quest)", "Fire SpinModel Prompt 14 times", function()
    local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    notify("Auto Spin", "Teleporting to Spin...", 2, "info")
    character:PivotTo(CFrame.new(-71.821, 49.343, 9.392))
    task.wait(0.5)
    
    local puzzleModel = workspace:FindFirstChild("Section1") 
        and workspace.Section1:FindFirstChild("Puzzle") 
        and workspace.Section1.Puzzle:FindFirstChild("SpinModel")
        
    local prompt = puzzleModel and puzzleModel:FindFirstChild("ProximityPrompt")
    
    if prompt then
        for i = 1, 14 do
            pcall(function() fireproximityprompt(prompt) end)
            task.wait(0.5)
        end
        notify("Auto Spin", "Spin Complete", 3, "success")
    else
        notify("Auto Spin", "Spin Prompt Not Found", 3, "error")
    end
end)


S1Tab.createCustomButton("Chase 1 Start", "Teleport to GrinDemon Chase Start", function()
    local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    
    if rootPart then
        character:PivotTo(CFrame.new(-265.143, 53.611, -32.770))
        notify("Chase 1", "Teleported to Start", 2, "info")
    else
        notify("Error", "Character not found!", 2, "error")
    end
end)


S1Tab.createCustomButton("Chase 1 End", "Teleport to Chase End", function()
    local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    
    if rootPart then
        character:PivotTo(CFrame.new(-101.210, 20.456, -395.666))
        notify("Chase 1", "Wait GrinDemon Chase End", 3, "warning")
    else
        notify("Error", "Character not found!", 2, "error")
    end
end)




-- ============================================================
-- SECTION 1 → AUTO COLLECT & CRAFT (Loop until complete)
-- ============================================================
local isAutoCraftRunning = false

S11Tab.createCustomButton("Auto Collect & Craft", "Loops collection until 2 Sticks & 1 Cloth are obtained, then crafts.", function()
    if isAutoCraftRunning then
        notify("Auto Craft", "Currently running, please wait...", 2, "info")
        return
    end

    isAutoCraftRunning = true
    notify("Auto Craft", "Started! Collecting until complete...", 3, "success")

    task.spawn(function()
        local Players = game:GetService("Players")
        local LocalPlayer = Players.LocalPlayer
        
        local holeCFrames = {
            CFrame.new(-59.096, 25.471, -596.931),
            CFrame.new(-25.330, 25.471, -463.755),
            CFrame.new(37.675, 25.471, -565.439),
            CFrame.new(-13.501, 25.471, -758.526),
            CFrame.new(-38.726, 25.471, -869.459),
            CFrame.new(-180.032, 25.471, -750.073)
        }
        local craftCFrame = CFrame.new(-214.153, 25.471, -734.088)

        -- Helpers
        local function instantTeleport(targetCFrame)
            local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            if character then
                character:PivotTo(targetCFrame)
                local hrp = character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end
                task.wait(0.3) 
            end
        end

        local function getClosestPromptInFolder(folderPath)
            local character = LocalPlayer.Character
            if not character or not character:FindFirstChild("HumanoidRootPart") then return nil end
            local hrp = character.HumanoidRootPart
            if not folderPath then return nil end
            
            local closestPrompt = nil
            local shortestDistance = math.huge
            for _, v in ipairs(folderPath:GetDescendants()) do
                if v:IsA("ProximityPrompt") then
                    local parentPart = v.Parent
                    if parentPart and parentPart:IsA("BasePart") then
                        local distance = (hrp.Position - parentPart.Position).Magnitude
                        if distance < shortestDistance then
                            shortestDistance = distance
                            closestPrompt = v
                        end
                    end
                end
            end
            return closestPrompt
        end

        local function hasAllItems()
            local char = LocalPlayer.Character
            local bp = LocalPlayer:FindFirstChild("Backpack")
            local stickCount = 0
            local clothCount = 0

            -- Check equipped tools
            if char then
                for _, item in ipairs(char:GetChildren()) do
                    if item.Name == "Stick" and item:IsA("Tool") then stickCount = stickCount + 1 end
                    if item.Name == "Cloth" and item:IsA("Tool") then clothCount = clothCount + 1 end
                end
            end
            
            -- Check backpack
            if bp then
                for _, item in ipairs(bp:GetChildren()) do
                    if item.Name == "Stick" and item:IsA("Tool") then stickCount = stickCount + 1 end
                    if item.Name == "Cloth" and item:IsA("Tool") then clothCount = clothCount + 1 end
                end
            end

            return (stickCount >= 2 and clothCount >= 1)
        end

        local function hideCraftingGui()
            local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
            if playerGui then
                local craftingGui = playerGui:FindFirstChild("Crafting")
                if craftingGui then
                    if craftingGui:IsA("ScreenGui") then
                        craftingGui.Enabled = false
                    end
                    for _, child in ipairs(craftingGui:GetDescendants()) do
                        if child:IsA("GuiObject") then
                            child.Visible = false
                        end
                    end
                end
            end
        end

        -- ==========================================
        -- 1. COLLECT LOOP (Hangga't hindi kumpleto)
        -- ==========================================
        local mazeFolder = workspace:FindFirstChild("Section1") and workspace.Section1:FindFirstChild("Maze")
        local holesFolder = mazeFolder and mazeFolder:FindFirstChild("Holes")

        while isAutoCraftRunning do
            -- Check kung kumpleto na ba
            if hasAllItems() then
                notify("Auto Craft", "✅ Materials Complete (2 Sticks, 1 Cloth)!", 2, "success")
                break -- Lumabas sa loop at mag-proceed sa craft
            end

            notify("Auto Craft", "Collecting materials...", 1.5, "info")
            
            for i, cframe in ipairs(holeCFrames) do
                if not isAutoCraftRunning then break end
                
                -- Check ulit bago pumunta sa susunod na butas
                if hasAllItems() then break end 

                instantTeleport(cframe)
                task.wait(0.2) 
                
                local prompt = getClosestPromptInFolder(holesFolder)
                if prompt then
                    pcall(function() fireproximityprompt(prompt) end)
                    task.wait(0.3)
                end
            end
            
            -- Kung natapos lahat ng butas at wala pa rin, uulitin niya ang loop
            task.wait(0.5) 
        end

        -- ==========================================
        -- 2. CRAFTING SEQUENCE
        -- ==========================================
        if not isAutoCraftRunning then 
            isAutoCraftRunning = false
            return 
        end

        notify("Auto Craft", "Proceeding to Craft Station...", 2, "info")
        
        -- 🔥 I-HIDE AGAD ANG GUI BAGO MAG-TELEPORT PARA HINDI MAG-OVERLAP
        hideCraftingGui()

        instantTeleport(craftCFrame)
        task.wait(0.4)
        
        local craftingFolder = mazeFolder and mazeFolder:FindFirstChild("Crafting")
        local craftPrompt = getClosestPromptInFolder(craftingFolder)
        
        if craftPrompt then
            -- Fire prompt
            pcall(function() fireproximityprompt(craftPrompt) end)
            task.wait(0.2)

            -- I-disable muli ang GUI (base sa request mo na i-disable bago i-fire ang remote)
            hideCraftingGui()

            -- Fire Remote Event
            pcall(function()
                local replicatedStorage = game:GetService("ReplicatedStorage")
                local packages = replicatedStorage:FindFirstChild("Packages")
                local packet = packages and packages:FindFirstChild("Packet")
                local packetFunc = packet and packet:FindFirstChild("PacketFunction")
                
                if packetFunc and packetFunc:IsA("RemoteFunction") then
                    packetFunc:InvokeServer(0, {
                        ["__args"] = {},
                        ["__tree"] = { [1] = "CraftingService", [2] = "Interact" },
                        ["__callType"] = 0,
                    })
                end
            end)
            
            notify("Auto Craft", "✅ Crafted successfully!", 3, "success")
        else
            notify("Auto Craft", "❌ Craft prompt not found!", 3, "error")
        end

        -- Tapos na
        isAutoCraftRunning = false
        notify("Auto Craft", "Sequence finished.", 3, "info")
    end)
end)


-- ============================================================
-- SECTION 1 → AUTO FIRE TORCH X AUTO THROW (Exact Standalone)
-- ============================================================
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

local function getClosestPrompt(folder)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not folder then return nil end

    local closest = nil
    local shortestDist = math.huge
    for _, desc in ipairs(folder:GetDescendants()) do
        if desc:IsA("ProximityPrompt") then
            local part = desc.Parent
            if part and part:IsA("BasePart") then
                local dist = (hrp.Position - part.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    closest = desc
                end
            end
        end
    end
    return closest
end

local isRunning = false

S11Tab.createCustomButton("Auto Fire Torch X Auto Throw", "Equips Torch, Lights Fire, Locks GrinDemon, Throws, & Returns", function()
    if isRunning then
        notify("Auto Fire", "Status: Currently Running...", 2, "warning")
        return
    end

    isRunning = true
    notify("Auto Fire", "Status: Starting...", 2, "info")

    task.spawn(function()
        local char = player.Character or player.CharacterAdded:Wait()
        local hrp = char:WaitForChild("HumanoidRootPart")
        local humanoid = char:WaitForChild("Humanoid")
        local backpack = player:FindFirstChild("Backpack")

        local fireCFrame = CFrame.new(-185.657, 25.471, -799.441)
        local craftCFrame = CFrame.new(-214.153, 25.471, -734.088)

        -- EQUIP TORCH
        notify("Auto Fire", "Status: Equipping Torch...", 2, "info")
        local torch = char:FindFirstChild("Torch") or (backpack and backpack:FindFirstChild("Torch"))
        if torch and torch:IsA("Tool") then
            humanoid:EquipTool(torch)
            task.wait(0.5)
        end

        -- TELEPORT TO FIRE
        notify("Auto Fire", "Status: Teleporting to Fire...", 2, "info")
        char:PivotTo(fireCFrame)
        hrp.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.5)

        -- FIRE PROMPT (FIX: Force HoldDuration = 0)
        notify("Auto Fire", "Status: Lighting Fire...", 2, "info")
        local maze = Workspace:FindFirstChild("Section1") and Workspace.Section1:FindFirstChild("Maze")
        local craftingFolder = maze and maze:FindFirstChild("Crafting")
        local prompt = getClosestPrompt(craftingFolder)

        if prompt then
            local origHold = prompt.HoldDuration
            prompt.HoldDuration = 0 -- Force instant fire

            for i = 1, 3 do
                pcall(function() fireproximityprompt(prompt) end)
                task.wait(0.2)
            end

            prompt.HoldDuration = origHold
            notify("Auto Fire", "Status: Fire Lit! Waiting 3s...", 3, "warning")
        else
            notify("Auto Fire", "Status: Prompt not found!", 3, "error")
            isRunning = false
            return
        end

        task.wait(3)

        -- FIND TARGET
        notify("Auto Fire", "Status: Finding GrinDemon...", 2, "info")
        local targetHitbox = nil
        if maze then
            local hb1 = maze:FindFirstChild("GrinDemon") and maze.GrinDemon:FindFirstChild("Hitbox")
            local hb2 = maze:FindFirstChild("GrinDemonNM") and maze.GrinDemonNM:FindFirstChild("Hitbox")

            if hb1 and hb1.Position.Y <= 50 then
                targetHitbox = hb1
            elseif hb2 and hb2.Position.Y <= 50 then
                targetHitbox = hb2
            end
        end

        if targetHitbox then
            -- LOCK & THROW
            notify("Auto Fire", "Status: Locking & Throwing...", 2, "info")

            -- I-lock sa likod (3 studs)
            char:PivotTo(targetHitbox.CFrame * CFrame.new(0, 15, 15))
            hrp.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.2)

            -- AUTO LOOK
            pcall(function()
                local Controllers = require(game:GetService("ReplicatedStorage").Client.Controllers)
                if Controllers and Controllers.camera then
                    local cam = Workspace.CurrentCamera
                    local targetCFrame = CFrame.lookAt(cam.CFrame.Position, targetHitbox.Position)
                    local x, y, _ = targetCFrame:ToOrientation()
                    Controllers.camera:Enforce(Vector2.new(math.deg(x), math.deg(y)))
                end
            end)

            task.wait(0.2)

            -- FIRE THROW REMOTE
            local torchEventFolder = Workspace:FindFirstChild(player.Name) and Workspace[player.Name]:FindFirstChild("Torch")
            local remote = torchEventFolder and torchEventFolder:FindFirstChild("RemoteEvent")

            if remote then
                remote:FireServer(targetHitbox.CFrame)
                notify("Auto Fire", "Status: Thrown! Returning...", 2, "success")
            else
                notify("Auto Fire", "Status: Torch RemoteEvent not found!", 3, "error")
            end
        else
            notify("Auto Fire", "Status: Target not found (Y > 50)", 3, "error")
        end

        -- RETURN TO CRAFT
        task.wait(1)
        char:PivotTo(craftCFrame)
        hrp.AssemblyLinearVelocity = Vector3.zero

        notify("Auto Fire", "Status: Sequence complete!", 3, "success")
        isRunning = false
    end)
end)


-- ============================================================
-- SECTION 1 → GRINDEMON END (Trigger Cutscene)
-- ============================================================
S11Tab.createCustomButton("Teleport SwordCutscene Version", "Move to the Trigger Cutscene", function()
    local Players = game:GetService("Players")
    local localPlayer = Players.LocalPlayer
    local character = localPlayer and localPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")

    if rootPart then
        rootPart.CFrame = CFrame.new(-325.581, 15.389, -1113.815)
        notify("GrinDemon End", "Moved to Trigger Cutscene!", 2, "success")
    else
        notify("GrinDemon End", "HumanoidRootPart not found!", 3, "error")
    end
end)

-- ====================================================================
-- SECTION 2 TAB (S2Tab): SWORD CUTSCENE TOUCHINTEREST BUTTON
-- ====================================================================
S11Tab.createCustomButton("Touch SwordCutscene Version", "Triggers Section2.Cutscene.SwordCutscene.Trigger.TouchInterest", function()
    local function resolveSwordTriggerLocal_v2()
        local sec2 = workspace:FindFirstChild("Section2")
        local rootObj = sec2
            and sec2:FindFirstChild("Cutscene")
            and sec2.Cutscene:FindFirstChild("SwordCutscene")
            and sec2.Cutscene.SwordCutscene:FindFirstChild("Trigger")

        if not rootObj then return nil, nil end

        if rootObj:IsA("BasePart") then
            local ti = rootObj:FindFirstChildOfClass("TouchTransmitter") or rootObj:FindFirstChild("TouchInterest")
            return rootObj, ti
        elseif rootObj:IsA("TouchTransmitter") or rootObj.Name == "TouchInterest" then
            local p = rootObj.Parent
            if p and p:IsA("BasePart") then
                return p, rootObj
            end
        end

        for _, desc in ipairs(rootObj:GetDescendants()) do
            if desc:IsA("TouchTransmitter") or desc.Name == "TouchInterest" then
                local p = desc.Parent
                if p and p:IsA("BasePart") then
                    return p, desc
                end
            end
        end

        for _, desc in ipairs(rootObj:GetDescendants()) do
            if desc:IsA("BasePart") then
                return desc, nil
            end
        end

        return nil, nil
    end

    local Players = game:GetService("Players")
    local player = LocalPlayer or Players.LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp then
        notify("Sword Cutscene", "Character / HumanoidRootPart not found!", 2, "error")
        return
    end

    local part, touchInst = resolveSwordTriggerLocal_v2()
    if not part then
        notify("Sword Cutscene", "SwordCutscene.Trigger not found!", 2.5, "warning")
        return
    end

    local ok, err = pcall(function()
        if typeof(firetouchinterest) == "function" then
            firetouchinterest(hrp, part, 0)
            task.wait(0.05)
            firetouchinterest(hrp, part, 1)
        else
            local origCF = hrp.CFrame
            if char then
                char:PivotTo(part.CFrame)
            else
                hrp.CFrame = part.CFrame
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            task.wait(0.1)
            if char then
                char:PivotTo(origCF)
            else
                hrp.CFrame = origCF
            end
        end
    end)

    if ok then
        local msg = touchInst and "Triggered SwordCutscene TouchInterest!" or "Triggered SwordCutscene part!"
        notify("Sword Cutscene", msg, 2, "success")
    else
        notify("Sword Cutscene Error", tostring(err), 3, "error")
    end
end)





local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local autoSolveThread = nil

-- Mga default delay
local CLICK_DELAY = 0.05
local BEFORE_FIRE_DELAY = 1.2
local AFTER_CLEAR_DELAY = 0.6

local function getPacketFunction()
    local packetFunc = nil
    pcall(function()
        packetFunc = ReplicatedStorage.Packages.Packet.PacketFunction
    end)

    if not packetFunc then
        local pkgs = ReplicatedStorage:WaitForChild("Packages", 5)
        if pkgs then
            local pkt = pkgs:WaitForChild("Packet", 5)
            if pkt then
                packetFunc = pkt:WaitForChild("PacketFunction", 5)
            end
        end
    end

    return packetFunc
end

local function getNearestBell2()
    local player = Players.LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local bellsFolder = workspace:FindFirstChild("Section2") and workspace.Section2:FindFirstChild("Bells")
    if not bellsFolder then return nil end

    local nearestBell = nil
    local shortestDist = math.huge

    for _, bellModel in ipairs(bellsFolder:GetChildren()) do
        local targetBell = bellModel:FindFirstChild("2")
        if targetBell then
            local partToCheck = targetBell:FindFirstChild("Base") or targetBell:FindFirstChildWhichIsA("BasePart")
            if partToCheck then
                local dist = (hrp.Position - partToCheck.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    nearestBell = targetBell
                end
            end
        end
    end

    return nearestBell
end

local function extractPartsFromBell(bellObj)
    if not bellObj or not bellObj.Parent then return {} end

    local targetContainer = nil
    for _, child in ipairs(bellObj:GetChildren()) do
        if child:IsA("Folder") or child:IsA("Model") then
            if #child:GetChildren() >= 5 then
                targetContainer = child
                break
            end
        end
    end
    if not targetContainer then targetContainer = bellObj end

    local rawParts = {}
    for _, part in ipairs(targetContainer:GetChildren()) do
        if part:IsA("BasePart") then
            table.insert(rawParts, part)
        end
    end

    local sizeCounts = {}
    for _, part in ipairs(rawParts) do
        local szStr = tostring(part.Size)
        sizeCounts[szStr] = (sizeCounts[szStr] or 0) + 1
    end

    local targetSize = nil
    local maxCount = 0
    for sz, count in pairs(sizeCounts) do
        if count >= 5 and count > maxCount then
            maxCount = count
            targetSize = sz
        end
    end

    local parts = {}
    for _, part in ipairs(rawParts) do
        if targetSize and tostring(part.Size) == targetSize then
            table.insert(parts, part)
        elseif not targetSize and #rawParts <= 12 then
            if part.Name ~= "Base" and part.Name ~= "Model" then
                table.insert(parts, part)
            end
        end
    end
    if #parts == 0 then parts = rawParts end

    table.sort(parts, function(a, b)
        local posA, posB = a.Position, b.Position
        if math.abs(posA.Y - posB.Y) > 0.6 then
            return posA.Y > posB.Y
        else
            return posA.X < posB.X
        end
    end)

    local finalParts = {}
    for i = 1, math.min(9, #parts) do
        table.insert(finalParts, parts[i])
    end

    return finalParts
end

S2Tab.createToggle("Auto Solve Bell Puzzle", "Automatically Submit the Puzzle", function(state)
    if not state then
        if autoSolveThread then
            task.cancel(autoSolveThread)
            autoSolveThread = nil
        end
        return
    end

    if autoSolveThread then
        task.cancel(autoSolveThread)
        autoSolveThread = nil
    end

    autoSolveThread = task.spawn(function()
        local packetFunc = getPacketFunction()
        if not packetFunc then
            warn("[Auto Solve Bell Puzzle] PacketFunction not found!")
            return
        end

        local currentBell = nil
        local activeParts = {}

        local function syncNearestBell()
            local nearest = getNearestBell2()
            if not nearest then
                currentBell = nil
                activeParts = {}
                return false
            end

            if nearest ~= currentBell or #activeParts == 0 then
                currentBell = nearest
                activeParts = extractPartsFromBell(currentBell)
            end

            return #activeParts > 0
        end

        local function recordHints()
            local recordedParts = {}
            local activeNeonPart = nil

            while true do
                local prevBell = currentBell
                local ready = syncNearestBell()

                if prevBell ~= nil and currentBell ~= prevBell then
                    recordedParts = {}
                    activeNeonPart = nil
                end

                if ready then
                    local currentNeonPart = nil

                    for _, part in ipairs(activeParts) do
                        if part and part.Parent and part.Material == Enum.Material.Neon then
                            currentNeonPart = part
                            break
                        end
                    end

                    if currentNeonPart then
                        if activeNeonPart ~= currentNeonPart then
                            activeNeonPart = currentNeonPart
                            table.insert(recordedParts, currentNeonPart)

                            if #recordedParts >= 5 then
                                break
                            end
                        end
                    else
                        activeNeonPart = nil
                    end
                end

                task.wait()
            end

            return recordedParts
        end

        local function fireSequence(partsToFire)
            if not partsToFire or #partsToFire == 0 then return end

            if BEFORE_FIRE_DELAY > 0 then
                task.wait(BEFORE_FIRE_DELAY)
            end

            for i, btnPart in ipairs(partsToFire) do
                if btnPart and btnPart.Parent then
                    task.spawn(function()
                        pcall(function()
                            packetFunc:InvokeServer(0, {
                                ["__args"] = { [1] = btnPart },
                                ["__tree"] = { [1] = "PuzzleService", [2] = "Clicked" },
                                ["__callType"] = 0,
                            })
                        end)
                    end)
                end

                if i < #partsToFire then
                    task.wait(CLICK_DELAY)
                end
            end

            task.wait(CLICK_DELAY)
        end

        local function clearAndReset()
            if AFTER_CLEAR_DELAY > 0 then
                task.wait(AFTER_CLEAR_DELAY)
            end
            syncNearestBell()
        end

        syncNearestBell()

        while true do
            local hints = recordHints()
            fireSequence(hints)
            clearAndReset()
        end
    end)
end)

--[[
-- ====================================================================
-- SECTION 2 TAB: AUTO SOLVE BELL PUZZLE (V2 - With Notify & Auto-Recover)
-- ====================================================================
local Players_v2 = game:GetService("Players")
local ReplicatedStorage_v2 = game:GetService("ReplicatedStorage")

local bellAutoSolveActive_v2 = false
local autoSolveThread_v2 = nil

-- Mga default delay (V2)
local CLICK_DELAY_v2 = 0.05
local BEFORE_FIRE_DELAY_v2 = 1
local AFTER_CLEAR_DELAY_v2 = 0.5
local HINT_IDLE_TIMEOUT_v2 = 2.5 -- Kung may na-record na hints pero tumigil mag-neon nang 2.5s, i-fire na

local function getPacketFunction_v2()
    local packetFunc = nil
    pcall(function()
        packetFunc = ReplicatedStorage_v2.Packages.Packet.PacketFunction
    end)

    if not packetFunc then
        local pkgs = ReplicatedStorage_v2:FindFirstChild("Packages")
        if pkgs then
            local pkt = pkgs:FindFirstChild("Packet")
            if pkt then
                packetFunc = pkt:FindFirstChild("PacketFunction")
            end
        end
    end

    return packetFunc
end

local function getNearestBell2_v2()
    local player = Players_v2.LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local bellsFolder = workspace:FindFirstChild("Section2") and workspace.Section2:FindFirstChild("Bells")
    if not bellsFolder then return nil end

    local nearestBell = nil
    local shortestDist = math.huge

    for _, bellModel in ipairs(bellsFolder:GetChildren()) do
        local targetBell = bellModel:FindFirstChild("2")
        if targetBell then
            local partToCheck = targetBell:FindFirstChild("Base") or targetBell:FindFirstChildWhichIsA("BasePart")
            if partToCheck then
                local dist = (hrp.Position - partToCheck.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    nearestBell = targetBell
                end
            end
        end
    end

    return nearestBell
end

local function extractPartsFromBell_v2(bellObj)
    if not bellObj or not bellObj.Parent then return {} end

    local targetContainer = nil
    for _, child in ipairs(bellObj:GetChildren()) do
        if child:IsA("Folder") or child:IsA("Model") then
            if #child:GetChildren() >= 5 then
                targetContainer = child
                break
            end
        end
    end
    if not targetContainer then targetContainer = bellObj end

    local rawParts = {}
    for _, part in ipairs(targetContainer:GetChildren()) do
        if part:IsA("BasePart") then
            table.insert(rawParts, part)
        end
    end

    local sizeCounts = {}
    for _, part in ipairs(rawParts) do
        local szStr = tostring(part.Size)
        sizeCounts[szStr] = (sizeCounts[szStr] or 0) + 1
    end

    local targetSize = nil
    local maxCount = 0
    for sz, count in pairs(sizeCounts) do
        if count >= 5 and count > maxCount then
            maxCount = count
            targetSize = sz
        end
    end

    local parts = {}
    for _, part in ipairs(rawParts) do
        if targetSize and tostring(part.Size) == targetSize then
            table.insert(parts, part)
        elseif not targetSize and #rawParts <= 12 then
            if part.Name ~= "Base" and part.Name ~= "Model" then
                table.insert(parts, part)
            end
        end
    end
    if #parts == 0 then parts = rawParts end

    table.sort(parts, function(a, b)
        local posA, posB = a.Position, b.Position
        if math.abs(posA.Y - posB.Y) > 0.6 then
            return posA.Y > posB.Y
        else
            return posA.X < posB.X
        end
    end)

    local finalParts = {}
    for i = 1, math.min(9, #parts) do
        table.insert(finalParts, parts[i])
    end

    return finalParts
end

S2Tab.createToggle("Auto Solve Bell Puzzle V2", "Automatically Submit the Puzzle", function(state)
    bellAutoSolveActive_v2 = state

    if autoSolveThread_v2 then
        task.cancel(autoSolveThread_v2)
        autoSolveThread_v2 = nil
    end

    if not state then
        notify("Bell Puzzle", "Auto Solve OFF", 1.5, "info")
        return
    end

    notify("Bell Puzzle", "Auto Solve ON! Recording hints...", 2, "success")

    autoSolveThread_v2 = task.spawn(function()
        local packetFunc = getPacketFunction_v2()
        if not packetFunc then
            notify("Bell Puzzle", "PacketFunction not found!", 3, "error")
            bellAutoSolveActive_v2 = false
            return
        end

        local currentBell = nil
        local activeParts = {}

        local function syncNearestBell_v2()
            local nearest = getNearestBell2_v2()
            if not nearest then
                currentBell = nil
                activeParts = {}
                return false
            end

            if nearest ~= currentBell or #activeParts == 0 then
                currentBell = nearest
                activeParts = extractPartsFromBell_v2(currentBell)
            end

            return #activeParts > 0
        end

        local function recordHints_v2()
            local recordedParts = {}
            local lastNeonPart = nil
            local lastHintClock = os.clock()

            while bellAutoSolveActive_v2 do
                local prevBell = currentBell
                local ready = syncNearestBell_v2()

                if prevBell ~= nil and currentBell ~= prevBell then
                    recordedParts = {}
                    lastNeonPart = nil
                    lastHintClock = os.clock()
                    notify("Bell Puzzle", "Switched to nearest bell; re-recording...", 1.5, "info")
                end

                if ready then
                    local currentNeonPart = nil

                    for _, part in ipairs(activeParts) do
                        if part and part:IsDescendantOf(workspace) and part.Material == Enum.Material.Neon then
                            currentNeonPart = part
                            break
                        end
                    end

                    if currentNeonPart and currentNeonPart ~= lastNeonPart then
                        lastNeonPart = currentNeonPart
                        lastHintClock = os.clock()
                        table.insert(recordedParts, currentNeonPart)

                        if #recordedParts >= 5 then
                            break
                        end
                    elseif not currentNeonPart then
                        lastNeonPart = nil
                    end
                end

                -- Kung may na-record na hints pero wala nang bagong hint sa loob ng HINT_IDLE_TIMEOUT_v2, i-fire na
                if #recordedParts > 0 and (os.clock() - lastHintClock) >= HINT_IDLE_TIMEOUT_v2 then
                    break
                end

                task.wait(0.03)
            end

            return recordedParts
        end

        local function fireSequence_v2(partsToFire)
            if not bellAutoSolveActive_v2 or not partsToFire or #partsToFire == 0 then return end

            notify("Bell Puzzle", "Firing " .. tostring(#partsToFire) .. " recorded parts...", 1.5, "info")

            if BEFORE_FIRE_DELAY_v2 > 0 then
                task.wait(BEFORE_FIRE_DELAY_v2)
            end

            for i, btnPart in ipairs(partsToFire) do
                if not bellAutoSolveActive_v2 then return end

                if btnPart and btnPart:IsDescendantOf(workspace) then
                    task.spawn(function()
                        pcall(function()
                            packetFunc:InvokeServer(0, {
                                ["__args"] = { [1] = btnPart },
                                ["__tree"] = { [1] = "PuzzleService", [2] = "Clicked" },
                                ["__callType"] = 0,
                            })
                        end)
                    end)
                end

                if i < #partsToFire then
                    task.wait(CLICK_DELAY_v2)
                end
            end

            task.wait(CLICK_DELAY_v2)
            notify("Bell Puzzle", "Submitted sequence! Ready for next...", 1.5, "success")
        end

        local function clearAndReset_v2()
            if AFTER_CLEAR_DELAY_v2 > 0 then
                task.wait(AFTER_CLEAR_DELAY_v2)
            end
            syncNearestBell_v2()
        end

        syncNearestBell_v2()

        while bellAutoSolveActive_v2 do
            local hints = recordHints_v2()
            if bellAutoSolveActive_v2 and #hints > 0 then
                fireSequence_v2(hints)
                clearAndReset_v2()
            else
                task.wait(0.2)
            end
        end
    end)
end)
--]]



-- ============================================================
-- SECTION 2 → CYCLE BELL LOCATIONS (With Auto Prompt Fire)
-- ============================================================
local BELL_LOCATIONS = {
    CFrame.new(-392.047, 9.000, -1364.373),
    CFrame.new(-202.990, 8.761, -1395.895),
    CFrame.new(-343.816, 9.000, -1702.281),
    CFrame.new(-685.956, 9.000, -2054.589),
    CFrame.new(-1012.033, 9.100, -1978.761),
    CFrame.new(-758.837, 18.869, -1701.883),
    CFrame.new(-804.377, 9.000, -1358.513),
    CFrame.new(-494.011, 11.308, -1434.631)
}

local currentBellIndex = 0

S2Tab.createCustomButton("Cycle Bell Locations", "Teleport to the next Bell & fire its prompt", function()
    -- I-update ang index (naka-start sa 0 para ang unang pindot ay maging 1)
    currentBellIndex = currentBellIndex + 1
    if currentBellIndex > #BELL_LOCATIONS then
        currentBellIndex = 1
    end
    
    local targetCF = BELL_LOCATIONS[currentBellIndex]
    
    local player = game.Players.LocalPlayer
    local char = player.Character or player.CharacterAdded:Wait()
    
    if char and char:FindFirstChild("HumanoidRootPart") then
        local hrp = char.HumanoidRootPart
        
        -- Teleport via PivotTo
        char:PivotTo(targetCF)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        
        notify("Bell Teleport", "📍 Teleported to Bell " .. currentBellIndex .. "! Firing prompt...", 2, "info")
        
        -- Wait for server to register position at the bell
        task.wait(0.5)
        
        -- Hanapin ang pinakamalapit na ProximityPrompt
        local closestPrompt = nil
        local shortestDist = 20 -- Maximum distance to search (20 studs)
        
        for _, desc in ipairs(workspace:GetDescendants()) do
            if desc:IsA("ProximityPrompt") then
                local promptPart = desc.Parent
                if promptPart and promptPart:IsA("BasePart") then
                    local dist = (hrp.Position - promptPart.Position).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        closestPrompt = desc
                    end
                end
            end
        end
        
        if closestPrompt then
            -- I-save original settings
            local origLOS = closestPrompt.RequiresLineOfSight
            local origDist = closestPrompt.MaxActivationDistance
            
            -- I-bypass ang restrictions
            closestPrompt.RequiresLineOfSight = false
            closestPrompt.MaxActivationDistance = 50
            
            -- Fire the prompt (with hold support)
            pcall(function()
                if typeof(fireproximityprompt) == "function" then
                    fireproximityprompt(closestPrompt)
                else
                    closestPrompt:InputHoldBegin()
                    task.wait(closestPrompt.HoldDuration > 0 and closestPrompt.HoldDuration + 0.1 or 0.5)
                    closestPrompt:InputHoldEnd()
                end
            end)
            
            -- Restore settings
            pcall(function()
                if closestPrompt and closestPrompt.Parent then
                    closestPrompt.RequiresLineOfSight = origLOS
                    closestPrompt.MaxActivationDistance = origDist
                end
            end)
            
            notify("Bell Teleport", "🔔 Successfully fired Bell " .. currentBellIndex .. "!", 2, "success")
        else
            notify("Bell Teleport", "📍 Teleported to Bell " .. currentBellIndex .. " (No prompt nearby)", 2, "warning")
        end
    else
        notify("Error", "Hindi makita ang Character!", 2, "error")
    end
end)

-- ============================================================
-- SECTION 2 → AUTO KILL (Hands First, then Flies)
-- ============================================================
local autoKillHandActive = false

S2Tab.createToggle("Auto Kill (Hands & Flies)", "Teleports & sticks to Hitbox1 (Y > 20), then scans nearby Flies", function(state)
    autoKillHandActive = state

    if not autoKillHandActive then
        notify("IOHUB", "Auto Kill OFF", 2, "info")
        return
    end

    notify("IOHUB", "Auto Kill ON", 2, "success")

    task.spawn(function()
        while autoKillHandActive do
            local player = game.Players.LocalPlayer
            local char = player.Character
            
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                local targetHitbox = nil
                local isFly = false
                local section2 = workspace:FindFirstChild("Section2")

                -- ==========================================
                -- 1. HANAPIN MUNA ANG HAND (Y > 20)
                -- ==========================================
                local bellsFolder = section2 and section2:FindFirstChild("Bells")
                if bellsFolder then
                    for _, bell in ipairs(bellsFolder:GetChildren()) do
                        local handMinions = bell:FindFirstChild("HandMinions")
                        local hitbox = handMinions and handMinions:FindFirstChild("Hitbox1")
                        
                        if hitbox and hitbox:IsA("BasePart") and hitbox.Position.Y >= 20 then
                            targetHitbox = hitbox
                            isFly = false
                            break
                        end
                    end
                end

                -- ==========================================
                -- 2. KUNG WALANG HAND, HANAPIN ANG FLY (20 Studs Radius)
                -- ==========================================
                if not targetHitbox then
                    local flyNoobs = section2 and section2:FindFirstChild("FlyNoobs")
                    local fliesFolder = flyNoobs and flyNoobs:FindFirstChild("Flies")
                    
                    if fliesFolder then
                        local closestFly = nil
                        local shortestDist = 20 -- Scan within 20 studs

                        for _, flyModel in ipairs(fliesFolder:GetChildren()) do
                            local flyAI = flyModel:FindFirstChild("FlyAI")
                            local flyHitbox = flyAI and flyAI:FindFirstChild("FlyHitbox")
                            
                            if flyHitbox and flyHitbox:IsA("BasePart") then
                                local dist = (hrp.Position - flyHitbox.Position).Magnitude
                                if dist <= shortestDist then
                                    shortestDist = dist
                                    closestFly = flyHitbox
                                end
                            end
                        end

                        if closestFly then
                            targetHitbox = closestFly
                            isFly = true
                        end
                    end
                end

                -- ==========================================
                -- 3. EXECUTE TELEPORT & SLASH
                -- ==========================================
                if targetHitbox then
                    if isFly then
                        -- FLY LOGIC: Safe Distance (4 studs) para hindi matusok
                        local dir = (hrp.Position - targetHitbox.Position).Unit
                        if dir.Magnitude == 0 then dir = Vector3.new(0, 4, 1) end
                        
                        local safePos = targetHitbox.Position + (dir * 4) + Vector3.new(0, 4, 0)
                        char:PivotTo(CFrame.lookAt(safePos, targetHitbox.Position))
                    else
                        -- HAND LOGIC: Exact CFrame (para dikit na dikit)
                        char:PivotTo(targetHitbox.CFrame)
                    end

                    -- Reset velocity para steady ang float
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero

                    -- Auto Slash Logic
                    local sword = char:FindFirstChild("Bone Sword")
                    if not sword and player:FindFirstChild("Backpack") then
                        local bpSword = player.Backpack:FindFirstChild("Bone Sword")
                        if bpSword then
                            bpSword.Parent = char
                            sword = char:FindFirstChild("Bone Sword")
                        end
                    end

                    if sword and sword:IsA("Tool") then
                        pcall(function()
                            sword:Activate()
                        end)
                    end
                end
            end

            -- Maghintay ng 0.05s bago umulit
            task.wait(0.05)
        end
    end)
end)

-- ============================================================
-- SECTION 2 → DODOMEKI AUTO SAFE ZONE (Toggle)
-- ============================================================
local autoDodomekiSafeActive = false

S2Tab.createToggle("Dodomeki Auto Safe", "Teleports you to SafeZone if Dodomeki is within 30 studs", function(state)
    autoDodomekiSafeActive = state

    if not autoDodomekiSafeActive then
        notify("Dodomeki Safe", "Disabled", 2, "info")
        return
    end

    notify("Dodomeki Safe", "Enabled! Monitoring Dodomeki...", 2, "success")

    task.spawn(function()
        local SAFE_SPOT = CFrame.new(-671.012, 119.269, -1735.589)

        while autoDodomekiSafeActive do
            pcall(function()
                local player = game.Players.LocalPlayer
                local char = player.Character or player.CharacterAdded:Wait()
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                
                if not hrp then return end

                -- Hanapin si Dodomeki
                local section2 = workspace:FindFirstChild("Section2")
                local monster = section2 and section2:FindFirstChild("Monster")
                local dodomeki = monster and monster:FindFirstChild("Dodomeki")

                if dodomeki then
                    -- Hanapin HRP or Hitbox ni Dodomeki
                    local targetPos = nil
                    local dodomekiHRP = dodomeki:FindFirstChild("HumanoidRootPart")
                    local dodomekiHitbox = dodomeki:FindFirstChild("Hitbox")
                    
                    if dodomekiHRP and dodomekiHRP:IsA("BasePart") then
                        targetPos = dodomekiHRP.Position
                    elseif dodomekiHitbox and dodomekiHitbox:IsA("BasePart") then
                        targetPos = dodomekiHitbox.Position
                    end

                    if targetPos then
                        local distToMonster = (targetPos - hrp.Position).Magnitude
                        local distToSafe = (SAFE_SPOT.Position - hrp.Position).Magnitude

                        -- Kapag malapit na si Dodomeki (<= 30 studs) at hindi pa tayo nasa safe spot
                        if distToMonster <= 100 and distToSafe > 5 then
                            char:PivotTo(SAFE_SPOT)
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.AssemblyAngularVelocity = Vector3.zero
                            
                            notify("Dodomeki Safe", "⚠️ Dodomeki is near! Teleported to Safe Spot.", 2, "warning")
                        end
                    end
                end
            end)

            task.wait(0.1) 
        end
    end)
end)

--[[

local isSolvingDoor = false

S2Tab.createCustomButton("Find and Solve Door Puzzle", "Teleports to highest door, fires prompt, submits shapes, & stops", function()
    if isSolvingDoor then
        notify("Door Solver", "Already running! Please wait...", 2, "warning")
        return
    end

    isSolvingDoor = true
    notify("Door Solver", "Searching for highest door...", 2, "info")

    task.spawn(function()
        local success, err = pcall(function()
            local player = game:GetService("Players").LocalPlayer
            local character = player.Character or player.CharacterAdded:Wait()
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

            if not humanoidRootPart then
                notify("Door Solver", "HumanoidRootPart not found!", 2, "error")
                return
            end

            local puzzleDoorsFolder = workspace:FindFirstChild("Section2")
                and workspace.Section2:FindFirstChild("PuzzleDoor")
                and workspace.Section2.PuzzleDoor:FindFirstChild("Doors")

            if not puzzleDoorsFolder then
                notify("Door Solver", "PuzzleDoor folder not found!", 2, "error")
                return
            end

            local targetPuzzleDoor = nil
            local targetWoodPart = nil
            local highestY = -999999

            -- 1. Hanapin ang PINAKAMATAAS na Door
            for _, puzzleDoor in ipairs(puzzleDoorsFolder:GetChildren()) do
                local doorPortal = puzzleDoor:FindFirstChild("DoorPortal")
                local wood = doorPortal and doorPortal:FindFirstChild("Wood")

                if wood and wood:IsA("BasePart") then
                    local currentY = wood.Position.Y
                    if currentY > highestY then
                        highestY = currentY
                        targetWoodPart = wood
                        targetPuzzleDoor = puzzleDoor
                    end
                end
            end

            if targetWoodPart and highestY >= 0 then
                -- 2. Teleport sa Harap ng Pinto
                local pos = targetWoodPart.Position
                character:PivotTo(CFrame.new(pos.X, pos.Y + 3, pos.Z))
                humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                humanoidRootPart.AssemblyAngularVelocity = Vector3.zero

                notify("Door Solver", "Teleported to highest door. Firing prompt...", 1.5, "info")
                task.wait(0.5) -- Wait for server sync

                -- 3. Fire DoorDetector Prompt
                local doorDetector = targetPuzzleDoor and targetPuzzleDoor:FindFirstChild("DoorDetector")
                local prompt = doorDetector and doorDetector:FindFirstChildOfClass("ProximityPrompt")

                if prompt then
                    local origLOS = prompt.RequiresLineOfSight
                    local origDist = prompt.MaxActivationDistance
                    local origHold = prompt.HoldDuration

                    prompt.HoldDuration = 0
                    prompt.RequiresLineOfSight = false
                    prompt.MaxActivationDistance = 50

                    pcall(function() fireproximityprompt(prompt) end)

                    task.wait(0.1)
                    prompt.HoldDuration = origHold
                    prompt.RequiresLineOfSight = origLOS
                    prompt.MaxActivationDistance = origDist
                end

                task.wait(0.5) -- Wait para lumabas yung shape UI

                -- 4. Hanapin ang Shapes sa mismong Door na tinarget natin
                local detectedCombo = {}
                for _, desc in ipairs(targetPuzzleDoor:GetDescendants()) do
                    if desc.Name == "Combos" then
                        for _, item in ipairs(desc:GetDescendants()) do
                            if item:IsA("GuiObject") or item:IsA("BasePart") then
                                if item.Name ~= "SurfaceGui" and item.Name ~= "Combos" and not item:IsA("UIListLayout") and not item:IsA("UIGridLayout") then
                                    if not table.find(detectedCombo, item.Name) then
                                        table.insert(detectedCombo, item.Name)
                                    end
                                end
                            end
                        end
                    end
                end

                -- 5. I-submit ang Shapes at huminto pagkatapos
                if #detectedCombo > 0 then
                    local packetFunc = game:GetService("ReplicatedStorage"):FindFirstChild("Packages")
                        and game.ReplicatedStorage.Packages:FindFirstChild("Packet")
                        and game.ReplicatedStorage.Packages.Packet:FindFirstChild("PacketFunction")

                    if packetFunc then
                        packetFunc:InvokeServer(0, {
                            ["__args"] = { detectedCombo },
                            ["__tree"] = { [1] = "DoorPuzzleService", [2] = "Clicked" },
                            ["__callType"] = 0,
                        })
                        notify("Door Solver", "Submitted shapes: " .. table.concat(detectedCombo, ", ") .. " (Stopped)", 3, "success")
                    else
                        notify("Door Solver", "PacketFunction not found!", 2, "error")
                    end
                else
                    notify("Door Solver", "No shapes found on this door. (Stopped)", 2, "warning")
                end
            else
                notify("Door Solver", "No valid door found (Y < 0).", 2, "warning")
            end
        end)

        if not success then
            notify("Door Solver Error", tostring(err), 3, "error")
        end

        -- Palaging i-reset ang lock para ready uli sa susunod na click
        isSolvingDoor = false
    end)
end)



-- ====================================================================
-- SECTION 2 TAB: SHARED DOOR PUZZLE STATE & HELPERS
-- ====================================================================
local selectedPuzzleDoor = nil
local isTeleportingDoor = false
local autoFixShapeActive = false
local autoFixShapeThread = nil

local AUTO_FIX_REPEAT_DELAY = 1.5 -- Delay bago mag-ulit ng 2x scan & fix habang naka-ON

local function getDoorPacketFunction()
    local rs = game:GetService("ReplicatedStorage")
    local pkgs = rs:FindFirstChild("Packages")
    local pkt = pkgs and pkgs:FindFirstChild("Packet")
    return pkt and pkt:FindFirstChild("PacketFunction")
end

local function findHighestPuzzleDoor()
    local puzzleDoorsFolder = workspace:FindFirstChild("Section2")
        and workspace.Section2:FindFirstChild("PuzzleDoor")
        and workspace.Section2.PuzzleDoor:FindFirstChild("Doors")

    if not puzzleDoorsFolder then
        return nil, nil, nil
    end

    local targetPuzzleDoor = nil
    local targetWoodPart = nil
    local highestY = -999999

    for _, puzzleDoor in ipairs(puzzleDoorsFolder:GetChildren()) do
        local doorPortal = puzzleDoor:FindFirstChild("DoorPortal")
        local wood = doorPortal and doorPortal:FindFirstChild("Wood")

        if wood and wood:IsA("BasePart") then
            local currentY = wood.Position.Y
            if currentY > highestY then
                highestY = currentY
                targetWoodPart = wood
                targetPuzzleDoor = puzzleDoor
            end
        end
    end

    if targetWoodPart and highestY >= 0 then
        return targetPuzzleDoor, targetWoodPart, highestY
    end

    return nil, nil, nil
end

local function fireDoorDetectorPrompt(puzzleDoor)
    local doorDetector = puzzleDoor and puzzleDoor:FindFirstChild("DoorDetector")
    local prompt = doorDetector and doorDetector:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then return false end

    local origLOS = prompt.RequiresLineOfSight
    local origDist = prompt.MaxActivationDistance
    local origHold = prompt.HoldDuration

    prompt.HoldDuration = 0
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 50

    local ok = pcall(function()
        fireproximityprompt(prompt)
    end)

    task.wait(0.1)
    pcall(function()
        prompt.HoldDuration = origHold
        prompt.RequiresLineOfSight = origLOS
        prompt.MaxActivationDistance = origDist
    end)

    return ok
end

local function scanAndSubmitShapes(puzzleDoor, passLabel)
    if not puzzleDoor or not puzzleDoor.Parent then
        local highestDoor = findHighestPuzzleDoor()
        puzzleDoor = highestDoor
        if puzzleDoor then
            selectedPuzzleDoor = puzzleDoor
        end
    end

    if not puzzleDoor then
        notify("Auto Fix Shape", passLabel .. ": Target door not found.", 2, "warning")
        return false
    end

    local detectedCombo = {}
    for _, desc in ipairs(puzzleDoor:GetDescendants()) do
        if desc.Name == "Combos" then
            for _, item in ipairs(desc:GetDescendants()) do
                if item:IsA("GuiObject") or item:IsA("BasePart") then
                    if item.Name ~= "SurfaceGui"
                        and item.Name ~= "Combos"
                        and not item:IsA("UIListLayout")
                        and not item:IsA("UIGridLayout")
                    then
                        if not table.find(detectedCombo, item.Name) then
                            table.insert(detectedCombo, item.Name)
                        end
                    end
                end
            end
        end
    end

    if #detectedCombo == 0 then
        notify("Auto Fix Shape", passLabel .. ": No shapes found.", 2, "warning")
        return false
    end

    local packetFunc = getDoorPacketFunction()
    if not packetFunc or not packetFunc:IsA("RemoteFunction") then
        notify("Auto Fix Shape", passLabel .. ": PacketFunction not found!", 2, "error")
        return false
    end

    local ok, err = pcall(function()
        packetFunc:InvokeServer(0, {
            ["__args"] = { detectedCombo },
            ["__tree"] = { [1] = "DoorPuzzleService", [2] = "Clicked" },
            ["__callType"] = 0,
        })
    end)

    if ok then
        notify("Auto Fix Shape", passLabel .. " fixed: " .. table.concat(detectedCombo, ", "), 2, "success")
        return true
    else
        notify("Auto Fix Shape", passLabel .. " error: " .. tostring(err), 2, "error")
        return false
    end
end

-- ====================================================================
-- SECTION 2 TAB: TELEPORT TO FIND DOOR (BUTTON)
-- ====================================================================
S2Tab.createCustomButton("Teleport to Find Door V2", "Teleports to highest door and fires DoorDetector prompt", function()
    if isTeleportingDoor then
        notify("Find Door", "Already teleporting! Please wait...", 2, "warning")
        return
    end

    isTeleportingDoor = true
    notify("Find Door", "Searching for highest door...", 2, "info")

    task.spawn(function()
        local success, err = pcall(function()
            local player = game:GetService("Players").LocalPlayer
            local character = player.Character or player.CharacterAdded:Wait()
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

            if not humanoidRootPart then
                notify("Find Door", "HumanoidRootPart not found!", 2, "error")
                return
            end

            local targetPuzzleDoor, targetWoodPart, highestY = findHighestPuzzleDoor()
            if not targetPuzzleDoor or not targetWoodPart or not highestY then
                notify("Find Door", "No valid door found (Y < 0 or folder missing).", 2, "warning")
                return
            end

            selectedPuzzleDoor = targetPuzzleDoor

            local pos = targetWoodPart.Position
            character:PivotTo(CFrame.new(pos.X, pos.Y + 3, pos.Z))
            humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            humanoidRootPart.AssemblyAngularVelocity = Vector3.zero

            notify("Find Door", "Teleported to highest door. Firing prompt...", 1.5, "info")
            task.wait(0.5)

            fireDoorDetectorPrompt(targetPuzzleDoor)
            notify("Find Door", "Door ready! Toggle Auto Fix Shape to fix.", 2, "success")
        end)

        if not success then
            notify("Find Door Error", tostring(err), 3, "error")
        end

        isTeleportingDoor = false
    end)
end)

-- ====================================================================
-- SECTION 2 TAB: AUTO FIX SHAPE (2X SCAN & FIX TOGGLE)
-- ====================================================================
S2Tab.createToggle("Auto Fix Shape V2", "Runs 2x Scan & Fix repeatedly while ON", function(state)
    autoFixShapeActive = state

    if autoFixShapeThread then
        task.cancel(autoFixShapeThread)
        autoFixShapeThread = nil
    end

    if not state then
        notify("Auto Fix Shape", "Auto Fix Shape OFF", 1.5, "info")
        return
    end

    notify("Auto Fix Shape", "Auto Fix Shape ON (2x Scan & Fix)", 2, "success")

    autoFixShapeThread = task.spawn(function()
        while autoFixShapeActive do
            -- Scan Fix #1
            scanAndSubmitShapes(selectedPuzzleDoor, "Scan Fix 1")
            if not autoFixShapeActive then break end

            task.wait(0.35)
            if not autoFixShapeActive then break end

            -- Scan Fix #2
            scanAndSubmitShapes(selectedPuzzleDoor, "Scan Fix 2")
            if not autoFixShapeActive then break end

            task.wait(AUTO_FIX_REPEAT_DELAY)
        end
    end)
end)


-- ====================================================================
-- SECTION 2 TAB: SHARED DOOR PUZZLE STATE & HELPERS (V2)
-- ====================================================================
local selectedPuzzleDoor_v2 = nil
local isTeleportingDoor_v2 = false
local autoFixShapeActive_v2 = false
local autoFixShapeThread_v2 = nil

local AUTO_FIX_REPEAT_DELAY_v2 = 1.5 -- Delay bago mag-ulit ng 2x scan & fix habang naka-ON
local SCAN_PASS_DELAY_v2 = 0.35      -- Delay sa pagitan ng Scan Fix 1 at Scan Fix 2

local function getDoorPacketFunction_v2()
    local rs = game:GetService("ReplicatedStorage")
    local pkgs = rs:FindFirstChild("Packages")
    local pkt = pkgs and pkgs:FindFirstChild("Packet")
    return pkt and pkt:FindFirstChild("PacketFunction")
end

local function findHighestPuzzleDoor_v2()
    local puzzleDoorsFolder = workspace:FindFirstChild("Section2")
        and workspace.Section2:FindFirstChild("PuzzleDoor")
        and workspace.Section2.PuzzleDoor:FindFirstChild("Doors")

    if not puzzleDoorsFolder then
        return nil, nil, nil
    end

    local targetPuzzleDoor = nil
    local targetWoodPart = nil
    local highestY = -999999

    for _, puzzleDoor in ipairs(puzzleDoorsFolder:GetChildren()) do
        local doorPortal = puzzleDoor:FindFirstChild("DoorPortal")
        local wood = doorPortal and doorPortal:FindFirstChild("Wood")

        if wood and wood:IsA("BasePart") then
            local currentY = wood.Position.Y
            if currentY > highestY then
                highestY = currentY
                targetWoodPart = wood
                targetPuzzleDoor = puzzleDoor
            end
        end
    end

    if targetWoodPart and highestY >= 0 then
        return targetPuzzleDoor, targetWoodPart, highestY
    end

    return nil, nil, nil
end

local function fireDoorDetectorPrompt_v2(puzzleDoor)
    local doorDetector = puzzleDoor and puzzleDoor:FindFirstChild("DoorDetector")
    local prompt = doorDetector and doorDetector:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then return false end

    local origLOS = prompt.RequiresLineOfSight
    local origDist = prompt.MaxActivationDistance
    local origHold = prompt.HoldDuration

    prompt.HoldDuration = 0
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 50

    local ok = pcall(function()
        fireproximityprompt(prompt)
    end)

    task.wait(0.1)
    pcall(function()
        prompt.HoldDuration = origHold
        prompt.RequiresLineOfSight = origLOS
        prompt.MaxActivationDistance = origDist
    end)

    return ok
end

local function scanAndSubmitShapes_v2(puzzleDoor, passLabel)
    if not puzzleDoor or not puzzleDoor.Parent then
        local highestDoor = findHighestPuzzleDoor_v2()
        puzzleDoor = highestDoor
        if puzzleDoor then
            selectedPuzzleDoor_v2 = puzzleDoor
        end
    end

    if not puzzleDoor then
        notify("Auto Fix Shape", passLabel .. ": Target door not found.", 2, "warning")
        return false
    end

    local detectedCombo = {}
    for _, desc in ipairs(puzzleDoor:GetDescendants()) do
        if desc.Name == "Combos" then
            for _, item in ipairs(desc:GetDescendants()) do
                if item:IsA("GuiObject") or item:IsA("BasePart") then
                    if item.Name ~= "SurfaceGui"
                        and item.Name ~= "Combos"
                        and not item:IsA("UIListLayout")
                        and not item:IsA("UIGridLayout")
                    then
                        if not table.find(detectedCombo, item.Name) then
                            table.insert(detectedCombo, item.Name)
                        end
                    end
                end
            end
        end
    end

    if #detectedCombo == 0 then
        notify("Auto Fix Shape", passLabel .. ": No shapes found.", 2, "warning")
        return false
    end

    local packetFunc = getDoorPacketFunction_v2()
    if not packetFunc or not packetFunc:IsA("RemoteFunction") then
        notify("Auto Fix Shape", passLabel .. ": PacketFunction not found!", 2, "error")
        return false
    end

    local ok, err = pcall(function()
        packetFunc:InvokeServer(0, {
            ["__args"] = { detectedCombo },
            ["__tree"] = { [1] = "DoorPuzzleService", [2] = "Clicked" },
            ["__callType"] = 0,
        })
    end)

    if ok then
        notify("Auto Fix Shape", passLabel .. " fixed: " .. table.concat(detectedCombo, ", "), 2, "success")
        return true
    else
        notify("Auto Fix Shape", passLabel .. " error: " .. tostring(err), 2, "error")
        return false
    end
end

-- ====================================================================
-- SECTION 2 TAB: TELEPORT TO FIND DOOR (BUTTON V2)
-- ====================================================================
S2Tab.createCustomButton("Teleport to Find Door V3", "Teleports to highest door and fires DoorDetector prompt", function()
    if isTeleportingDoor_v2 then
        notify("Find Door", "Already teleporting! Please wait...", 2, "warning")
        return
    end

    isTeleportingDoor_v2 = true
    notify("Find Door", "Searching for highest door...", 2, "info")

    task.spawn(function()
        local success, err = pcall(function()
            local player = game:GetService("Players").LocalPlayer
            local character = player.Character or player.CharacterAdded:Wait()
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

            if not humanoidRootPart then
                notify("Find Door", "HumanoidRootPart not found!", 2, "error")
                return
            end

            local targetPuzzleDoor, targetWoodPart, highestY = findHighestPuzzleDoor_v2()
            if not targetPuzzleDoor or not targetWoodPart or not highestY then
                notify("Find Door", "No valid door found (Y < 0 or folder missing).", 2, "warning")
                return
            end

            selectedPuzzleDoor_v2 = targetPuzzleDoor

            local pos = targetWoodPart.Position
            character:PivotTo(CFrame.new(pos.X, pos.Y + 3, pos.Z))
            humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            humanoidRootPart.AssemblyAngularVelocity = Vector3.zero

            notify("Find Door", "Teleported to highest door. Firing prompt...", 1.5, "info")
            task.wait(0.5)

            fireDoorDetectorPrompt_v2(targetPuzzleDoor)
            notify("Find Door", "Door ready! Toggle Auto Fix Shape to fix.", 2, "success")
        end)

        if not success then
            notify("Find Door Error", tostring(err), 3, "error")
        end

        isTeleportingDoor_v2 = false
    end)
end)

-- ====================================================================
-- SECTION 2 TAB: AUTO FIX SHAPE (2X SCAN & FIX TOGGLE V2)
-- ====================================================================
S2Tab.createToggle("Auto Fix Shape V3", "Runs 2x Scan & Fix repeatedly while ON", function(state)
    autoFixShapeActive_v2 = state

    if autoFixShapeThread_v2 then
        task.cancel(autoFixShapeThread_v2)
        autoFixShapeThread_v2 = nil
    end

    if not state then
        notify("Auto Fix Shape", "Auto Fix Shape OFF", 1.5, "info")
        return
    end

    notify("Auto Fix Shape", "Auto Fix Shape ON (2x Scan & Fix)", 2, "success")

    autoFixShapeThread_v2 = task.spawn(function()
        while autoFixShapeActive_v2 do
            -- Scan Fix #1
            scanAndSubmitShapes_v2(selectedPuzzleDoor_v2, "Scan Fix 1")
            if not autoFixShapeActive_v2 then break end

            task.wait(SCAN_PASS_DELAY_v2)
            if not autoFixShapeActive_v2 then break end

            -- Scan Fix #2
            scanAndSubmitShapes_v2(selectedPuzzleDoor_v2, "Scan Fix 2")
            if not autoFixShapeActive_v2 then break end

            task.wait(AUTO_FIX_REPEAT_DELAY_v2)
        end
    end)
end)


--]]

-- ====================================================================
-- SECTION 2 TAB: SHARED STATE TABLE ONLY (V2)
-- ====================================================================
local doorState_v2 = {
    selectedDoor = nil,
    isTeleporting = false,
    autoFixActive = false,
    autoFixThread = nil,
    repeatDelay = 1.5,
    passDelay = 0.35
}


-- ====================================================================
-- SECTION 2 TAB: AUTO FIX SHAPE (2X SCAN & FIX TOGGLE V2)
-- ====================================================================
S2Tab.createToggle("Auto Fix Door Shape", "Runs 2x Scan & Fix repeatedly while ON", function(state)
    doorState_v2.autoFixActive = state

    if doorState_v2.autoFixThread then
        task.cancel(doorState_v2.autoFixThread)
        doorState_v2.autoFixThread = nil
    end

    if not state then
        notify("Auto Fix Shape", "Auto Fix Shape OFF", 1.5, "info")
        return
    end

    notify("Auto Fix Shape", "Auto Fix Shape ON (2x Scan & Fix)", 2, "success")

    doorState_v2.autoFixThread = task.spawn(function()
        local function getPacketLocal_v2()
            local rs = game:GetService("ReplicatedStorage")
            local pkgs = rs:FindFirstChild("Packages")
            local pkt = pkgs and pkgs:FindFirstChild("Packet")
            return pkt and pkt:FindFirstChild("PacketFunction")
        end

        local function fallbackHighestDoorLocal_v2()
            local puzzleDoorsFolder = workspace:FindFirstChild("Section2")
                and workspace.Section2:FindFirstChild("PuzzleDoor")
                and workspace.Section2.PuzzleDoor:FindFirstChild("Doors")
            if not puzzleDoorsFolder then return nil end

            local bestDoor, bestY = nil, -999999
            for _, puzzleDoor in ipairs(puzzleDoorsFolder:GetChildren()) do
                local doorPortal = puzzleDoor:FindFirstChild("DoorPortal")
                local wood = doorPortal and doorPortal:FindFirstChild("Wood")
                if wood and wood:IsA("BasePart") and wood.Position.Y > bestY then
                    bestY = wood.Position.Y
                    bestDoor = puzzleDoor
                end
            end

            return (bestY >= 0) and bestDoor or nil
        end

        local function runScanFixPassLocal_v2(passLabel)
            local puzzleDoor = doorState_v2.selectedDoor
            if not puzzleDoor or not puzzleDoor.Parent then
                puzzleDoor = fallbackHighestDoorLocal_v2()
                if puzzleDoor then
                    doorState_v2.selectedDoor = puzzleDoor
                end
            end

            if not puzzleDoor then
                notify("Auto Fix Shape", passLabel .. ": Target door not found.", 2, "warning")
                return false
            end

            local detectedCombo = {}
            for _, desc in ipairs(puzzleDoor:GetDescendants()) do
                if desc.Name == "Combos" then
                    for _, item in ipairs(desc:GetDescendants()) do
                        if item:IsA("GuiObject") or item:IsA("BasePart") then
                            if item.Name ~= "SurfaceGui"
                                and item.Name ~= "Combos"
                                and not item:IsA("UIListLayout")
                                and not item:IsA("UIGridLayout")
                            then
                                if not table.find(detectedCombo, item.Name) then
                                    table.insert(detectedCombo, item.Name)
                                end
                            end
                        end
                    end
                end
            end

            if #detectedCombo == 0 then
                notify("Auto Fix Shape", passLabel .. ": No shapes found.", 2, "warning")
                return false
            end

            local packetFunc = getPacketLocal_v2()
            if not packetFunc or not packetFunc:IsA("RemoteFunction") then
                notify("Auto Fix Shape", passLabel .. ": PacketFunction not found!", 2, "error")
                return false
            end

            local ok, err = pcall(function()
                packetFunc:InvokeServer(0, {
                    ["__args"] = { detectedCombo },
                    ["__tree"] = { [1] = "DoorPuzzleService", [2] = "Clicked" },
                    ["__callType"] = 0,
                })
            end)

            if ok then
                notify("Auto Fix Shape", passLabel .. " fixed: " .. table.concat(detectedCombo, ", "), 2, "success")
                return true
            else
                notify("Auto Fix Shape", passLabel .. " error: " .. tostring(err), 2, "error")
                return false
            end
        end

        while doorState_v2.autoFixActive do
            runScanFixPassLocal_v2("Scan Fix 1")
            if not doorState_v2.autoFixActive then break end

            task.wait(doorState_v2.passDelay)
            if not doorState_v2.autoFixActive then break end

            runScanFixPassLocal_v2("Scan Fix 2")
            if not doorState_v2.autoFixActive then break end

            task.wait(doorState_v2.repeatDelay)
        end
    end)
end)





-- ====================================================================
-- SECTION 2 TAB: TELEPORT TO FIND DOOR (BUTTON V2)
-- ====================================================================
S2Tab.createCustomButton("Teleport to Puzzle Door", "Teleports to highest door and fires DoorDetector prompt", function()
    if doorState_v2.isTeleporting then
        notify("Find Door", "Already teleporting! Please wait...", 2, "warning")
        return
    end

    local function findHighestDoorLocal_v2()
        local puzzleDoorsFolder = workspace:FindFirstChild("Section2")
            and workspace.Section2:FindFirstChild("PuzzleDoor")
            and workspace.Section2.PuzzleDoor:FindFirstChild("Doors")

        if not puzzleDoorsFolder then
            return nil, nil, nil
        end

        local targetPuzzleDoor = nil
        local targetWoodPart = nil
        local highestY = -999999

        for _, puzzleDoor in ipairs(puzzleDoorsFolder:GetChildren()) do
            local doorPortal = puzzleDoor:FindFirstChild("DoorPortal")
            local wood = doorPortal and doorPortal:FindFirstChild("Wood")

            if wood and wood:IsA("BasePart") then
                local currentY = wood.Position.Y
                if currentY > highestY then
                    highestY = currentY
                    targetWoodPart = wood
                    targetPuzzleDoor = puzzleDoor
                end
            end
        end

        if targetWoodPart and highestY >= 0 then
            return targetPuzzleDoor, targetWoodPart, highestY
        end

        return nil, nil, nil
    end

    local function fireDoorPromptLocal_v2(puzzleDoor)
        local doorDetector = puzzleDoor and puzzleDoor:FindFirstChild("DoorDetector")
        local prompt = doorDetector and doorDetector:FindFirstChildOfClass("ProximityPrompt")
        if not prompt then return false end

        local origLOS = prompt.RequiresLineOfSight
        local origDist = prompt.MaxActivationDistance
        local origHold = prompt.HoldDuration

        prompt.HoldDuration = 0
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = 50

        local ok = pcall(function()
            fireproximityprompt(prompt)
        end)

        task.wait(0.1)
        pcall(function()
            prompt.HoldDuration = origHold
            prompt.RequiresLineOfSight = origLOS
            prompt.MaxActivationDistance = origDist
        end)

        return ok
    end

    doorState_v2.isTeleporting = true
    notify("Find Door", "Searching for highest door...", 2, "info")

    task.spawn(function()
        local success, err = pcall(function()
            local player = game:GetService("Players").LocalPlayer
            local character = player.Character or player.CharacterAdded:Wait()
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

            if not humanoidRootPart then
                notify("Find Door", "HumanoidRootPart not found!", 2, "error")
                return
            end

            local targetPuzzleDoor, targetWoodPart, highestY = findHighestDoorLocal_v2()
            if not targetPuzzleDoor or not targetWoodPart or not highestY then
                notify("Find Door", "No valid door found (Y < 0 or folder missing).", 2, "warning")
                return
            end

            doorState_v2.selectedDoor = targetPuzzleDoor

            local pos = targetWoodPart.Position
            character:PivotTo(CFrame.new(pos.X, pos.Y + 3, pos.Z))
            humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            humanoidRootPart.AssemblyAngularVelocity = Vector3.zero

            notify("Find Door", "Teleported to highest door. Firing prompt...", 1.5, "info")
            task.wait(0.5)

            fireDoorPromptLocal_v2(targetPuzzleDoor)
            notify("Find Door", "Door ready! Toggle Auto Fix Shape to fix.", 2, "success")
        end)

        if not success then
            notify("Find Door Error", tostring(err), 3, "error")
        end

        doorState_v2.isTeleporting = false
    end)
end)






-- ============================================================
-- SECTION 2 → TELEPORT TO END CHASE
-- ============================================================
S22Tab.createCustomButton("Teleport to End Chase", "Trigger Chase End", function()
    local player = game.Players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    
    if rootPart then
        -- Teleport via PivotTo (mas safe at hindi nag-glitch)
        character:PivotTo(CFrame.new(-3889.054, -57.371, -2292.617))
        
        -- Reset velocity para hindi mag-slide pagka-lapag
        rootPart.AssemblyLinearVelocity = Vector3.zero
        rootPart.AssemblyAngularVelocity = Vector3.zero
        
        notify("Chase End", "📍 Teleported to End Chase", 2, "success")
    else
        notify("Error", "Hindi makita ang Character!", 2, "error")
    end
end)




-- ====================================================================
-- SECTION 2 TAB: SKIP WALK (TELEPORT SEQUENCE)
-- ====================================================================
local SKIP_WALK_LOCATIONS = {
    CFrame.new(4240.901, 25.269, -2339.474),
    CFrame.new(4241.483, 27.676, -2519.480)
}

local isSkippingWalk = false

S3Tab.createCustomButton("Skip Walk", "Teleports through the skip walk sequence with a 1-second delay", function()
    if isSkippingWalk then
        notify("Skip Walk", "Already running!", 2, "warning")
        return
    end

    local player = game:GetService("Players").LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp then
        notify("Skip Walk", "HumanoidRootPart not found!", 3, "error")
        return
    end

    isSkippingWalk = true

    task.spawn(function()
        -- 1. Teleport sa Unang CFrame
        hrp.CFrame = SKIP_WALK_LOCATIONS[1]
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        notify("Skip Walk", "Step 1/2: Waiting 1s...", 1, "info")

        -- 2. Maghintay ng 1 segundo
        task.wait(1)

        -- I-check ulit kung buhay o naroon pa ang character bago ang sunod na TP
        char = player.Character
        hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            -- 3. Teleport sa Pangalawang CFrame
            hrp.CFrame = SKIP_WALK_LOCATIONS[2]
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            notify("Skip Walk", "Step 2/2: Skip walk complete!", 2, "success")
        end

        isSkippingWalk = false
    end)
end)


-- ============================================================
-- SECTION 3 TAB: AUTO ENZUKAI PROMPT (Closest Boat for Player)
-- ============================================================
local isAutoPromptActive = false

local function triggerPromptSafely(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end

    local origEnabled = prompt.Enabled
    local origLOS = prompt.RequiresLineOfSight
    local origDist = prompt.MaxActivationDistance
    local origHold = prompt.HoldDuration

    prompt.Enabled = true
    prompt.RequiresLineOfSight = false
    if prompt.MaxActivationDistance < 100 then
        prompt.MaxActivationDistance = 100
    end
    prompt.HoldDuration = 0

    local fired = false
    if fireproximityprompt then
        fired = pcall(function()
            fireproximityprompt(prompt)
        end)
    end

    if not fired then
        pcall(function()
            prompt:InputHoldBegin()
            task.wait(0.05)
            prompt:InputHoldEnd()
            fired = true
        end)
    end

    task.wait(0.05)
    pcall(function()
        prompt.HoldDuration = origHold
        prompt.RequiresLineOfSight = origLOS
        prompt.MaxActivationDistance = origDist
        prompt.Enabled = origEnabled
    end)

    return fired
end

local function getClosestEnzukaiPrompt(section)
    local mindGame = section and section:FindFirstChild("MindGame")
    local boats = mindGame and mindGame:FindFirstChild("Boats")
    if not boats then return nil end

    local player = game:GetService("Players").LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    local closestPrompt = nil
    local shortestDist = math.huge
    local firstFallbackPrompt = nil

    for _, boat in ipairs(boats:GetChildren()) do
        local ez = boat:FindFirstChild("EnzukaiGame")
        local rp = ez and ez:FindFirstChild("RootPart")
        local att = rp and rp:FindFirstChild("PromptAttachment")
        local prompt = att and att:FindFirstChild("ProximityPrompt")

        if prompt and prompt:IsA("ProximityPrompt") then
            if not firstFallbackPrompt then
                firstFallbackPrompt = prompt
            end

            if hrp and rp and rp:IsA("BasePart") then
                local dist = (hrp.Position - rp.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    closestPrompt = prompt
                end
            end
        end
    end

    return closestPrompt or firstFallbackPrompt
end

task.spawn(function()
    while true do
        if isAutoPromptActive then
            pcall(function()
                local section = workspace:FindFirstChild("Section2.5") or workspace:FindFirstChild("Section2_5")
                if section then
                    local targetPrompt = getClosestEnzukaiPrompt(section)
                    if targetPrompt then
                        triggerPromptSafely(targetPrompt)
                    end
                end
            end)
        end
        task.wait(0.25)
    end
end)



S3Tab.createToggle("Auto Enzukai Prompt", "Automatically Fire Enzukai Prompt", function(state)
    isAutoPromptActive = state

    if state then
        notify("Auto Prompt", "Naka-ON na! (Closest Boat)", 2, "success")
    else
        notify("Auto Prompt", "Naka-OFF na.", 2, "info")
    end
end)


-- ====================================================================
-- SECTION 3.3 TAB (S33Tab): TRIGGER START GAME BUTTON
-- ====================================================================
S33Tab.createCustomButton("Trigger Start Game", "Triggers Section3 GameStart TouchInterest", function()
    local function getGameStartTargetLocal_v2()
        local sec3 = workspace:FindFirstChild("Section3")
        if not sec3 then return nil, nil end

        local gameStart = sec3:FindFirstChild("GameStart", true)
        if gameStart then
            if gameStart:IsA("BasePart") then
                local ti = gameStart:FindFirstChildOfClass("TouchTransmitter") or gameStart:FindFirstChild("TouchInterest")
                return gameStart, ti
            elseif gameStart:IsA("TouchTransmitter") or gameStart.Name == "TouchInterest" then
                local parentPart = gameStart.Parent
                if parentPart and parentPart:IsA("BasePart") then
                    return parentPart, gameStart
                end
            else
                for _, desc in ipairs(gameStart:GetDescendants()) do
                    if desc:IsA("BasePart") then
                        local ti = desc:FindFirstChildOfClass("TouchTransmitter") or desc:FindFirstChild("TouchInterest")
                        return desc, ti
                    end
                end
            end
        end

        for _, desc in ipairs(sec3:GetDescendants()) do
            if desc:IsA("TouchTransmitter") or desc.Name == "TouchInterest" then
                local p = desc.Parent
                if p and p:IsA("BasePart") then
                    return p, desc
                end
            end
        end

        return nil, nil
    end

    local Players = game:GetService("Players")
    local player = LocalPlayer or Players.LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp then
        notify("Start Game", "Character / HumanoidRootPart not found!", 2, "error")
        return
    end

    local targetPart, touchInst = getGameStartTargetLocal_v2()
    if not targetPart then
        notify("Start Game", "Section3.GameStart not found!", 2.5, "error")
        return
    end

    local ok, err = pcall(function()
        if typeof(firetouchinterest) == "function" then
            firetouchinterest(hrp, targetPart, 0)
            task.wait(0.05)
            firetouchinterest(hrp, targetPart, 1)
        else
            local origCF = hrp.CFrame
            if char then
                char:PivotTo(targetPart.CFrame)
            else
                hrp.CFrame = targetPart.CFrame
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            task.wait(0.15)
            if char then
                char:PivotTo(origCF)
            else
                hrp.CFrame = origCF
            end
        end
    end)

    if ok then
        local infoText = touchInst and "Triggered GameStart TouchInterest!" or "Triggered GameStart part!"
        notify("Start Game", infoText, 2, "success")
    else
        notify("Start Game Error", tostring(err), 3, "error")
    end
end)




-- ============================================================
-- SECTION 3 TAB: DISABLE ISAMU (Toggle)
-- ============================================================
S33Tab.createToggle("Disable Isamu", "Ignore Isamu", function(state)
    if state then
        if _G.IsamuConnection then
            _G.IsamuConnection:Disconnect()
            _G.IsamuConnection = nil
        end

        _G.IsamuConnection = game:GetService("RunService").Heartbeat:Connect(function()
            local section3 = workspace:FindFirstChild("Section3")
            local isamuModel = section3 and section3:FindFirstChild("IsamuAI")

            if isamuModel then
                for _, obj in ipairs(isamuModel:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        obj.CanTouch = false
                        obj.CanCollide = false
                    elseif obj:IsA("TouchTransmitter") then
                        obj:Destroy()
                    end
                end
            end
        end)

        notify("Disable Isamu", "Naka-ON na! Ignoring IsamuAI.", 2, "success")
    else
        if _G.IsamuConnection then
            _G.IsamuConnection:Disconnect()
            _G.IsamuConnection = nil
        end

        notify("Disable Isamu", "Naka-OFF na.", 2, "info")
    end
end)



-- ============================================================
-- FATHER AUTO SAFE SPOT
-- ============================================================
local safeSpotConnection = nil
local safeSpotCFrame = CFrame.new(1136.000, 29.324, -2400.000)

S33Tab.createToggle("Father Auto Safe Spot", "Active only when SanityFrame is visible", function(state)
    -- I-disconnect kung existing bago mag-umpisa
    if safeSpotConnection then
        safeSpotConnection:Disconnect()
        safeSpotConnection = nil
    end

    if state then
        local Players = game:GetService("Players")
        local localPlayer = Players.LocalPlayer
        
        notify("Safe Spot", "Naka-ON na! Waiting for SanityFrame...", 2, "success")

        safeSpotConnection = game:GetService("RunService").Heartbeat:Connect(function()
            -- 1. Hanapin ang SanityFrame
            local playerGui = localPlayer:FindFirstChild("PlayerGui")
            local handlerGui = playerGui and playerGui:FindFirstChild("03_Handler")
            local sanityFrame = handlerGui and handlerGui:FindFirstChild("SanityFrame")

            -- 2. Check kung Visible
            if not (sanityFrame and sanityFrame.Visible) then
                -- 🔥 KUNG HINDI VISIBLE, AUTO-OFF NATIN!
                if safeSpotConnection then
                    safeSpotConnection:Disconnect()
                    safeSpotConnection = nil
                end
                notify("Safe Spot", "SanityFrame closed! Auto-disabling.", 2, "warning")
                forceToggleOff("Father Auto Safe Spot")
                return -- Tapusin na yung Heartbeat
            end

            -- 3. Kung Visible, I-lock sa safe spot
            local character = localPlayer.Character
            local rootPart = character and character:FindFirstChild("HumanoidRootPart")

            if rootPart then
                rootPart.CFrame = safeSpotCFrame
                rootPart.AssemblyLinearVelocity = Vector3.zero
                rootPart.AssemblyAngularVelocity = Vector3.zero
            end
        end)
    else
        -- Normal OFF logic (Kapag pinindot mo yung toggle)
        notify("Safe Spot", "Naka-OFF na.", 2, "info")
    end
end)






local function triggerTouchInterest(targetPart)
    local Players = game:GetService("Players")
    local player = LocalPlayer or Players.LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp or not targetPart or not targetPart:IsA("BasePart") then
        return false
    end

    if firetouchinterest then
        firetouchinterest(hrp, targetPart, 0)
        task.wait(0.05)
        firetouchinterest(hrp, targetPart, 1)
        return true
    end
    return false
end

S4Tab.createCustomButton("GhostTrain: Train Trigger", "Fires TouchInterest on TrainTrigger", function()
    local sec = workspace:FindFirstChild("Section3.5") or workspace:FindFirstChild("Section3_5")
    local ghostTrain = sec and sec:FindFirstChild("GhostTrain")
    local triggerPart = ghostTrain and ghostTrain:FindFirstChild("TrainTrigger")

    if triggerPart and triggerTouchInterest(triggerPart) then
        notify("GhostTrain", "Fired TrainTrigger!", 2, "success")
    else
        notify("GhostTrain", "TrainTrigger or firetouchinterest not found!", 3, "error")
    end
end)



S4Tab.createCustomButton("GhostTrain: Enter to Train", "Fires TouchInterest on TeleportStart", function()
    local sec = workspace:FindFirstChild("Section3.5") or workspace:FindFirstChild("Section3_5")
    local ghostTrain = sec and sec:FindFirstChild("GhostTrain")
    local tpStartPart = ghostTrain and ghostTrain:FindFirstChild("TeleportStart")

    if tpStartPart and triggerTouchInterest(tpStartPart) then
        notify("GhostTrain", "Fired TeleportStart!", 2, "success")
    else
        notify("GhostTrain", "TeleportStart or firetouchinterest not found!", 3, "error")
    end
end)




local LARVAE_SUBMIT_CFRAME = CFrame.new(1936.610, 19.545, 4646.815)
local isCollectingLarvae = false

local function teleportLarvaeTo(cf)
    local player = game:GetService("Players").LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = cf
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

S44Tab.createCustomButton("Collect 1 Larvae and Submit", "Collects a single Larvae and submits it once to DogWall", function()
    if isCollectingLarvae then
        notify("Larvae", "Already running! Please wait...", 2, "warning")
        return
    end

    local player = game:GetService("Players").LocalPlayer
    local char = player and player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        notify("Larvae", "Character not found!", 2, "error")
        return
    end

    isCollectingLarvae = true
    notify("Larvae", "Scanning for Larvae...", 1.5, "info")

    task.spawn(function()
        local success, err = pcall(function()
            -- 1. Isang beses lang maghahanap sa buong Workspace para sa LarvaeGiver
            local larvaeGiver = workspace:FindFirstChild("LarvaeGiver", true)

            if larvaeGiver then
                local targetPart = larvaeGiver:FindFirstChild("RootPart") or (larvaeGiver:IsA("BasePart") and larvaeGiver)
                local targetCF = targetPart
                    and (targetPart:IsA("BasePart") and targetPart.CFrame or targetPart:GetPivot())
                    or larvaeGiver:GetPivot()

                -- Teleport sa Larvae
                teleportLarvaeTo(targetCF + Vector3.new(0, 3, 0))
                task.wait(0.4)

                -- Hanapin at i-fire ang ProximityPrompt
                local prompt = larvaeGiver:FindFirstChild("ProximityPrompt", true)
                if prompt and prompt:IsA("ProximityPrompt") then
                    fireproximityprompt(prompt)
                    notify("Larvae", "Larvae collected! Submitting...", 1.5, "info")
                else
                    notify("Larvae", "Prompt not found on Larvae!", 2, "error")
                    return
                end
            else
                notify("Larvae", "No Larvae found in workspace!", 2, "warning")
                return
            end

            task.wait(0.6)

            -- 2. Teleport sa DogWall para i-submit
            teleportLarvaeTo(LARVAE_SUBMIT_CFRAME)
            task.wait(0.4)

            -- Hanapin at i-fire ang submit prompt sa DogWall
            local dogWall = workspace:FindFirstChild("DogWall", true)
            local submitPrompt = dogWall and dogWall:FindFirstChild("ProximityPrompt", true)

            if submitPrompt and submitPrompt:IsA("ProximityPrompt") then
                fireproximityprompt(submitPrompt)
                notify("Larvae", "Successfully submitted!", 2, "success")
            else
                notify("Larvae", "Submit prompt not found!", 2, "warning")
            end
        end)

        if not success then
            notify("Larvae Error", tostring(err), 3, "error")
        end

        isCollectingLarvae = false
    end)
end)



-- ============================================================
-- SECTION 4 TAB: SECTION 4 DOOR (TELEPORT & FIRE PROMPT)
-- ============================================================
S44Tab.createCustomButton("Teleport and Door Enter", "Gets Door CFrame, teleports, and fires Prompt", function()
    task.spawn(function()
        local Players = game:GetService("Players")
        local player = LocalPlayer or Players.LocalPlayer
        local char = player and player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")

        if not hrp then
            notify("Section 4 Door", "HumanoidRootPart not found!", 3, "error")
            return
        end

        local sec4 = workspace:FindFirstChild("Section4")
        local door = sec4 and sec4:FindFirstChild("Door")
        if not door then
            notify("Section 4 Door", "Door not found!", 3, "error")
            return
        end

        -- Kunin ang CFrame ng Door (kahit BasePart o Model)
        local doorCF = door:IsA("BasePart") and door.CFrame or door:GetPivot()
        char:PivotTo(doorCF * CFrame.new(0, 2, 0))
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero

        task.wait(0.4) -- Hintayin mag-sync ang position bago mag-fire

        local prompt = door:FindFirstChild("Prompt", true) or door:FindFirstChildOfClass("ProximityPrompt")
        if prompt and prompt:IsA("ProximityPrompt") then
            local origHold = prompt.HoldDuration
            local origLOS = prompt.RequiresLineOfSight
            local origDist = prompt.MaxActivationDistance

            prompt.HoldDuration = 0
            prompt.RequiresLineOfSight = false
            prompt.MaxActivationDistance = 50

            pcall(function() fireproximityprompt(prompt) end)

            task.wait(0.1)
            prompt.HoldDuration = origHold
            prompt.RequiresLineOfSight = origLOS
            prompt.MaxActivationDistance = origDist

            notify("Section 4 Door", "Teleported & fired Door Prompt!", 2, "success")
        else
            notify("Section 4 Door", "Prompt not found on Door!", 3, "error")
        end
    end)
end)


-- ============================================================
-- SECTION 4 TAB: HOLE (TELEPORT TO HOLE)
-- ============================================================
S444Tab.createCustomButton("Teleport to Hole Version", "Teleport to Hole", function()
    local Players = game:GetService("Players")
    local player = LocalPlayer or Players.LocalPlayer
    local character = player and player.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")

    if rootPart then
        rootPart.CFrame = CFrame.new(2370.575, -1.333, 6127.396)
        rootPart.AssemblyLinearVelocity = Vector3.zero
        rootPart.AssemblyAngularVelocity = Vector3.zero
        notify("Hole", "Teleported to Hole!", 2, "success")
    else
        notify("Hole", "HumanoidRootPart not found!", 3, "error")
    end
end)

-- ============================================================
-- SECTION 4 TAB: TELEPORT TO SECTION 5
-- ============================================================
S444Tab.createCustomButton("FireTouch to Hole Version", "Fires TouchInterest on TeleportToSection5", function()
    local sec = workspace:FindFirstChild("Section4.5") or workspace:FindFirstChild("Section4_5")
    local tpSec5Part = sec and sec:FindFirstChild("TeleportToSection5")

    if tpSec5Part and triggerTouchInterest(tpSec5Part) then
        notify("Section 4.5", "Fired TeleportToSection5!", 2, "success")
    else
        notify("Section 4.5", "TeleportToSection5 or firetouchinterest not found!", 3, "error")
    end
end)



-- ====================================================================
-- SECTION 5 TAB: AUTO SPOT TOGGLE (ISPY SERVICE)
-- ====================================================================
local autoSpotActive = false
local spotTask = nil

S5Tab.createToggle("Auto Spot Yurei", "Automatically Remove Yurei", function(state)
    autoSpotActive = state

    if spotTask then
        task.cancel(spotTask)
        spotTask = nil
    end

    if autoSpotActive then
        notify("Auto Spot", "Auto Spot ON", 1.5, "success")

        spotTask = task.spawn(function()
            local replicatedStorage = game:GetService("ReplicatedStorage")

            while autoSpotActive do
                local packages = replicatedStorage:FindFirstChild("Packages")
                local packet = packages and packages:FindFirstChild("Packet")
                local packetFunc = packet and packet:FindFirstChild("PacketFunction")

                if packetFunc and packetFunc:IsA("RemoteFunction") then
                    pcall(function()
                        packetFunc:InvokeServer(0, {
                            ["__args"] = {},
                            ["__tree"] = {
                                [1] = "IspyService",
                                [2] = "Spotted"
                            },
                            ["__callType"] = 0
                        })
                    end)
                end

                task.wait(0.5)
            end
        end)
    else
        notify("Auto Spot", "Auto Spot OFF", 1.5, "info")
    end
end)



-- ====================================================================
-- SECTION 5 TAB: AUTO SCAN ITEM TOGGLE (With Live Detection)
-- ====================================================================
scannedMatches = scannedMatches or {}
isAutoScanActive = isAutoScanActive or false
local autoScanTask = nil

S5Tab.createToggle("Auto Scan Item", "Automatically Scan Items and Send Notification", function(state)
    isAutoScanActive = state

    if autoScanTask then
        task.cancel(autoScanTask)
        autoScanTask = nil
    end

    if not state then
        scannedMatches = {}
        notify("Auto Scan", "Auto Scan OFF", 1.5, "info")
        return
    end

    notify("Auto Scan", "Auto Scan ON! Watching Section5 TextLabel...", 2, "success")

    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    local localItems = {
        "Godzilla", "Fan", "Pineapple", "Hat", "Doll", "Apple", "Sword", "Book", "Key",
        "Arrow", "Bell", "Eyes", "Vase", "SunSymbol", "Butterfly", "Horse", "Foot",
        "Hawk", "Crystal", "JapaneseStoneLantern", "Amongus", "Skull", "TraditionalLantern",
        "Katana", "Crown", "Telephone", "Oni", "Tank", "RubberDuck", "Moustache", "Painting",
        "Fish", "MailBox", "Trash", "Cat", "KintoruHead", "VoDooDoll", "DeerSkull",
        "TeddyBear", "WorkingLantern", "Trap", "RiceBarrel", "Alien", "Mask"
    }

    autoScanTask = task.spawn(function()
        local lastTextProcessed = ""

        while isAutoScanActive do
            local targetText = ""
            pcall(function()
                local section5 = playerGui:FindFirstChild("Section5")
                if section5 then
                    local textLbl = section5:FindFirstChild("TextLabel")
                    if textLbl and textLbl:IsA("TextLabel") then
                        targetText = textLbl.Text
                    end
                end
            end)

            if targetText ~= "" and targetText ~= lastTextProcessed then
                lastTextProcessed = targetText
                local newMatches = {}

                for itemTarget in string.gmatch(targetText, "[^,]+") do
                    local cleanTargetName = string.gsub(itemTarget, "^%s*(.-)%s*$", "%1")
                    local targetNormalized = cleanTargetName:lower():gsub("%s+", "")

                    for _, validItem in ipairs(localItems) do
                        local validNormalized = validItem:lower():gsub("%s+", "")
                        if validNormalized == targetNormalized then
                            local exists = false
                            for _, m in ipairs(newMatches) do
                                if m == validItem then
                                    exists = true
                                    break
                                end
                            end
                            if not exists then
                                table.insert(newMatches, validItem)
                            end
                        end
                    end
                end

                scannedMatches = newMatches

                if #scannedMatches > 0 then
                    notify("Auto Scan", "Cursed Item: " .. table.concat(scannedMatches, ", "), 3, "success")
                end
            end

            task.wait(0.5)
        end
    end)
end)


-- ====================================================================
-- SECTION 5 TAB: ISPY HOUSE (PER CLICK) BUTTON
-- ====================================================================
local ISPY_HOUSES = {
    { name = "House 1", cframe = CFrame.new(1682.987, 32.865, -764.905) },
    { name = "House 2", cframe = CFrame.new(2074.665, 32.879, -793.259) },
    { name = "House 3", cframe = CFrame.new(2193.862, 32.881, -490.308) },
    { name = "House 4", cframe = CFrame.new(1646.422, 32.797, -449.143) },
    { name = "House 5", cframe = CFrame.new(1870.938, 32.881, -466.799) }
}

local currentHouseIndex = 1
local isFindingHouse = false

local function teleportHouseTo(cf)
    local player = game:GetService("Players").LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = cf
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

local function getClosestHousePrompt()
    local player = game:GetService("Players").LocalPlayer
    local hrp = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local closestPrompt = nil
    local shortestDistance = math.huge

    local section5 = workspace:FindFirstChild("Section5")
    local ispy = section5 and section5:FindFirstChild("ISPY")
    local houses = ispy and ispy:FindFirstChild("Houses")

    if houses then
        for _, houseFolder in ipairs(houses:GetChildren()) do
            local playerPart = houseFolder:FindFirstChild("Player")
            local hrPart = playerPart and playerPart:FindFirstChild("HumanoidRootPart")
            local prompt = hrPart and hrPart:FindFirstChild("ProximityPrompt")

            if hrPart and prompt then
                local dist = (hrp.Position - hrPart.Position).Magnitude
                if dist < 12 and dist < shortestDistance then
                    shortestDistance = dist
                    closestPrompt = prompt
                end
            end
        end
    end

    return closestPrompt
end

S5Tab.createCustomButton("Find House", "Teleport to House 1 to House 5", function()
    if isFindingHouse then
        notify("Find House", "Please wait...", 1.5, "warning")
        return
    end

    local player = game:GetService("Players").LocalPlayer
    local char = player and player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        notify("Find House", "Character Not Found!", 2, "error")
        return
    end

    isFindingHouse = true
    local houseData = ISPY_HOUSES[currentHouseIndex]

    task.spawn(function()
        teleportHouseTo(houseData.cframe)
        task.wait(0.35)

        local prompt = getClosestHousePrompt()
        if prompt then
            pcall(function() fireproximityprompt(prompt) end)
            notify("Find House", "Checked " .. houseData.name .. " & fired prompt!", 2, "success")
        else
            local fallbackPrompt = workspace:FindFirstChild("ProximityPrompt", true)
            if fallbackPrompt and fallbackPrompt:IsA("ProximityPrompt") then
                pcall(function() fireproximityprompt(fallbackPrompt) end)
                notify("Find House", "Checked " .. houseData.name .. " (Fallback prompt)", 2, "info")
            else
                notify("Find House", "Teleported to " .. houseData.name .. " (No prompt)", 2, "warning")
            end
        end

        currentHouseIndex = currentHouseIndex + 1
        if currentHouseIndex > #ISPY_HOUSES then
            currentHouseIndex = 1
        end

        isFindingHouse = false
    end)
end)



-- ====================================================================
-- SECTION 5 TAB: FIRE SCANNED ITEMS BUTTON
-- ====================================================================
local isClickingCursedItems = false

S5Tab.createCustomButton("Auto Click Cursed Items", "Automatically Click the Cursed Items", function()
    if isClickingCursedItems then
        notify("Auto Click", "Already clicking items! Please wait...", 2, "warning")
        return
    end

    if not isAutoScanActive then
        notify("Auto Click", "Must Turn on Scanner First", 3, "warning")
        return
    end

    if not scannedMatches or #scannedMatches == 0 then
        notify("Auto Click", "Items not Found", 3, "warning")
        return
    end

    isClickingCursedItems = true
    notify("Auto Click", "Starting Click (" .. tostring(#scannedMatches) .. " items)...", 2, "info")

    task.spawn(function()
        local success, err = pcall(function()
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local packetFunc = ReplicatedStorage:FindFirstChild("Packages")
                and ReplicatedStorage.Packages:FindFirstChild("Packet")
                and ReplicatedStorage.Packages.Packet:FindFirstChild("PacketFunction")

            for _, itemName in ipairs(scannedMatches) do
                if packetFunc and packetFunc:IsA("RemoteFunction") then
                    pcall(function()
                        packetFunc:InvokeServer(0, {
                            ["__args"] = { itemName },
                            ["__tree"] = { "IspyService", "Clicked" },
                            ["__callType"] = 0
                        })
                    end)
                end

                task.wait(0.5)
            end
        end)

        if not success then
            notify("Auto Click Error", tostring(err), 3, "error")
        else
            notify("Auto Click", "Complete", 3, "success")
        end

        isClickingCursedItems = false
    end)
end)


-- ====================================================================
-- SECTION 5 TAB: DELETE BOSS WALLS & DECORS BUTTON
-- ====================================================================
S55Tab.createCustomButton("Delete Boss Walls & Decors", "Deletes invisible walls and specific structural models in Section 5 Boss build", function()
    local success, err = pcall(function()
        local buildFolder = workspace:FindFirstChild("Section5")
            and workspace.Section5:FindFirstChild("Boss")
            and workspace.Section5.Boss:FindFirstChild("Build")

        if not buildFolder then
            notify("Clean Boss", "Build folder not found in Section 5!", 2, "error")
            return
        end

        local deletedCount = 0

        local namesToDelete = {
            ["InvisWall"] = true,
            ["c01-15k"] = true,
            ["roman1-10k"] = true,
            ["roman2-5k"] = true,
            ["roman3-8k"] = true
        }

        for _, obj in ipairs(buildFolder:GetChildren()) do
            if namesToDelete[obj.Name] then
                obj:Destroy()
                deletedCount = deletedCount + 1
            end
        end

        if deletedCount > 0 then
            notify("Clean Boss", "Successfully deleted " .. deletedCount .. " objects!", 2, "success")
        else
            notify("Clean Boss", "No matching objects left to delete.", 2, "info")
        end
    end)

    if not success then
        notify("Clean Boss Error", tostring(err), 3, "error")
    end
end)


--[[
-- ====================================================================
-- SECTION 5 TAB: ESP YUREI TOGGLE (WHOLE MODEL V2)
-- ====================================================================
local espYureiActive_v2 = false
local espYureiTask_v2 = nil

local YUREI_MODEL_NAMES_v2 = {
    Yurei = Color3.fromRGB(0, 255, 255),   -- Cyan para sa Yurei model
    YureiNM = Color3.fromRGB(255, 0, 255)  -- Magenta para sa YureiNM model
}

local function getYureiModels_v2()
    local bossFolder = workspace:FindFirstChild("Section5")
        and workspace.Section5:FindFirstChild("Boss")
        and workspace.Section5.Boss:FindFirstChild("MonsterFolder")

    local foundModels = {}
    if not bossFolder then return foundModels end

    local seen = {}
    for modelName, color in pairs(YUREI_MODEL_NAMES_v2) do
        local direct = bossFolder:FindFirstChild(modelName)
        if direct and direct:IsA("Model") and not seen[direct] then
            seen[direct] = true
            table.insert(foundModels, { model = direct, color = color })
        end
    end

    -- Fallback scan kung sakaling naka-nest o na-respawn sa loob ng MonsterFolder
    for _, desc in ipairs(bossFolder:GetDescendants()) do
        if desc:IsA("Model") and not seen[desc] then
            local color = YUREI_MODEL_NAMES_v2[desc.Name]
            if color then
                seen[desc] = true
                table.insert(foundModels, { model = desc, color = color })
            end
        end
    end

    return foundModels
end

local function clearYureiModelHighlights_v2()
    local bossFolder = workspace:FindFirstChild("Section5")
        and workspace.Section5:FindFirstChild("Boss")
        and workspace.Section5.Boss:FindFirstChild("MonsterFolder")

    if not bossFolder then return end

    for _, desc in ipairs(bossFolder:GetDescendants()) do
        if desc:IsA("Highlight") and desc.Name == "YureiESP_v2" then
            desc:Destroy()
        end
    end
end

local function applyWholeModelHighlight_v2(model, fillColor)
    if not model or not model:IsA("Model") or not model.Parent then return end

    local hl = model:FindFirstChild("YureiESP_v2")
    if not hl then
        hl = Instance.new("Highlight")
        hl.Name = "YureiESP_v2"
        hl.Adornee = model
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillTransparency = 0.45
        hl.OutlineTransparency = 0
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.Parent = model
    end

    hl.Adornee = model
    hl.FillColor = fillColor
end

S55Tab.createToggle("ESP Yurei", "Highlight whole Yurei and YureiNM models", function(state)
    espYureiActive_v2 = state

    if espYureiTask_v2 then
        task.cancel(espYureiTask_v2)
        espYureiTask_v2 = nil
    end

    if not state then
        clearYureiModelHighlights_v2()
        notify("ESP Yurei", "ESP Yurei OFF", 1.5, "info")
        return
    end

    notify("ESP Yurei", "ESP Yurei ON (Whole Model)", 1.5, "success")

    espYureiTask_v2 = task.spawn(function()
        while espYureiActive_v2 do
            pcall(function()
                local models = getYureiModels_v2()
                for _, entry in ipairs(models) do
                    applyWholeModelHighlight_v2(entry.model, entry.color)
                end
            end)
            task.wait(0.5)
        end

        clearYureiModelHighlights_v2()
    end)
end)

--]]

-- 🔥 FIXED HELPER: Hahanapin yung toggle sa CoreGui at PlayerGui
local function forceToggleOff(toggleTitle)
    local searchRoots = {
        (gethui and gethui() or game:GetService("CoreGui")), -- Yung mismong IOHUB UI mo
        game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
    }
    
    for _, root in ipairs(searchRoots) do
        if root then
            for _, gui in ipairs(root:GetDescendants()) do
                if gui:IsA("TextButton") then
                    local lbl = gui:FindFirstChildOfClass("TextLabel")
                    if lbl and lbl.Text == toggleTitle then
                        -- Nahanap na! Pindutin ang click event para mag-animate pabalik
                        if firesignal then
                            pcall(firesignal, gui.MouseButton1Click)
                        else
                            pcall(function() gui:Activate() end)
                        end
                        return true
                    end
                end
            end
        end
    end
    return false
end

local autoFirePromptTabActive = false
local autoFirePromptTask = nil

S55Tab.createToggle("Auto Fire Prompt", "Fires prompts ONLY if BossFight GUI is enabled", function(state)
    autoFirePromptTabActive = state

    if autoFirePromptTask then
        task.cancel(autoFirePromptTask)
        autoFirePromptTask = nil
    end

    if not state then
        notify("Auto Fire Prompt", "Auto Fire Prompt OFF", 1.5, "info")
        return
    end

    notify("Auto Fire Prompt", "Auto Fire Prompt ON", 1.5, "success")

    autoFirePromptTask = task.spawn(function()
        while autoFirePromptTabActive do
            local playerGui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
            local bossGui = playerGui and playerGui:FindFirstChild("BossFight")
            
            if not (bossGui and bossGui.Enabled) then
                notify("Auto Fire Prompt", "BossFight ended! Auto-disabling toggle.", 2, "warning")
                
                -- I-trigger yung force toggle off
                forceToggleOff("Auto Fire Prompt")
                
                autoFirePromptTabActive = false -- Force stop yung loop
                break
            end

            pcall(function()
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then
                        d.HoldDuration = 0
                        fireproximityprompt(d)
                    end
                end
            end)
            
            task.wait(0.2)
        end
    end)
end)





--[[
-- ====================================================================
-- SECTION 5 TAB: BOSS SAFE SPOT & SHARED STATE (V2)
-- ====================================================================
local bossSafeSpotCFrame = CFrame.new(3078.000, 17.000, -540.000)
local isCollectingKatana = false

local s5BossState_v2 = {
    vineActive = false,
    vineDangerActive = false, -- true kapag Y < 32 (danger / bawal mag-collect)
    vinePhase = "idle",       -- "waiting_31_below" | "waiting_32_up" | "idle"
    vineThread = nil,
    vineBelowThresholdY = 31, -- Y < 32 (kasama ang 31 pababa at decimals tulad ng 31.4)
    vineSafeMinY = 32,        -- Y >= 32 para bumalik sa Safe Spot
    vineHeightOffset = 200,
    vineCheckInterval = 0.1,
    vineNotifyStayInterval = 1.2,
    safeSpotCFrame = bossSafeSpotCFrame,

    espActive = false,
    espThread = nil,
    espInterval = 0.5,
    espHighlightName = "YureiESP_v2",
    espColors = {
        Yurei = Color3.fromRGB(0, 255, 255),
        YureiNM = Color3.fromRGB(255, 0, 255)
    }
}

-- ====================================================================
-- SECTION 5 TAB: ESP YUREI TOGGLE (WHOLE MODEL V2)
-- ====================================================================
S55Tab.createToggle("ESP Yurei", "Highlight whole Yurei and YureiNM models", function(state)
    local function getYureiModelsLocal_v2()
        local bossFolder = workspace:FindFirstChild("Section5")
            and workspace.Section5:FindFirstChild("Boss")
            and workspace.Section5.Boss:FindFirstChild("MonsterFolder")

        local foundModels = {}
        if not bossFolder then return foundModels end

        local seen = {}
        for modelName, color in pairs(s5BossState_v2.espColors) do
            local direct = bossFolder:FindFirstChild(modelName)
            if direct and direct:IsA("Model") and not seen[direct] then
                seen[direct] = true
                table.insert(foundModels, { model = direct, color = color })
            end
        end

        for _, desc in ipairs(bossFolder:GetDescendants()) do
            if desc:IsA("Model") and not seen[desc] then
                local color = s5BossState_v2.espColors[desc.Name]
                if color then
                    seen[desc] = true
                    table.insert(foundModels, { model = desc, color = color })
                end
            end
        end

        return foundModels
    end

    local function clearYureiHighlightsLocal_v2()
        local bossFolder = workspace:FindFirstChild("Section5")
            and workspace.Section5:FindFirstChild("Boss")
            and workspace.Section5.Boss:FindFirstChild("MonsterFolder")

        if not bossFolder then return end

        for _, desc in ipairs(bossFolder:GetDescendants()) do
            if desc:IsA("Highlight") and desc.Name == s5BossState_v2.espHighlightName then
                desc:Destroy()
            end
        end
    end

    local function applyModelHighlightLocal_v2(model, fillColor)
        if not model or not model:IsA("Model") or not model.Parent then return end

        local hl = model:FindFirstChild(s5BossState_v2.espHighlightName)
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = s5BossState_v2.espHighlightName
            hl.Adornee = model
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillTransparency = 0.45
            hl.OutlineTransparency = 0
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.Parent = model
        end

        hl.Adornee = model
        hl.FillColor = fillColor
    end

    s5BossState_v2.espActive = state

    if s5BossState_v2.espThread then
        task.cancel(s5BossState_v2.espThread)
        s5BossState_v2.espThread = nil
    end

    if not state then
        clearYureiHighlightsLocal_v2()
        notify("ESP Yurei", "ESP Yurei OFF", 1.5, "info")
        return
    end

    notify("ESP Yurei", "ESP Yurei ON (Whole Model)", 1.5, "success")

    s5BossState_v2.espThread = task.spawn(function()
        while s5BossState_v2.espActive do
            pcall(function()
                local models = getYureiModelsLocal_v2()
                for _, entry in ipairs(models) do
                    applyModelHighlightLocal_v2(entry.model, entry.color)
                end
            end)
            task.wait(s5BossState_v2.espInterval)
        end

        clearYureiHighlightsLocal_v2()
    end)
end)

-- ====================================================================
-- SECTION 5 TAB: AUTO SAFESPOT VINE ATTACK TOGGLE (V2 - 31 BELOW / 32 UP CYCLE)
-- ====================================================================
S55Tab.createToggle("Auto SafeSpot Vine Attack", "Waits for Y <= 31 (safe), lifts +200 & waits for Y >= 32, then returns", function(state)
    local function setVineFlyLocal_v2(character, flyState)
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local hum = character:FindFirstChild("Humanoid")
        if not hrp then return end

        if flyState then
            if not hrp:FindFirstChild("VineSafeFlyVel_v2") then
                local bv = Instance.new("BodyVelocity")
                bv.Name = "VineSafeFlyVel_v2"
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.zero
                bv.Parent = hrp

                local bg = Instance.new("BodyGyro")
                bg.Name = "VineSafeFlyGyro_v2"
                bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                bg.P = 1000
                bg.Parent = hrp
            end
            if hum then hum.PlatformStand = true end
        else
            for _, v in ipairs(hrp:GetChildren()) do
                if v.Name == "VineSafeFlyVel_v2" or v.Name == "VineSafeFlyGyro_v2" then
                    v:Destroy()
                end
            end
            if hum then hum.PlatformStand = false end
        end
    end

    local function isAnyHitboxHeadBelow32Local_v2()
        local bossFolder = workspace:FindFirstChild("Section5")
            and workspace.Section5:FindFirstChild("Boss")
            and workspace.Section5.Boss:FindFirstChild("MonsterFolder")

        if not bossFolder then return false end

        local heads = {
            bossFolder:FindFirstChild("Yurei") and bossFolder.Yurei:FindFirstChild("YureiHitboxHead"),
            bossFolder:FindFirstChild("YureiNM") and bossFolder.YureiNM:FindFirstChild("YureiHitboxHead")
        }

        for _, head in ipairs(heads) do
            if head and head:IsA("BasePart") then
                if head.Position.Y < s5BossState_v2.vineBelowThresholdY then
                    return true
                end
            end
        end

        return false
    end

    local function teleportVineLocal_v2(char, hrp, cf)
        if not hrp then return end
        pcall(function()
            if char then
                char:PivotTo(cf)
            else
                hrp.CFrame = cf
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    s5BossState_v2.vineActive = state

    if s5BossState_v2.vineThread then
        task.cancel(s5BossState_v2.vineThread)
        s5BossState_v2.vineThread = nil
    end

    local Players = game:GetService("Players")
    local player = LocalPlayer or Players.LocalPlayer

    if not state then
        s5BossState_v2.vineDangerActive = false
        s5BossState_v2.vinePhase = "idle"
        local char = player and player.Character
        setVineFlyLocal_v2(char, false)
        notify("Vine SafeSpot", "Auto SafeSpot Vine Attack OFF", 1.5, "info")
        return
    end

    s5BossState_v2.vineDangerActive = false
    s5BossState_v2.vinePhase = "waiting_31_below"
    notify("Vine SafeSpot", "Waiting for Y = 31 Below... Safe to collect!", 2.5, "success")

    s5BossState_v2.vineThread = task.spawn(function()
        local elevatedForVine = false
        local lastWait31NotifyClock = os.clock()
        local lastWait32NotifyClock = 0

        while s5BossState_v2.vineActive do
            local char = player and player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")

            if hrp then
                local below32Now = isAnyHitboxHeadBelow32Local_v2()

                if below32Now then
                    s5BossState_v2.vineDangerActive = true

                    if not elevatedForVine then
                        elevatedForVine = true
                        s5BossState_v2.vinePhase = "waiting_32_up"
                        setVineFlyLocal_v2(char, true)

                        local basePos = bossSafeSpotCFrame.Position
                        local highCF = CFrame.new(basePos.X, basePos.Y + s5BossState_v2.vineHeightOffset, basePos.Z)
                        teleportVineLocal_v2(char, hrp, highCF)

                        lastWait32NotifyClock = os.clock()
                        notify("Y = 31 Below Detected", "Lifted +200 studs! Waiting for Y = 32 Up...", s5BossState_v2.vineNotifyStayInterval + 0.3, "warning")
                    else
                        local basePos = bossSafeSpotCFrame.Position
                        local highCF = CFrame.new(basePos.X, basePos.Y + s5BossState_v2.vineHeightOffset, basePos.Z)
                        if (hrp.Position - highCF.Position).Magnitude > 15 then
                            teleportVineLocal_v2(char, hrp, highCF)
                        end

                        if (os.clock() - lastWait32NotifyClock) >= s5BossState_v2.vineNotifyStayInterval then
                            lastWait32NotifyClock = os.clock()
                            notify("Waiting for Y = 32 Up", "Still lifted +200 studs! Waiting for Y >= 32...", s5BossState_v2.vineNotifyStayInterval + 0.3, "warning")
                        end
                    end
                else
                    -- Y >= 32 na: ibalik sa Safe Spot kung naka-angat, tapos balik sa Waiting for 31 Below
                    s5BossState_v2.vineDangerActive = false

                    if elevatedForVine and not isCollectingKatana then
                        elevatedForVine = false
                        setVineFlyLocal_v2(char, false)
                        teleportVineLocal_v2(char, hrp, bossSafeSpotCFrame)
                        s5BossState_v2.vinePhase = "waiting_31_below"
                        lastWait31NotifyClock = os.clock()
                        notify("Y = 32 Up Reached", "Returned to Safe Spot! Waiting for Y = 31 Below...", 2.5, "success")
                    elseif not isCollectingKatana then
                        elevatedForVine = false
                        setVineFlyLocal_v2(char, false)

                        if s5BossState_v2.vinePhase ~= "waiting_31_below" then
                            s5BossState_v2.vinePhase = "waiting_31_below"
                            lastWait31NotifyClock = os.clock()
                            notify("Waiting for Y = 31 Below", "Y >= 32 safe! Safe to collect...", 2, "info")
                        elseif (os.clock() - lastWait31NotifyClock) >= 4 then
                            lastWait31NotifyClock = os.clock()
                            notify("Waiting for Y = 31 Below", "Safe! Waiting for Y = 31 Below...", 2, "info")
                        end
                    end
                end
            end

            task.wait(s5BossState_v2.vineCheckInterval)
        end

        s5BossState_v2.vineDangerActive = false
        s5BossState_v2.vinePhase = "idle"
        local char = player and player.Character
        setVineFlyLocal_v2(char, false)
    end)
end)

-- ====================================================================
-- SECTION 5 TAB: AUTO COLLECT KATANA & TELEPORT TO SAFE SPOT BUTTON
-- ====================================================================
S55Tab.createCustomButton("Collect Katana X Safe Spot", "Collects Katana while waiting for Y=31 below, pauses during Y=32 up wait", function()
    local function setBossFlyLocal_v2(character, flyState)
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local hum = character:FindFirstChild("Humanoid")
        if not hrp then return end

        if flyState then
            if not hrp:FindFirstChild("FlyVel") then
                local bv = Instance.new("BodyVelocity", hrp)
                bv.Name = "FlyVel"
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.zero

                local bg = Instance.new("BodyGyro", hrp)
                bg.Name = "FlyGyro"
                bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                bg.P = 1000
            end
            if hum then hum.PlatformStand = true end
        else
            for _, v in ipairs(hrp:GetChildren()) do
                if v.Name == "FlyVel" or v.Name == "FlyGyro" then
                    v:Destroy()
                end
            end
            if hum then hum.PlatformStand = false end
        end
    end

    if isCollectingKatana then
        notify("Katana Collect", "Already collecting! Please wait...", 2, "warning")
        return
    end

    if s5BossState_v2.vineActive and s5BossState_v2.vineDangerActive then
        notify("Katana Collect Paused", "Y = 31 Below detected! Waiting for Y = 32 Up...", 2.5, "warning")
        return
    end

    local Players = game:GetService("Players")
    local player = LocalPlayer or Players.LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp then
        notify("Katana Collect", "Character / HumanoidRootPart not found!", 2, "error")
        return
    end

    isCollectingKatana = true
    notify("Katana Collect", "Scanning for available KatanaGiver...", 1.5, "info")

    task.spawn(function()
        local foundGiver = false
        local cancelledByVine = false

        local success, err = pcall(function()
            setBossFlyLocal_v2(char, true)

            for _, d in ipairs(workspace:GetDescendants()) do
                if s5BossState_v2.vineActive and s5BossState_v2.vineDangerActive then
                    cancelledByVine = true
                    break
                end

                if d:IsA("ProximityPrompt") and d.Parent and d.Parent.Name == "KatanaGiver" then
                    local giverPart = d.Parent
                    if giverPart:IsA("BasePart") and giverPart.Transparency < 1 then
                        local pos = giverPart.Position
                        hrp.CFrame = CFrame.new(pos.X, pos.Y - 18, pos.Z)
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero

                        d.HoldDuration = 0
                        fireproximityprompt(d)

                        foundGiver = true
                        task.wait(0.3)
                        break
                    end
                end
            end

            setBossFlyLocal_v2(char, false)
            hrp.CFrame = bossSafeSpotCFrame
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)

        pcall(function()
            setBossFlyLocal_v2(char, false)
        end)

        if not success then
            notify("Katana Collect Error", tostring(err), 3, "error")
        elseif cancelledByVine then
            notify("Katana Collect", "Stopped early: Y = 31 Below detected, waiting for Y = 32 Up!", 2.5, "warning")
        elseif foundGiver then
            notify("Katana Collect", "Collected Katana & teleported to Safe Spot!", 2, "success")
        else
            notify("Katana Collect", "No active KatanaGiver found; teleported to Safe Spot.", 2, "warning")
        end

        isCollectingKatana = false
    end)
end)
--]]



-- ====================================================================
-- SECTION 5 TAB: BOSS SAFE SPOT & SHARED STATE (V2)
-- ====================================================================
local bossSafeSpotCFrame = CFrame.new(3078.000, 17.000, -540.000)
local isCollectingKatana = false

local s5BossState_v2 = {
    vineActive = false,
    vineDangerActive = false, -- true kapag Y < 32 (danger / bawal mag-collect)
    vinePhase = "idle",       -- "waiting_31_below" | "waiting_32_up" | "idle"
    vineThread = nil,
    vineBelowThresholdY = 30, -- Y < 32 (kasama ang 31 pababa at decimals tulad ng 31.4)
    vineSafeMinY = 32,        -- Y >= 32 para bumalik sa Safe Spot
    vineHeightOffset = 200,
    vineCheckInterval = 0.1,
    vineNotifyStayInterval = 1.2,
    safeSpotCFrame = bossSafeSpotCFrame,

    espActive = false,
    espThread = nil,
    espInterval = 0.5,
    espHighlightName = "YureiESP_v2",
    espColors = {
        Yurei = Color3.fromRGB(0, 255, 255),
        YureiNM = Color3.fromRGB(255, 0, 255)
    }
}

-- ====================================================================
-- SECTION 5 TAB: ESP YUREI TOGGLE (WHOLE MODEL V2)
-- ====================================================================
S55Tab.createToggle("ESP Yurei", "Highlight whole Yurei and YureiNM models", function(state)
    local function getYureiModelsLocal_v2()
        local bossFolder = workspace:FindFirstChild("Section5")
            and workspace.Section5:FindFirstChild("Boss")
            and workspace.Section5.Boss:FindFirstChild("MonsterFolder")

        local foundModels = {}
        if not bossFolder then return foundModels end

        local seen = {}
        for modelName, color in pairs(s5BossState_v2.espColors) do
            local direct = bossFolder:FindFirstChild(modelName)
            if direct and direct:IsA("Model") and not seen[direct] then
                seen[direct] = true
                table.insert(foundModels, { model = direct, color = color })
            end
        end

        for _, desc in ipairs(bossFolder:GetDescendants()) do
            if desc:IsA("Model") and not seen[desc] then
                local color = s5BossState_v2.espColors[desc.Name]
                if color then
                    seen[desc] = true
                    table.insert(foundModels, { model = desc, color = color })
                end
            end
        end

        return foundModels
    end

    local function clearYureiHighlightsLocal_v2()
        local bossFolder = workspace:FindFirstChild("Section5")
            and workspace.Section5:FindFirstChild("Boss")
            and workspace.Section5.Boss:FindFirstChild("MonsterFolder")

        if not bossFolder then return end

        for _, desc in ipairs(bossFolder:GetDescendants()) do
            if desc:IsA("Highlight") and desc.Name == s5BossState_v2.espHighlightName then
                desc:Destroy()
            end
        end
    end

    local function applyModelHighlightLocal_v2(model, fillColor)
        if not model or not model:IsA("Model") or not model.Parent then return end

        local hl = model:FindFirstChild(s5BossState_v2.espHighlightName)
        if not hl then
            hl = Instance.new("Highlight")
            hl.Name = s5BossState_v2.espHighlightName
            hl.Adornee = model
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillTransparency = 0.45
            hl.OutlineTransparency = 0
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.Parent = model
        end

        hl.Adornee = model
        hl.FillColor = fillColor
    end

    s5BossState_v2.espActive = state

    if s5BossState_v2.espThread then
        task.cancel(s5BossState_v2.espThread)
        s5BossState_v2.espThread = nil
    end

    if not state then
        clearYureiHighlightsLocal_v2()
        notify("ESP Yurei", "ESP Yurei OFF", 1.5, "info")
        return
    end

    notify("ESP Yurei", "ESP Yurei ON (Whole Model)", 1.5, "success")

    s5BossState_v2.espThread = task.spawn(function()
        while s5BossState_v2.espActive do
            pcall(function()
                local models = getYureiModelsLocal_v2()
                for _, entry in ipairs(models) do
                    applyModelHighlightLocal_v2(entry.model, entry.color)
                end
            end)
            task.wait(s5BossState_v2.espInterval)
        end

        clearYureiHighlightsLocal_v2()
    end)
end)

-- ====================================================================
-- SECTION 5 TAB: AUTO SAFESPOT VINE ATTACK TOGGLE (V2 - 31 BELOW / 32 UP CYCLE)
-- ====================================================================
S55Tab.createToggle("Auto SafeSpot Vine Attack", "Waits for Y <= 31 (safe), lifts +200 & waits for Y >= 32, then returns", function(state)
    local function setVineFlyLocal_v2(character, flyState)
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local hum = character:FindFirstChild("Humanoid")
        if not hrp then return end

        if flyState then
            if not hrp:FindFirstChild("VineSafeFlyVel_v2") then
                local bv = Instance.new("BodyVelocity")
                bv.Name = "VineSafeFlyVel_v2"
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.zero
                bv.Parent = hrp

                local bg = Instance.new("BodyGyro")
                bg.Name = "VineSafeFlyGyro_v2"
                bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                bg.P = 1000
                bg.Parent = hrp
            end
            if hum then hum.PlatformStand = true end
        else
            for _, v in ipairs(hrp:GetChildren()) do
                if v.Name == "VineSafeFlyVel_v2" or v.Name == "VineSafeFlyGyro_v2" then
                    v:Destroy()
                end
            end
            if hum then hum.PlatformStand = false end
        end
    end

    local function findBossHitboxHeadsLocal_v2()
        local bossFolder = workspace:FindFirstChild("Section5")
            and workspace.Section5:FindFirstChild("Boss")
            and workspace.Section5.Boss:FindFirstChild("MonsterFolder")

        local entries = {}
        if not bossFolder then return entries end

        local seenHeads = {}
        for _, bossName in ipairs({ "YureiNM", "Yurei" }) do
            local model = bossFolder:FindFirstChild(bossName)
            if model then
                local head = model:FindFirstChild("YureiHitboxHead", true)
                if head and head:IsA("BasePart") and not seenHeads[head] then
                    seenHeads[head] = true
                    table.insert(entries, { bossName = bossName, head = head })
                end
            end
        end

        for _, desc in ipairs(bossFolder:GetDescendants()) do
            if desc:IsA("BasePart") and desc.Name == "YureiHitboxHead" and not seenHeads[desc] then
                seenHeads[desc] = true
                local detectedBoss = "Yurei"
                local parentObj = desc.Parent
                while parentObj and parentObj ~= bossFolder do
                    if parentObj.Name == "YureiNM" or parentObj.Name == "Yurei" then
                        detectedBoss = parentObj.Name
                        break
                    end
                    parentObj = parentObj.Parent
                end
                table.insert(entries, { bossName = detectedBoss, head = desc })
            end
        end

        return entries
    end

    local function isAnyHitboxHeadBelow32Local_v2()
        local entries = findBossHitboxHeadsLocal_v2()
        for _, item in ipairs(entries) do
            local head = item.head
            if head and head.Parent and head:IsA("BasePart") then
                if head.Position.Y < s5BossState_v2.vineBelowThresholdY then
                    return true, item.bossName, head.Position.Y
                end
            end
        end

        local firstItem = entries[1]
        if firstItem and firstItem.head then
            return false, firstItem.bossName, firstItem.head.Position.Y
        end

        return false, nil, nil
    end

    local function teleportVineLocal_v2(char, hrp, cf)
        if not hrp then return end
        pcall(function()
            if char then
                char:PivotTo(cf)
            else
                hrp.CFrame = cf
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    s5BossState_v2.vineActive = state

    if s5BossState_v2.vineThread then
        task.cancel(s5BossState_v2.vineThread)
        s5BossState_v2.vineThread = nil
    end

    local Players = game:GetService("Players")
    local player = LocalPlayer or Players.LocalPlayer

    if not state then
        s5BossState_v2.vineDangerActive = false
        s5BossState_v2.vinePhase = "idle"
        local char = player and player.Character
        setVineFlyLocal_v2(char, false)
        notify("Vine SafeSpot", "Auto SafeSpot Vine Attack OFF", 1.5, "info")
        return
    end

    s5BossState_v2.vineDangerActive = false
    s5BossState_v2.vinePhase = "waiting_31_below"
    notify("Vine SafeSpot", "Waiting for Y = 31 Below... Safe to collect!", 2.5, "success")

    s5BossState_v2.vineThread = task.spawn(function()
        local elevatedForVine = false
        local lastWait31NotifyClock = os.clock()
        local lastWait32NotifyClock = 0

        while s5BossState_v2.vineActive do
            local char = player and player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")

            if hrp then
                local below32Now, activeBoss = isAnyHitboxHeadBelow32Local_v2()
                local bossTag = activeBoss or "Yurei"

                if below32Now then
                    s5BossState_v2.vineDangerActive = true

                    if not elevatedForVine then
                        elevatedForVine = true
                        s5BossState_v2.vinePhase = "waiting_32_up"
                        setVineFlyLocal_v2(char, true)

                        local basePos = bossSafeSpotCFrame.Position
                        local highCF = CFrame.new(basePos.X, basePos.Y + s5BossState_v2.vineHeightOffset, basePos.Z)
                        teleportVineLocal_v2(char, hrp, highCF)

                        lastWait32NotifyClock = os.clock()
                        notify("Y = 31 Below Detected (" .. bossTag .. ")", "Lifted +200 studs! Waiting for Y = 32 Up...", s5BossState_v2.vineNotifyStayInterval + 0.3, "warning")
                    else
                        local basePos = bossSafeSpotCFrame.Position
                        local highCF = CFrame.new(basePos.X, basePos.Y + s5BossState_v2.vineHeightOffset, basePos.Z)
                        if (hrp.Position - highCF.Position).Magnitude > 15 then
                            teleportVineLocal_v2(char, hrp, highCF)
                        end

                        if (os.clock() - lastWait32NotifyClock) >= s5BossState_v2.vineNotifyStayInterval then
                            lastWait32NotifyClock = os.clock()
                            notify("Waiting for Y = 32 Up (" .. bossTag .. ")", "Still lifted +200 studs! Waiting for Y >= 32...", s5BossState_v2.vineNotifyStayInterval + 0.3, "warning")
                        end
                    end
                else
                    -- Y >= 32 na: ibalik sa Safe Spot kung naka-angat, tapos balik sa Waiting for 31 Below
                    s5BossState_v2.vineDangerActive = false

                    if elevatedForVine and not isCollectingKatana then
                        elevatedForVine = false
                        setVineFlyLocal_v2(char, false)
                        teleportVineLocal_v2(char, hrp, bossSafeSpotCFrame)
                        s5BossState_v2.vinePhase = "waiting_31_below"
                        lastWait31NotifyClock = os.clock()
                        notify("Y = 32 Up Reached (" .. bossTag .. ")", "Returned to Safe Spot! Waiting for Y = 31 Below...", 2.5, "success")
                    elseif not isCollectingKatana then
                        elevatedForVine = false
                        setVineFlyLocal_v2(char, false)

                        if s5BossState_v2.vinePhase ~= "waiting_31_below" then
                            s5BossState_v2.vinePhase = "waiting_31_below"
                            lastWait31NotifyClock = os.clock()
                            notify("Waiting for Y = 31 Below (" .. bossTag .. ")", "Y >= 32 safe! Safe to collect...", 2, "info")
                        elseif (os.clock() - lastWait31NotifyClock) >= 4 then
                            lastWait31NotifyClock = os.clock()
                            notify("Waiting for Y = 31 Below (" .. bossTag .. ")", "Safe! Waiting for Y = 31 Below...", 2, "info")
                        end
                    end
                end
            end

            task.wait(s5BossState_v2.vineCheckInterval)
        end

        s5BossState_v2.vineDangerActive = false
        s5BossState_v2.vinePhase = "idle"
        local char = player and player.Character
        setVineFlyLocal_v2(char, false)
    end)
end)

-- ====================================================================
-- SECTION 5 TAB: AUTO COLLECT KATANA & TELEPORT TO SAFE SPOT BUTTON
-- ====================================================================
S55Tab.createCustomButton("Collect Katana X Safe Spot", "Collects Katana while waiting for Y=31 below, pauses during Y=32 up wait", function()
    local function ensureCollectFlyLocal_v2(character, flyState)
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local hum = character:FindFirstChildOfClass("Humanoid")
        if not hrp then return end

        if flyState then
            local bv = hrp:FindFirstChild("FlyVel")
            if not bv then
                bv = Instance.new("BodyVelocity")
                bv.Name = "FlyVel"
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.zero
                bv.Parent = hrp
            else
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = Vector3.zero
            end

            local bg = hrp:FindFirstChild("FlyGyro")
            if not bg then
                bg = Instance.new("BodyGyro")
                bg.Name = "FlyGyro"
                bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                bg.P = 1000
                bg.Parent = hrp
            end

            if hum then
                hum.PlatformStand = true
            end
        else
            for _, v in ipairs(hrp:GetChildren()) do
                if v.Name == "FlyVel" or v.Name == "FlyGyro" then
                    v:Destroy()
                end
            end
            if hum then
                hum.PlatformStand = false
            end
        end
    end

    local function isValidKatanaPromptLocal_v2(prompt)
        if not prompt or not prompt:IsA("ProximityPrompt") then
            return nil
        end

        -- 1. Tanggihan agad kung hindi naka-Enabled ang ProximityPrompt
        if not prompt.Enabled then
            return nil
        end

        local parentObj = prompt.Parent
        if not parentObj then
            return nil
        end

        -- 2. Direct BasePart named KatanaGiver (Transparency < 1)
        if parentObj.Name == "KatanaGiver" and parentObj:IsA("BasePart") then
            if parentObj.Transparency < 1 then
                return parentObj
            end
            return nil
        end

        -- 3. Kung ang KatanaGiver ay Model/Folder at ang prompt ay nasa child BasePart
        local giverModel = parentObj:FindFirstAncestor("KatanaGiver")
        if giverModel then
            if parentObj:IsA("BasePart") and parentObj.Transparency < 1 then
                return parentObj
            end
            for _, part in ipairs(giverModel:GetDescendants()) do
                if part:IsA("BasePart") and part.Transparency < 1 then
                    return part
                end
            end
        end

        return nil
    end

    if isCollectingKatana then
        notify("Katana Collect", "Already collecting! Please wait...", 2, "warning")
        return
    end

    if s5BossState_v2.vineActive and s5BossState_v2.vineDangerActive then
        notify("Katana Collect Paused", "Y = 31 Below detected! Waiting for Y = 32 Up...", 2.5, "warning")
        return
    end

    local Players = game:GetService("Players")
    local player = LocalPlayer or Players.LocalPlayer
    local char = player and player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp then
        notify("Katana Collect", "Character / HumanoidRootPart not found!", 2, "error")
        return
    end

    isCollectingKatana = true
    notify("Katana Collect", "Scanning for enabled KatanaGiver...", 1.5, "info")

    task.spawn(function()
        local foundGiver = false
        local cancelledByVine = false

        local success, err = pcall(function()
            ensureCollectFlyLocal_v2(char, true)

            for _, d in ipairs(workspace:GetDescendants()) do
                if s5BossState_v2.vineActive and s5BossState_v2.vineDangerActive then
                    cancelledByVine = true
                    break
                end

                local giverPart = isValidKatanaPromptLocal_v2(d)
                if giverPart then
                    local pos = giverPart.Position
                    local targetCF = CFrame.new(pos.X, pos.Y - 18, pos.Z)

                    -- I-hold nang sandali sa ilalim ng KatanaGiver hangga't Enabled pa ang prompt
                    for _ = 1, 5 do
                        if s5BossState_v2.vineActive and s5BossState_v2.vineDangerActive then
                            cancelledByVine = true
                            break
                        end

                        -- Kapag nag-disable na ang prompt (na-claim na), labas agad sa loop
                        if not d.Parent or not d.Enabled or giverPart.Transparency >= 1 then
                            break
                        end

                        ensureCollectFlyLocal_v2(char, true)
                        if char then
                            char:PivotTo(targetCF)
                        else
                            hrp.CFrame = targetCF
                        end
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero

                        pcall(function()
                            d.HoldDuration = 0
                            fireproximityprompt(d)
                        end)

                        foundGiver = true
                        task.wait(0.08)
                    end

                    break
                end
            end

            -- Ibalik muna sa Safe Spot bago tanggalin ang fly para hindi mahulog sa daan
            ensureCollectFlyLocal_v2(char, true)
            if char then
                char:PivotTo(bossSafeSpotCFrame)
            else
                hrp.CFrame = bossSafeSpotCFrame
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            task.wait(0.1)
            ensureCollectFlyLocal_v2(char, false)
        end)

        pcall(function()
            ensureCollectFlyLocal_v2(char, false)
        end)

        if not success then
            notify("Katana Collect Error", tostring(err), 3, "error")
        elseif cancelledByVine then
            notify("Katana Collect", "Stopped early: Y = 31 Below detected, waiting for Y = 32 Up!", 2.5, "warning")
        elseif foundGiver then
            notify("Katana Collect", "Collected Katana & teleported to Safe Spot!", 2, "success")
        else
            notify("Katana Collect", "No enabled KatanaGiver found; teleported to Safe Spot.", 2, "warning")
        end

        isCollectingKatana = false
    end)
end)










-- ====================================================================
-- SECTION 6 TAB: TRIGGER SHINIGAMI CUTSCENE (BUTTON V2)
-- ====================================================================
local isTriggeringCutscene_v2 = false

S6Tab.createCustomButton("Trigger Shinigami Cutscene", "Fires TouchInterest on Section6 TriggerCutscene", function()
    if isTriggeringCutscene_v2 then
        notify("Cutscene", "Already triggering cutscene! Please wait...", 2, "warning")
        return
    end

    isTriggeringCutscene_v2 = true
    notify("Cutscene", "Triggering Shinigami cutscene...", 1.5, "info")

    task.spawn(function()
        local success, err = pcall(function()
            local Players = game:GetService("Players")
            local player = LocalPlayer or Players.LocalPlayer
            local char = player and player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")

            if not hrp then
                notify("Cutscene", "HumanoidRootPart not found!", 2, "error")
                return
            end

            local sec6 = workspace:FindFirstChild("Section6")
            local triggerPart = sec6 and sec6:FindFirstChild("TriggerCutscene")

            if not triggerPart or not triggerPart:IsA("BasePart") then
                notify("Cutscene", "Section6.TriggerCutscene not found!", 2, "error")
                return
            end

            if not firetouchinterest then
                notify("Cutscene", "firetouchinterest not supported by executor!", 3, "error")
                return
            end

            firetouchinterest(hrp, triggerPart, 0)
            task.wait(0.05)
            firetouchinterest(hrp, triggerPart, 1)

            notify("Cutscene", "Shinigami cutscene triggered!", 2, "success")
        end)

        if not success then
            notify("Cutscene Error", tostring(err), 3, "error")
        end

        isTriggeringCutscene_v2 = false
    end)
end)



-- ====================================================================
-- SECTION 6 TAB: SHINIGAMI CHASE END (TELEPORT & TOUCH INTEREST LOOP V2)
-- ====================================================================
local chaseEndLoopActive_v2 = false
local chaseEndLoopThread_v2 = nil
local CHASE_END_CFRAME_v2 = CFrame.new(-1699.319, 88.252, 7807.395)
local CHASE_END_LOOP_DELAY_v2 = 0.25

local function getChaseEndPart_v2()
    local sec6 = workspace:FindFirstChild("Section6")
    local chase = sec6 and sec6:FindFirstChild("Chase")
    return chase and chase:FindFirstChild("END")
end

local function fireChaseEndTouch_v2(hrp, endPart)
    if not hrp or not endPart or not endPart:IsA("BasePart") then
        return false
    end

    if not firetouchinterest then
        return false
    end

    local ok = pcall(function()
        firetouchinterest(hrp, endPart, 0)
        task.wait(0.05)
        firetouchinterest(hrp, endPart, 1)
    end)

    return ok
end





S6Tab.createToggle("Shinigami Chase End", "Teleport & fire Chase END TouchInterest loop", function(state)
    chaseEndLoopActive_v2 = state

    if chaseEndLoopThread_v2 then
        task.cancel(chaseEndLoopThread_v2)
        chaseEndLoopThread_v2 = nil
    end

    if not state then
        notify("Chase End", "Shinigami Chase End OFF", 1.5, "info")
        return
    end

    notify("Chase End", "Shinigami Chase End ON! Looping...", 2, "success")

    chaseEndLoopThread_v2 = task.spawn(function()
        local Players = game:GetService("Players")
        local player = LocalPlayer or Players.LocalPlayer

        while chaseEndLoopActive_v2 do
            local char = player and player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")

            if hrp then
                pcall(function()
                    hrp.CFrame = CHASE_END_CFRAME_v2
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end)

                local endPart = getChaseEndPart_v2()
                if endPart then
                    if not fireChaseEndTouch_v2(hrp, endPart) then
                        notify("Chase End", "firetouchinterest not supported by executor!", 3, "error")
                        chaseEndLoopActive_v2 = false
                        break
                    end
                end
            end

            task.wait(CHASE_END_LOOP_DELAY_v2)
        end
    end)
end)



local Lighting = game:GetService("Lighting")

local originalLightingData = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Ambient = Lighting.Ambient,
    GlobalShadows = Lighting.GlobalShadows,
    Atmosphere = {},
    ColorCorrection = {},
    Sky = {}
}

GamePlayTab.createToggle("DayTime/Morning", "Toggles full brightness / removes darkness and red atmosphere", function(state)
    if state then
        originalLightingData.ClockTime = Lighting.ClockTime
        originalLightingData.Brightness = Lighting.Brightness
        originalLightingData.OutdoorAmbient = Lighting.OutdoorAmbient
        originalLightingData.Ambient = Lighting.Ambient
        originalLightingData.GlobalShadows = Lighting.GlobalShadows

        pcall(function()
            Lighting.ClockTime = 14
            Lighting.Brightness = 3
            Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
            Lighting.Ambient = Color3.fromRGB(150, 150, 150)
            Lighting.GlobalShadows = false
            
            for _, child in ipairs(Lighting:GetChildren()) do
                if child:IsA("Atmosphere") then
                    originalLightingData.Atmosphere[child] = {Density = child.Density, Haze = child.Haze, Color = child.Color, Decay = child.Decay}
                    child.Density = 0
                    child.Haze = 0
                    child.Color = Color3.fromRGB(255, 255, 255)
                    child.Decay = Color3.fromRGB(255, 255, 255)
                elseif child:IsA("ColorCorrectionEffect") then
                    originalLightingData.ColorCorrection[child] = {TintColor = child.TintColor, Saturation = child.Saturation, Contrast = child.Contrast}
                    child.TintColor = Color3.fromRGB(255, 255, 255)
                    child.Saturation = 0.1
                    child.Contrast = 0.1
                elseif child:IsA("Sky") then
                    originalLightingData.Sky[child] = child.StarCount
                    child.StarCount = 0
                end
            end
        end)
        
        notify("Success", "DayTime Morning Enabled", 2.5, "success")
    else
        pcall(function()
            Lighting.ClockTime = originalLightingData.ClockTime
            Lighting.Brightness = originalLightingData.Brightness
            Lighting.OutdoorAmbient = originalLightingData.OutdoorAmbient
            Lighting.Ambient = originalLightingData.Ambient
            Lighting.GlobalShadows = originalLightingData.GlobalShadows
            
            for child, data in pairs(originalLightingData.Atmosphere) do
                if child and child.Parent then
                    child.Density = data.Density
                    child.Haze = data.Haze
                    child.Color = data.Color
                    child.Decay = data.Decay
                end
            end

            for child, data in pairs(originalLightingData.ColorCorrection) do
                if child and child.Parent then
                    child.TintColor = data.TintColor
                    child.Saturation = data.Saturation
                    child.Contrast = data.Contrast
                end
            end

            for child, starCount in pairs(originalLightingData.Sky) do
                if child and child.Parent then
                    child.StarCount = starCount
                end
            end
        end)

        notify("Info", "Original Darkness Restored", 2.5, "info")
    end
end)


-- ====================================================================
-- 3. ANTI-LAG / LOW GRAPHICS TOGGLE
-- ====================================================================
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local antilagConnection = nil
local originalSettings = {}

GraphicsTab.createToggle("Anti-Lag", "Boosts FPS by disabling shadows, particles, and heavy textures", function(state)
    if state then
        notify("Info", "Enabling FPS Boost...", 2, "info")

        local Terrain = Workspace:FindFirstChildWhichIsA("Terrain")
        if Terrain then
            originalSettings.WaterWaveSize = Terrain.WaterWaveSize
            originalSettings.WaterWaveSpeed = Terrain.WaterWaveSpeed
            originalSettings.WaterReflectance = Terrain.WaterReflectance
            originalSettings.WaterTransparency = Terrain.WaterTransparency
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterReflectance = 0
            Terrain.WaterTransparency = 1
        end

        originalSettings.GlobalShadows = Lighting.GlobalShadows
        originalSettings.FogEnd = Lighting.FogEnd
        originalSettings.FogStart = Lighting.FogStart
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.FogStart = 9e9

        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("BasePart") then
                originalSettings[v] = {CastShadow = v.CastShadow, Material = v.Material, Reflectance = v.Reflectance}
                v.CastShadow = false
                v.Material = "Plastic"
                v.Reflectance = 0
            elseif v:IsA("Decal") then
                if originalSettings[v] == nil then originalSettings[v] = v.Transparency end
                v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                if originalSettings[v] == nil then originalSettings[v] = v.Lifetime end
                v.Lifetime = NumberRange.new(0)
            end
        end

        for _, v in pairs(Lighting:GetDescendants()) do
            if v:IsA("PostEffect") then
                originalSettings[v] = v.Enabled
                v.Enabled = false
            end
        end

        antilagConnection = Workspace.DescendantAdded:Connect(function(child)
            task.spawn(function()
                if child:IsA("ForceField") or child:IsA("Sparkles") or child:IsA("Smoke") or child:IsA("Fire") or child:IsA("Beam") then
                    RunService.Heartbeat:Wait()
                    child:Destroy()
                elseif child:IsA("BasePart") then
                    child.CastShadow = false
                end
            end)
        end)

        notify("Success", "Anti-Lag Enabled: Graphics Optimized", 3, "success")
    else
        if antilagConnection then
            antilagConnection:Disconnect()
            antilagConnection = nil
        end

        local Terrain = Workspace:FindFirstChildWhichIsA("Terrain")
        if Terrain and originalSettings.WaterTransparency then
            Terrain.WaterWaveSize = originalSettings.WaterWaveSize
            Terrain.WaterWaveSpeed = originalSettings.WaterWaveSpeed
            Terrain.WaterReflectance = originalSettings.WaterReflectance
            Terrain.WaterTransparency = originalSettings.WaterTransparency
        end

        Lighting.GlobalShadows = originalSettings.GlobalShadows ~= nil and originalSettings.GlobalShadows or true
        Lighting.FogEnd = originalSettings.FogEnd ~= nil and originalSettings.FogEnd or 100000
        Lighting.FogStart = originalSettings.FogStart ~= nil and originalSettings.FogStart or 0

        for _, v in pairs(game:GetDescendants()) do
            if originalSettings[v] then
                if v:IsA("BasePart") then
                    v.CastShadow = originalSettings[v].CastShadow
                    v.Material = originalSettings[v].Material
                    v.Reflectance = originalSettings[v].Reflectance
                elseif v:IsA("Decal") then
                    v.Transparency = originalSettings[v]
                elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                    v.Lifetime = originalSettings[v]
                end
            end
        end

        for _, v in pairs(Lighting:GetDescendants()) do
            if originalSettings[v] ~= nil and v:IsA("PostEffect") then
                v.Enabled = originalSettings[v]
            end
        end

        originalSettings = {}
        notify("Info", "Anti-Lag Disabled: Original Graphics Restored", 2, "info")
    end
end)






-- latest global chat updated


do
    local chatPage = pages["Global Chat"]
    for _, c in ipairs(chatPage:GetChildren()) do
        if c:IsA("UIListLayout") then c:Destroy() end
    end
    chatPage.ScrollingEnabled = false
    chatPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    chatPage.ScrollBarThickness = 0
    
  chatPage.Position = UDim2.new(0, 0, 0, 0)
chatPage.Size = UDim2.new(1, 0, 1, 0)

    local P = game:GetService("Players")
    local H = game:GetService("HttpService")
    local TS = game:GetService("TweenService")
    local MarketplaceService = game:GetService("MarketplaceService")
    local TeleportService = game:GetService("TeleportService")
    local L = P.LocalPlayer

-- [FIXED] Direct API Fetch para makuha ang tamang pangalan (The Mimic, etc.)
-- Direktang kukunin ang totoong pangalan ng laro gamit ang MarketplaceService
local MarketplaceService = game:GetService("MarketplaceService")
local success, info = pcall(function()
    return MarketplaceService:GetProductInfo(game.PlaceId, Enum.InfoType.Asset)
end)

-- Kung nag-success, kunin ang .Name, kung hindi, "Unknown Game" (pero walang ibang checks)
local GameName = success and info.Name or "Unknown Game"

    local I = {
        info="rbxassetid://124560466474914", reply="rbxassetid://109788633497028",
        send="rbxassetid://127751956873796", x="rbxassetid://110786993356448",
        minus="rbxassetid://118026365011536", hash="rbxassetid://82890331678520",
        shield="rbxassetid://110987169760162", ["message-square"]="rbxassetid://83881670383280",
        user="rbxassetid://81589895647169",
    }

    local C = {
        DB="https://global-chat-bb7ef-default-rtdb.asia-southeast1.firebasedatabase.app",
        Poll=1.5, Max=180, History=40, Cool=1.2, PresTTL=20,
    }

    local S = {
        Main=nil, Input=nil, List=nil, Status=nil, ReplyBar=nil, ReplyLabel=nil,
        Msgs={}, Seen={}, LastCount=0, LastSend=0, Order=0,
        Alive=false, Mode="global", PrivTarget=nil, Online={}, DMList={}, ReplyTo=nil,
        OnlineCount = 1,
        PopupReady = false,
    }

    local function normalizeRobloxAsset(input)
        if not input or type(input) ~= "string" then return nil end
        local s = input:gsub("%s", "")
        if s == "" then return nil end
        if s:match("^%d+$") then return "rbxassetid://" .. s end
        local id = s:match("^rbxassetid://(%d+)")
        if id then return "rbxassetid://" .. id end
        id = s:match("^rbxassetid:(%d+)$")
        if id then return "rbxassetid://" .. id end
        id = s:match("roblox%.com/asset/?%?id=(%d+)")
        if id then return "rbxassetid://" .. id end
        id = s:match("roblox%.com/library/(%d+)")
        if id then return "rbxassetid://" .. id end
        id = s:match("roblox%.com/catalog/(%d+)")
        if id then return "rbxassetid://" .. id end
        return nil
    end

    local function getClipboardText()
        if type(getclipboard) == "function" then
            local ok, r = pcall(getclipboard)
            if ok and r then return tostring(r) end
        end
        if type(syn) == "table" and type(syn.get_clipboard) == "function" then
            local ok, r = pcall(syn.get_clipboard)
            if ok and r then return tostring(r) end
        end
        if type(fluxus) == "table" and type(fluxus.getclipboard) == "function" then
            local ok, r = pcall(fluxus.getclipboard)
            if ok and r then return tostring(r) end
        end
        return ""
    end

    local popupQueue = {}
    local popupActive = false

    local function ShowMentionPopup(title, subtitle, accentColor)
        table.insert(popupQueue, {t=title, s=subtitle, c=accentColor or Color3.fromRGB(88,101,242)})
        if popupActive then return end
        task.spawn(function()
            popupActive = true
            while #popupQueue > 0 do
                local data = table.remove(popupQueue, 1)
                local popup = Instance.new("Frame")
                popup.Size = UDim2.new(0, 340, 0, 56)
                popup.Position = UDim2.new(0.5, -170, 0, -80)
                popup.BackgroundColor3 = Color3.fromRGB(30, 32, 40)
                popup.BackgroundTransparency = 1
                popup.BorderSizePixel = 0
                popup.ZIndex = 2000
                popup.Parent = screenGui

                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 10)
                corner.Parent = popup
                local stroke = Instance.new("UIStroke")
                stroke.Color = data.c; stroke.Thickness = 1.5
                stroke.Transparency = 1; stroke.Parent = popup

                local accent = Instance.new("Frame")
                accent.Size = UDim2.new(0, 4, 1, -16)
                accent.Position = UDim2.new(0, 0, 0, 8)
                accent.BackgroundColor3 = data.c
                accent.BorderSizePixel = 0
                accent.ZIndex = 2001
                accent.Parent = popup
                Instance.new("UICorner", accent).CornerRadius = UDim.new(0, 2)

                local titleLbl = Instance.new("TextLabel")
                titleLbl.Size = UDim2.new(1, -24, 0, 22)
                titleLbl.Position = UDim2.new(0, 14, 0, 8)
                titleLbl.BackgroundTransparency = 1
                titleLbl.Text = data.t
                titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                titleLbl.Font = Enum.Font.GothamBold
                titleLbl.TextSize = 13
                titleLbl.TextXAlignment = Enum.TextXAlignment.Left
                titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
                titleLbl.TextTransparency = 1
                titleLbl.ZIndex = 2001
                titleLbl.Parent = popup

                local subLbl = Instance.new("TextLabel")
                subLbl.Size = UDim2.new(1, -24, 0, 18)
                subLbl.Position = UDim2.new(0, 14, 0, 30)
                subLbl.BackgroundTransparency = 1
                subLbl.Text = data.s or ""
                subLbl.TextColor3 = Color3.fromRGB(180, 185, 195)
                subLbl.Font = Enum.Font.Gotham
                subLbl.TextSize = 11
                subLbl.TextXAlignment = Enum.TextXAlignment.Left
                subLbl.TextTruncate = Enum.TextTruncate.AtEnd
                subLbl.TextTransparency = 1
                subLbl.ZIndex = 2001
                subLbl.Parent = popup

                local tIn = TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                TweenService:Create(popup, tIn, {Position = UDim2.new(0.5, -170, 0, 20), BackgroundTransparency = 0}):Play()
                TweenService:Create(stroke, tIn, {Transparency = 0.2}):Play()
                TweenService:Create(accent, tIn, {BackgroundTransparency = 0}):Play()
                TweenService:Create(titleLbl, tIn, {TextTransparency = 0}):Play()
                TweenService:Create(subLbl, tIn, {TextTransparency = 0}):Play()

                task.wait(4)

                local tOut = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                TweenService:Create(popup, tOut, {Position = UDim2.new(0.5, -170, 0, -80), BackgroundTransparency = 1}):Play()
                TweenService:Create(stroke, tOut, {Transparency = 1}):Play()
                TweenService:Create(accent, tOut, {BackgroundTransparency = 1}):Play()
                TweenService:Create(titleLbl, tOut, {TextTransparency = 1}):Play()
                TweenService:Create(subLbl, tOut, {TextTransparency = 1}):Play()
                task.wait(0.3)
                if popup and popup.Parent then popup:Destroy() end
            end
            popupActive = false
        end)
    end

local function showProfilePopup(data)
    local panel = S.ProfilePanel
    if not panel then return end
    
    panel:ClearAllChildren()

    -- Background Gradient
    panel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    local pGrad = Instance.new("UIGradient")
    pGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 15))
    })
    pGrad.Rotation = 90
    pGrad.Parent = panel
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

    -- Close Button (X) - Nasa pinakataas
    local closeX = Instance.new("TextButton")
    closeX.Size = UDim2.fromOffset(28, 28)
    closeX.Position = UDim2.new(1, -38, 0, 15)
    closeX.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    closeX.Text = "X"
    closeX.TextColor3 = Color3.fromRGB(200, 200, 200)
    closeX.Font = Enum.Font.GothamBold
    closeX.TextSize = 12
    closeX.AutoButtonColor = true
    closeX.ZIndex = 22
    closeX.Parent = panel
    Instance.new("UICorner", closeX).CornerRadius = UDim.new(1, 0)

    closeX.MouseButton1Click:Connect(function()
        TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 0, 0, 0)
        }):Play()
    end)

    -- =====================================================================
    -- TOP ROW (Avatar + Join Button)
    -- =====================================================================
    local topRow = Instance.new("Frame")
    topRow.Size = UDim2.new(1, -40, 0, 64)
    topRow.Position = UDim2.new(0, 20, 0, 40) -- Inadjust pababa ng konti
    topRow.BackgroundTransparency = 1
    topRow.ZIndex = 21
    topRow.Parent = panel

    -- Profile Icon
    local avatar = Instance.new("ImageLabel")
    avatar.Size = UDim2.fromOffset(64, 64)
    avatar.Position = UDim2.new(0, 0, 0, 0)
    avatar.BackgroundColor3 = Color3.fromRGB(47, 49, 54)
    avatar.BorderSizePixel = 0
    avatar.Image = ""
    avatar.ZIndex = 22
    avatar.Parent = topRow
    Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
    
    local aStroke = Instance.new("UIStroke")
    aStroke.Color = Color3.fromRGB(60, 60, 60)
    aStroke.Thickness = 2
    aStroke.Parent = avatar

    if data.userId and data.userId > 0 then
        task.spawn(function()
            local ok, url = pcall(P.GetUserThumbnailAsync, P, data.userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
            if ok and url and avatar.Parent then avatar.Image = url end
        end)
    end

    -- Join Button (Nilagyan ng Stroke at inayos ang posisyon)
    local joinBtn = Instance.new("TextButton")
    joinBtn.Size = UDim2.fromOffset(90, 34)
    joinBtn.Position = UDim2.new(1, 0, 1, 0) -- Nakaposisyon sa ilalim ng topRow para hindi umabot sa X
    joinBtn.AnchorPoint = Vector2.new(1, 1)
    joinBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    joinBtn.Text = "JOIN GAME"
    joinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    joinBtn.Font = Enum.Font.GothamBold
    joinBtn.TextSize = 12
    joinBtn.AutoButtonColor = false
    joinBtn.ZIndex = 22
    joinBtn.Parent = topRow
    
    Instance.new("UICorner", joinBtn).CornerRadius = UDim.new(0, 6)
    
    -- [BAGONG DAGDAG] Stroke para sa Join Button
    local jStroke = Instance.new("UIStroke")
    jStroke.Color = Color3.fromRGB(80, 80, 80)
    jStroke.Thickness = 1
    jStroke.Parent = joinBtn

    joinBtn.MouseEnter:Connect(function()
        TweenService:Create(jStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(150, 150, 150)}):Play()
    end)
    joinBtn.MouseLeave:Connect(function()
        TweenService:Create(jStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(80, 80, 80)}):Play()
    end)

    joinBtn.MouseButton1Click:Connect(function()
        if data.placeId and data.jobId and tostring(data.jobId) ~= "Not Available" then
            local ok = pcall(function()
                TeleportService:TeleportToPlaceInstance(tonumber(data.placeId), tostring(data.jobId), L)
            end)
            if not ok then notify("Teleport Failed", "Executor blocked the teleport.") end
        elseif data.placeId then
            local ok = pcall(function()
                TeleportService:Teleport(tonumber(data.placeId), L)
            end)
            if not ok then notify("Teleport Failed", "Could not join the game.") end
        else
            notify("Cannot Join", "This message is old.")
        end
    end)

    -- =====================================================================
    -- NAME (Below Icon)
    -- =====================================================================
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -40, 0, 24)
    nameLbl.Position = UDim2.new(0, 20, 0, 115) -- Inadjust pababa
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = "@" .. tostring(data.name or "?")
    nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 18
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.ZIndex = 21
    nameLbl.Parent = panel
    
    local nGrad = Instance.new("UIGradient")
    nGrad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 150)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 100)),
    }
    nGrad.Parent = nameLbl

    -- =====================================================================
    -- INFO CARD (Compact)
    -- =====================================================================
    local infoCard = Instance.new("Frame")
    infoCard.Size = UDim2.new(1, -40, 0, 80) -- Dinagdagan ng konting height para sa gradient text
    infoCard.Position = UDim2.new(0, 20, 0, 150)
    infoCard.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    infoCard.BorderSizePixel = 0
    infoCard.ZIndex = 21
    infoCard.Parent = panel
    Instance.new("UICorner", infoCard).CornerRadius = UDim.new(0, 8)
    
    local icStroke = Instance.new("UIStroke")
    icStroke.Color = Color3.fromRGB(50, 50, 50)
    icStroke.Thickness = 1
    icStroke.Parent = infoCard

    local icPad = Instance.new("UIPadding")
    icPad.PaddingTop = UDim.new(0, 10)
    icPad.PaddingBottom = UDim.new(0, 10)
    icPad.PaddingLeft = UDim.new(0, 12)
    icPad.PaddingRight = UDim.new(0, 12)
    icPad.Parent = infoCard
    
    local icLayout = Instance.new("UIListLayout")
    icLayout.Padding = UDim.new(0, 4)
    icLayout.SortOrder = Enum.SortOrder.LayoutOrder
    icLayout.Parent = infoCard

    local function infoRow(labelText, valueText, order)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 12)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(140, 145, 155)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.LayoutOrder = order
        lbl.ZIndex = 22
        lbl.Parent = infoCard

        local val = Instance.new("TextLabel")
        val.Size = UDim2.new(1, 0, 0, 16)
        val.BackgroundTransparency = 1
        val.Text = tostring(valueText or "N/A")
        val.TextColor3 = Color3.fromRGB(255, 255, 255) -- Base white
        val.Font = Enum.Font.GothamMedium
        val.TextSize = 12
        val.TextXAlignment = Enum.TextXAlignment.Left
        val.TextTruncate = Enum.TextTruncate.AtEnd
        val.LayoutOrder = order + 1
        val.ZIndex = 22
        val.Parent = infoCard
        
        -- [BAGONG DAGDAG] Gradient sa Values ng Info para maging colorful
        local vGrad = Instance.new("UIGradient")
        vGrad.Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 255, 150)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255))
        }
        vGrad.Parent = val
    end

    infoRow("GAME NAME", tostring(data.gameName or "Unknown Game"), 1)
    infoRow("JOB ID", data.jobId and tostring(data.jobId) or "Not Available", 3)

    -- I-slide pabalik sa screen
    TweenService:Create(panel, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()
end

    local function showImageDialog(imageUrl)
        local backdrop = Instance.new("TextButton")
        backdrop.Size = UDim2.new(1, 0, 1, 0)
        backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        backdrop.BackgroundTransparency = 0.6
        backdrop.Text = ""
        backdrop.AutoButtonColor = false
        backdrop.ZIndex = 500
        backdrop.Parent = screenGui

        local dialog = Instance.new("Frame")
        dialog.Size = UDim2.new(0, 480, 0, 380)
        dialog.Position = UDim2.new(0.5, -240, 0.5, -190)
        dialog.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
        dialog.BorderSizePixel = 0
        dialog.ZIndex = 501
        dialog.Parent = screenGui
        Instance.new("UICorner", dialog).CornerRadius = UDim.new(0, 12)
        local dStroke = Instance.new("UIStroke")
        dStroke.Color = Color3.fromRGB(88, 101, 242)
        dStroke.Thickness = 1.5
        dStroke.Transparency = 0.3
        dStroke.Parent = dialog

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, -24, 1, -72)
        img.Position = UDim2.new(0, 12, 0, 12)
        img.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
        img.BorderSizePixel = 0
        img.Image = imageUrl
        img.ScaleType = Enum.ScaleType.Fit
        img.ZIndex = 502
        img.Parent = dialog
        Instance.new("UICorner", img).CornerRadius = UDim.new(0, 8)

        local function destroy()
            if backdrop and backdrop.Parent then backdrop:Destroy() end
            if dialog and dialog.Parent then dialog:Destroy() end
        end
        backdrop.MouseButton1Click:Connect(destroy)

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.new(0, 100, 0, 32)
        closeBtn.Position = UDim2.new(0.5, -50, 1, -42)
        closeBtn.BackgroundColor3 = Color3.fromRGB(60, 63, 70)
        closeBtn.Text = "Close"
        closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 12
        closeBtn.AutoButtonColor = true
        closeBtn.ZIndex = 503
        closeBtn.Parent = dialog
        Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
        closeBtn.MouseButton1Click:Connect(destroy)

        local copyBtn = Instance.new("TextButton")
        copyBtn.Size = UDim2.new(0, 110, 0, 32)
        copyBtn.Position = UDim2.new(1, -122, 1, -42)
        copyBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
        copyBtn.Text = "Copy ID"
        copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        copyBtn.Font = Enum.Font.GothamBold
        copyBtn.TextSize = 12
        copyBtn.AutoButtonColor = true
        copyBtn.ZIndex = 503
        copyBtn.Parent = dialog
        Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 6)
        copyBtn.MouseButton1Click:Connect(function()
            local id = imageUrl:match("(%d+)")
            if setclipboard then pcall(setclipboard, id or imageUrl)
            elseif toclipboard then pcall(toclipboard, id or imageUrl)
            elseif type(syn) == "table" and syn.write_clipboard then pcall(syn.write_clipboard, id or imageUrl) end
            notify("IOHUB", "Asset ID copied!", 2)
        end)
    end

    local function showOnlinePlayersDialog(others)
        local backdrop = Instance.new("TextButton")
        backdrop.Size = UDim2.new(1, 0, 1, 0)
        backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        backdrop.BackgroundTransparency = 0.45
        backdrop.Text = ""
        backdrop.AutoButtonColor = false
        backdrop.ZIndex = 500
        backdrop.Parent = screenGui

        local dialog = Instance.new("Frame")
        dialog.Size = UDim2.new(0, 340, 0, 360)
        dialog.Position = UDim2.new(0.5, -170, 0.5, -180)
        dialog.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        dialog.BorderSizePixel = 0
        dialog.ZIndex = 501
        dialog.Parent = screenGui
        Instance.new("UICorner", dialog).CornerRadius = UDim.new(0, 12)
        local dStroke = Instance.new("UIStroke")
        dStroke.Color = Color3.fromRGB(88, 101, 242)
        dStroke.Thickness = 1.5
        dStroke.Transparency = 0.3
        dStroke.Parent = dialog

        local dTitle = Instance.new("TextLabel")
        dTitle.Size = UDim2.new(1, -60, 0, 32)
        dTitle.Position = UDim2.new(0, 14, 0, 12)
        dTitle.BackgroundTransparency = 1
        dTitle.Text = "Online Players ("..(1 + #others)..")"
        dTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        dTitle.Font = Enum.Font.GothamBold
        dTitle.TextSize = 16
        dTitle.TextXAlignment = Enum.TextXAlignment.Left
        dTitle.ZIndex = 502
        dTitle.Parent = dialog

        local closeX = Instance.new("TextButton")
        closeX.Size = UDim2.fromOffset(24, 24)
        closeX.Position = UDim2.new(1, -36, 0, 14)
        closeX.BackgroundColor3 = Color3.fromRGB(60, 62, 70)
        closeX.Text = "X"
        closeX.TextColor3 = Color3.fromRGB(230, 230, 230)
        closeX.Font = Enum.Font.GothamBold
        closeX.TextSize = 12
        closeX.AutoButtonColor = true
        closeX.ZIndex = 502
        closeX.Parent = dialog
        Instance.new("UICorner", closeX).CornerRadius = UDim.new(0, 6)

        local function destroy()
            if backdrop and backdrop.Parent then backdrop:Destroy() end
            if dialog and dialog.Parent then dialog:Destroy() end
        end
        closeX.MouseButton1Click:Connect(destroy)
        backdrop.MouseButton1Click:Connect(destroy)

        local listFrame = Instance.new("ScrollingFrame")
        listFrame.Size = UDim2.new(1, -28, 1, -110)
        listFrame.Position = UDim2.new(0, 14, 0, 50)
        listFrame.BackgroundTransparency = 1
        listFrame.BorderSizePixel = 0
        listFrame.ScrollBarThickness = 4
        listFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 82, 88)
        listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
        listFrame.ZIndex = 502
        listFrame.Parent = dialog

        local listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 8)
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.Parent = listFrame

        local function makePlayerCard(name, gameName, isMe, userId, order)
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, 0, 0, 56)
            card.BackgroundColor3 = isMe and Color3.fromRGB(44, 46, 56) or Color3.fromRGB(36, 38, 46)
            card.BorderSizePixel = 0
            card.LayoutOrder = order
            card.ZIndex = 503
            card.Parent = listFrame
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
            local cStroke = Instance.new("UIStroke")
            cStroke.Color = isMe and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(60, 62, 70)
            cStroke.Thickness = 1
            cStroke.Transparency = isMe and 0.4 or 0.5
            cStroke.Parent = card

            local avatar = Instance.new("ImageLabel")
            avatar.Size = UDim2.fromOffset(38, 38)
            avatar.Position = UDim2.new(0, 8, 0.5, -19)
            avatar.BackgroundColor3 = Color3.fromRGB(47, 49, 54)
            avatar.BorderSizePixel = 0
            avatar.Image = ""
            avatar.ZIndex = 504
            avatar.Parent = card
            Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
            if userId and userId > 0 then
                task.spawn(function()
                    local ok, url = pcall(P.GetUserThumbnailAsync, P, userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                    if ok and url and avatar.Parent then avatar.Image = url end
                end)
            end

            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, -62, 0, 18)
            nameLbl.Position = UDim2.new(0, 54, 0, 8)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = "@" .. name .. (isMe and " (You)" or "")
            nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 13
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left
            nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
            nameLbl.ZIndex = 504
            nameLbl.Parent = card
            local nGrad = Instance.new("UIGradient")
            nGrad.Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 150)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 150, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255))
            }
            nGrad.Parent = nameLbl

            local gameLbl = Instance.new("TextLabel")
            gameLbl.Size = UDim2.new(1, -62, 0, 16)
            gameLbl.Position = UDim2.new(0, 54, 0, 28)
            gameLbl.BackgroundTransparency = 1
            gameLbl.Text = "🎮 " .. tostring(gameName or "Unknown Game")
            gameLbl.TextColor3 = Color3.fromRGB(100, 255, 150)
            gameLbl.Font = Enum.Font.GothamMedium
            gameLbl.TextSize = 11
            gameLbl.TextXAlignment = Enum.TextXAlignment.Left
            gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
            gameLbl.ZIndex = 504
            gameLbl.Parent = card
            local gGrad = Instance.new("UIGradient")
            gGrad.Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 255, 150)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255))
            }
            gGrad.Parent = gameLbl
        end

        makePlayerCard(L.Name, GameName, true, L.UserId, 0)
        for i, info in ipairs(others) do
            makePlayerCard(info.n or "?", info.g or "Unknown Game", false, tonumber(info.uid), i)
        end

        if #others == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 40)
            empty.BackgroundTransparency = 1
            empty.Text = "Walang ibang online users ngayon."
            empty.TextColor3 = Color3.fromRGB(150, 150, 160)
            empty.Font = Enum.Font.Gotham
            empty.TextSize = 12
            empty.LayoutOrder = 999
            empty.ZIndex = 504
            empty.Parent = listFrame
        end
    end

    local function Req()
        if type(request)=="function" then return request end
        if type(http_request)=="function" then return http_request end
        if type(syn)=="table" and type(syn.request)=="function" then return syn.request end
        if type(fluxus)=="table" and type(fluxus.request)=="function" then return fluxus.request end
        local ok,g=pcall(function() return type(getgenv)=="function" and getgenv() or nil end)
        if ok and type(g)=="table" then
            if type(g.request)=="function" then return g.request end
            if type(g.http_request)=="function" then return g.http_request end
        end
        return nil
    end

    local RQ = Req()

    local function Http(o)
        if not RQ then return nil, "no request" end
        local ok,r=pcall(RQ,o)
        if not ok or type(r)~="table" then return nil, tostring(r) end
        local s=tonumber(r.StatusCode or r.Status or r.status_code or r.status)
        local b=tostring(r.Body or r.body or r.Data or r.data or "")
        local suc=r.Success; if suc==nil then suc=r.success end
        if suc==false then return nil, "fail" end
        if s and s~=0 and (s<200 or s>=300) then return nil, "HTTP "..tostring(s) end
        return b
    end

    local function Enc(v)
        local ok,r=pcall(H.JSONEncode,H,v); return ok and r or "{}"
    end
    local function Dec(v)
        local ok,r=pcall(H.JSONDecode,H,v); return ok and r or nil
    end
    local function Url(v) return H:UrlEncode(tostring(v)) end
    local function Tw(o,t,p)
        return TS:Create(o,TweenInfo.new(t or 0.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),p)
    end

    local function AddBorder(obj,ic,oc,it,ot)
        local o=Instance.new("UIStroke"); o.Name="OuterStroke"
        o.Color=oc or Color3.fromRGB(88,101,242); o.Thickness=ot or 1.5
        o.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; o.Parent=obj
        local i=Instance.new("UIStroke"); i.Name="InnerStroke"
        i.Color=ic or Color3.fromRGB(0,0,0); i.Thickness=it or 1
        i.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; i.Parent=obj
        return o
    end

    local function BindBorder(btn,baseT,hoverT,clickT)
        baseT=baseT or 1.5; hoverT=hoverT or 2.4; clickT=clickT or 3
        local outer=btn:FindFirstChild("OuterStroke")
        if not outer then return end
        btn.MouseEnter:Connect(function() Tw(outer,0.1,{Thickness=hoverT}):Play() end)
        btn.MouseLeave:Connect(function() Tw(outer,0.1,{Thickness=baseT}):Play() end)
        btn.MouseButton1Down:Connect(function() Tw(outer,0.08,{Thickness=clickT}):Play() end)
        btn.MouseButton1Up:Connect(function() Tw(outer,0.08,{Thickness=hoverT}):Play() end)
    end

    local function RelTime(ts)
        local t=tonumber(ts) or 0
        if t>1e12 then t=math.floor(t/1000) end
        local d=os.time()-t
        if d<60 then return "just now"
        elseif d<3600 then return math.floor(d/60).."m"
        elseif d<86400 then return math.floor(d/3600).."h"
        else return os.date("%m/%d",t) end
    end

    local function fmtName(dn,un)
        dn,un=tostring(dn or "?"),tostring(un or "?")
        if dn:lower()==un:lower() then return dn end
        return dn.." (@"..un..")"
    end

    function S:_base() return C.DB:gsub("/+$","") end

    function S:_o(t,p)
        local o=Instance.new(t[1])
        for k,v in pairs(t[2] or {}) do o[k]=v end
        o.Parent=p
        return o
    end

    function S:_ico(name,size,col)
        local img=Instance.new("ImageLabel")
        img.BackgroundTransparency=1
        img.Size=UDim2.fromOffset(size or 14,size or 14)
        img.Image=I[name] or ""
        img.ImageColor3=col or Color3.new(1,1,1)
        img.ScaleType=Enum.ScaleType.Fit
        return img
    end

    function S:_notice(t,c)
        if not self.Status then return end
        self.Status.Text=t
        self.Status.TextColor3=c or Color3.fromRGB(160,165,175)
        local s=os.clock(); self._ns=s
        task.delay(2,function()
            if self.Alive and self._ns==s and self.Status then
                self.Status.Text="● Active Now ("..(self.OnlineCount or 1)..")"
                self.Status.TextColor3=Color3.new(1,1,1)
            end
        end)
    end

    function S:_bottom()
        task.defer(function()
            if self.List then
                self.List.CanvasPosition=Vector2.new(0,math.max(0,self.List.AbsoluteCanvasSize.Y-self.List.AbsoluteWindowSize.Y))
            end
        end)
    end

    function S:_isBottom()
        if not self.List then return true end
        local m=math.max(0,self.List.AbsoluteCanvasSize.Y-self.List.AbsoluteWindowSize.Y)
        return m-self.List.CanvasPosition.Y<70
    end

    function S:SetReply(d)
        self.ReplyTo=d
        if self.ReplyBar and self.ReplyLabel then
            if d then
                self.ReplyBar.Visible=true
                self.ReplyLabel.Text="Reply: @"..(d.Username or d.username or "?")
            else
                self.ReplyBar.Visible=false
            end
        end
    end

    function S:ShowOnlineList()
    if not self.ActivePanel then return end
    
    -- Linisin ang lumang listahan
    for _, child in ipairs(self.ActivePanel:GetChildren()) do
        if child:IsA("ScrollingFrame") then child:Destroy() end
    end

    local others = {}
    for _, info in pairs(self.Online or {}) do
        table.insert(others, info)
    end
    table.sort(others, function(a, b) return (a.n or "") < (b.n or "") end)

    -- Gumawa ng ScrollingFrame
    local listFrame = Instance.new("ScrollingFrame")
    listFrame.Size = UDim2.new(1, -20, 1, -70) 
    listFrame.Position = UDim2.new(0, 10, 0, 55)
    listFrame.BackgroundTransparency = 1
    listFrame.BorderSizePixel = 0
    listFrame.ScrollBarThickness = 0 -- [INAYOS] GINAWANG 0 PARA HINDI KITA
    listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listFrame.ZIndex = 12
    listFrame.Parent = self.ActivePanel

    local listPadding = Instance.new("UIPadding")
    listPadding.PaddingLeft = UDim.new(0, 4)
    listPadding.PaddingRight = UDim.new(0, 4)
    listPadding.PaddingTop = UDim.new(0, 4)
    listPadding.Parent = listFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 6) -- [INAYOS] Ginawang 6 lang para hindi masikip
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = listFrame

    -- Function para gumawa ng player card
    local function makePlayerCard(name, gameName, isMe, userId, order)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 52) -- [INAYOS] Height 52 (dating 60)
        card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        card.BorderSizePixel = 0
        card.LayoutOrder = order
        card.ZIndex = 13
        card.Parent = listFrame
        
        local cCorner = Instance.new("UICorner", card)
        cCorner.CornerRadius = UDim.new(0, 8)
        
        local cardGrad = Instance.new("UIGradient")
        if isMe then
            cardGrad.Color = ColorSequence.new(Color3.fromRGB(40, 45, 60), Color3.fromRGB(25, 30, 45))
        else
            cardGrad.Color = ColorSequence.new(Color3.fromRGB(35, 35, 35), Color3.fromRGB(22, 22, 22))
        end
        cardGrad.Rotation = 90
        cardGrad.Parent = card

        local cStroke = Instance.new("UIStroke", card)
        cStroke.Color = isMe and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(55, 55, 55)
        cStroke.Thickness = 1
        cStroke.Transparency = 0.5

        local avatar = Instance.new("ImageLabel")
        avatar.Size = UDim2.fromOffset(36, 36) -- [INAYOS] 36x36 (dating 40x40)
        avatar.Position = UDim2.new(0, 8, 0.5, -18)
        avatar.BackgroundColor3 = Color3.fromRGB(47, 49, 54)
        avatar.BorderSizePixel = 0
        avatar.Image = ""
        avatar.ZIndex = 14
        avatar.Parent = card
        Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
        
        if userId and userId > 0 then
            task.spawn(function()
                local ok, url = pcall(P.GetUserThumbnailAsync, P, userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                if ok and url and avatar.Parent then avatar.Image = url end
            end)
        end

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -55, 0, 16)
        nameLbl.Position = UDim2.new(0, 52, 0, 8) 
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = "@" .. name .. (isMe and " (You)" or "")
        nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLbl.Font = Enum.Font.GothamBold
        nameLbl.TextSize = 12 -- [INAYOS] 12 (dating 13)
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        nameLbl.ZIndex = 14
        nameLbl.Parent = card

        local gameLbl = Instance.new("TextLabel")
        gameLbl.Size = UDim2.new(1, -55, 0, 14)
        gameLbl.Position = UDim2.new(0, 52, 0, 26)
        gameLbl.BackgroundTransparency = 1
        gameLbl.Text = "🎮 " .. tostring(gameName or "Unknown Game")
        gameLbl.TextColor3 = Color3.fromRGB(100, 255, 150)
        gameLbl.Font = Enum.Font.GothamMedium
        gameLbl.TextSize = 10 -- [INAYOS] 10 (dating 11)
        gameLbl.TextXAlignment = Enum.TextXAlignment.Left
        gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        gameLbl.ZIndex = 14
        gameLbl.Parent = card
    end

    makePlayerCard(L.Name, GameName, true, L.UserId, 0)
    for i, info in ipairs(others) do
        makePlayerCard(info.n or "?", info.g or "Unknown Game", false, tonumber(info.uid), i)
    end
    
    TweenService:Create(self.ActivePanel, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()
end

    function S:_postMessage(body)
        local path = self:_base() .. "/public_chat.json"
        local ok = false
        local res = select(1, Http({Url=path, Method="POST", Headers={["Content-Type"]="application/json"}, Body=Enc(body)}))
        if res then ok = true end
        if not ok then
            local id = tostring(L.UserId).."_"..tostring(os.time()).."_"..tostring(math.random(10000,99999))
            res = select(1, Http({Url=path:gsub("%.json$","").."/"..Url(id)..".json", Method="PUT", Headers={["Content-Type"]="application/json"}, Body=Enc(body)}))
            ok = res ~= nil
        end
        return ok
    end

    function S:SendImage(imageInput)
        local normalized = normalizeRobloxAsset(imageInput)
        if not normalized then
            self:_notice("Roblox asset ID lang ang pwede", Color3.fromRGB(237, 66, 69))
            return false
        end
        if os.clock() - self.LastSend < C.Cool then
            self:_notice("Slow down!", Color3.fromRGB(237, 66, 69))
            return false
        end
        self.LastSend = os.clock()

        local body = {
            sender = L.Name, Username = L.Name, DisplayName = L.DisplayName,
            msg = "[image]", Text = "[image]",
            imageUrl = normalized,
            userId = L.UserId, UserId = L.UserId,
            time = os.time(), timestamp = os.time(),
            gameName = GameName, JobId = game.JobId, PlaceId = game.PlaceId,
        }
        if self.ReplyTo then
            body.replyUser = fmtName(self.ReplyTo.DisplayName, self.ReplyTo.Username)
            body.replyText = tostring(self.ReplyTo.Text or ""):sub(1, 40)
            body.replyTo = self.ReplyTo.Id
            body.replyToUserId = self.ReplyTo.UserId
        end

        if not self:_postMessage(body) then
            self:_notice("Image send failed", Color3.fromRGB(237, 66, 69))
            return false
        end

        self:NewMessage(body)
        self.LastCount = self.LastCount + 1
        self:SetReply(nil)
        return true
    end

    function S:NewMessage(d)
        if not self.Alive or not self.List then return end
        if type(d)~="table" then return end
        local id=tostring(d.Id or d.id or d._key or "")
        local uid=tonumber(d.UserId or d.userId or d.userId or 0) or 0
        local un=tostring(d.Username or d.username or d.sender or "?")
        local raw=tostring(d.Text or d.text or d.msg or "")
        local ts=tonumber(d.timestamp or d.time or 0) or 0
        local gName=tostring(d.gameName or d.GameName or "Unknown Game")
        local msgPlaceId=d.PlaceId or d.placeId
        local msgJobId=d.JobId or d.jobId

        local msgImageUrl = ""
        local rawImageField = tostring(d.imageUrl or d.ImageUrl or "")
        if rawImageField ~= "" then
            msgImageUrl = normalizeRobloxAsset(rawImageField) or ""
        end
        if msgImageUrl == "" then
            local auto = normalizeRobloxAsset(raw)
            if auto then msgImageUrl = auto end
        end

        if #raw>C.Max then raw=raw:sub(1,C.Max).."…" end

        local fp=tostring(uid).."|"..tostring(ts).."|"..raw:sub(1,40)
        if (id~="" and self.Seen[id]) or self.Seen[fp] then
            if id~="" then self.Seen[id]=true end
            self.Seen[fp]=true
            return
        end
        if id~="" then self.Seen[id]=true end
        self.Seen[fp]=true

        local stick=self:_isBottom()
        self.Order=self.Order+1
        local mine=(uid==L.UserId) or (un:lower()==L.Name:lower())

        if self.PopupReady then
    local isEveryoneMsg = raw:lower():find("@everyone", 1, true) ~= nil
    local replyTargetUid = tonumber(d.replyToUserId or 0) or 0
    local replyToMe = (replyTargetUid > 0 and replyTargetUid == L.UserId)

    -- Gagamitin na natin yung custom notify() mo
    if isEveryoneMsg and not mine then
        notify("@everyone Mention", "@"..un..": "..raw:sub(1, 40).."...", 4, "warning")
    end
    
    if replyToMe then
        local preview
        if msgImageUrl ~= "" then
            preview = "📷 Sent you an image"
        elseif raw ~= "" then
            preview = '"'..raw:sub(1, 40)..'"'
        else
            preview = "Replied to your message"
        end
        notify("New Reply", "@"..un.." replied:\n"..preview, 4, "info")
    end
end

        local wrap=self:_o({"Frame",{
            Size=UDim2.new(1,-2,0,0),AutomaticSize=Enum.AutomaticSize.Y,
            BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=self.Order
        }},self.List)

        local row=self:_o({"Frame",{
    Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
    BackgroundColor3=Color3.fromRGB(255,255,255), -- Base white
    BorderSizePixel=0
}},wrap)
self:_o({"UICorner",{CornerRadius=UDim.new(0,6)}},row)

-- Gradient para sa Message Bubbles
local rowGrad = Instance.new("UIGradient")
if mine then
    -- Sariling message (Medyo mas maliwanag at blue-ish)
    rowGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 45, 60)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 32, 45))
    })
else
    -- Iba pang tao (Dark gray)
    rowGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 35, 35)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 22, 22))
    })
end
rowGrad.Rotation = 90
rowGrad.Parent = row

local stroke=Instance.new("UIStroke")
stroke.Color=mine and Color3.fromRGB(88,101,242) or Color3.fromRGB(60,60,60)
stroke.Thickness=1
stroke.Transparency=mine and 0.6 or 0.7
stroke.Parent=row
        
        -- ✅ PINALIT: Pinaliit ang padding sa 4 (dating 6)
        self:_o({"UIPadding",{
            PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4),
            PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6)
        }},row)
        
        self:_o({"UIListLayout",{
            FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder
        }},row)

        local lo=0
        if d.replyUser or d.replyText then
            lo=lo+1
            local rq=self:_o({"Frame",{
                Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
                BackgroundColor3=Color3.fromRGB(48,50,56),BorderSizePixel=0,LayoutOrder=lo
            }},row)
            self:_o({"UICorner",{CornerRadius=UDim.new(0,4)}},rq)
            self:_o({"UIPadding",{
                PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,3),
                PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,4)
            }},rq)
            self:_o({"TextLabel",{
                Size=UDim2.new(1,-4,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,
                Text=tostring(d.replyUser or "?").."\n"..tostring(d.replyText or ""):sub(1,50),
                TextColor3=Color3.fromRGB(160,170,190),Font=Enum.Font.Gotham,TextSize=10,
                TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left
            }},rq)
        end

        lo=lo+1
        local mainContainer = self:_o({"Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=lo}},row)
        self:_o({"UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder,VerticalAlignment=Enum.VerticalAlignment.Top}},mainContainer)

        -- ✅ PINALIT: Avatar size 28x28 (dating 36x36)
        local av = self:_o({"ImageButton",{
            Size=UDim2.fromOffset(28,28),BackgroundColor3=Color3.fromRGB(47,49,54),BorderSizePixel=0,Image="",LayoutOrder=1,
            AutoButtonColor=false
        }},mainContainer)
        self:_o({"UICorner",{CornerRadius=UDim.new(1,0)}},av)
        if uid>0 then
            task.spawn(function()
                local ok,url=pcall(P.GetUserThumbnailAsync,P,uid,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size48x48)
                if ok and url and av.Parent then av.Image=url end
            end)
        end

        local function OpenProfilePopup()
            showProfilePopup({
                name = un, gameName = gName,
                placeId = msgPlaceId, jobId = msgJobId,
                userId = uid,
            })
        end

        av.MouseButton1Click:Connect(OpenProfilePopup)

        -- ✅ PINALIT: Content width -36 (dating -44)
        local contentColumn = self:_o({"Frame",{Size=UDim2.new(1,-36,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=2}},mainContainer)
        self:_o({"UIListLayout",{FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder}},contentColumn)

        local headerRow = self:_o({"Frame",{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,LayoutOrder=1}},contentColumn)
        local leftHeader = self:_o({"Frame",{Size=UDim2.new(1,-50,1,0),BackgroundTransparency=1}},headerRow)
        self:_o({"UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,VerticalAlignment=Enum.VerticalAlignment.Center}},leftHeader)

      local userLabel = self:_o({"TextButton",{
            Size=UDim2.new(0, 90, 1, 0), -- Fixed width para hindi lumampas
            BackgroundTransparency=1,Text="@"..un,TextColor3=Color3.new(1,1,1),
            Font=Enum.Font.GothamBold,TextSize=12,AutoButtonColor=false,LayoutOrder=1,
            TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd
        }},leftHeader)
        
        
        local uGrad = Instance.new("UIGradient")
        uGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 150)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 100))}
        uGrad.Parent = userLabel
        userLabel.MouseButton1Click:Connect(OpenProfilePopup)

        self:_o({"TextLabel",{Size=UDim2.new(0,0,1,0),AutomaticSize=Enum.AutomaticSize.X,BackgroundTransparency=1,Text="|",TextColor3=Color3.fromRGB(150,150,150),Font=Enum.Font.Gotham,TextSize=12,LayoutOrder=2}},leftHeader)

        -- ✅ PINALIT: TextSize 12 (dating 13)
        local gameLabel = self:_o({"TextLabel",{
            Size=UDim2.new(1, -100, 1, 0), -- Kakainin yung natitirang space
            BackgroundTransparency=1,Text=gName,TextColor3=Color3.new(1,1,1),
            Font=Enum.Font.GothamBold,TextSize=12,LayoutOrder=3,
            TextTruncate=Enum.TextTruncate.AtEnd, TextXAlignment=Enum.TextXAlignment.Left
        }},leftHeader)
        local gGrad = Instance.new("UIGradient")
        gGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 255, 150)), ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255))}
        gGrad.Parent = gameLabel

        local rightHeader = self:_o({"Frame",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,0),Size=UDim2.fromOffset(50,20),BackgroundTransparency=1}},headerRow)
        self:_o({"UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,4),HorizontalAlignment=Enum.HorizontalAlignment.Right,VerticalAlignment=Enum.VerticalAlignment.Center}},rightHeader)

        local replyBtn = self:_o({"ImageButton",{Size=UDim2.fromOffset(14,14),BackgroundTransparency=1,Image=I.reply,ImageColor3=Color3.fromRGB(130,135,145),AutoButtonColor=false,LayoutOrder=1}},rightHeader)
        replyBtn.MouseButton1Click:Connect(function()
            self:SetReply({Id=id,Username=un,DisplayName=un,Text=raw,UserId=uid})
        end)
        replyBtn.MouseEnter:Connect(function() replyBtn.ImageColor3=Color3.fromRGB(88,150,255) end)
        replyBtn.MouseLeave:Connect(function() replyBtn.ImageColor3=Color3.fromRGB(130,135,145) end)

        self:_o({"TextLabel",{Size=UDim2.new(0,0,1,0),AutomaticSize=Enum.AutomaticSize.X,BackgroundTransparency=1,Text=RelTime(ts),TextColor3=Color3.fromRGB(120,125,135),Font=Enum.Font.Gotham,TextSize=10,LayoutOrder=2}},rightHeader)

        -- ✅ PINALIT: TextSize 12 (dating 14)
        local txt=self:_o({"TextLabel",{
            Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,
            Text=raw,TextColor3=Color3.fromRGB(235,235,235),Font=Enum.Font.GothamBold,TextSize=12,
            TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,LayoutOrder=2
        }},contentColumn)
        local chatStroke = Instance.new("UIStroke")
        chatStroke.Color = Color3.fromRGB(0, 0, 0)
        chatStroke.Thickness = 1.2
        chatStroke.Transparency = 0.3
        chatStroke.Parent = txt

        if msgImageUrl ~= "" then
            local imgBtn = Instance.new("ImageButton")
            imgBtn.Size = UDim2.new(1, 0, 0, 140) -- ✅ PINALIT: Height 140 (dating 170)
            imgBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
            imgBtn.BorderSizePixel = 0
            imgBtn.Image = msgImageUrl
            imgBtn.ScaleType = Enum.ScaleType.Crop
            imgBtn.AutoButtonColor = false
            imgBtn.LayoutOrder = 3
            imgBtn.ClipsDescendants = true
            imgBtn.Parent = contentColumn
            Instance.new("UICorner", imgBtn).CornerRadius = UDim.new(0, 6)
            local iStroke = Instance.new("UIStroke")
            iStroke.Color = Color3.fromRGB(60, 62, 70)
            iStroke.Thickness = 1
            iStroke.Transparency = 0.5
            iStroke.Parent = imgBtn

            imgBtn.MouseEnter:Connect(function()
                TweenService:Create(imgBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(30, 30, 40)}):Play()
            end)
            imgBtn.MouseLeave:Connect(function()
                TweenService:Create(imgBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(15, 15, 20)}):Play()
            end)
            imgBtn.MouseButton1Click:Connect(function()
                showImageDialog(msgImageUrl)
            end)

            if raw == "[image]" or raw == msgImageUrl then
                txt.Visible = false
            end
        end

        self.Msgs[#self.Msgs+1]=wrap
        while #self.Msgs>C.History+8 do
            local old=table.remove(self.Msgs,1)
            if old then pcall(function() old:Destroy() end) end
        end
        if stick then self:_bottom() end
    end

    function S:Clear()
        for i=#self.Msgs,1,-1 do
            local x=self.Msgs[i]
            if x then pcall(function() x:Destroy() end) end
            self.Msgs[i]=nil
        end
        for k in pairs(self.Seen) do self.Seen[k]=nil end
        self.LastCount=0
        self.Order=0
        self:SetReply(nil)
    end

    function S:_loadChat(full)
        local path=self:_base().."/public_chat.json"
        local body=Http({Url=path,Method="GET",Headers={["Content-Type"]="application/json"}})
        if not body or body=="" or body=="null" then return end
        local data=Dec(body)
        if type(data)~="table" then return end
        local list={}
        for k,v in pairs(data) do
            if type(v)=="table" then
                v._key=tostring(k); v.Id=tostring(k)
                if not v.Text and v.msg then v.Text=v.msg end
                if not v.Username and v.sender then v.Username=v.sender end
                if not v.UserId and v.userId then v.UserId=v.userId end
                if not v.timestamp and v.time then v.timestamp=v.time end
                list[#list+1]=v
            end
        end
        table.sort(list,function(a,b)
            return (tonumber(a.timestamp or a.time) or 0)<(tonumber(b.timestamp or b.time) or 0)
        end)
        if #list>C.History then
            local sliced={}
            for i=#list-C.History+1,#list do sliced[#sliced+1]=list[i] end
            list=sliced
        end
        if full then
            for _,v in ipairs(list) do self:NewMessage(v) end
            self.LastCount=#list; self:_bottom()
        else
            if #list>self.LastCount then
                for i=self.LastCount+1,#list do self:NewMessage(list[i]) end
                self.LastCount=#list
            elseif #list<self.LastCount then
                self:Clear()
                for _,v in ipairs(list) do self:NewMessage(v) end
                self.LastCount=#list
            end
        end
    end

    function S:Send(text)
        if os.clock()-self.LastSend<C.Cool then return false end
        text=tostring(text==nil and (self.Input and self.Input.Text or "") or text or "")
        text=text:gsub("\r",""):gsub("\0",""):gsub("^%s+",""):gsub("%s+$","")
        
        if text=="" then
            self:_notice("Type something",Color3.fromRGB(237,66,69))
            return false
        end

        -- ✅ BAGO: Auto-detect kung Image ID/URL ang tinype sa textbox
        local normalizedImage = normalizeRobloxAsset(text)
        if normalizedImage then
            if self.Input then self.Input.Text = "" end
            return self:SendImage(normalizedImage)
        end

        if #text>C.Max then
            text=text:sub(1,C.Max)
            self:_notice("Trimmed to "..C.Max,Color3.fromRGB(250,200,80))
        end
        self.LastSend=os.clock()
        if self.Input then self.Input.Text="" end

        local body={
            sender=L.Name, Username=L.Name, DisplayName=L.DisplayName,
            msg=text, Text=text, userId=L.UserId, UserId=L.UserId,
            time=os.time(), timestamp=os.time(),
            gameName=GameName, JobId=game.JobId, PlaceId=game.PlaceId
        }
        if self.ReplyTo then
            body.replyUser=fmtName(self.ReplyTo.DisplayName,self.ReplyTo.Username)
            body.replyText=tostring(self.ReplyTo.Text or ""):sub(1,40)
            body.replyTo=self.ReplyTo.Id
            body.replyToUserId=self.ReplyTo.UserId
        end

        if not self:_postMessage(body) then
            self:_notice("Send failed",Color3.fromRGB(237,66,69))
            return false
        end

        self:NewMessage(body)
        self.LastCount=self.LastCount+1
        self:SetReply(nil)
        return true
    end

    function S:_presence()
    -- [BAGONG DAGDAG] Hintayin makuha muna yung tamang pangalan ng laro bago mag-send
    if GameName == "Fetching..." then
        local timeout = 0
        repeat 
            task.wait(0.2) 
            timeout = timeout + 1
        until GameName ~= "Fetching..." or timeout > 25 or not self.Alive -- Max 5 seconds na hintay
    end

    pcall(function()
        Http({
            Url=self:_base().."/presence/"..Url(tostring(L.UserId))..".json",
            Method="PUT", Headers={["Content-Type"]="application/json"},
            Body=Enc({
                t=os.time(), n=L.Name, d=L.DisplayName,
                g=GameName, pid=game.PlaceId, jid=game.JobId,
            }),
        })
    end)
end

    function S:_cleanIfAlone()
        local body=select(1,Http({Url=self:_base().."/presence.json",Method="GET",Headers={["Content-Type"]="application/json"}}))
        if not body or body=="" or body=="null" then
            pcall(function() Http({Url=self:_base().."/public_chat.json",Method="DELETE"}) end)
            self:Clear(); return true
        end
        local d=Dec(body)
        if type(d)~="table" then return false end
        local now,any=os.time(),false
        self.Online={}
        local onlineCount = 1
        for uid,v in pairs(d) do
            if type(v)=="table" and tonumber(v.t) and (now-tonumber(v.t))<=C.PresTTL then
                any=true
                if tostring(uid)~=tostring(L.UserId) then
                    self.Online[tostring(uid)]={
                        n=tostring(v.n or "?"),
                        d=tostring(v.d or v.n or "?"),
                        t=v.t,
                        g=tostring(v.g or "Unknown Game"),
                        pid=v.pid, jid=v.jid,
                        uid=tonumber(uid),
                    }
                    onlineCount = onlineCount + 1
                end
            end
        end
        self.OnlineCount = onlineCount
        if self.Status then
            self.Status.Text = "● Active Now ("..onlineCount..")"
            self.Status.TextColor3 = Color3.new(1,1,1)
        end
        if not any then
            pcall(function() Http({Url=self:_base().."/public_chat.json",Method="DELETE"}) end)
            self:Clear(); return true
        end
        return false
    end

    function S:Destroy()
        self.Alive=false
        pcall(function()
            Http({Url=self:_base().."/presence/"..Url(tostring(L.UserId))..".json",Method="DELETE"})
        end)
        task.wait(0.3)
        pcall(function()
            local body=select(1,Http({Url=self:_base().."/presence.json",Method="GET",Headers={["Content-Type"]="application/json"}}))
            local alone=true
            if body and body~="" and body~="null" then
                local d=Dec(body)
                if type(d)=="table" then
                    local now=os.time()
                    for uid,v in pairs(d) do
                        if type(v)=="table" and tonumber(v.t) and (now-tonumber(v.t))<=C.PresTTL and tostring(uid)~=tostring(L.UserId) then
                            alone=false; break
                        end
                    end
                end
            end
            if alone then Http({Url=self:_base().."/public_chat.json",Method="DELETE"}) end
        end)
        if self.Main then pcall(function() self.Main:Destroy() end) end
        self.Main=nil
    end
 
    function S:Init()
        if self.Alive and self.Main then return self end
        self:Destroy()
        self.Alive=true
        self.PopupReady = false

        local container = pages["Global Chat"]
        local old = container:FindFirstChild("GlobalChatEmbedded")
        if old then old:Destroy() end

          local main=self:_o({"Frame",{
    Name="GlobalChatEmbedded",
    Size=UDim2.new(1, 0, 1, 0),
    Position=UDim2.new(0, 0, 0, 0),
    BackgroundColor3=Color3.fromRGB(255,255,255), -- Base white para sa gradient
    BorderSizePixel=0,ClipsDescendants=true
}},container)
self.Main=main
self:_o({"UICorner",{CornerRadius=UDim.new(0,12)}},main)

-- BAGONG DAGDAG: Main Gradient
local mainGrad = Instance.new("UIGradient")
mainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 26, 26)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 14))
})
mainGrad.Rotation = 90
mainGrad.Parent = main

-- ❌ TINANGGAL NATIN YUNG AddBorder(main, ...) para hindi na lumabas yung makapal na border sa gilid

local top=self:_o({"Frame",{
    Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0,40),
    BackgroundColor3=Color3.fromRGB(255,255,255),BorderSizePixel=0
}},main)

local topGrad = Instance.new("UIGradient")
topGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 35, 35)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
})
topGrad.Rotation = 90
topGrad.Parent = top





        local state=self:_o({"TextButton",{
            Position=UDim2.fromOffset(12,10),Size=UDim2.new(1,-24,0,20),
            BackgroundTransparency=1,
            Text="● Active Now (1)",TextColor3=Color3.new(1,1,1),
            Font=Enum.Font.GothamBold,TextSize=16,TextXAlignment=Enum.TextXAlignment.Left,
            AutoButtonColor=false
        }},top)
        local statusGrad = Instance.new("UIGradient")
        statusGrad.Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 200)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 150, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 100, 255))
        }
        statusGrad.Parent = state
        self.Status = state
        state.MouseButton1Click:Connect(function() self:ShowOnlineList() end)
        state.MouseEnter:Connect(function()
            TweenService:Create(state, TweenInfo.new(0.15), {TextTransparency = 0.3}):Play()
        end)
        state.MouseLeave:Connect(function()
            TweenService:Create(state, TweenInfo.new(0.15), {TextTransparency = 0}):Play()
        end)

        local list=self:_o({"ScrollingFrame",{
            Position=UDim2.new(0,4,0,44),Size=UDim2.new(1,-8,1,-112),
            BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
            ScrollBarImageColor3=Color3.fromRGB(80,82,88),AutomaticCanvasSize=Enum.AutomaticSize.Y,
            CanvasSize=UDim2.fromScale(0,0),ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true
        }},main)
       self.List=list
self:_o({"UIPadding",{PaddingTop=UDim.new(0,2),PaddingBottom=UDim.new(0,4),PaddingLeft=UDim.new(0,2),PaddingRight=UDim.new(0,2)}},list)
self:_o({"UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder}},list)

-- [BAGONG DAGDAG] SLIDE PANEL PARA SA ACTIVE PLAYERS
local activePanel = self:_o({"Frame",{
    Name = "ActivePanel",
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255), -- PALITAN TO PUTI PARA LUMABAS GRADIENT
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 10
}}, main)

self:_o({"UICorner",{CornerRadius=UDim.new(0, 12)}},activePanel)

-- Ito yung gradient, kaya dapat puti yung base
local actGrad = Instance.new("UIGradient")
actGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 28)), -- Mas madilim na gray
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 14))
})
actGrad.Rotation = 90
actGrad.Parent = activePanel
self.ActivePanel = activePanel



-- [BAGONG DAGDAG] PROFILE SLIDE PANEL
local profilePanel = self:_o({"Frame",{
    Name = "ProfilePanel",
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.new(1, 0, 0, 0), -- Nakatago sa kanan
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 20 -- Mas mataas sa ActivePanel para hindi mag-overlap
}}, main)

self:_o({"UICorner",{CornerRadius=UDim.new(0, 12)}},profilePanel)

local pGrad = Instance.new("UIGradient")
pGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 28)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 14))
})
pGrad.Rotation = 90
pGrad.Parent = profilePanel
self.ProfilePanel = profilePanel



-- PANSAMANTALANG AYUSIN: Ilagay natin yung UIStroke sa labas (hindi sa loob) para hindi magka-cube
-- Actually, yung UIStroke na may ApplyStrokeMode.Border minsan nagca-cause nito.
-- Pero dahil gradient at UICorner tayo, hayaan na natin walang UIStroke yung panel para super smooth.

-- Close Button sa Slide Panel
local closePanelBtn = self:_o({"TextButton",{
    Size=UDim2.fromOffset(30,30), Position=UDim2.new(1,-40,0,10),
    BackgroundColor3=Color3.fromRGB(50,50,50), Text="X", TextColor3=Color3.fromRGB(255,255,255),
    Font=Enum.Font.GothamBold, TextSize=14, ZIndex=11
}},activePanel)
self:_o({"UICorner",{CornerRadius=UDim.new(0,6)}},closePanelBtn)

closePanelBtn.MouseButton1Click:Connect(function()
    TweenService:Create(activePanel, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
        Position = UDim2.new(1, 0, 0, 0) -- I-slide pabalik sa kanan
    }):Play()
end)

-- Title ng Slide Panel
self:_o({"TextLabel",{
    Size=UDim2.new(1,-60,0,30), Position=UDim2.new(0,15,0,10),
    BackgroundTransparency=1, Text="Active Players", TextColor3=Color3.fromRGB(255,255,255),
    Font=Enum.Font.GothamBold, TextSize=16, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=11
}},activePanel)

        local replyBar=self:_o({"Frame",{
            AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,0,1,-52),Size=UDim2.new(1,0,0,22),
            BackgroundColor3=Color3.fromRGB(42,45,55),BorderSizePixel=0,Visible=false
        }},main)
        self.ReplyBar=replyBar
        local rI=self:_ico("reply",11,Color3.fromRGB(88,150,255))
        rI.Position=UDim2.fromOffset(6,5); rI.Parent=replyBar
        local rLab=self:_o({"TextLabel",{
            Position=UDim2.fromOffset(22,2),Size=UDim2.new(1,-48,1,-4),BackgroundTransparency=1,Text="",
            TextColor3=Color3.fromRGB(170,180,200),Font=Enum.Font.Gotham,TextSize=10,
            TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd
        }},replyBar)
        self.ReplyLabel=rLab
        local rX=self:_o({"ImageButton",{
            AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-4,0.5,0),Size=UDim2.fromOffset(16,16),
            BackgroundTransparency=1,Image=I.x,ImageColor3=Color3.fromRGB(180,90,90),AutoButtonColor=false
        }},replyBar)
        rX.MouseButton1Click:Connect(function() self:SetReply(nil) end)

    -- =====================================================================
    -- BOTTOM BAR (Input & Send Button)
    -- =====================================================================
    local bottom=self:_o({"Frame",{
        AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,0,1,0),Size=UDim2.new(1,0,0,54), -- Pinalaki height
        BackgroundColor3=Color3.fromRGB(255,255,255),BorderSizePixel=0
    }},main)

    local botGrad = Instance.new("UIGradient")
    botGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 15))
    })
    botGrad.Rotation = 90
    botGrad.Parent = bottom

    -- 1. GLASS INPUT BOX (Pill Shape)
    local input=self:_o({"TextBox",{
        Position=UDim2.fromOffset(10, 10), -- Margins
        Size=UDim2.new(1, -60, 0, 34), -- Height 34
        BackgroundColor3=Color3.fromRGB(40, 40, 40), 
        BackgroundTransparency=0.4, -- Glass effect (translucent)
        BorderSizePixel=0,
        ClearTextOnFocus=false,
        MultiLine=false,
        Text="",
        PlaceholderText="Message or Image ID...",
        PlaceholderColor3=Color3.fromRGB(150, 150, 150), 
        TextColor3=Color3.fromRGB(230,232,235),
        Font=Enum.Font.Gotham,
        TextSize=13,
        TextXAlignment=Enum.TextXAlignment.Left,
        TextYAlignment=Enum.TextYAlignment.Center
    }},bottom)
    
    self.Input=input
    -- [BAGONG DAGDAG] Bilog na dulo (Pill shape)
    self:_o({"UICorner",{CornerRadius=UDim.new(1, 0)}},input)
    self:_o({"UIPadding",{PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)}},input)

    -- [BAGONG DAGDAG] Faint Glass Stroke
    local inStroke = Instance.new("UIStroke")
    inStroke.Color = Color3.fromRGB(255, 255, 255)
    inStroke.Thickness = 1
    inStroke.Transparency = 0.85 -- Napaka-faint
    inStroke.Parent = input

    -- 2. SEND BUTTON (Icon Only)
    local send=self:_o({"ImageButton",{
        AnchorPoint=Vector2.new(1,0.5), 
        Position=UDim2.new(1,-10,0.5,0), -- Naka-center vertically sa kanan
        Size=UDim2.fromOffset(38, 38),
        BackgroundTransparency=1, -- WALANG BACKGROUND
        BorderSizePixel=0,
        Image=I.send,
        ImageColor3=Color3.fromRGB(100, 150, 255), -- Asul na icon
        ScaleType=Enum.ScaleType.Fit,
        AutoButtonColor=false
    }},bottom)
    
    self.SendBtn=send
    
    -- Hover effect
    send.MouseEnter:Connect(function()
        TweenService:Create(send, TweenInfo.new(0.15), {ImageColor3 = Color3.fromRGB(150, 180, 255)}):Play()
    end)
    send.MouseLeave:Connect(function()
        TweenService:Create(send, TweenInfo.new(0.15), {ImageColor3 = Color3.fromRGB(100, 150, 255)}):Play()
    end)
    
    send.MouseButton1Click:Connect(function() self:Send() end)
    input.FocusLost:Connect(function(e) if e then self:Send() end end)
    input.MouseEnter:Connect(function() self:_bottom() end)

    task.spawn(function()
        self:_presence()
        local alone=self:_cleanIfAlone()
        pcall(function() self:_loadChat(true) end)
        task.wait(0.5)
        self.PopupReady = true
        self:_notice(alone and "● Fresh" or "● Connected",Color3.fromRGB(87,242,135))
        local tick=0
        while self.Alive and self.Main and self.Main.Parent do
            tick=tick+1
            if tick%3==0 then
                self:_presence()
                self:_cleanIfAlone()
            end
            pcall(function() self:_loadChat(false) end)
            task.wait(C.Poll)
        end
    end)
    return self
end

        

    TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage, placeId, teleportOptions)
        if player == L then
            if teleportResult == Enum.TeleportResult.GameFull then
                notify("Server Is Full", "Cannot join the server. Please try again later.", 5)
            elseif teleportResult == Enum.TeleportResult.Fail then
                notify("Teleport Failed", tostring(errorMessage), 3)
            end
        end
    end)

    task.spawn(function()
        task.wait(0.5)
        S:Init()
    end)
end





