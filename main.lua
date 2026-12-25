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

for _, name in ipairs({"TestUI", "Hub1File", "HubV2"}) do
    if PlayerGui:FindFirstChild(name) then
        PlayerGui[name]:Destroy()
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "HubV2"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

-- Khung chính
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(330, 225)
main.Position = UDim2.fromScale(0.5, 0.5)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = main

-- Tiêu đề
local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -44, 0, 32)
header.BackgroundTransparency = 1
header.Text = "  Kainv Hub (1-File v2.1)"
header.TextColor3 = Color3.fromRGB(240, 244, 248)
header.TextXAlignment = Enum.TextXAlignment.Left
header.Font = Enum.Font.GothamBold
header.TextSize = 14
header.Parent = main

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(30, 26)
minBtn.Position = UDim2.new(1, -34, 0, 3)
minBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Text = "-"
minBtn.Parent = main

-- Thanh Tab
local tabBar = Instance.new("ScrollingFrame")
tabBar.Size = UDim2.new(1, -16, 0, 30)
tabBar.Position = UDim2.fromOffset(8, 36)
tabBar.BackgroundTransparency = 1
tabBar.BorderSizePixel = 0
tabBar.ScrollBarThickness = 2
tabBar.CanvasSize = UDim2.new(0, 410, 0, 0)
tabBar.Parent = main

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabBar

-- Vùng nội dung
local body = Instance.new("Frame")
body.Size = UDim2.new(1, -16, 1, -78)
body.Position = UDim2.fromOffset(8, 72)
body.BackgroundTransparency = 1
body.Parent = main

local pages = {}
local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 92, 1, -2)
    btn.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
    btn.TextColor3 = Color3.fromRGB(230, 235, 245)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Text = name
    btn.Parent = tabBar

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.Visible = false
    page.CanvasSize = UDim2.new(0, 0, 0, 280)
    page.Parent = body

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = page

    pages[name] = {Btn = btn, Page = page}
    btn.MouseButton1Click:Connect(function()
        for k, v in pairs(pages) do
            local active = (k == name)
            v.Page.Visible = active
            v.Btn.BackgroundColor3 = active and Color3.fromRGB(58, 110, 82) or Color3.fromRGB(36, 40, 50)
        end
    end)
    return page
end

local function addToggle(page, label, callback)
    local state = false
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Text = label .. ": OFF"
    btn.Parent = page

    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = label .. ": " .. (state and "ON" or "OFF")
        btn.BackgroundColor3 = state and Color3.fromRGB(46, 125, 86) or Color3.fromRGB(48, 54, 68)
        task.spawn(function()
            pcall(callback, state)
        end)
    end)
    return btn
end

local function addButton(page, label, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(62, 68, 86)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Text = label
    btn.Parent = page

    btn.MouseButton1Click:Connect(function()
        task.spawn(function()
            pcall(callback)
        end)
    end)
    return btn
end

-- Kéo thả mobile
local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Thu gọn
local collapsed = false
minBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    tabBar.Visible = not collapsed
    body.Visible = not collapsed
    main.Size = collapsed and UDim2.fromOffset(330, 32) or UDim2.fromOffset(330, 225)
    minBtn.Text = collapsed and "+" or "-"
end)

-- Tạo 4 tab
local farmTab = createTab("Farm")
local mainTab = createTab("Main")
local espTab = createTab("ESP")
local serverTab = createTab("Server")

pages["Farm"].Page.Visible = true
pages["Farm"].Btn.BackgroundColor3 = Color3.fromRGB(58, 110, 82)

-- Flags chung
local flags = {
    AutoFarmLevel = false,
    Speed = false,
    Noclip = false,
    EspPlayer = false,
}

-- ================= LOGIC FARM LEVEL CƠ BẢN =================
local QuestTable = {
    {MinLv = 1, MaxLv = 9, Quest = "BanditQuest1", Id = 1, Mob = "Bandit", Pos = CFrame.new(1059, 16, 1544)},
    {MinLv = 10, MaxLv = 14, Quest = "JungleQuest", Id = 1, Mob = "Monkey", Pos = CFrame.new(-1598, 36, 153)},
    {MinLv = 15, MaxLv = 29, Quest = "JungleQuest", Id = 2, Mob = "Gorilla", Pos = CFrame.new(-1148, 124, -515)},
    {MinLv = 30, MaxLv = 39, Quest = "BuggyQuest1", Id = 1, Mob = "Pirate", Pos = CFrame.new(-1141, 4, 3831)},
    {MinLv = 40, MaxLv = 59, Quest = "BuggyQuest1", Id = 2, Mob = "Brute", Pos = CFrame.new(-1140, 14, 4312)},
}

local function getQuestByLevel()
    local data = LocalPlayer:FindFirstChild("Data")
    local level = data and data:FindFirstChild("Level") and data.Level.Value or 1
    for _, q in ipairs(QuestTable) do
        if level >= q.MinLv and level <= q.MaxLv then
            return q
        end
    end
    return nil
end

local function equipWeapon()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return end
    if char:FindFirstChildOfClass("Tool") then return end
    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip ~= "Blox Fruit" then
            char.Humanoid:EquipTool(tool)
            break
        end
    end
end

local function moveTo(cf)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local dist = (hrp.Position - cf.Position).Magnitude
    if dist < 8 then
        hrp.CFrame = cf
        return
    end
    local info = TweenInfo.new(math.clamp(dist / 260, 0.1, 2.5), Enum.EasingStyle.Linear)
    local tw = TweenService:Create(hrp, info, {CFrame = cf})
    tw:Play()
    tw.Completed:Wait()
end

local function clickAttack()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(400, 400, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(400, 400, 0, false, game, 0)
    end)
end

local function getNearestEnemy(mobName)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local best, bestDist = nil, math.huge
    for _, m in ipairs(enemies:GetChildren()) do
        local hum = m:FindFirstChildOfClass("Humanoid")
        local root = m:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then
            if (not mobName) or string.find(string.lower(m.Name), string.lower(mobName), 1, true) then
                local d = (root.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = m
                end
            end
        end
    end
    return best
end

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -6, 0, 26)
statusLabel.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
statusLabel.TextColor3 = Color3.fromRGB(180, 225, 200)
statusLabel.Font = Enum.Font.Code
statusLabel.TextSize = 11
statusLabel.Text = "Trạng thái: Chờ bật"
statusLabel.Parent = farmTab

addToggle(farmTab, "Auto Farm Level", function(on)
    flags.AutoFarmLevel = on
    if not on then
        statusLabel.Text = "Trạng thái: Đã tắt"
        return
    end

    task.spawn(function()
        while flags.AutoFarmLevel do
            local ok, err = pcall(function()
                local q = getQuestByLevel()
                local guiQuest = PlayerGui:FindFirstChild("Main") and PlayerGui.Main:FindFirstChild("Quest")

                if q and guiQuest and not guiQuest.Visible then
                    statusLabel.Text = "Nhận quest: " .. q.Quest
                    moveTo(q.Pos)
                    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                    local commF = remotes and remotes:FindFirstChild("CommF_")
                    if commF then
                        commF:InvokeServer("StartQuest", q.Quest, q.Id)
                    end
                    task.wait(0.4)
                end

                local target = getNearestEnemy(q and q.Mob or nil)
                if target and target:FindFirstChild("HumanoidRootPart") then
                    statusLabel.Text = "Đang đánh: " .. target.Name
                    equipWeapon()
                    local targetCF = target.HumanoidRootPart.CFrame * CFrame.new(0, 14, 0) * CFrame.Angles(math.rad(-90), 0, 0)
                    moveTo(targetCF)
                    clickAttack()
                elseif q then
                    statusLabel.Text = "Chờ quái: " .. q.Mob
                    moveTo(q.Pos * CFrame.new(0, 16, 0))
                else
                    statusLabel.Text = "Quái gần nhất ( ngoài bảng mẫu )"
                    local fallback = getNearestEnemy(nil)
                    if fallback and fallback:FindFirstChild("HumanoidRootPart") then
                        equipWeapon()
                        moveTo(fallback.HumanoidRootPart.CFrame * CFrame.new(0, 14, 0))
                        clickAttack()
                    end
                end
            end)
            if not ok then
                statusLabel.Text = "Lỗi farm: " .. tostring(err)
            end
            task.wait(0.25)
        end
    end)
end)

-- ================= MAIN =================
addToggle(mainTab, "Tăng tốc chạy (Speed 45)", function(on)
    flags.Speed = on
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = on and 45 or 16 end
end)

addToggle(mainTab, "Đi xuyên tường (Noclip)", function(on)
    flags.Noclip = on
end)

RunService.Stepped:Connect(function()
    if flags.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

addButton(mainTab, "Anti-AFK", function()
    local vu = game:GetService("VirtualUser")
    LocalPlayer.Idled:Connect(function()
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)

-- ================= ESP =================
local espFolder = Instance.new("Folder")
espFolder.Name = "KainvESP"
espFolder.Parent = gui

addToggle(espTab, "ESP Tên Người Chơi", function(on)
    flags.EspPlayer = on
    if not on then espFolder:ClearAllChildren() return end
    task.spawn(function()
        while flags.EspPlayer do
            espFolder:ClearAllChildren()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
                    local bb = Instance.new("BillboardGui")
                    bb.Adornee = plr.Character.Head
                    bb.Size = UDim2.fromOffset(140, 28)
                    bb.StudsOffset = Vector3.new(0, 2.5, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = espFolder

                    local txt = Instance.new("TextLabel")
                    txt.Size = UDim2.fromScale(1, 1)
                    txt.BackgroundTransparency = 1
                    txt.TextColor3 = Color3.fromRGB(0, 255, 160)
                    txt.TextStrokeTransparency = 0.2
                    txt.Font = Enum.Font.GothamBold
                    txt.TextSize = 12
                    local dist = 0
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - plr.Character.Head.Position).Magnitude)
                    end
                    txt.Text = plr.Name .. " [" .. dist .. "m]"
                    txt.Parent = bb
                end
            end
            task.wait(0.8)
        end
    end)
end)

-- ================= SERVER =================
addButton(serverTab, "Rejoin Server", function()
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)

addButton(serverTab, "Server Hop", function()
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