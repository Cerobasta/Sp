-- CERO HUB - COMPLETE SCRIPT (PART 1/4)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

-- Clean up old GUI if re-executed
if game:GetService("CoreGui"):FindFirstChild("CeroHubUI") then
    game:GetService("CoreGui").CeroHubUI:Destroy()
elseif LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("CeroHubUI") then
    LocalPlayer.PlayerGui.CeroHubUI:Destroy()
end

local State = {
    AutoMob = false,
    AutoBoss = false,
    InstantTP = true, -- True = Instant TP behind target, False = Tween
    HitboxSize = 15,
    HitboxEnabled = false,
    SelectedIsland = "Starter Island",
    SelectedMob = "Bandit",
    SelectedBoss = "Bandit Leader",
    DistanceBehind = 4.5,
    TweenSpeed = 120,
}

-- Island Teleport Coordinates
local Islands = {
    ["Starter Island"]  = CFrame.new(-31, 3, 1745),
    ["Skeleton Island"] = CFrame.new(612, 12, -1420),
    ["Hueco Island"]    = CFrame.new(-1520, 18, 980),
    ["Demon Island"]    = CFrame.new(1840, 22, 1120),
    ["Jujutsu Island"]  = CFrame.new(-940, 15, -2150),
    ["NameK Island"]    = CFrame.new(-2681.62109, 26.9389992, -2006.76294, 0.636975944, 0, 0.770883679, 0, 1, 0, -0.770883679, 0, 0.636975944),
}

local IslandOrder = {
    "Starter Island",
    "Skeleton Island",
    "Hueco Island",
    "Demon Island",
    "Jujutsu Island",
    "NameK Island",
}

-- Mobs & Bosses per Island
local IslandTargets = {
    ["Starter Island"]  = { Mobs = {"Bandit"}, Bosses = {"Bandit Leader"} },
    ["Skeleton Island"] = { Mobs = {"Skeleton"}, Bosses = {"Skeleton King"} },
    ["Hueco Island"]    = { Mobs = {"Hollow"}, Bosses = {"Arrancar Boss"} },
    ["Demon Island"]    = { Mobs = {"Demon"}, Bosses = {"Demon Lord"} },
    ["Jujutsu Island"]  = { Mobs = {"Cursed Spirit"}, Bosses = {"Special Grade"} },
    ["NameK Island"]    = { Mobs = {"Saiyan Warrior"}, Bosses = {"Goku", "Broly"} },
}
-- CERO HUB - COMPLETE SCRIPT (PART 2/4)
local function getRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function moveToCFrame(targetCF)
    local hrp = getRoot()
    if not hrp then return end

    if State.InstantTP then
        hrp.CFrame = targetCF
        hrp.AssemblyLinearVelocity = Vector3.zero
    else
        local dist = (hrp.Position - targetCF.Position).Magnitude
        local duration = math.clamp(dist / State.TweenSpeed, 0.05, 5)
        local tween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = targetCF})
        tween:Play()
    end
end

local function getFolderForIsland(islandName)
    local gameFolder = workspace:FindFirstChild("Game")
    local npcs = gameFolder and gameFolder:FindFirstChild("Npcs")
    local mobs = npcs and npcs:FindFirstChild("Mobs")
    if mobs and mobs:FindFirstChild(islandName) then
        return mobs[islandName]
    end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies and enemies:FindFirstChild(islandName) then
        return enemies[islandName]
    end
    return mobs or enemies or workspace
end

local function findNearestTarget(targetName, islandName)
    local hrp = getRoot()
    if not hrp then return nil end

    local folder = getFolderForIsland(islandName)
    local closest, shortest = nil, math.huge

    for _, obj in ipairs(folder:GetDescendants()) do
        if obj:IsA("Model") and obj.Name == targetName then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local targetHRP = obj:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and targetHRP then
                local dist = (hrp.Position - targetHRP.Position).Magnitude
                if dist < shortest then
                    shortest = dist
                    closest = obj
                end
            end
        end
    end
    return closest
end

local function autoAttack()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        tool:Activate()
    else
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local firstTool = backpack and backpack:FindFirstChildOfClass("Tool")
        if firstTool and char:FindFirstChildOfClass("Humanoid") then
            char:FindFirstChildOfClass("Humanoid"):EquipTool(firstTool)
        end
    end
end
-- CERO HUB - COMPLETE SCRIPT (PART 3/4)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CeroHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = gethui and gethui() or game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 410)
MainFrame.Position = UDim2.new(0.5, -170, 0.5, -205)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 36)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "CERO HUB | 6 ISLANDS + NAMEK"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -34, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 54)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = MainFrame
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 1, -46)
Scroll.Position = UDim2.new(0, 10, 0, 40)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.Parent = MainFrame

local Layout = Instance.new("UIListLayout", Scroll)
Layout.Padding = UDim.new(0, 6)
Layout.SortOrder = Enum.SortOrder.LayoutOrder

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Scroll.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 340, 0, 36) or UDim2.new(0, 340, 0, 410)
    MinBtn.Text = minimized and "+" or "-"
end)

local function makeButton(text, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 32)
    btn.BackgroundColor3 = color or Color3.fromRGB(35, 39, 48)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(240, 240, 240)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    btn.Parent = Scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function() callback(btn) end)
    return btn
end
-- CERO HUB - COMPLETE SCRIPT (PART 4/4)
local islandIdx = 6 -- Defaults directly to NameK Island
State.SelectedIsland = IslandOrder[islandIdx]
State.SelectedMob = IslandTargets[State.SelectedIsland].Mobs[1]
State.SelectedBoss = IslandTargets[State.SelectedIsland].Bosses[1]

local mobBtn, bossBtn, islandBtn

local function refreshLabels()
    if islandBtn then islandBtn.Text = "Island: " .. State.SelectedIsland .. " (Click to Switch)" end
    if mobBtn then mobBtn.Text = "Target Mob: " .. State.SelectedMob .. " (Click to Switch)" end
    if bossBtn then bossBtn.Text = "Target Boss: " .. State.SelectedBoss .. " (Click to Switch)" end
end

islandBtn = makeButton("Island: " .. State.SelectedIsland, Color3.fromRGB(45, 52, 68), function()
    islandIdx = (islandIdx % #IslandOrder) + 1
    State.SelectedIsland = IslandOrder[islandIdx]
    State.SelectedMob = IslandTargets[State.SelectedIsland].Mobs[1]
    State.SelectedBoss = IslandTargets[State.SelectedIsland].Bosses[1]
    refreshLabels()
end)

makeButton("Teleport to Selected Island", Color3.fromRGB(46, 125, 85), function()
    local cf = Islands[State.SelectedIsland]
    if cf then moveToCFrame(cf) end
end)

mobBtn = makeButton("Target Mob: " .. State.SelectedMob, Color3.fromRGB(38, 42, 52), function()
    local list = IslandTargets[State.SelectedIsland].Mobs
    local cur = table.find(list, State.SelectedMob) or 0
    State.SelectedMob = list[(cur % #list) + 1]
    refreshLabels()
end)

makeButton("Auto Farm Mob: OFF", Color3.fromRGB(140, 45, 45), function(btn)
    State.AutoMob = not State.AutoMob
    if State.AutoMob then State.AutoBoss = false end
    btn.Text = "Auto Farm Mob: " .. (State.AutoMob and "ON" or "OFF")
    btn.BackgroundColor3 = State.AutoMob and Color3.fromRGB(46, 145, 85) or Color3.fromRGB(140, 45, 45)
end)

bossBtn = makeButton("Target Boss: " .. State.SelectedBoss, Color3.fromRGB(38, 42, 52), function()
    local list = IslandTargets[State.SelectedIsland].Bosses
    local cur = table.find(list, State.SelectedBoss) or 0
    State.SelectedBoss = list[(cur % #list) + 1]
    refreshLabels()
end)

makeButton("Auto Farm Boss: OFF", Color3.fromRGB(140, 45, 45), function(btn)
    State.AutoBoss = not State.AutoBoss
    if State.AutoBoss then State.AutoMob = false end
    btn.Text = "Auto Farm Boss: " .. (State.AutoBoss and "ON" or "OFF")
    btn.BackgroundColor3 = State.AutoBoss and Color3.fromRGB(46, 145, 85) or Color3.fromRGB(140, 45, 45)
end)

makeButton("Move Mode: Instant TP", Color3.fromRGB(55, 65, 90), function(btn)
    State.InstantTP = not State.InstantTP
    btn.Text = "Move Mode: " .. (State.InstantTP and "Instant TP" or "Tween")
end)

makeButton("Hitbox Expander (15): OFF", Color3.fromRGB(55, 65, 90), function(btn)
    State.HitboxEnabled = not State.HitboxEnabled
    btn.Text = "Hitbox Expander (15): " .. (State.HitboxEnabled and "ON" or "OFF")
end)

refreshLabels()

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- Main Farm & Hitbox Loop
RunService.Heartbeat:Connect(function()
    local targetName = nil
    if State.AutoBoss then
        targetName = State.SelectedBoss
    elseif State.AutoMob then
        targetName = State.SelectedMob
    end

    if targetName then
        local target = findNearestTarget(targetName, State.SelectedIsland)
        if target and target:FindFirstChild("HumanoidRootPart") then
            local tHRP = target.HumanoidRootPart
            if State.HitboxEnabled then
                tHRP.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
                tHRP.Transparency = 0.7
                tHRP.CanCollide = false
            end
            moveToCFrame(tHRP.CFrame * CFrame.new(0, 0, State.DistanceBehind))
            autoAttack()
        else
            -- Stay at island spawn if waiting for Goku/Broly or mobs to respawn
            local islandCF = Islands[State.SelectedIsland]
            local hrp = getRoot()
            if islandCF and hrp and (hrp.Position - islandCF.Position).Magnitude > 250 then
                moveToCFrame(islandCF)
            end
        end
    end
end)
