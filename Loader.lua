local currentId = game.PlaceId
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

-- ==========================================
-- CUSTOM LOADER GUI (IOHUB Theme)
-- ==========================================
local function showCustomLoader(gameName)
    local loaderGui = Instance.new("ScreenGui")
    loaderGui.Name = "IOHUB_Loader"
    loaderGui.IgnoreGuiInset = true
    loaderGui.DisplayOrder = 2147483647 -- Pinaka-taas para hindi matabunan
    loaderGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Safe Parenting (Anti-Detect)
    local success = pcall(function()
        if gethui then
            loaderGui.Parent = gethui()
        else
            loaderGui.Parent = CoreGui
        end
    end)
    if not success then
        loaderGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    end

    -- 2. Dark Background Overlay
    local bgFrame = Instance.new("Frame")
    bgFrame.Size = UDim2.new(1, 0, 1, 0)
    bgFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bgFrame.BackgroundTransparency = 0.4
    bgFrame.BorderSizePixel = 0
    bgFrame.Parent = loaderGui

    -- 3. Main Loader Box
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 320, 0, 150)
    mainFrame.Position = UDim2.new(0.5, -160, 0.5, -75)
    mainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = bgFrame
    
    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 12)
    frameCorner.Parent = mainFrame
    
    local frameGradient = Instance.new("UIGradient")
    frameGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 25, 25)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 12))
    })
    frameGradient.Rotation = 90
    frameGradient.Parent = mainFrame
    
    local frameStroke = Instance.new("UIStroke")
    frameStroke.Color = Color3.fromRGB(45, 45, 45)
    frameStroke.Thickness = 1
    frameStroke.Parent = mainFrame

    -- 4. IOHUB Logo/Title
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.new(0, 0, 0, 15)
    title.BackgroundTransparency = 1
    title.Text = "IOHUB"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.Parent = mainFrame

    local titleLine = Instance.new("Frame")
    titleLine.Size = UDim2.new(0, 40, 0, 2)
    titleLine.Position = UDim2.new(0.5, -20, 0, 40)
    titleLine.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    titleLine.BorderSizePixel = 0
    titleLine.Parent = mainFrame
    local lineCorner = Instance.new("UICorner")
    lineCorner.CornerRadius = UDim.new(1, 0)
    lineCorner.Parent = titleLine

    -- 5. "Checking Game" Text
    local statusText = Instance.new("TextLabel")
    statusText.Size = UDim2.new(1, 0, 0, 20)
    statusText.Position = UDim2.new(0, 0, 0, 60)
    statusText.BackgroundTransparency = 1
    statusText.Text = "Checking Game..."
    statusText.TextColor3 = Color3.fromRGB(150, 150, 150)
    statusText.Font = Enum.Font.Gotham
    statusText.TextSize = 14
    statusText.Parent = mainFrame

    -- 6. Game Name Text
    local gameNameText = Instance.new("TextLabel")
    gameNameText.Size = UDim2.new(1, 0, 0, 24)
    gameNameText.Position = UDim2.new(0, 0, 0, 82)
    gameNameText.BackgroundTransparency = 1
    gameNameText.Text = gameName or "Unknown Game"
    gameNameText.TextColor3 = Color3.fromRGB(255, 255, 255)
    gameNameText.Font = Enum.Font.GothamBold
    gameNameText.TextSize = 16
    gameNameText.TextTransparency = 1
    gameNameText.Parent = mainFrame

    -- 7. Loading Bar
    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(0.8, 0, 0, 4)
    barBg.Position = UDim2.new(0.1, 0, 1, -25)
    barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    barBg.BorderSizePixel = 0
    barBg.ClipsDescendants = true
    barBg.Parent = mainFrame
    local barBgCorner = Instance.new("UICorner")
    barBgCorner.CornerRadius = UDim.new(1, 0)
    barBgCorner.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0.3, 0, 1, 0)
    barFill.Position = UDim2.new(-0.3, 0, 0, 0)
    barFill.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    local barFillCorner = Instance.new("UICorner")
    barFillCorner.CornerRadius = UDim.new(1, 0)
    barFillCorner.Parent = barFill

    -- Indeterminate Animation Loop
    task.spawn(function()
        while loaderGui and loaderGui.Parent do
            barFill.Position = UDim2.new(-0.3, 0, 0, 0)
            local tween = TweenService:Create(barFill, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                Position = UDim2.new(1, 0, 0, 0)
            })
            tween:Play()
            tween.Completed:Wait()
            task.wait(0.1)
        end
    end)

    -- Text Transition Sequence
    task.spawn(function()
        task.wait(0.8)
        TweenService:Create(statusText, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
        task.wait(0.3)
        statusText.Text = "Game Found!"
        statusText.Position = UDim2.new(0, 0, 0, 55)
        statusText.TextSize = 12
        statusText.TextColor3 = Color3.fromRGB(80, 255, 120)
        TweenService:Create(statusText, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
        TweenService:Create(gameNameText, TweenInfo.new(0.4), {TextTransparency = 0}):Play()
    end)

    return loaderGui
end

-- ==========================================
-- BOOT FUNCTION
-- ==========================================
local function boot(msg, url)
    -- 1. Ipakita ang Loader
    local myLoader = showCustomLoader(msg)
    
    -- 2. Bigyan ng 1.5 seconds ang user na makita ang animation
    task.wait(1.5) 
    
    -- 3. I-load ang script (nasa task.spawn para hindi mag-freeze ang UI)
    task.spawn(function()
        local success, err = pcall(function()
            loadstring(game:HttpGet(url))()
        end)
        if not success then
            warn("IOHUB Script Error: ", err)
        end
    end)
    
    -- 4. Mag-antay ng konti bago i-destroy ang loader
    task.wait(1) 
    
    -- 5. Smooth Fade Out
    if myLoader and myLoader.Parent then
        local bg = myLoader:FindFirstChildWhichIsA("Frame")
        if bg then
            local fade = TweenService:Create(bg, TweenInfo.new(0.4), {BackgroundTransparency = 1})
            fade:Play()
            fade.Completed:Wait()
        end
        myLoader:Destroy()
    end
end

-- ==========================================
-- LISTAHAN NG MGA IDs
-- ==========================================
local controlIds = {
    6296321810, 6301638949, 6373539583, 7251865082, 7251866503, 7251867155, 7251867574,
    6485055338, 6485055836, 6485056556, 6688734180, 6688734313, 6688734395, 6479231833, 
    6480994221, 6406571212, 6425178683, 6472459099, 6682163754, 6682164423, 7265396387, 
    7265396805, 7265397072, 7265397848, 7618863566
}

local halloweenIds = { 7633631103, 7633631351, 7633631511 }

local thewitchtrialsids = {
    7068951438, 7068738088, 7068951914, 7068739000, 7068952294, 7068740106,
}

local themimicclassids = {
    15996404472, 15996407335, 15996410294, 15996411979, 15996413469, 15996414738, 15996416081, 15996417416,
}

-- ==========================================
-- PLACE ID MATCHING & EXECUTION
-- ==========================================
if currentId == 128715637193371 then 
    boot("Rage Book 3 Chapter 1", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/buk3tsapter1.lua")

elseif currentId == 8056702588 then  
    boot("Jealousy Book 2 Chapter 1", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/buk2tsapter1.lua")

elseif currentId == 91058462594174 then 
    boot("[SA] Rage Book 3 Chapter 1", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/buk3tsapter1_sa.lua")

elseif currentId == 8311299084 then 
    boot("Christmas Trials", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/gm_ct.lua")

elseif currentId == 96354063422506 then 
    boot("Jealousy Book 2 Chapter 4", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/buk2tsapter4.lua")
    
elseif currentId == 15962819441 then 
    boot("Jealousy Book 2 Chapter 3", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/buk2tsapter3.lua")
    
elseif currentId == 13489800654 then 
    boot("Jealousy Book 2 Chapter 2", "https://raw.githubusercontent.com/Moymoy21/IOHUB/refs/heads/main/b2c2.txt")
    
elseif currentId == 15989427413 then 
    boot("The Mimic Classic Lobby", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/DaMikMikLobby_klasik.lua")

elseif table.find(controlIds, currentId) then
    boot("Control Book All Chapters", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/ControlAllChapter.lua")
    
elseif table.find(themimicclassids, currentId) then
    boot("The Mimic Classic All Chapters", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/ClassicMimic.lua")
    
elseif table.find(halloweenIds, currentId) then
    boot("Halloween Trials", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/gm_ht.lua")

elseif table.find(thewitchtrialsids, currentId) then
    boot("The Witch Trials", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/gm_twt.lua")

elseif currentId == 11126398230 then 
    boot("Nightmare Circus", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/gm_nc.lua")
    
elseif currentId == 16750505007 then 
    boot("The Mimic X Ken Carson", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/ev_xcrsn.lua")

-- DEFAULT HUB FALLBACK
else 
    boot("Loading Default Loader...", "https://raw.githubusercontent.com/aceeria3-lab/DaMikMik/refs/heads/main/DaMikMiKLobi.lua")
end
