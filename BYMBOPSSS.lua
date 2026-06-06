-- ================= SERVICES =================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

-- ================= REFS =================
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ================= CONFIG =================
local AIM_RADIUS = 400
local AIM_SPEED  = 1.25
local LOCK_PART  = "Head"

local AIM_MODE = 1
-- 1 = LOCK TETAP
-- 2 = AUTO SWITCH

local USE_CAM_HEIGHT = true
local CAM_HEIGHT = 2
local SCREEN_TILT = -12

local USE_FRIEND_FILTER = true
local USE_FACE_TARGET = false
local USE_STEALTH_MODE = false

local TOGGLE_KEY = Enum.KeyCode.V

-- ================= ESP CONFIG =================
local ESP_ENABLED = false
local ESP = {}

-- ================= STATE =================
local aiming = false
local targetPart = nil
local lastTarget = nil
local holdTime = 0
local LOCK_DELAY = 0.05

local function clearTarget()
	targetPart = nil
	lastTarget = nil
	holdTime = 0
end

-- ================= ESP =================
local function createESPForPlayer(player)
	if player and player ~= LocalPlayer then
		if not ESP[player] then
			local data = {}
			ESP[player] = data

			local function applyESP(character)
				if not character then return end

				if data.highlight then data.highlight:Destroy() end
				if data.billboard then data.billboard:Destroy() end

				-- HIGHLIGHT
				local highlight = Instance.new("Highlight")
				highlight.FillColor = Color3.fromRGB(255,0,0)
				highlight.OutlineColor = Color3.fromRGB(0,0,0)
				highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				highlight.Adornee = character
				highlight.Parent = workspace

				data.highlight = highlight

				-- NAME
				local head = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")

				if head then
					local billboard = Instance.new("BillboardGui")
					billboard.Name = "ESPName"
					billboard.Adornee = head
					billboard.Size = UDim2.new(0,80,0,18)
					billboard.StudsOffset = Vector3.new(0,2,0)
					billboard.AlwaysOnTop = true
					billboard.Parent = character

					local label = Instance.new("TextLabel")
					label.Size = UDim2.new(1,0,1,0)
					label.BackgroundTransparency = 1
					label.Text = player.Name
					label.TextColor3 = Color3.new(1,1,1)
					label.Font = Enum.Font.GothamBold
					label.TextSize = 12
					label.TextScaled = false
					label.TextStrokeTransparency = 0.2
					label.Parent = billboard

					data.billboard = billboard
				end
			end

			data.charConn = player.CharacterAdded:Connect(function(char)
				task.wait(0.1)
				if ESP_ENABLED then
					applyESP(char)
				end
			end)

			if player.Character and ESP_ENABLED then
				applyESP(player.Character)
			end

			function data.remove()
				if data.highlight then data.highlight:Destroy() end
				if data.billboard then data.billboard:Destroy() end
				if data.charConn then data.charConn:Disconnect() end
				ESP[player] = nil
			end
		end
	end
end

local function removeESPForPlayer(player)
	local data = ESP[player]
	if data then
		data.remove()
	end
end

local function toggleESP(state)
	ESP_ENABLED = state

	for _,plr in ipairs(Players:GetPlayers()) do
		if state then
			createESPForPlayer(plr)
		else
			removeESPForPlayer(plr)
		end
	end
end

Players.PlayerAdded:Connect(function(plr)
	if ESP_ENABLED and plr ~= LocalPlayer then
		task.wait(0.1)
		createESPForPlayer(plr)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	removeESPForPlayer(plr)
end)

-- ================= GUI PROTECTION =================
local ProtectedFolder = Instance.new("Folder")
ProtectedFolder.Parent = CoreGui
ProtectedFolder.Name = "RobloxGui"

local function Protect(inst)
	if not inst then return end
	local HiddenUI = gethui or gethiddenui or get_hidden_ui or get_hui or get_h_ui
	inst.Parent = (HiddenUI and HiddenUI()) or cloneref(ProtectedFolder)
	inst.Name = HttpService:GenerateGUID(false)
end

-- ================= GUI ROOT =================
local gui = Instance.new("ScreenGui")
gui.Name = "AimlockUI"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
pcall(function()
	gui.Parent = gethui and gethui() or game.CoreGui
end)
if not gui.Parent then
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
Protect(gui)

-- ================= SAFE FRAME =================
local SafeFrame = Instance.new("Frame", gui)
SafeFrame.Size = UDim2.fromScale(1,1)
SafeFrame.BackgroundTransparency = 1
Instance.new("UIPadding",SafeFrame).PaddingTop = UDim.new(0,90)

-- ================= MAIN PANEL =================
local main = Instance.new("Frame", SafeFrame)
main.Size = UDim2.new(0,300,0,95)
main.Position = UDim2.new(0.5,0,0,20)
main.AnchorPoint = Vector2.new(0.5,0)
main.BackgroundColor3 = Color3.fromRGB(20,20,20)
main.Active = true
main.Draggable = true
Instance.new("UICorner",main).CornerRadius = UDim.new(0,14)

local title = Instance.new("TextLabel", main)
title.Text = "Pengontrol Aimlock"
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.Position = UDim2.new(0,12,0,6)
title.Size = UDim2.new(1,-50,0,26)
title.TextXAlignment = Enum.TextXAlignment.Left

local setBtn = Instance.new("TextButton", main)
setBtn.Text = "-"
setBtn.Font = Enum.Font.GothamBold
setBtn.TextSize = 18
setBtn.Size = UDim2.new(0,24,0,24)
setBtn.Position = UDim2.new(1,-30,0,8)
setBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
Instance.new("UICorner",setBtn).CornerRadius = UDim.new(1,0)

local aimBtn = Instance.new("TextButton", main)
aimBtn.Size = UDim2.new(0.7,0,0,36)
aimBtn.Position = UDim2.new(0,12,0,46)
aimBtn.Text = "AIMBOT: NONAKTIF"
aimBtn.Font = Enum.Font.GothamBold
aimBtn.TextSize = 16
aimBtn.BackgroundColor3 = Color3.fromRGB(45,45,45)
aimBtn.TextColor3 = Color3.fromRGB(180,180,180)
Instance.new("UICorner",aimBtn).CornerRadius = UDim.new(0,10)

local dot = Instance.new("Frame", main)
dot.Size = UDim2.new(0,16,0,16)
dot.Position = UDim2.new(1,-38,0,52)
dot.BackgroundColor3 = Color3.fromRGB(150,0,0)
Instance.new("UICorner",dot).CornerRadius = UDim.new(1,0)

-- ================= MINI AIM BUTTONS =================

-- LOCK MODE
local miniLock = Instance.new("TextButton", SafeFrame)
miniLock.Size = UDim2.new(0,62,0,62)
miniLock.Position = UDim2.new(0.88,0,0.50,0)
miniLock.Text = "LOCK"
miniLock.Font = Enum.Font.GothamBold
miniLock.TextSize = 14
miniLock.TextColor3 = Color3.new(1,1,1)
miniLock.BackgroundColor3 = Color3.fromRGB(150,0,0)
miniLock.Active = true
miniLock.Draggable = true
miniLock.ZIndex = 999
Instance.new("UICorner",miniLock).CornerRadius = UDim.new(1,0)

-- SWITCH MODE
local miniSwitch = Instance.new("TextButton", SafeFrame)
miniSwitch.Size = UDim2.new(0,62,0,62)
miniSwitch.Position = UDim2.new(0.88,0,0.62,0)
miniSwitch.Text = "GESER"
miniSwitch.Font = Enum.Font.GothamBold
miniSwitch.TextSize = 12
miniSwitch.TextColor3 = Color3.new(1,1,1)
miniSwitch.BackgroundColor3 = Color3.fromRGB(150,0,0)
miniSwitch.Active = true
miniSwitch.Draggable = true
miniSwitch.ZIndex = 999
Instance.new("UICorner",miniSwitch).CornerRadius = UDim.new(1,0)

-- ================= SETTINGS PANEL =================
local settings = Instance.new("Frame", SafeFrame)
settings.Size = UDim2.new(0,300,0,0)
settings.Position = UDim2.new(0.5,0,0,125)
settings.AnchorPoint = Vector2.new(0.5,0)
settings.BackgroundColor3 = Color3.fromRGB(25,25,25)
settings.Visible = false
settings.ClipsDescendants = true
settings.Active = true
settings.Draggable = true
Instance.new("UICorner",settings).CornerRadius = UDim.new(0,14)

local pad = Instance.new("UIPadding",settings)
pad.PaddingTop = UDim.new(0,10)
pad.PaddingLeft = UDim.new(0,10)
pad.PaddingRight = UDim.new(0,10)

local list = Instance.new("UIListLayout",settings)
list.Padding = UDim.new(0,8)

-- ================= UI BUILDERS =================
local function makeToggle(text, state, callback)
	local btn = Instance.new("TextButton",settings)
	btn.Size = UDim2.new(1,0,0,32)
	btn.BackgroundColor3 = Color3.fromRGB(40,40,40)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 14
	btn.TextColor3 = Color3.new(1,1,1)
	Instance.new("UICorner",btn).CornerRadius = UDim.new(0,8)

	local value = state
	btn.Text = text..": "..(value and "AKTIF" or "NONAKTIF")

	btn.MouseButton1Click:Connect(function()
		value = not value
		btn.Text = text..": "..(value and "AKTIF" or "NONAKTIF")
		callback(value)
	end)
end

local function makeStepper(text, min, max, step, value, callback)
	local f = Instance.new("Frame",settings)
	f.Size = UDim2.new(1,0,0,34)
	f.BackgroundTransparency = 1

	local lbl = Instance.new("TextLabel",f)
	lbl.Size = UDim2.new(0.55,0,1,0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextColor3 = Color3.new(1,1,1)
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local minus = Instance.new("TextButton",f)
	minus.Size = UDim2.new(0,30,0,30)
	minus.Position = UDim2.new(0.6,0,0,2)
	minus.Text = "-"
	minus.TextSize = 18
	minus.BackgroundColor3 = Color3.fromRGB(50,50,50)
	Instance.new("UICorner",minus)

	local plus = Instance.new("TextButton",f)
	plus.Size = UDim2.new(0,30,0,30)
	plus.Position = UDim2.new(0.75,0,0,2)
	plus.Text = "+"
	plus.TextSize = 18
	plus.BackgroundColor3 = Color3.fromRGB(50,50,50)
	Instance.new("UICorner",plus)

	local v = value
	local function update()
		v = math.clamp(v, min, max)
		lbl.Text = text..": "..string.format("%.2f",v)
		callback(v)
	end
	update()

	minus.MouseButton1Click:Connect(function() v -= step; update() end)
	plus.MouseButton1Click:Connect(function() v += step; update() end)
end

-- ================= SETTINGS ITEMS =================
makeStepper("Aim Speed",0.02,1.5,0.05,AIM_SPEED,function(v) AIM_SPEED=v end)
makeStepper("Camera Height",0,5,0.5,CAM_HEIGHT,function(v) CAM_HEIGHT=v end)
makeStepper("Screen Tilt",-15,15,1,SCREEN_TILT,function(v) SCREEN_TILT=v end)

makeToggle("Offset Height",USE_CAM_HEIGHT,function(v) USE_CAM_HEIGHT=v end)
makeToggle("Filter Friend",USE_FRIEND_FILTER,function(v) USE_FRIEND_FILTER=v end)
makeToggle("Face Target",USE_FACE_TARGET,function(v) USE_FACE_TARGET=v end)
makeToggle("Stealth Mode",USE_STEALTH_MODE,function(v) USE_STEALTH_MODE=v end)

makeToggle("Switch Target Mode", false, function(v)
	if v then
		AIM_MODE = 2
	else
		AIM_MODE = 1
	end
end)

makeToggle("ESP Player",ESP_ENABLED,function(v)
	toggleESP(v)
end)

-- ================= UI EVENTS =================

local function updateUI()
	aimBtn.Text = aiming and "AIMBOT: AKTIF" or "AIMBOT: NONAKTIF"
	aimBtn.TextColor3 = aiming and Color3.fromRGB(0,220,0) or Color3.fromRGB(180,180,180)
	dot.BackgroundColor3 = aiming and Color3.fromRGB(0,220,0) or Color3.fromRGB(150,0,0)

	if AIM_MODE == 1 and aiming then
		miniLock.BackgroundColor3 = Color3.fromRGB(0,200,0)
		miniSwitch.BackgroundColor3 = Color3.fromRGB(150,0,0)
	elseif AIM_MODE == 2 and aiming then
		miniSwitch.BackgroundColor3 = Color3.fromRGB(0,200,0)
		miniLock.BackgroundColor3 = Color3.fromRGB(150,0,0)
	else
		miniLock.BackgroundColor3 = Color3.fromRGB(150,0,0)
		miniSwitch.BackgroundColor3 = Color3.fromRGB(150,0,0)
	end
end

updateUI()

aimBtn.MouseButton1Click:Connect(function()
	aiming = not aiming
	clearTarget()
	updateUI()
end)

miniLock.MouseButton1Click:Connect(function()
	AIM_MODE = 1
	aiming = true
	clearTarget()
	updateUI()
end)

miniSwitch.MouseButton1Click:Connect(function()
	AIM_MODE = 2
	aiming = true
	clearTarget()
	updateUI()
end)

setBtn.MouseButton1Click:Connect(function()
	settings.Visible = not settings.Visible
	TweenService:Create(settings,TweenInfo.new(0.25),{
		Size = settings.Visible and UDim2.new(0,300,0,list.AbsoluteContentSize.Y+20) or UDim2.new(0,300,0,0)
	}):Play()
end)

UserInputService.InputBegan:Connect(function(i,p)
	if not p and i.KeyCode==TOGGLE_KEY then
		aiming = not aiming
		clearTarget()
		updateUI()
	end
end)

-- ================= SEAT PRIORITY =================

local function getSeatPriority(char)
	-- semua pemain sama (driver, passenger, pejalan kaki)
	return 0
end

-- ================= TARGET LOGIC =================

local function findTarget()
	local best = nil
	local bestScore = -1
	local camPos = Camera.CFrame.Position

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and (not USE_FRIEND_FILTER or not LocalPlayer:IsFriendsWith(plr.UserId)) then

			local char = plr.Character
			if not char then continue end

			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then continue end

			-- cari part terbaik
			local part = char:FindFirstChild("Head") 
				or char:FindFirstChild("HumanoidRootPart")

			if not part then continue end

			local dist = (part.Position - camPos).Magnitude
			if dist <= AIM_RADIUS then

				local dir = (part.Position - camPos).Unit
				local score = Camera.CFrame.LookVector:Dot(dir)

				-- prioritas kendaraan
				score += getSeatPriority(char)

				if score > bestScore then
					bestScore = score
					best = part
				end
			end
		end
	end

	return best
end

-- ================= AIM LOOP =================
RunService.RenderStepped:Connect(function(dt)
	if not aiming then return end

	-- cari target pertama
	if not targetPart then
		targetPart = findTarget()
		lastTarget = targetPart
		return
	end

	-- ================= MODE 1 (LOCK TETAP) =================
	if AIM_MODE == 1 then
		if not targetPart.Parent
		or not targetPart.Parent:FindFirstChildWhichIsA("Humanoid")
		or targetPart.Parent:FindFirstChildWhichIsA("Humanoid").Health <= 0 then
			return
		end
	end

	-- ================= MODE 2 (AUTO SWITCH TARGET) =================
	if AIM_MODE == 2 then
		local newTarget = findTarget()

		if newTarget == lastTarget then
			holdTime += dt
		else
			holdTime = 0
		end

		if holdTime > LOCK_DELAY then
			targetPart = newTarget
		end

		lastTarget = newTarget
	end

	-- ================= AIM =================
	if targetPart then
		local origin = Camera.CFrame.Position

		if USE_CAM_HEIGHT then
			origin += Vector3.new(0,CAM_HEIGHT,0)
		end

		if USE_FACE_TARGET and LocalPlayer.Character and LocalPlayer.Character.PrimaryPart then
			LocalPlayer.Character:SetPrimaryPartCFrame(
				CFrame.new(LocalPlayer.Character.PrimaryPart.Position,targetPart.Position)
			)
		end

		local goal = targetPart.Position

		if USE_STEALTH_MODE then
			goal += Vector3.new(
				(math.random()-0.5)*0.05,
				(math.random()-0.5)*0.05,
				(math.random()-0.5)*0.05
			)
		end

		Camera.CFrame = Camera.CFrame:Lerp(
			CFrame.new(origin,goal) * CFrame.Angles(math.rad(SCREEN_TILT),0,0),
			AIM_SPEED
		)
	end
end)
