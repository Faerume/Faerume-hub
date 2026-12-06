-- language: Luau, file: attach_to_existing_gui.lua, runtime: Roblox Luau (Client / Existing GUI), target: Adopt Me Christmas 2026 (Existing ScreenGui/Frame)
-- *Mounts Auto Win Mistletoe Mimics and Autofarm Gingerbreads buttons inside an existing GUI container instead of executor CoreGui*

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

getgenv().FaerumeHub = getgenv().FaerumeHub or {
	AutofarmGingerbread = false,
	AutoWinMimics = false,
	ScanInterval = 0.75,
	TpDelay = 0.14
}

-- Locate an existing Frame/ScreenGui in PlayerGui (or create a clean container inside PlayerGui if none is named)
local function resolveTargetContainer()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Name ~= "FaerumeHubWinter2026" then
			local main = gui:FindFirstChild("MainFrame") or gui:FindFirstChild("Frame") or gui:FindFirstChildWhichIsA("Frame")
			if main then
				return main
			end
		end
	end

	local fallbackGui = playerGui:FindFirstChild("FaerumeCustomGUI")
	if not fallbackGui then
		fallbackGui = Instance.new("ScreenGui")
		fallbackGui.Name = "FaerumeCustomGUI"
		fallbackGui.ResetOnSpawn = false
		fallbackGui.Parent = playerGui
	end

	local host = fallbackGui:FindFirstChild("ButtonsHost")
	if not host then
		host = Instance.new("Frame")
		host.Name = "ButtonsHost"
		host.Size = UDim2.new(0, 320, 0, 110)
		host.Position = UDim2.new(0.5, -160, 0.5, -55)
		host.BackgroundColor3 = Color3.fromRGB(24, 27, 32)
		host.BorderSizePixel = 0
		host.Parent = fallbackGui
	end
	return host
end

local function createButton(parent, yPos, textOff, textOn, onToggle)
	local button = Instance.new("TextButton")
	button.Name = textOff:gsub("%s+", "_")
	button.Size = UDim2.new(1, -16, 0, 42)
	button.Position = UDim2.new(0, 8, 0, yPos)
	button.BackgroundColor3 = Color3.fromRGB(52, 58, 68)
	button.TextColor3 = Color3.fromRGB(240, 244, 250)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 13
	button.Text = textOff .. " [OFF]"
	button.Parent = parent

	local active = false
	button.MouseButton1Click:Connect(function()
		active = not active
		button.Text = (active and textOn .. " [ON]" or textOff .. " [OFF]")
		button.BackgroundColor3 = active and Color3.fromRGB(39, 174, 96) or Color3.fromRGB(52, 58, 68)
		onToggle(active)
	end)
	return button
end

local function getCharParts()
	local char = LocalPlayer.Character
	if not char then return nil, nil, nil end
	return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

local function instaTp(targetPos, yOffset)
	local char, root, hum = getCharParts()
	if not char or not root then return end
	local finalPos = Vector3.new(targetPos.X, targetPos.Y + (yOffset or 2.2), targetPos.Z)
	pcall(function()
		if hum and hum.Sit then hum.Sit = false end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(CFrame.new(finalPos))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
end

local hostFrame = resolveTargetContainer()

createButton(hostFrame, 8, "Autofarm Gingerbreads", "Autofarm Gingerbreads", function(state)
	getgenv().FaerumeHub.AutofarmGingerbread = state
end)

createButton(hostFrame, 58, "Auto Win Mistletoe Mimics", "Auto Win Mistletoe Mimics", function(state)
	getgenv().FaerumeHub.AutoWinMimics = state
end)

RunService.Stepped:Connect(function()
	if not (getgenv().FaerumeHub.AutofarmGingerbread or getgenv().FaerumeHub.AutoWinMimics) then return end
	pcall(function()
		local char = LocalPlayer.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end
	end)
end)

task.spawn(function()
	while true do
		if getgenv().FaerumeHub.AutofarmGingerbread and not getgenv().FaerumeHub.AutoWinMimics then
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
					return (root.Position - a.Position).Magnitude < (root.Position - b.Position).Magnitude
				end)
				for _, node in ipairs(nodes) do
					if not getgenv().FaerumeHub.AutofarmGingerbread or getgenv().FaerumeHub.AutoWinMimics then break end
					if node and node.Parent and node.Transparency < 0.95 then
						instaTp(node.Position, 2.2)
						task.wait(getgenv().FaerumeHub.TpDelay)
					end
				end
			end
		end
		task.wait(getgenv().FaerumeHub.ScanInterval)
	end
end)

task.spawn(function()
	while true do
		if getgenv().FaerumeHub.AutoWinMimics then
			pcall(function()
				local char, root = getCharParts()
				if not char or not root then return end
				local candyCane = char:FindFirstChildWhichIsA("Tool")
				if candyCane and candyCane.Name:lower():find("candy") then
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
							local tRoot = plr.Character.HumanoidRootPart
							instaTp(tRoot.Position + tRoot.CFrame.LookVector * -2.5, 1.5)
							candyCane:Activate()
							task.wait(0.12)
						end
					end
				else
					for _, obj in ipairs(workspace:GetDescendants()) do
						local n = obj.Name:lower()
						if (n:find("mistletoe") or n:find("mimic") or n:find("toyshop")) and (n:find("ring") or n:find("join") or n:find("queue") or n:find("portal")) then
							local p = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or obj
							if p and p:IsA("BasePart") and (root.Position - p.Position).Magnitude > 8 then
								instaTp(p.Position, 2.8)
								break
							end
						end
					end
				end
			end)
		end
		task.wait(0.3)
	end
end)
