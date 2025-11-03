--// AUTO HIT + FIXED WEAPON SELECT (ALL VARIANTS) + FIX REFRESH by Keanu
--// STEAL A BRAINROT
--// NAMA STEAL-A-BRAINTOT

local h = Instance.new("Hint", workspace)
h.Text = "Keanu Pro"
task.wait(3)
h:Destroy()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- CONFIG
local enabled = true
local selectedTarget = nil
local selectedWeapon = nil
local followSpeed = 0.35
local weaponKeywords = {"Bat","SLAP","Sword"} -- keyword semua variant

-- UTILITY
local function lerp(a,b,t)
	return a + (b - a) * t
end

local function equipTool(keyword)
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
	if not humanoid then return end
	local currentTool = LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
	if currentTool and currentTool.Name:lower():find(keyword:lower()) then return end
	for _, t in pairs(LocalPlayer.Backpack:GetChildren()) do
		if t:IsA("Tool") and t.Name:lower():find(keyword:lower()) then
			humanoid:EquipTool(t)
			return
		end
	end
end

-- ===== GUI AUTO HIT MENU =====
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "AutoHitMenuUI"

local OpenButton = Instance.new("TextButton", ScreenGui)
OpenButton.Size = UDim2.new(0,120,0,30)
OpenButton.Position = UDim2.new(1,-130,0,10)
OpenButton.Text = "AutoHit Menu"
OpenButton.BackgroundColor3 = Color3.fromRGB(50,50,50)
OpenButton.TextColor3 = Color3.fromRGB(255,255,255)
OpenButton.Font = Enum.Font.SourceSansBold
OpenButton.TextSize = 14

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0,220,0,0)
MainFrame.Position = UDim2.new(1,-230,0,45)
MainFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
MainFrame.Visible = false
MainFrame.BorderSizePixel = 0

local UIListLayout = Instance.new("UIListLayout", MainFrame)
UIListLayout.Padding = UDim.new(0,3)

local playerButtons = {}
local playerStates = {} -- simpan status ON/OFF

local function refreshPlayerList()
	-- simpan status lama
	for player, btn in pairs(playerButtons) do
		playerStates[player] = (selectedTarget == player)
	end

	-- hapus tombol lama
	for _, btn in pairs(playerButtons) do btn:Destroy() end
	playerButtons = {}

	-- buat ulang tombol
	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local btn = Instance.new("TextButton", MainFrame)
			btn.Size = UDim2.new(1,0,0,25)
			btn.Text = player.Name.." : OFF"
			btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
			btn.TextColor3 = Color3.fromRGB(255,255,255)
			btn.Font = Enum.Font.SourceSans
			btn.TextSize = 14

			local toggled = playerStates[player] or false
			if toggled then
				selectedTarget = player
				btn.Text = player.Name.." : ON"
				btn.BackgroundColor3 = Color3.fromRGB(60,120,60)
			end

			btn.MouseButton1Click:Connect(function()
				if selectedTarget == player then
					selectedTarget = nil
					btn.Text = player.Name.." : OFF"
					btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
				else
					selectedTarget = player
					for _, other in pairs(MainFrame:GetChildren()) do
						if other:IsA("TextButton") and other ~= btn then
							other.Text = other.Text:gsub(" : ON"," : OFF")
							other.BackgroundColor3 = Color3.fromRGB(50,50,50)
						end
					end
					btn.Text = player.Name.." : ON"
					btn.BackgroundColor3 = Color3.fromRGB(60,120,60)
				end
			end)

			playerButtons[player] = btn
		end
	end
	MainFrame.Size = UDim2.new(0,220,0,(#playerButtons*28)+5)
end

refreshPlayerList()
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(refreshPlayerList)
OpenButton.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

-- ===== GUI FIXED WEAPON MENU =====
local WeaponGui = Instance.new("ScreenGui", game.CoreGui)
WeaponGui.Name = "WeaponSelectUI"

local WeaponButton = Instance.new("TextButton", WeaponGui)
WeaponButton.Size = UDim2.new(0,120,0,30)
WeaponButton.Position = UDim2.new(0,10,0,10)
WeaponButton.Text = "Weapon Menu"
WeaponButton.BackgroundColor3 = Color3.fromRGB(50,50,50)
WeaponButton.TextColor3 = Color3.fromRGB(255,255,255)
WeaponButton.Font = Enum.Font.SourceSansBold
WeaponButton.TextSize = 14

local WeaponFrame = Instance.new("Frame", WeaponGui)
WeaponFrame.Size = UDim2.new(0,150,0,0)
WeaponFrame.Position = UDim2.new(0,10,0,45)
WeaponFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
WeaponFrame.Visible = false
WeaponFrame.BorderSizePixel = 0

local WeaponLayout = Instance.new("UIListLayout", WeaponFrame)
WeaponLayout.Padding = UDim.new(0,3)

local weaponButtons = {}

for _, w in ipairs(weaponKeywords) do
	local btn = Instance.new("TextButton", WeaponFrame)
	btn.Size = UDim2.new(1,0,0,30)
	btn.Text = w
	btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	btn.Font = Enum.Font.SourceSans
	btn.TextSize = 14
	btn.MouseButton1Click:Connect(function()
		selectedWeapon = w
		for _, b in pairs(WeaponFrame:GetChildren()) do
			if b:IsA("TextButton") then
				b.BackgroundColor3 = Color3.fromRGB(50,50,50)
			end
		end
		btn.BackgroundColor3 = Color3.fromRGB(60,120,60)
	end)
	table.insert(weaponButtons, btn)
end

WeaponButton.MouseButton1Click:Connect(function()
	WeaponFrame.Visible = not WeaponFrame.Visible
end)

-- ===== AUTO HIT LOOP =====
RunService.RenderStepped:Connect(function(delta)
	if not enabled or not selectedTarget then return end
	local char = LocalPlayer.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then return end
	local HRP = char.HumanoidRootPart
	local humanoid = char:FindFirstChild("Humanoid")
	if not humanoid then return end

	local targetChar = selectedTarget.Character
	if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
		local targetHRP = targetChar.HumanoidRootPart

		-- equip selected weapon (all variants)
		if selectedWeapon then
			equipTool(selectedWeapon)
		end

		local newPos = Vector3.new(
			lerp(HRP.Position.X, targetHRP.Position.X, followSpeed),
			lerp(HRP.Position.Y, targetHRP.Position.Y, followSpeed),
			lerp(HRP.Position.Z, targetHRP.Position.Z, followSpeed)
		)
		humanoid:MoveTo(newPos)
		if targetHRP.Position.Y - HRP.Position.Y > 2 then
			humanoid.Jump = true
		end

		local tool = char:FindFirstChildWhichIsA("Tool")
		if tool then
			pcall(function() tool:Activate() end)
		end
	end
end)
