```
-- Lunyx Universal Loop-Fling (R6 / R15 / MM2 uyumlu)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local function getGuiParent()
	if gethui then
		local ok, res = pcall(gethui)
		if ok and res then return res end
	end
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and core then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
if guiParent:FindFirstChild("LunyxFlingUI") then
	guiParent.LunyxFlingUI:Destroy()
end

-- Durum değişkenleri
local selectedPlayer = nil
local flingEnabled = false
local activeFlinging = false
local savedCFrame = nil
local savedDestroyHeight = Workspace.FallenPartsDestroyHeight
local bavInstance = nil
local spinAngle = 0
local playerButtons = {}

-- UI Oluşturma
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LunyxFlingUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 280, 0, 380)
MainFrame.Position = UDim2.new(0.5, -140, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(55, 55, 70)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Üst Bar (Sürüklenebilir)
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 34)
TopBar.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "LUNYX FLING"
Title.TextColor3 = Color3.fromRGB(235, 235, 245)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -58, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 5)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -30, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(160, 45, 55)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)

-- İçerik Alanı
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -16, 1, -42)
Content.Position = UDim2.new(0, 8, 0, 38)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- Arama Kutusu
local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, 0, 0, 30)
SearchBox.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
SearchBox.PlaceholderText = "Oyuncu ara..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 145)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(235, 235, 245)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 12
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = Content
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 6)

-- Oyuncu Listesi
local PlayerList = Instance.new("ScrollingFrame")
PlayerList.Size = UDim2.new(1, 0, 1, -112)
PlayerList.Position = UDim2.new(0, 0, 0, 36)
PlayerList.BackgroundColor3 = Color3.fromRGB(25, 25, 31)
PlayerList.BorderSizePixel = 0
PlayerList.ScrollBarThickness = 4
PlayerList.ScrollBarImageColor3 = Color3.fromRGB(90, 90, 115)
PlayerList.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerList.Parent = Content
Instance.new("UICorner", PlayerList).CornerRadius = UDim.new(0, 6)

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 4)
ListLayout.SortOrder = Enum.SortOrder.Name
ListLayout.Parent = PlayerList

local ListPadding = Instance.new("UIPadding")
ListPadding.PaddingTop = UDim.new(0, 4)
ListPadding.PaddingBottom = UDim.new(0, 4)
ListPadding.PaddingLeft = UDim.new(0, 4)
ListPadding.PaddingRight = UDim.new(0, 4)
ListPadding.Parent = PlayerList

-- Durum Etiketi
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 22)
StatusLabel.Position = UDim2.new(0, 0, 1, -70)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Durum: Hedef seçilmedi"
StatusLabel.TextColor3 = Color3.fromRGB(165, 165, 180)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
StatusLabel.Parent = Content

-- Fling Başlat / Durdur Butonu
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(1, 0, 0, 38)
ToggleBtn.Position = UDim2.new(0, 0, 1, -42)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 130, 220)
ToggleBtn.Text = "FLING BAŞLAT"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 13
ToggleBtn.Parent = Content
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

-- Sürükleme Mantığı
do
	local dragging, dragInput, dragStart, startPos
	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Küçültme
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	Content.Visible = not minimized
	MainFrame.Size = minimized and UDim2.new(0, 280, 0, 34) or UDim2.new(0, 280, 0, 380)
	MinBtn.Text = minimized and "+" or "-"
end)

-- Yardımcı Fonksiyonlar
local function getCharacterParts(player)
	if not player then return nil end
	local char = player.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart") or (hum and hum.RootPart)
	return char, hum, root
end

local function cleanupFlingPhysics(restorePos)
	if bavInstance then
		bavInstance:Destroy()
		bavInstance = nil
	end

	local _, localHum, localRoot = getCharacterParts(LocalPlayer)
	if localRoot then
		localRoot.Velocity = Vector3.zero
		localRoot.RotVelocity = Vector3.zero
		pcall(function()
			localRoot.AssemblyLinearVelocity = Vector3.zero
			localRoot.AssemblyAngularVelocity = Vector3.zero
		end)
		if restorePos and savedCFrame then
			localRoot.CFrame = savedCFrame
		end
	end

	if localHum then
		localHum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
		Workspace.CurrentCamera.CameraSubject = localHum
	end

	pcall(function()
		Workspace.FallenPartsDestroyHeight = savedDestroyHeight
	end)

	activeFlinging = false
end

local function updateButtonVisuals()
	for plr, btn in pairs(playerButtons) do
		if plr == selectedPlayer then
			btn.BackgroundColor3 = Color3.fromRGB(50, 110, 190)
		else
			btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
		end
	end

	if flingEnabled then
		ToggleBtn.BackgroundColor3 = Color3.fromRGB(200, 55, 65)
		ToggleBtn.Text = "FLING DURDUR"
	else
		ToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 130, 220)
		ToggleBtn.Text = "FLING BAŞLAT"
	end
end

local function refreshPlayerList()
	local query = string.lower(SearchBox.Text or "")
	for plr, btn in pairs(playerButtons) do
		if not plr.Parent then
			btn:Destroy()
			playerButtons[plr] = nil
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local btn = playerButtons[plr]
			if not btn then
				btn = Instance.new("TextButton")
				btn.Name = plr.Name
				btn.Size = UDim2.new(1, 0, 0, 28)
				btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
				btn.TextColor3 = Color3.fromRGB(230, 230, 240)
				btn.Font = Enum.Font.Gotham
				btn.TextSize = 12
				btn.TextXAlignment = Enum.TextXAlignment.Left
				btn.TextTruncate = Enum.TextTruncate.AtEnd
				btn.Parent = PlayerList

				Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
				local pad = Instance.new("UIPadding", btn)
				pad.PaddingLeft = UDim.new(0, 8)

				local label = (plr.DisplayName ~= plr.Name)
					and (plr.DisplayName .. " (@" .. plr.Name .. ")")
					or plr.Name
				btn.Text = label

				btn.MouseButton1Click:Connect(function()
					selectedPlayer = plr
					if not flingEnabled then
						StatusLabel.Text = "Seçili: " .. plr.Name
					end
					updateButtonVisuals()
				end)

				playerButtons[plr] = btn
			end

			local matchName = string.find(string.lower(plr.Name), query, 1, true)
			local matchDisplay = string.find(string.lower(plr.DisplayName), query, 1, true)
			btn.Visible = (query == "" or matchName ~= nil or matchDisplay ~= nil)
		end
	end

	updateButtonVisuals()
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(refreshPlayerList)
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(function(plr)
	if plr == selectedPlayer then
		flingEnabled = false
		cleanupFlingPhysics(true)
		savedCFrame = nil
		selectedPlayer = nil
		StatusLabel.Text = "Durum: Hedef sunucudan çıktı"
	end
	refreshPlayerList()
end)

ToggleBtn.MouseButton1Click:Connect(function()
	if not selectedPlayer or not selectedPlayer.Parent then
		StatusLabel.Text = "Durum: Önce listeden hedef seç"
		return
	end

	flingEnabled = not flingEnabled
	if not flingEnabled then
		cleanupFlingPhysics(true)
		savedCFrame = nil
		StatusLabel.Text = "Durum: Durduruldu (" .. selectedPlayer.Name .. ")"
	else
		local _, _, localRoot = getCharacterParts(LocalPlayer)
		if localRoot then
			savedCFrame = localRoot.CFrame
		end
		StatusLabel.Text = "Başlatılıyor: " .. selectedPlayer.Name
	end
	updateButtonVisuals()
end)

-- Ana Fling & Respawn Takip Döngüsü
local heartbeatConn
heartbeatConn = RunService.Heartbeat:Connect(function()
	if not flingEnabled or not selectedPlayer then return end

	if not selectedPlayer.Parent then
		flingEnabled = false
		cleanupFlingPhysics(true)
		savedCFrame = nil
		selectedPlayer = nil
		StatusLabel.Text = "Durum: Hedef sunucudan çıktı"
		updateButtonVisuals()
		return
	end

	local _, localHum, localRoot = getCharacterParts(LocalPlayer)
	if not localHum or not localRoot or localHum.Health <= 0 then
		if activeFlinging then
			cleanupFlingPhysics(false)
		end
		StatusLabel.Text = "Senin respawn olman bekleniyor..."
		return
	end

	local targetChar, targetHum, targetRoot = getCharacterParts(selectedPlayer)
	local targetAlive = targetChar and targetHum and targetRoot
		and targetHum.Health > 0
		and targetRoot.Position.Y > -450

	if not targetAlive then
		if activeFlinging then
			cleanupFlingPhysics(true)
		end
		StatusLabel.Text = "Respawn bekleniyor: " .. selectedPlayer.Name
		return
	end

	-- Hedef canlı: Fling başlat veya devam ettir
	if not activeFlinging then
		if not savedCFrame then
			savedCFrame = localRoot.CFrame
		end
		pcall(function()
			savedDestroyHeight = Workspace.FallenPartsDestroyHeight
			Workspace.FallenPartsDestroyHeight = 0 / 0
		end)

		localHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
		localHum.Sit = false

		bavInstance = Instance.new("BodyAngularVelocity")
		bavInstance.Name = "LunyxSpin"
		bavInstance.MaxTorque = Vector3.new(0, math.huge, 0)
		bavInstance.P = math.huge
		bavInstance.AngularVelocity = Vector3.new(0, 99999, 0)
		bavInstance.Parent = localRoot

		activeFlinging = true
	end

	StatusLabel.Text = "Flingleniyor: " .. selectedPlayer.Name
	Workspace.CurrentCamera.CameraSubject = targetHum
	localHum.Sit = false

	spinAngle = (spinAngle + 60) % 360
	local predictedCFrame = targetRoot.CFrame + (targetRoot.Velocity * 0.12)
	localRoot.CFrame = predictedCFrame * CFrame.Angles(math.rad(spinAngle), math.rad(spinAngle * 0.5), 0)
	localRoot.Velocity = Vector3.new(9e7, 9e7 * 10, 9e7)
	localRoot.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
end)

CloseBtn.MouseButton1Click:Connect(function()
	flingEnabled = false
	if heartbeatConn then
		heartbeatConn:Disconnect()
	end
	cleanupFlingPhysics(true)
	ScreenGui:Destroy()
end)

refreshPlayerList()
```