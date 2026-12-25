local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

for _, name in ipairs({"TestUI", "Hub1File", "HubV2", "KainvWStyle"}) do
    if PlayerGui:FindFirstChild(name) then
        PlayerGui[name]:Destroy()
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "KainvWStyle"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

-- Nút nổi thu gọn / mở (kiểu W-azure)
local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.fromOffset(52, 52)
floatBtn.Position = UDim2.new(0.05, 0, 0.45, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
floatBtn.BorderSizePixel = 0
floatBtn.Active = true
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Color3.fromRGB(90, 105, 130)
floatStroke.Thickness = 1.5
floatStroke.Parent = floatBtn

local floatLabel = Instance.new("TextLabel")
floatLabel.Size = UDim2.fromScale(1, 1)
floatLabel.BackgroundTransparency = 1
floatLabel.Text = "W\nHUB"
floatLabel.TextColor3 = Color3.fromRGB(240, 245, 255)
floatLabel.Font = Enum.Font.GothamBold
floatLabel.TextSize = 12
floatLabel.Parent = floatBtn

-- Khung chính W-style
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(440, 250)
main.Position = UDim2.fromScale(0.5, 0.5)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 34)
header.BackgroundColor3 = Color3.fromRGB(28, 31, 38)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "Kainv Hub  |  W-Style v3"
title.TextColor3 = Color3.fromRGB(245, 248, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = header

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.fromOffset(64, 24)
hideBtn.Position = UDim2.new(1, -72, 0.5, -12)
hideBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
hideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 11
hideBtn.Text = "Ẩn UI"
hideBtn.Parent = header
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 5)

-- Sidebar trái (tab)
local side = Instance.new("ScrollingFrame")
side.Size = UDim2.new(0, 118, 1, -42)
side.Position = UDim2.fromOffset(6, 38)
side.BackgroundColor3 = Color3.fromRGB(25, 28, 34)
side.BorderSizePixel = 0
side.ScrollBarThickness = 3
side.CanvasSize = UDim2.new(0, 0, 0, 440)
side.Parent = main
Instance.new("UICorner", side).CornerRadius = UDim.new(0, 6)

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 4)
sideLayout.Parent = side

-- Khu nội dung phải
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -134, 1, -42)
content.Position = UDim2.fromOffset(128, 38)
content.BackgroundTransparency = 1
content.Parent = main

-- Kéo thả khung chính
local function makeDraggable(dragTarget, moveTarget)
    local dragging, dragStart, startPos = false, nil, nil
    dragTarget.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = moveTarget.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            moveTarget.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end
makeDraggable(header, main)
makeDraggable(floatBtn, floatBtn)

hideBtn.MouseButton1Click:Connect(function()
    main.Visible = false
end)
floatBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- Flags & Helpers
local flags = {
    AutoFarmLevel = false,
    KillAura = false,
    FastAttack = false,
    Speed = false,
    Noclip = false,
    WalkWater = false,
    EspPlayer = false,
    TweenSpeed = 280,
}

local tabs = {}
local function addTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 30)
    btn.Position = UDim2.fromOffset(3, 0)
    btn.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
    btn.TextColor3 = Color3.fromRGB(225, 230, 240)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Text = name
    btn.Parent = side
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.Visible = false
    page.CanvasSize = UDim2.new(0, 0, 0, 520)
    page.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.Parent = page

    tabs[name] = {Btn = btn, Page = page}
    btn.MouseButton1Click:Connect(function()
        for k, v in pairs(tabs) do
            local active = (k == name)
            v.Page.Visible = active
            v.Btn.BackgroundColor3 = active and Color3.fromRGB(42, 92, 68) or Color3.fromRGB(34, 38, 48)
        end
    end)
    return page
end

local function addSection(page, text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -6, 0, 22)
    lbl.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
    lbl.TextColor3 = Color3.fromRGB(160, 200, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = "  " .. text
    lbl.Parent = page
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 4)
end

local function addToggle(page, label, defaultState, callback)
    local state = defaultState or false
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -6, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(38, 42, 52)
    row.Text = ""
    row.Parent = page
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(240, 244, 250)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.Parent = row

    local status = Instance.new("TextLabel")
    status.Size = UDim2.fromOffset(42, 24)
    status.Position = UDim2.new(1, -48, 0.5, -12)
    status.BackgroundColor3 = state and Color3.fromRGB(26, 74, 48) or Color3.fromRGB(74, 28, 32)
    status.Text = state and "🟢" or "🔴"
    status.TextSize = 14
    status.Parent = row
    Instance.new("UICorner", status).CornerRadius = UDim.new(0, 6)

    row.MouseButton1Click:Connect(function()
        state = not state
        status.Text = state and "🟢" or "🔴"
        status.BackgroundColor3 = state and Color3.fromRGB(26, 74, 48) or Color3.fromRGB(74, 28, 32)
        task.spawn(function()
            pcall(callback, state)
        end)
    end)
    return row
end

local function addAction(page, label, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(50, 56, 70)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Text = label
    btn.Parent = page
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        task.spawn(function() pcall(callback) end)
    end)
end

-- Farm logic cải tiến (giữ trên đầu + noclip + tự đánh)
local QuestTable = {
    {MinLv = 1, MaxLv = 9, Quest = "BanditQuest1", Id = 1, Mob = "Bandit", Pos = CFrame.new(1059, 16, 1544)},
    {MinLv = 10, MaxLv = 14, Quest = "JungleQuest", Id = 1, Mob = "Monkey", Pos = CFrame.new(-1598, 36, 153)},
    {MinLv = 15, MaxLv = 29, Quest = "JungleQuest", Id = 2, Mob = "Gorilla", Pos = CFrame.new(-1148, 124, -515)},
    {MinLv = 30, MaxLv = 39, Quest = "BuggyQuest1", Id = 1, Mob = "Pirate", Pos = CFrame.new(-1141, 4, 3831)},
    {MinLv = 40, MaxLv = 59, Quest = "BuggyQuest1", Id = 2, Mob = "Brute", Pos = CFrame.new(-1140, 14, 4312)},
}

local function getQuest()
    local lv = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Level") and LocalPlayer.Data.Level.Value or 1
    for _, q in ipairs(QuestTable) do
        if lv >= q.MinLv and lv <= q.MaxLv then return q end
    end
end

local function equipWeapon()
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not char or not bp or char:FindFirstChildOfClass("Tool") then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip ~= "Blox Fruit" then
            char.Humanoid:EquipTool(t)
            break
        end
    end
end

local function moveSmooth(cf)
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local dist = (hrp.Position - cf.Position).Magnitude
    if dist < 6 then hrp.CFrame = cf return end
    local tw = TweenService:Create(hrp, TweenInfo.new(math.clamp(dist / flags.TweenSpeed, 0.08, 2.2), Enum.EasingStyle.Linear), {CFrame = cf})
    tw:Play()
    tw.Completed:Wait()
end

local function getEnemy(mobName)
    local enemies = workspace:FindFirstChild("Enemies")
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not enemies or not hrp then return nil end
    local best, dist = nil, math.huge
    for _, m in ipairs(enemies:GetChildren()) do
        local hum = m:FindFirstChildOfClass("Humanoid")
        local root = m:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then
            if (not mobName) or string.find(string.lower(m.Name), string.lower(mobName), 1, true) then
                local d = (root.Position - hrp.Position).Magnitude
                if d < dist then dist = d; best = m end
            end
        end
    end
    return best
end

-- Tạo các Tab
local pMain = addTab("Main Farm")
local pStack = addTab("Stack Farm")
local pSub = addTab("Sub Farm")
local pStatus = addTab("Status")
local pFruit = addTab("Fruit")
local pPlayer = addTab("Player")
local pTravel = addTab("Travel")
local pEsp = addTab("PVP-ESP")
local pRaid = addTab("Raid-V4")
local pSea = addTab("Sea-Shop")

tabs["Main Farm"].Page.Visible = true
tabs["Main Farm"].Btn.BackgroundColor3 = Color3.fromRGB(42, 92, 68)

-- Main Farm
addSection(pMain, "FARM CHÍNH")
local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -6, 0, 26)
statusLbl.BackgroundColor3 = Color3.fromRGB(28, 34, 42)
statusLbl.TextColor3 = Color3.fromRGB(160, 240, 195)
statusLbl.Font = Enum.Font.Code
statusLbl.TextSize = 11
statusLbl.Text = "Status: Sẵn sàng"
statusLbl.Parent = pMain

addToggle(pMain, "Auto Farm Level", false, function(on)
    flags.AutoFarmLevel = on
    flags.Noclip = on
    task.spawn(function()
        while flags.AutoFarmLevel do
            local ok, err = pcall(function()
                local q = getQuest()
                local qGui = PlayerGui:FindFirstChild("Main") and PlayerGui.Main:FindFirstChild("Quest")
                if q and qGui and not qGui.Visible then
                    statusLbl.Text = "Quest: " .. q.Quest
                    moveSmooth(q.Pos)
                    local commF = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
                    if commF then commF:InvokeServer("StartQuest", q.Quest, q.Id) end
                end
                local enemy = getEnemy(q and q.Mob or nil)
                if enemy and enemy:FindFirstChild("HumanoidRootPart") then
                    statusLbl.Text = "Đánh: " .. enemy.Name
                    equipWeapon()
                    moveSmooth(enemy.HumanoidRootPart.CFrame * CFrame.new(0, 12, 0) * CFrame.Angles(math.rad(-90), 0, 0))
                    VirtualInputManager:SendMouseButtonEvent(420, 420, 0, true, game, 0)
                    task.wait(flags.FastAttack and 0.03 or 0.12)
                    VirtualInputManager:SendMouseButtonEvent(420, 420, 0, false, game, 0)
                else
                    statusLbl.Text = "Chờ quái..."
                end
            end)
            if not ok then statusLbl.Text = "Err: " .. tostring(err) end
            task.wait(0.15)
        end
        statusLbl.Text = "Status: Đã tắt"
    end)
end)

addToggle(pMain, "Fast Attack", false, function(on) flags.FastAttack = on end)
addToggle(pMain, "Kill Aura (UI)", false, function(on) flags.KillAura = on end)
addToggle(pMain, "Auto Katakuri (UI)", false, function() end)
addToggle(pMain, "Auto Bone (UI)", false, function() end)
addToggle(pMain, "Accept Quest", true, function() end)

-- Stack Farm
addSection(pStack, "STACK AUTO FARM")
for _, name in ipairs({"Auto Elite", "Auto Pirate Raid", "Auto Dough King", "Auto Soul Guitar", "Auto CDK"}) do
    addToggle(pStack, name .. " (UI)", false, function() end)
end

-- Sub Farm
addSection(pSub, "SUB FARMING")
for _, name in ipairs({"Auto Chest Hop", "Auto Observation V2", "Auto Saber Hop", "Auto Bartilo"}) do
    addToggle(pSub, name .. " (UI)", false, function() end)
end

-- Status
addSection(pStatus, "TRẠNG THÁI SERVER")
for _, name in ipairs({"Server Status", "Mirage Status", "Kitsune Status", "Full Moon Status"}) do
    addToggle(pStatus, name .. " (UI)", false, function() end)
end

-- Fruit
addSection(pFruit, "FRUIT")
for _, name in ipairs({"Auto Collect Fruit", "Auto Store Fruit", "Snipe Fruit"}) do
    addToggle(pFruit, name .. " (UI)", false, function() end)
end

-- Player
addSection(pPlayer, "LOCAL PLAYER")
addToggle(pPlayer, "Speed 45", false, function(on)
    flags.Speed = on
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = on and 45 or 16 end
end)
addToggle(pPlayer, "Noclip", false, function(on) flags.Noclip = on end)
addToggle(pPlayer, "Walk Water (UI)", false, function(on) flags.WalkWater = on end)
addToggle(pPlayer, "Auto Buso (UI)", false, function() end)
addToggle(pPlayer, "Auto Race V3/V4 (UI)", false, function() end)

RunService.Stepped:Connect(function()
    if flags.Noclip and LocalPlayer.Character then
        for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)

-- Travel
addSection(pTravel, "TRAVEL")
addAction(pTravel, "Rejoin Server", function()
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)
addAction(pTravel, "Server Hop", function()
    local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"
    local ok, res = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
    if ok and res and res.data then
        for _, s in ipairs(res.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                break
            end
        end
    end
end)

-- PVP-ESP
local espFolder = Instance.new("Folder", gui)
addSection(pEsp, "VISUAL / ESP")
addToggle(pEsp, "ESP Players", false, function(on)
    flags.EspPlayer = on
    if not on then espFolder:ClearAllChildren() return end
    task.spawn(function()
        while flags.EspPlayer do
            espFolder:ClearAllChildren()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
                    local bb = Instance.new("BillboardGui", espFolder)
                    bb.Adornee = plr.Character.Head
                    bb.Size = UDim2.fromOffset(130, 24)
                    bb.StudsOffset = Vector3.new(0, 2.5, 0)
                    bb.AlwaysOnTop = true
                    local t = Instance.new("TextLabel", bb)
                    t.Size = UDim2.fromScale(1, 1)
                    t.BackgroundTransparency = 1
                    t.TextColor3 = Color3.fromRGB(0, 255, 160)
                    t.TextStrokeTransparency = 0.2
                    t.Font = Enum.Font.GothamBold
                    t.TextSize = 11
                    t.Text = plr.Name
                end
            end
            task.wait(0.8)
        end
    end)
end)
for _, name in ipairs({"ESP Boss", "ESP Chests", "ESP Island", "ESP Fruit"}) do
    addToggle(pEsp, name .. " (UI)", false, function() end)
end

-- Raid-V4
addSection(pRaid, "RAID & RACE V4")
for _, name in ipairs({"Enable Raid", "Auto Trial", "Auto Train", "TP Temple of Time"}) do
    addToggle(pRaid, name .. " (UI)", false, function() end)
end

-- Sea-Shop
addSection(pSea, "SEA EVENTS & SHOP")
for _, name in ipairs({"Auto Shark", "Auto Piranha", "Auto Buy Bone", "Auto Buy Fruit"}) do
    addToggle(pSea, name .. " (UI)", false, function() end)
end