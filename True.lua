-- language: Luau, file: dusk_shine_winter2026.lua, runtime: Arceus X / Mobile & Desktop Executors, target: Adopt Me Christmas Update 2026 (Mistletoe Mimics)
-- *Matches Dusk & Shine dark card UI with pill toggles; runs guarded mobile-safe loops for ice-rink gingerbread + Mistletoe Mimics Hider/Seeker automation*

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

getgenv().DuskShine = {
    AutofarmGingerbread = false,
    AutoWinMimics = false,
    MoveSpeed = 52,
    ScanInterval = 1.1,
    StepDelay = 0.16
}

-- Safe GUI parent for Arceus X / mobile executors
local function getGuiParent()
    local ok, parent = pcall(function()
        if gethui then return gethui() end
        return CoreGui
    end)
    if ok and parent then return parent end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Remove previous instance if re-executed
local parentContainer = getGuiParent()
local oldGui = parentContainer:FindFirstChild("DuskShineWinter2026")
if oldGui then oldGui:Destroy() end

-- ==========================================
-- UI CONSTRUCTION (Dusk & Shine Style)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DuskShineWinter2026"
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

-- Top Header Bar (macOS dots + Title + Online badge)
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
TitleLabel.Size = UDim2.new(0, 175, 1, 0)
TitleLabel.Position = UDim2.new(0, 68, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "dusk & shine v5.1.0"
TitleLabel.TextColor3 = Color3.fromRGB(235, 238, 245)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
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

-- Status Scheduler Bar
local StatusBar = Instance.new("Frame")
StatusBar.Size = UDim2.new(1, -28, 0, 32)
StatusBar.Position = UDim2.new(0, 14, 0, 46)
StatusBar.BackgroundColor3 = Color3.fromRGB(30, 34, 41)
StatusBar.BorderSizePixel = 0
StatusBar.Parent = MainFrame
local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 8)
StatusCorner.Parent = StatusBar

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
StatusText.Text = "scheduler: idle — toggle a module below"
StatusText.TextColor3 = Color3.fromRGB(190, 198, 210)
StatusText.Font = Enum.Font.GothamMedium
StatusText.TextSize = 12
StatusText.TextXAlignment = Enum.TextXAlignment.Left
StatusText.Parent = StatusBar

-- Helper to create Dusk & Shine toggle cards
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

    -- Pill Toggle Switch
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

-- Card 1: Auto Mistletoe Mimics
createToggleCard(
    88,
    "PRIORITY #1",
    Color3.fromRGB(22, 54, 72),
    Color3.fromRGB(56, 189, 248),
    "auto mistletoe mimics",
    "auto-joins toy store circle, seeker candy-cane aura & hider safe-spot evasion.",
    function(enabled)
        getgenv().DuskShine.AutoWinMimics = enabled
        StatusText.Text = enabled and "scheduler: mistletoe mimics active" or "scheduler: idle"
    end
)

-- Card 2: Gingerbread Autofarm
createToggleCard(
    180,
    "AUTOFARM",
    Color3.fromRGB(20, 56, 44),
    Color3.fromRGB(52, 211, 153),
    "autofarm gingerbreads",
    "collects frozen lake gingerbread nodes & dropped minigame treats.",
    function(enabled)
        getgenv().DuskShine.AutofarmGingerbread = enabled
        StatusText.Text = enabled and "scheduler: farming lake gingerbread..." or "scheduler: idle"
    end
)

-- ==========================================
-- GAMEPLAY AUTOMATION LOOPS
-- ==========================================
local function getRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function tweenTo(targetCFrame)
    local root = getRoot()
    if not root then return end
    local dist = (root.Position - targetCFrame.Position).Magnitude
    if dist < 2.5 then return end
    local dur = math.clamp(dist / getgenv().DuskShine.MoveSpeed, 0.08, 5)
    pcall(function()
        local tw = TweenService:Create(root, TweenInfo.new(dur, Enum.EasingStyle.Linear), { CFrame = targetCFrame })
        tw:Play()
        tw.Completed:Wait()
    end)
end

-- Noclip while either automation toggle is running
task.spawn(function()
    while true do
        if getgenv().DuskShine.AutofarmGingerbread or getgenv().DuskShine.AutoWinMimics then
            pcall(function()
                local char = LocalPlayer.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        end
        RunService.Heartbeat:Wait()
    end
end)

-- Loop 1: Gingerbread Autofarm (Lake & World Drops)
task.spawn(function()
    while true do
        if getgenv().DuskShine.AutofarmGingerbread and not getgenv().DuskShine.AutoWinMimics then
            local root = getRoot()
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
                    if not getgenv().DuskShine.AutofarmGingerbread or getgenv().DuskShine.AutoWinMimics then break end
                    if node and node.Parent then
                        StatusText.Text = string.format("scheduler: gingerbread [%d / %d]...", i, #nodes)
                        tweenTo(node.CFrame + Vector3.new(0, 2.2, 0))
                        task.wait(getgenv().DuskShine.StepDelay)
                    end
                end
            end
        end
        task.wait(getgenv().DuskShine.ScanInterval)
    end
end)

-- Loop 2: Auto-Win Mistletoe Mimics (Queue Join + Seeker Candy-Cane Hunt + Hider Safe Evade)
task.spawn(function()
    while true do
        if getgenv().DuskShine.AutoWinMimics then
            pcall(function()
                local root = getRoot()
                local char = LocalPlayer.Character
                if not root or not char then return end

                -- 1. Check if holding Seeker Candy Cane tool
                local candyCane = char:FindFirstChildWhichIsA("Tool")
                if candyCane and candyCane.Name:lower():find("candy") then
                    StatusText.Text = "scheduler: mimics [seeker hunt active]"
                    -- Target disguised players or NPC mimics in Toy Store
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                            local targetRoot = plr.Character.HumanoidRootPart
                            if (root.Position - targetRoot.Position).Magnitude < 250 then
                                tweenTo(targetRoot.CFrame * CFrame.new(0, 0, 2.5))
                                candyCane:Activate()
                                task.wait(0.2)
                            end
                        end
                    end
                    -- Also scan for NPC mimics/decoys in Toy Store
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Model") and (obj.Name:lower():find("mimic") or obj.Name:lower():find("decoy")) then
                            local p = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                            if p then
                                tweenTo(p.CFrame * CFrame.new(0, 0, 2.5))
                                candyCane:Activate()
                                task.wait(0.2)
                            end
                        end
                    end
                else
                    -- 2. Hider / Lobby Queue Logic
                    -- Look for Toy Store Mistletoe Mimics queue ring when not in round
                    local queueRing = nil
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        local n = obj.Name:lower()
                        if (n:find("mistletoe") or n:find("mimic")) and (n:find("ring") or n:find("join") or n:find("queue")) then
                            queueRing = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or obj
                            if queueRing and queueRing:IsA("BasePart") then break end
                        end
                    end

                    if queueRing and (root.Position - queueRing.Position).Magnitude > 12 then
                        StatusText.Text = "scheduler: joining mistletoe mimics..."
                        tweenTo(queueRing.CFrame + Vector3.new(0, 3, 0))
                    else
                        -- Inside round as Hider: elevate slightly above high Toy Store shelving out of Candy Cane swing arc
                        StatusText.Text = "scheduler: mimics [hider safe-shelf]"
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr ~= LocalPlayer and plr.Character then
                                local tool = plr.Character:FindFirstChildWhichIsA("Tool")
                                local sRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                                if tool and tool.Name:lower():find("candy") and sRoot then
                                    if (root.Position - sRoot.Position).Magnitude < 28 then
                                        -- Seeker closing in: shift position to opposite side of room
                                        local evadeOffset = (root.Position - sRoot.Position).Unit * 45
                                        tweenTo(CFrame.new(root.Position + Vector3.new(evadeOffset.X, 6, evadeOffset.Z)))
                                    end
                                end
                            end
                        end
                    end
                end
            end)
        end
        task.wait(0.35)
    end
end)
