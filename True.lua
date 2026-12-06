-- language: Luau, file: faerume_hub_instatp.lua, runtime: Arceus X / Mobile & Desktop Executors, target: Adopt Me Christmas Update 2026 (Mistletoe Mimics)
-- *Fixes StatusBar.Parent typo so both toggle cards render cleanly; keeps instant CFrame teleport + noclip for Gingerbread Autofarm & Mistletoe Mimics*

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
    Knob.
