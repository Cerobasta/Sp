-- CERO HUB (PART 1/4) - DATA & SETTINGS
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

-- Destroy previous UI if already running
local uiParent = (gethui and gethui()) or game:GetService("CoreGui")
if uiParent:FindFirstChild("CeroHubExact") then
    uiParent.CeroHubExact:Destroy()
end

local Config = {
    FarmBoss = false,
    FarmMobs = false,
    SelectedBoss = "Goku",
    SelectedMob = "Saiyan Warrior",
    InstantTP = true,
    DistanceBehind = 4.5,
    TweenSpeed = 120,
    AutoEquip = true,
    HitboxExpander = false,
    HitboxSize = 15,
}

-- Island Coordinates (used to keep chunks loaded when waiting for respawns or teleporting)
local IslandCFrames = {
    ["Starter Island"]  = CFrame.new(-31, 3, 1745),
    ["Skeleton Island"] = CFrame.new(612, 12, -1420),
    ["Hueco Island"]    = CFrame.new(-1520, 18, 980),
    ["Demon Island"]    = CFrame.new(1840, 22, 1120),
    ["Jujutsu Island"]  = CFrame.new(-940, 15, -2150),
    ["NameK Island"]    = CFrame.new(-2681.62109, 26.9389992, -2006.76294, 0.636975944, 0, 0.770883679, 0, 1, 0, -0.770883679, 0, 0.636975944),
}

-- Boss List (Name = exact workspace model name, Folder = island folder, Label = UI display text)
local BossOptions = {
    { Label = "Saber", Name = "Saber", Folder = nil },
    { Label = "Goku (NameK)", Name = "Goku", Folder = "NameK Island" },
    { Label = "Broly (NameK)", Name = "Broly", Folder = "NameK Island" },
    { Label = "Bandit Leader", Name = "Bandit Leader", Folder = "Starter Island" },
    { Label = "Skeleton King", Name = "Skeleton King", Folder = "Skeleton Island" },
    { Label = "Arrancar Boss", Name = "Arrancar Boss", Folder = "Hueco Island" },
    { Label = "Demon Lord", Name = "Demon Lord", Folder = "Demon Island" },
    { Label = "Special Grade", Name = "Special Grade", Folder = "Jujutsu Island" },
}

-- Mob List
local MobOptions = {
    { Label = "Bandit (Lv1+)", Name = "Bandit", Folder = "Starter Island" },
    { Label = "Saiyan Warrior (Lv435+)", Name = "Saiyan Warrior", Folder = "NameK Island" },
    { Label = "Skeleton", Name = "Skeleton", Folder = "Skeleton Island" },
    { Label = "Hollow", Name = "Hollow", Folder = "Hueco Island" },
    { Label = "Demon", Name = "Demon", Folder = "Demon Island" },
    { Label = "Cursed Spirit", Name = "Cursed Spirit", Folder = "Jujutsu Island" },
}

-- CERO HUB (PART 2/4) - EXACT SCREENSHOT UI SHELL
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CeroHubExact"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = uiParent

-- Circular Green Floating Toggle Button (Matches Left Side of Screenshot)
local ToggleCircle = Instance.new("TextButton")
ToggleCircle.Size = UDim2.new(0, 42, 0, 42)
ToggleCircle.Position = UDim2.new(0.16, 0, 0.31, 0)
ToggleCircle.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
ToggleCircle.Text = "C"
ToggleCircle.TextColor3 = Color3.fromRGB(15, 23, 42)
ToggleCircle.Font = Enum.Font.GothamBlack
ToggleCircle.TextSize = 22
ToggleCircle.Active = true
ToggleCircle.Draggable = true
ToggleCircle.Parent = ScreenGui
Instance.new("UICorner", ToggleCircle).CornerRadius = UDim.new(1, 0)
local CircleStroke = Instance.new("UIStroke", ToggleCircle)
CircleStroke.Color = Color3.fromRGB(18, 20, 26)
CircleStroke.Thickness = 3

-- Main Container Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 520, 0, 315)
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -157)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 23, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(45, 48, 56)
MainStroke.Thickness = 1.5

ToggleCircle.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- Left Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 145, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(18, 19, 24)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(0, 1, 1, 0)
Divider.Position = UDim2.new(0, 145, 0, 0)
Divider.BackgroundColor3 = Color3.fromRGB(42, 45, 52)
Divider.BorderSizePixel = 0
Divider.Parent = MainFrame

local HubTitle = Instance.new("TextLabel")
HubTitle.Size = UDim2.new(1, 0, 0, 46)
HubTitle.BackgroundTransparency = 1
HubTitle.Text = "CERO HUB"
HubTitle.TextColor3 = Color3.fromRGB(34, 197, 94)
HubTitle.Font = Enum.Font.GothamBold
HubTitle.TextSize = 15
HubTitle.Parent = Sidebar

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 0, 38)
StatusLabel.Position = UDim2.new(0, 8, 1, -48)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status:\nIdle"
StatusLabel.TextColor3 = Color3.fromRGB(148, 155, 168)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.Parent = Sidebar

-- Content Pages
local AutoFarmPage = Instance.new("ScrollingFrame")
AutoFarmPage.Size = UDim2.new(1, -165, 1, -24)
AutoFarmPage.Position = UDim2.new(0, 155, 0, 12)
AutoFarmPage.BackgroundTransparency = 1
AutoFarmPage.ScrollBarThickness = 3
AutoFarmPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
AutoFarmPage.CanvasSize = UDim2.new(0, 0, 0, 0)
AutoFarmPage.Parent = MainFrame

local SettingsPage = Instance.new("ScrollingFrame")
SettingsPage.Size = UDim2.new(1, -165, 1, -24)
SettingsPage.Position = UDim2.new(0, 155, 0, 12)
SettingsPage.BackgroundTransparency = 1
SettingsPage.ScrollBarThickness = 3
SettingsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
SettingsPage.CanvasSize = UDim2.new(0, 0, 0, 0)
SettingsPage.Visible = false
SettingsPage.Parent = MainFrame

for _, page in ipairs({AutoFarmPage, SettingsPage}) do
    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 8)
    list.SortOrder = Enum.SortOrder.LayoutOrder
end

-- CERO HUB (PART 3/4) - TABS, TOGGLES & DROPDOWNS
local function makeTabBtn(text, yPos, isDefault)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 32)
    btn.Position = UDim2.new(0, 10, 0, yPos)
    btn.BackgroundColor3 = isDefault and Color3.fromRGB(32, 35, 42) or Color3.fromRGB(18, 19, 24)
    btn.BackgroundTransparency = isDefault and 0 or 1
    btn.Text = text
    btn.TextColor3 = isDefault and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(200, 205, 215)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    btn.Parent = Sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end

local AutoTabBtn = makeTabBtn("AutoFarm", 54, true)
local SettingsTabBtn = makeTabBtn("Settings", 94, false)

AutoTabBtn.MouseButton1Click:Connect(function()
    AutoFarmPage.Visible = true
    SettingsPage.Visible = false
    AutoTabBtn.BackgroundTransparency = 0
    AutoTabBtn.TextColor3 = Color3.fromRGB(34, 197, 94)
    SettingsTabBtn.BackgroundTransparency = 1
    SettingsTabBtn.TextColor3 = Color3.fromRGB(200, 205, 215)
end)

SettingsTabBtn.MouseButton1Click:Connect(function()
    AutoFarmPage.Visible = false
    SettingsPage.Visible = true
    SettingsTabBtn.BackgroundTransparency = 0
    SettingsTabBtn.TextColor3 = Color3.fromRGB(34, 197, 94)
    AutoTabBtn.BackgroundTransparency = 1
    AutoTabBtn.TextColor3 = Color3.fromRGB(200, 205, 215)
end)

-- Card Builder (Matches Screenshot's Rounded Dark Cards + Green/Red Status Dot)
local function createToggleCard(parent, titleText, initialValue, onToggle)
    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, -6, 0, 42)
    card.BackgroundColor3 = Color3.fromRGB(30, 32, 38)
    card.Text = ""
    card.AutoButtonColor = false
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -45, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = titleText
    lbl.TextColor3 = Color3.fromRGB(230, 233, 240)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = UDim2.new(1, -26, 0.5, -7)
    dot.BackgroundColor3 = initialValue and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(239, 68, 68)
    dot.Parent = card
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local state = initialValue
    card.MouseButton1Click:Connect(function()
        state = not state
        dot.BackgroundColor3 = state and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(239, 68, 68)
        onToggle(state)
    end)
    return card
end

-- Dropdown Builder (Matches "Select Boss: ... ▼" and "Select Mob: ... ▼")
local function createDropdown(parent, prefixText, options, defaultIndex, onSelect)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -6, 0, 40)
    holder.BackgroundColor3 = Color3.fromRGB(26, 28, 34)
    holder.ClipsDescendants = true
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 7)

    local header = Instance.new("TextButton")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundTransparency = 1
    header.Text = "   " .. prefixText .. ": " .. options[defaultIndex].Label .. "  ▼"
    header.TextColor3 = Color3.fromRGB(220, 224, 232)
    header.Font = Enum.Font.GothamSemibold
    header.TextSize = 13
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Parent = holder

    local listFrame = Instance.new("Frame")
    listFrame.Size = UDim2.new(1, -12, 0, #options * 28)
    listFrame.Position = UDim2.new(0, 6, 0, 42)
    listFrame.BackgroundTransparency = 1
    listFrame.Parent = holder

    local layout = Instance.new("UIListLayout", listFrame)
    layout.Padding = UDim.new(0, 2)

    local open = false
    header.MouseButton1Click:Connect(function()
        open = not open
        holder.Size = open and UDim2.new(1, -6, 0, 46 + (#options * 28)) or UDim2.new(1, -6, 0, 40)
        header.Text = "   " .. prefixText .. ": " .. Config[prefixText == "Select Boss" and "SelectedBoss" or "SelectedMob"] .. (open and "  ▲" or "  ▼")
    end)

    for _, item in ipairs(options) do
        local optBtn = Instance.new("TextButton")
        optBtn.Size = UDim2.new(1, 0, 0, 26)
        optBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 46)
        optBtn.Text = "  " .. item.Label
        optBtn.TextColor3 = Color3.fromRGB(210, 215, 225)
        optBtn.Font = Enum.Font.Gotham
        optBtn.TextSize = 12
        optBtn.TextXAlignment = Enum.TextXAlignment.Left
        optBtn.Parent = listFrame
        Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 5)

        optBtn.MouseButton1Click:Connect(function()
            open = false
            holder.Size = UDim2.new(1, -6, 0, 40)
            header.Text = "   " .. prefixText .. ": " .. item.Label .. "  ▼"
            onSelect(item)
        end)
    end
end

-- Populate AutoFarm Tab (Matches Screenshot Order & Labels)
createToggleCard(AutoFarmPage, "Farm Boss (Priority 1)", Config.FarmBoss, function(val) Config.FarmBoss = val end)
createDropdown(AutoFarmPage, "Select Boss", BossOptions, 2, function(item) Config.SelectedBoss = item.Name end)
createToggleCard(AutoFarmPage, "Farm Mobs (Priority 2)", Config.FarmMobs, function(val) Config.FarmMobs = val end)
createDropdown(AutoFarmPage, "Select Mob", MobOptions, 2, function(item) Config.SelectedMob = item.Name end)

-- Populate Settings Tab
createToggleCard(SettingsPage, "Instant TP (OFF = Tween)", Config.InstantTP, function(val) Config.InstantTP = val end)
createToggleCard(SettingsPage, "Auto Equip Weapon", Config.AutoEquip, function(val) Config.AutoEquip = val end)
createToggleCard(SettingsPage, "Hitbox Expander (15)", Config.HitboxExpander, function(val) Config.HitboxExpander = val end)

local tpNamekBtn = Instance.new("TextButton")
tpNamekBtn.Size = UDim2.new(1, -6, 0, 38)
tpNamekBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
tpNamekBtn.Text = "Teleport to NameK Island"
tpNamekBtn.TextColor3 = Color3.fromRGB(15, 23, 42)
tpNamekBtn.Font = Enum.Font.GothamBold
tpNamekBtn.TextSize = 13
tpNamekBtn.Parent = SettingsPage
Instance.new("UICorner", tpNamekBtn).CornerRadius = UDim.new(0, 7)
tpNamekBtn.MouseButton1Click:Connect(function()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = IslandCFrames["NameK Island"] end
end)

-- CERO HUB (PART 4/4) - PRIORITY FARMING ENGINE
local function getRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function moveTo(cf)
    local hrp = getRoot()
    if not hrp then return end
    if Config.InstantTP then
        hrp.CFrame = cf
        hrp.AssemblyLinearVelocity = Vector3.zero
    else
        local dist = (hrp.Position - cf.Position).Magnitude
        local dur = math.clamp(dist / Config.TweenSpeed, 0.05, 4)
        TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), {CFrame = cf}):Play()
    end
end

local function findAliveNPC(npcName)
    local hrp = getRoot()
    if not hrp then return nil end

    -- Check exact path: workspace.Game.Npcs.Mobs["NameK Island"] first, then all Mobs folders
    local gameFolder = workspace:FindFirstChild("Game")
    local npcs = gameFolder and gameFolder:FindFirstChild("Npcs")
    local mobsRoot = npcs and npcs:FindFirstChild("Mobs")
    local searchRoot = mobsRoot or workspace

    local closest, shortest = nil, math.huge
    for _, obj in ipairs(searchRoot:GetDescendants()) do
        if obj:IsA("Model") and obj.Name == npcName then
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

local function equipAndAttack()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        tool:Activate()
    elseif Config.AutoEquip then
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local first = bp and bp:FindFirstChildOfClass("Tool")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if first and hum then hum:EquipTool(first) end
    end
end

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- Main Priority Loop (Priority 1: Boss -> Priority 2: Mobs)
RunService.Heartbeat:Connect(function()
    if not Config.FarmBoss and not Config.FarmMobs then
        StatusLabel.Text = "Status:\nIdle"
        StatusLabel.TextColor3 = Color3.fromRGB(148, 155, 168)
        return
    end

    local target = nil
    local activeName = nil

    -- Priority 1: Check Boss first if enabled
    if Config.FarmBoss then
        target = findAliveNPC(Config.SelectedBoss)
        if target then activeName = Config.SelectedBoss end
    end

    -- Priority 2: Fallback to Mob if Boss is dead/not spawned
    if not target and Config.FarmMobs then
        target = findAliveNPC(Config.SelectedMob)
        if target then activeName = Config.SelectedMob end
    end

    if target and target:FindFirstChild("HumanoidRootPart") then
        StatusLabel.Text = "Status:\nFarming " .. activeName
        StatusLabel.TextColor3 = Color3.fromRGB(34, 197, 94)

        local tHRP = target.HumanoidRootPart
        if Config.HitboxExpander then
            tHRP.Size = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
            tHRP.Transparency = 0.7
            tHRP.CanCollide = false
        end

        moveTo(tHRP.CFrame * CFrame.new(0, 0, Config.DistanceBehind))
        equipAndAttack()
    else
        StatusLabel.Text = "Status:\nWaiting Spawn..."
        StatusLabel.TextColor3 = Color3.fromRGB(234, 179, 8)

        -- If farming NameK targets and nothing is spawned yet, stay at NameK Island CFrame
        local isNamekTarget = (Config.FarmBoss and (Config.SelectedBoss == "Goku" or Config.SelectedBoss == "Broly"))
            or (Config.FarmMobs and Config.SelectedMob == "Saiyan Warrior")
        local hrp = getRoot()
        if isNamekTarget and hrp and (hrp.Position - IslandCFrames["NameK Island"].Position).Magnitude > 250 then
            moveTo(IslandCFrames["NameK Island"])
        end
    end
end)

