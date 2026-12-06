
-- language: Luau, file: script.lua, runtime: Roblox Luau (Mobile Executor / NEO / Arceus X), target: Adopt Me Christmas (Existing ScreenGui/Frame)
-- *Mounts toggles into an existing or fallback PlayerGui container and runs separated loops for gingerbreads and mimics*

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local function getEnvTable(): { [string]: any }
	local envFn = (typeof(getgenv) == "function") and getgenv or nil
	local rootEnv = envFn and envFn() or _G
	rootEnv.FaerumeHub = rootEnv.FaerumeHub or {
		AutofarmGingerbread = false,
		AutoWinMimics = false,
		ScanInterval = 1.15,
		TpDelay = 0.18,
		MaxReachDistance = 2600
	}
	return rootEnv.FaerumeHub
end

local HUB = getEnvTable()

local function safeFirePrompt(prompt: ProximityPrompt)
	if not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Enabled then
		return
	end
	if typeof(fireproximityprompt) == "function" then
		pcall(fireproximityprompt, prompt)
		return
	end
	pcall(function()
		prompt:InputHoldBegin()
		task.wait(math.clamp(prompt.HoldDuration, 0.02, 0.25))
		prompt:InputHoldEnd()
	end)
end

local function findExistingContainer(): Frame?
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Name ~= "FaerumeCustomGUI" and gui.Name ~= "FaerumeHubWinter2026" and gui.Name ~= "DebugTestGui" and gui.Name ~= "NeoDirectGui" then
			for _, obj in ipairs(gui:GetDescendants()) do
				if obj:IsA("Frame") and obj.Visible then
					local sz = obj.AbsoluteSize
					if sz.X >= 140 and sz.Y >= 80 then
						return obj
					end
				end
			end
		end
	end
	return nil
end

local function createHostFrame(parentInstance: Instance, name: string, pos: UDim2, draggable: boolean): Frame
	local existing = parentInstance:FindFirstChild(name) :: Frame?
	if existing and existing:IsA("Frame") then
		return existing
	end

	local host = Instance.new("Frame")
	host.Name = name
	host.Size = UDim2.fromOffset(316, 128)
	host.Position = pos
	host.BackgroundColor3 = Color3.fromRGB(24, 27, 32)
	host.BackgroundTransparency = 0.08
	host.BorderSizePixel = 0
	host.Active = true
	host.Draggable = draggable
	host.Parent = parentInstance

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = host

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = host

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = host

	return host
end

local function mountHost(): Frame
	local existing = findExistingContainer()
	if existing then
		return createHostFrame(existing, "FaerumeMountedHost", UDim2.new(0.5, -158, 0.1, 0), false)
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local guiName = "FaerumeCustomGUI"
	local screenGui = playerGui:FindFirstChild(guiName) :: ScreenGui?
	if not screenGui then
		screenGui = Instance.new("ScreenGui")
		screenGui.Name = guiName
		screenGui.ResetOnSpawn = false
		screenGui.IgnoreGuiInset = true
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.DisplayOrder = 100
		screenGui.Parent = playerGui
	end

	return createHostFrame(screenGui, "ButtonsHost", UDim2.new(0.5, -158, 0.45, -64), true)
end

local function makeToggle(parent: GuiObject, order: number, text: string, callback: (boolean) -> ()): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = "Toggle_" .. order
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 50)
	btn.BackgroundColor3 = Color3.fromRGB(52, 58, 68)
	btn.TextColor3 = Color3.fromRGB(240, 244, 250)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.TextWrapped = true
	btn.AutoButtonColor = true
	btn.Text = text .. " [OFF]"
	btn.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = btn

	local state = false
	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = text .. (state and " [ON]" or " [OFF]")
		btn.BackgroundColor3 = state and Color3.fromRGB(39, 174, 96) or Color3.fromRGB(52, 58, 68)
		callback(state)
	end)

	return btn
end

local function getRig(): (Model?, BasePart?, Humanoid?)
	local char = LocalPlayer.Character
	if not char or not char.Parent then
		return nil, nil, nil
	end
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then
		return nil, nil, nil
	end
	return char, root, hum
end

local function getPart(obj: Instance): BasePart?
	if obj:IsA("BasePart") then
		return obj
	end
	if obj:IsA("Model") then
		if obj.PrimaryPart and obj.PrimaryPart:IsA("BasePart") then
			return obj.PrimaryPart
		end
		return obj:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function findPrompt(part: BasePart): ProximityPrompt?
	local p = part:FindFirstChildOfClass("ProximityPrompt")
	if p then
		return p
	end
	if part.Parent then
		return part.Parent:FindFirstChildOfClass("ProximityPrompt")
	end
	return nil
end

local function isActive(part: BasePart): boolean
	if not part.Parent or not part:IsDescendantOf(Workspace) or part.Transparency >= 0.95 then
		return false
	end
	local prompt = findPrompt(part)
	if prompt and not prompt.Enabled then
		return false
	end
	return true
end

local function touchPrompt(part: BasePart)
	local prompt = findPrompt(part)
	if prompt and prompt.Enabled then
		safeFirePrompt(prompt)
	end
end

local function moveTo(pos: Vector3, yOff: number)
	local char, root, hum = getRig()
	if not char or not root or not hum then
		return
	end
	local target = Vector3.new(pos.X, pos.Y + yOff, pos.Z)
	pcall(function()
		if hum.Sit then
			hum.Sit = false
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(CFrame.new(target))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
end

local function scanGingerbreads(origin: Vector3): { BasePart }
	local list: { BasePart } = {}
	local seen: { [BasePart]: boolean } = {}
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") or obj:IsA("Model") then
			local lower = obj.Name:lower()
			if lower:find("gingerbread", 1, true) or lower:find("ginger", 1, true) then
				local part = getPart(obj)
				if part and not seen[part] and isActive(part) and (part.Position - origin).Magnitude <= HUB.MaxReachDistance then
					seen[part] = true
					table.insert(list, part)
				end
			end
		end
	end
	table.sort(list, function(a, b)
		return (a.Position - origin).Magnitude < (b.Position - origin).Magnitude
	end)
	return list
end

local function findMimicTarget(origin: Vector3): BasePart?
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") or obj:IsA("BasePart") then
			local lower = obj.Name:lower()
			if lower:find("mimic", 1, true) or lower:find("mistletoe", 1, true) then
				local part = getPart(obj)
				if part and isActive(part) and (part.Position - origin).Magnitude <= HUB.MaxReachDistance then
					return part
				end
			end
		end
	end
	return nil
end

local host = mountHost()

makeToggle(host, 1, "Autofarm Gingerbreads", function(v)
	HUB.AutofarmGingerbread = v
end)

makeToggle(host, 2, "Auto Win Mistletoe Mimics", function(v)
	HUB.AutoWinMimics = v
end)

RunService.Stepped:Connect(function()
	if not (HUB.AutofarmGingerbread or HUB.AutoWinMimics) then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			part.CanCollide = false
		end
	end
end)

task.spawn(function()
	while true do
		if HUB.AutofarmGingerbread and not HUB.AutoWinMimics then
			local _, root = getRig()
			if root then
				local nodes = scanGingerbreads(root.Position)
				for _, node in ipairs(nodes) do
					if not HUB.AutofarmGingerbread or HUB.AutoWinMimics then
						break
					end
					if isActive(node) then
						moveTo(node.Position, 2.2)
						touchPrompt(node)
						task.wait(HUB.TpDelay)
					end
				end
			end
		end
		task.wait(HUB.ScanInterval)
	end
end)

task.spawn(function()
	while true do
		if HUB.AutoWinMimics then
			local char, root = getRig()
			if char and root then
				local target = findMimicTarget(root.Position)
				if target then
					moveTo(target.Position, 2.0)
					touchPrompt(target)
					local tool = char:FindFirstChildWhichIsA("Tool")
					if tool then
						pcall(function()
							tool:Activate()
						end)
					end
					task.wait(0.18)
				end
			end
		end
		task.wait(0.35)
	end
end)
