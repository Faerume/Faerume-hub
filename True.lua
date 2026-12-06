-- language: Luau, file: faerume_hub_instatp.lua, runtime: Arceus X / Mobile & Desktop Executors, target: Adopt Me Christmas Update 2026 (Mistletoe Mimics)
-- *Instant CFrame teleport from any position to gingerbread nodes or Mistletoe Mimics ring/targets; zero tween fly, zero velocity, noclip enabled*

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

getgenv().FaerumeHub = {
    AutofarmGingerbread = false,
    AutoWinMimics = false,
    ScanInterval = 0.75,
    TpDelay = 0.14
}

local function getGuiParent()
    local ok, parent = pcall(function()
        if gethui then return gethui() end
        return CoreGui
    end)
    if ok and parent then return parent end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local parentContainer = getGuiParent()
for _, name in ipairs({"DuskShineWinter2026", "FaerumeHubWinter2026"}) do
    local old = parentContainer:FindFirstChild(name)
    if old then old:Destroy() end
end

-- ==========================================
-- UI CONSTRUCTION (Faerume Hub)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FaerumeHubWinter2026"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentContainer

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 420, 0, 275)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -137)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 27, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(48, 53, 62)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundTransparency = 1
TopBar.Parent = MainFrame

local dotColors = {
    Color3.fromRGB(255, 95, 86),
    Color3.fromRGB(255, 189, 46),
    Color3.fromRGB(39, 201, 63)
}
for i, col in ipairs(dotColors) do
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 10, 0, 10)
    dot.Position = UDim2.new(0, 14 + (i - 1) * 16, 0.5, -5)
    dot.BackgroundColor3 = col
    dot.BorderSizePixel = 0
    dot.Parent = TopBar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = dot
end

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 185, 1, 0)
TitleLabel.Position = UDim2.new(0, 68, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "faerume hub"
TitleLabel.TextColor3 = Color3.fromRGB(235, 238, 245)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local EventBadge = Instance.new("TextLabel")
EventBadge.Size = UDim2.new(0, 120, 0, 22)
EventBadge.Position = UDim2.new(1, -134, 0.5, -11)
EventBadge.BackgroundColor3 = Color3.fromRGB(20, 52, 42)
EventBadge.Text = "winter 2026 event"
EventBadge.TextColor3 = Color3.fromRGB(52, 211, 153)
EventBadge.Font = Enum.Font.GothamBold
EventBadge.TextSize = 11
EventBadge.Parent = TopBar
local BadgeCorner = Instance.new("UICorner")
BadgeCorner.CornerRadius = UDim.new(0, 6)
BadgeCorner.Parent = EventBadge

local StatusBar = Instance.new("Frame")
StatusBar.Size = UDim2.new(1, -28, 0, 32)
StatusBar.Position = UDim2.new(0, 14, 0, 46)
StatusBar.BackgroundColor3 = Color3.fromRGB(30, 34, 41)
StatusBar.BorderSizePixel = 0
StatusBar.Parent = MainFrame
local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 8)
StatusBar.Parent = StatusBar

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(0, 12, 0.5, -4)
StatusDot.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
StatusDot.BorderSizePixel = 0
StatusDot.Parent = StatusBar
local SDotCorner = Instance.new("UICorner")
SDotCorner.CornerRadius = UDim.new(1, 0)
SDotCorner.Parent = StatusDot

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, -32, 1, 0)
StatusText.Position = UDim2.new(0, 28, 0, 0)
StatusText.BackgroundTransparency = 1
StatusText.Text = "scheduler: idle"
StatusText.TextColor3 = Color3.fromRGB(190, 198, 210)
StatusText.Font = Enum.Font.GothamMedium
StatusText.TextSize = 12
StatusText.TextXAlignment = Enum.TextXAlignment.Left
StatusText.Parent = StatusBar

local function createToggleCard(posY, tagText, tagBg, tagFg, titleText, descText, callback)
    local Card = Instance.new("Frame")
    Card.Size = UDim2.new(1, -28, 0, 82)
    Card.Position = UDim2.new(0, 14, 0, posY)
    Card.BackgroundColor3 = Color3.fromRGB(30, 34, 41)
    Card.BorderSizePixel = 0
    Card.Parent = MainFrame

    local CardCorner = Instance.new("UICorner")
    CardCorner.CornerRadius = UDim.new(0, 10)
    CardCorner.Parent = Card

    local CardStroke = Instance.new("UIStroke")
    CardStroke.Color = Color3.fromRGB(45, 50, 58)
    CardStroke.Thickness = 1
    CardStroke.Parent = Card

    local Tag = Instance.new("TextLabel")
    Tag.Size = UDim2.new(0, 96, 0, 18)
    Tag.Position = UDim2.new(0, 12, 0, 10)
    Tag.BackgroundColor3 = tagBg
    Tag.Text = tagText
    Tag.TextColor3 = tagFg
    Tag.Font = Enum.Font.GothamBold
    Tag.TextSize = 10
    Tag.Parent = Card
    local TagCorner = Instance.new("UICorner")
    TagCorner.CornerRadius = UDim.new(0, 5)
    TagCorner.Parent = Tag

    local CardTitle = Instance.new("TextLabel")
    CardTitle.Size = UDim2.new(1, -84, 0, 20)
    CardTitle.Position = UDim2.new(0, 12, 0, 32)
    CardTitle.BackgroundTransparency = 1
    CardTitle.Text = titleText
    CardTitle.TextColor3 = Color3.fromRGB(240, 244, 250)
    CardTitle.Font = Enum.Font.GothamBold
    CardTitle.TextSize = 14
    CardTitle.TextXAlignment = Enum.TextXAlignment.Left
    CardTitle.Parent = Card

    local CardDesc = Instance.new("TextLabel")
    CardDesc.Size = UDim2.new(1, -84, 0, 24)
    CardDesc.Position = UDim2.new(0, 12, 0, 52)
    CardDesc.BackgroundTransparency = 1
    CardDesc.Text = descText
    CardDesc.TextColor3 = Color3.fromRGB(140, 148, 162)
    CardDesc.Font = Enum.Font.Gotham
    CardDesc.TextSize = 11
    CardDesc.TextWrapped = true
    CardDesc.TextXAlignment = Enum.TextXAlignment.Left
    CardDesc.Parent = Card

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 48, 0, 26)
    ToggleBtn.Position = UDim2.new(1, -60, 0, 12)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 68)
    ToggleBtn.Text = ""
    ToggleBtn.AutoButtonColor = false
    ToggleBtn.Parent = Card
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(1, 0)
    BtnCorner.Parent = ToggleBtn

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 20, 0, 20)
    Knob.Position = UDim2.new(0, 3, 0.5, -10)
    Knob.BackgroundColor3 = Color3.fromRGB(235, 240, 245)
    Knob.BorderSizePixel = 0
    Knob.Parent = ToggleBtn
    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local state = false
    ToggleBtn.MouseButton1Click:Connect(function()
        state = not state
        local goalBg = state and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(52, 58, 68)
        local goalPos = state and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
        TweenService:Create(ToggleBtn, TweenInfo.new(0.18), { BackgroundColor3 = goalBg }):Play()
        TweenService:Create(Knob, TweenInfo.new(0.18), { Position = goalPos }):Play()
        callback(state)
    end)
end

createToggleCard(
    88,
    "PRIORITY #1",
    Color3.fromRGB(22, 54, 72),
    Color3.fromRGB(56, 189, 248),
    "auto mistletoe mimics",
    "insta-tp from anywhere to mistletoe mimics ring, seeker hunt & hider evade.",
    function(enabled)
        getgenv().FaerumeHub.AutoWinMimics = enabled
        StatusText.Text = enabled and "scheduler: mistletoe mimics active" or "scheduler: idle"
    end
)

createToggleCard(
    180,
    "AUTOFARM",
    Color3.fromRGB(20, 56, 44),
    Color3.fromRGB(52, 211, 153),
    "autofarm gingerbreads",
    "noclip + insta-tp straight onto lake & dropped gingerbreads.",
    function(enabled)
        getgenv().FaerumeHub.AutofarmGingerbread = enabled
        StatusText.Text = enabled and "scheduler: autofarm gingerbreads active" or "scheduler: idle"
    end
)

-- ==========================================
-- INSTANT TELEPORT & NOCLIP ENGINE
-- ==========================================
local lastHouseAttempt = 0

local function getCharParts()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

-- Snap directly to target position with zero flying or momentum
local function instaTp(targetPos, yOffset)
    local char, root, hum = getCharParts()
    if not char or not root then return end

    local finalPos = Vector3.new(targetPos.X, targetPos.Y + (yOffset or 2.2), targetPos.Z)
    pcall(function()
        if hum and hum.Sit then
            hum.Sit = false
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        char:PivotTo(CFrame.new(finalPos))
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end)
end

-- Non-blocking house check (once every 4s max)
local function tryExitHouseIfInside()
    local interiors = workspace:FindFirstChild("HouseInteriors")
    if not interiors or #interiors:GetChildren() == 0 then return end
    if os.clock() - lastHouseAttempt < 4 then return end
    lastHouseAttempt = os.clock()

    StatusText.Text = "scheduler: exiting house..."
    local _, root = getCharParts()
    pcall(function()
        local pGui = LocalPlayer:FindFirstChild("PlayerGui")
        if pGui then
            for _, v in ipairs(pGui:GetDescendants()) do
                if v:IsA("TextButton") and v.Visible and v.Text and v.Text:lower():find("exit home") then
                    if firesignal then
                        firesignal(v.MouseButton1Click)
                    elseif getconnections then
                        for _, conn in ipairs(getconnections(v.MouseButton1Click)) do
                            if conn.Fire then conn:Fire() end
                        end
                    end
                end
            end
        end
        if root then
            for _, obj in ipairs(interiors:GetDescendants()) do
                if obj:IsA("BasePart") and (obj.Name:lower():find("exit") or obj.Name:lower():find("door")) then
                    instaTp(obj.Position, 2)
                    break
                end
            end
        end
    end)
end

-- Keep character parts non-collidable during active farm/minigame without locking humanoid physics
RunService.Stepped:Connect(function()
    if not (getgenv().FaerumeHub.AutofarmGingerbread or getgenv().FaerumeHub.AutoWinMimics) then
        return
    end
    pcall(function()
        local char, root = getCharParts()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
        if root and root.Position.Y < -35 then
            instaTp(Vector3.new(root.Position.X, 15, root.Position.Z), 0)
        end
    end)
end)

-- ==========================================
-- LOOP 1: INSTA-TP GINGERBREAD AUTOFARM
-- ==========================================
task.spawn(function()
    while true do
        if getgenv().FaerumeHub.AutofarmGingerbread and not getgenv().FaerumeHub.AutoWinMimics then
            tryExitHouseIfInside()
            local _, root = getCharParts()
            local nodes = {}

            pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") or obj:IsA("Model") then
                        local n = obj.Name:lower()
                        if n:find("gingerbread") or n:find("ginger") or n:find("treat") then
                            local p = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or obj
                            if p and p:IsA("BasePart") and p.Parent and p.Transparency < 0.95 then
                                table.insert(nodes, p)
                            end
                        end
                    end
                end
            end)

            if root and #nodes > 0 then
                table.sort(nodes, function(a, b)
                    if not a.Parent then return false end
                    if not b.Parent then return true end
                    return (root.Position - a.Position).Magnitude < (root.Position - b.Position).Magnitude
                end)

                for i, node in ipairs(nodes) do
                    if not getgenv().FaerumeHub.AutofarmGingerbread or getgenv().FaerumeHub.AutoWinMimics then break end
                    if node and node.Parent and node.Transparency < 0.95 then
                        StatusText.Text = string.format("scheduler: insta-tp gingerbread [%d / %d]", i, #nodes)
                        instaTp(node.Position, 2.2)
                        task.wait(getgenv().FaerumeHub.TpDelay)
                    end
                end
            elseif root then
                StatusText.Text = "scheduler: scanning gingerbread spawns..."
            end
        end
        task.wait(getgenv().FaerumeHub.ScanInterval)
    end
end)

-- ==========================================
-- LOOP 2: INSTA-TP MISTLETOE MIMICS
-- ==========================================
task.spawn(function()
    while true do
        if getgenv().FaerumeHub.AutoWinMimics then
            tryExitHouseIfInside()
            pcall(function()
                local char, root = getCharParts()
                if not char or not root then return end

                local candyCane = char:FindFirstChildWhichIsA("Tool")
                if candyCane and candyCane.Name:lower():find("candy") then
                    StatusText.Text = "scheduler: mimics [seeker insta-tp]"
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                            local tRoot = plr.Character.HumanoidRootPart
                            instaTp(tRoot.Position + tRoot.CFrame.LookVector * -2.5, 1.5)
                            candyCane:Activate()
                            task.wait(0.12)
                        end
                    end
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Model") and (obj.Name:lower():find("mimic") or obj.Name:lower():find("decoy")) then
                            local p = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                            if p then
                                instaTp(p.Position, 1.5)
                                candyCane:Activate()
                                task.wait(0.12)
                            end
                        end
                    end
                else
                    local targetRing = nil
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        local n = obj.Name:lower()
                        if n:find("mistletoe") or n:find("mimic") or n:find("toyshop") or n:find("toy_shop") then
                            local p = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or obj
                            if p and p:IsA("BasePart") then
                                if n:find("ring") or n:find("join") or n:find("queue") or n:find("portal") then
                                    targetRing = p
                                    break
                                elseif not targetRing then
                                    targetRing = p
                                end
                            end
                        end
                    end

                    if targetRing then
                        local dist = (root.Position - targetRing.Position).Magnitude
                        if dist > 8 then
                            StatusText.Text = "scheduler: insta-tp to mistletoe mimics..."
                            instaTp(targetRing.Position, 2.8)
                        else
                            StatusText.Text = "scheduler: mimics [ready / in round]"
                        end
                    else
                        StatusText.Text = "scheduler: locating mistletoe mimics..."
                    end
                end
            end)
        end
        task.wait(0.3)
    end
end)
