-- NONSAN ARMY HUB
-- Roblox Studio LocalScript

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local AimEnabled = false
local FlyEnabled = false
local ESPEnabled = false

local Speed = 16
local FlySpeed = 65

local FlyConnection
local NoclipConnection
local BodyVelocity
local BodyGyro
local SavedCollisions = {}

local AIM_BIND_NAME = "NonsanArmyCameraAim"

-- TEAM FILTER

local ExcludedTeams = {
	["시민"] = true,
	["레이더"] = true,
	["영창"] = true,
	["육군"] = true,
	["육군본부"] = true,
}

local function IsEnemy(plr)
	if plr == LP then
		return false
	end

	local team = plr.Team

	if not team then
		return true
	end

	local teamName = team.Name:match("^%s*(.-)%s*$")

	if teamName:find("육군") then
		return false
	end

	return not ExcludedTeams[teamName]
end

-- WALL CHECK

local function HasLineOfSightTo(part)
	if not part or not part.Parent then
		return false
	end

	Camera = workspace.CurrentCamera

	if not Camera then
		return false
	end

	local origin = Camera.CFrame.Position
	local direction = part.Position - origin

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {
		LP.Character,
	}
	params.IgnoreWater = true

	local result = workspace:Raycast(origin, direction, params)

	if not result then
		return true
	end

	return result.Instance:IsDescendantOf(part.Parent)
end

local function HasLineOfSight(target)
	return HasLineOfSightTo(target)
end

-- CLOSEST VISIBLE ENEMY

local function GetTarget()
	local closestTarget = nil
	local shortestDistance = math.huge

	Camera = workspace.CurrentCamera

	if not Camera then
		return nil
	end

	local myCharacter = LP.Character

	local myRoot = myCharacter and
		myCharacter:FindFirstChild("HumanoidRootPart")

	if not myRoot then
		return nil
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if IsEnemy(plr) then
			local char = plr.Character

			local hum = char and
				char:FindFirstChildOfClass("Humanoid")

			local head = char and
				char:FindFirstChild("Head")

			local root = char and
				char:FindFirstChild("HumanoidRootPart")

			if hum and head and root and hum.Health > 0 then
				local distance =
					(myRoot.Position - root.Position).Magnitude

				if distance < shortestDistance
					and HasLineOfSight(head) then
					shortestDistance = distance
					closestTarget = head
				end
			end
		end
	end

	return closestTarget
end

-- GUI

local GUI = Instance.new("ScreenGui")
GUI.Name = "NonsanArmyHub"
GUI.ResetOnSpawn = false
GUI.Parent = LP:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(260, 355)
Main.Position = UDim2.new(0.5, -130, 0.5, -177)
Main.BackgroundColor3 = Color3.fromRGB(25, 28, 40)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

-- TITLE

local Title = Instance.new("TextButton")
Title.Size = UDim2.new(1, 0, 0, 42)
Title.BackgroundColor3 = Color3.fromRGB(45, 75, 130)
Title.Text = "NON SAN ARMY HUB"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 17
Title.Parent = Main

-- DRAG

local dragging = false
local dragStart
local startPos

Title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = Main.Position
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart

		Main.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- BUTTON CREATOR

local function MakeButton(text, y, callback)
	local b = Instance.new("TextButton")

	b.Size = UDim2.new(1, -20, 0, 38)
	b.Position = UDim2.fromOffset(10, y)

	b.BackgroundColor3 = Color3.fromRGB(55, 65, 90)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 15
	b.Text = text

	b.Parent = Main

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 7)
	c.Parent = b

	b.MouseButton1Click:Connect(callback)

	return b
end

-- TARGET MARKER

local Marker = Instance.new("Frame")
Marker.Name = "TargetMarker"
Marker.Size = UDim2.fromOffset(12, 12)
Marker.AnchorPoint = Vector2.new(0.5, 0.5)
Marker.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
Marker.BorderSizePixel = 0
Marker.Visible = false
Marker.ZIndex = 10
Marker.Parent = GUI

local MarkerCorner = Instance.new("UICorner")
MarkerCorner.CornerRadius = UDim.new(1, 0)
MarkerCorner.Parent = Marker

local MarkerStroke = Instance.new("UIStroke")
MarkerStroke.Color = Color3.new(1, 1, 1)
MarkerStroke.Thickness = 2
MarkerStroke.Parent = Marker

-- TARGET LABEL

local TargetLabel = Instance.new("TextLabel")
TargetLabel.Size = UDim2.new(1, -20, 0, 22)
TargetLabel.Position = UDim2.fromOffset(10, 325)
TargetLabel.BackgroundTransparency = 1
TargetLabel.TextColor3 = Color3.fromRGB(100, 255, 130)
TargetLabel.TextSize = 12
TargetLabel.Text = "TARGET: NONE"
TargetLabel.Parent = Main

-- ESP

local ESPGui = Instance.new("ScreenGui")
ESPGui.Name = "NonsanArmyESP"
ESPGui.ResetOnSpawn = false
ESPGui.IgnoreGuiInset = true
ESPGui.Parent = LP:WaitForChild("PlayerGui")

local ESPObjects = {}

local function CreateESPObject(plr)
	local obj = {}

	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false
	box.ZIndex = 5
	box.Parent = ESPGui

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 60, 60)
	stroke.Thickness = 1.5
	stroke.Parent = box

	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.TextColor3 = Color3.new(1, 1, 1)
	name.TextSize = 13
	name.Font = Enum.Font.GothamBold
	name.TextStrokeTransparency = 0
	name.TextStrokeColor3 = Color3.new(0, 0, 0)
	name.Size = UDim2.new(1, 0, 0, 16)
	name.Position = UDim2.new(0, 0, 0, -18)
	name.Text = plr.Name
	name.ZIndex = 6
	name.Parent = box

	local dist = Instance.new("TextLabel")
	dist.BackgroundTransparency = 1
	dist.TextColor3 = Color3.new(1, 1, 1)
	dist.TextSize = 12
	dist.Font = Enum.Font.Gotham
	dist.TextStrokeTransparency = 0
	dist.TextStrokeColor3 = Color3.new(0, 0, 0)
	dist.Size = UDim2.new(1, 0, 0, 14)
	dist.Position = UDim2.new(0, 0, 1, 2)
	dist.Text = ""
	dist.ZIndex = 6
	dist.Parent = box

	local healthBG = Instance.new("Frame")
	healthBG.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	healthBG.BorderSizePixel = 0
	healthBG.AnchorPoint = Vector2.new(1, 0)
	healthBG.Position = UDim2.new(0, -4, 0, 0)
	healthBG.Size = UDim2.new(0, 3, 1, 0)
	healthBG.ZIndex = 6
	healthBG.Parent = box

	local healthFill = Instance.new("Frame")
	healthFill.BackgroundColor3 = Color3.fromRGB(80, 255, 100)
	healthFill.BorderSizePixel = 0
	healthFill.AnchorPoint = Vector2.new(0, 1)
	healthFill.Position = UDim2.new(0, 0, 1, 0)
	healthFill.Size = UDim2.new(1, 0, 1, 0)
	healthFill.ZIndex = 7
	healthFill.Parent = healthBG

	local tracer = Instance.new("Frame")
	tracer.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
	tracer.BorderSizePixel = 0
	tracer.AnchorPoint = Vector2.new(0.5, 0.5)
	tracer.Size = UDim2.fromOffset(0, 1)
	tracer.Visible = false
	tracer.ZIndex = 4
	tracer.Parent = ESPGui

	obj.Box = box
	obj.Stroke = stroke
	obj.Name = name
	obj.Dist = dist
	obj.HealthBG = healthBG
	obj.HealthFill = healthFill
	obj.Tracer = tracer

	return obj
end

local function DestroyESPObject(obj)
	if not obj then
		return
	end

	if obj.Box then
		obj.Box:Destroy()
	end

	if obj.Tracer then
		obj.Tracer:Destroy()
	end
end

local function UpdateESP()
	Camera = workspace.CurrentCamera

	if not Camera then
		return
	end

	local viewport = Camera.ViewportSize
	local bottomCenter = Vector2.new(viewport.X / 2, viewport.Y)

	local myChar = LP.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

	local activePlayers = {}

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and IsEnemy(plr) then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local head = char and char:FindFirstChild("Head")
			local root = char and char:FindFirstChild("HumanoidRootPart")

			if hum and head and root and hum.Health > 0 then
				activePlayers[plr] = true

				local obj = ESPObjects[plr]

				if not obj or not obj.Box.Parent then
					obj = CreateESPObject(plr)
					ESPObjects[plr] = obj
				end

				local headTop = head.Position + Vector3.new(0, head.Size.Y / 2, 0)
				local feet = root.Position - Vector3.new(0, 3, 0)

				local topPos, topOn = Camera:WorldToViewportPoint(headTop)
				local botPos, botOn = Camera:WorldToViewportPoint(feet)

				if topOn and botOn and topPos.Z > 0 and botPos.Z > 0 then
					local height = math.abs(botPos.Y - topPos.Y)
					local width = height * 0.55

					if height > 5 then
						local x = topPos.X - width / 2
						local y = topPos.Y

						obj.Box.Visible = true
						obj.Box.Position = UDim2.fromOffset(x, y)
						obj.Box.Size = UDim2.fromOffset(width, height)

						local hp = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
						obj.HealthFill.Size = UDim2.new(1, 0, hp, 0)

						if hp > 0.6 then
							obj.HealthFill.BackgroundColor3 = Color3.fromRGB(80, 255, 100)
						elseif hp > 0.3 then
							obj.HealthFill.BackgroundColor3 = Color3.fromRGB(255, 200, 60)
						else
							obj.HealthFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
						end

						if myRoot then
							local d = (myRoot.Position - root.Position).Magnitude
							obj.Dist.Text = string.format("%d studs", math.floor(d))
						end

						local visible = HasLineOfSightTo(head)
						local color = visible
							and Color3.fromRGB(255, 60, 60)
							or Color3.fromRGB(255, 160, 60)

						obj.Stroke.Color = color
						obj.Tracer.BackgroundColor3 = color

						local targetScreen = Vector2.new(topPos.X, topPos.Y + height / 2)
						local delta = targetScreen - bottomCenter
						local length = delta.Magnitude
						local angle = math.deg(math.atan2(delta.Y, delta.X))

						obj.Tracer.Visible = true
						obj.Tracer.Position = UDim2.fromOffset(
							(bottomCenter.X + targetScreen.X) / 2,
							(bottomCenter.Y + targetScreen.Y) / 2
						)
						obj.Tracer.Size = UDim2.fromOffset(length, 1)
						obj.Tracer.Rotation = angle
					else
						obj.Box.Visible = false
						obj.Tracer.Visible = false
					end
				else
					obj.Box.Visible = false
					obj.Tracer.Visible = false
				end
			end
		end
	end

	for plr, obj in pairs(ESPObjects) do
		if not activePlayers[plr] then
			obj.Box.Visible = false
			obj.Tracer.Visible = false
		end
	end
end

local function SetESP(state)
	ESPEnabled = state

	if not state then
		for _, obj in pairs(ESPObjects) do
			DestroyESPObject(obj)
		end
		table.clear(ESPObjects)
	end
end

Players.PlayerRemoving:Connect(function(plr)
	local obj = ESPObjects[plr]

	if obj then
		DestroyESPObject(obj)
		ESPObjects[plr] = nil
	end
end)

RunService.RenderStepped:Connect(function()
	if ESPEnabled then
		UpdateESP()
	end
end)

-- CAMERA AIM

local function SetAim(state)
	AimEnabled = state

	pcall(function()
		RunService:UnbindFromRenderStep(AIM_BIND_NAME)
	end)

	if not state then
		TargetLabel.Text = "TARGET: NONE"
		Marker.Visible = false
		return
	end

	RunService:BindToRenderStep(
		AIM_BIND_NAME,
		Enum.RenderPriority.Camera.Value + 1,

		function()
			Camera = workspace.CurrentCamera

			if not Camera then
				return
			end

			local target = GetTarget()

			if not target or not target.Parent then
				TargetLabel.Text = "TARGET: NONE"
				Marker.Visible = false
				return
			end

			local targetPosition = target.Position
			local cameraPosition = Camera.CFrame.Position

			Camera.CFrame = CFrame.lookAt(
				cameraPosition,
				targetPosition
			)

			local screenPosition, visible =
				Camera:WorldToViewportPoint(targetPosition)

			if visible and screenPosition.Z > 0 then
				Marker.Position = UDim2.fromOffset(
					screenPosition.X,
					screenPosition.Y
				)
				Marker.Visible = true
			else
				Marker.Visible = false
			end

			TargetLabel.Text = "TARGET: VISIBLE LOCK"
		end
	)
end

-- NOCLIP HELPERS

local function RestoreCollisions()
	for part, canCollide in pairs(SavedCollisions) do
		if part and part.Parent then
			part.CanCollide = canCollide
		end
	end
	table.clear(SavedCollisions)
end

local function SetNoclip(state, char)
	if NoclipConnection then
		NoclipConnection:Disconnect()
		NoclipConnection = nil
	end

	if not state then
		RestoreCollisions()
		return
	end

	if not char then
		return
	end

	table.clear(SavedCollisions)
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BasePart") then
			SavedCollisions[obj] = obj.CanCollide
			obj.CanCollide = false
		end
	end

	NoclipConnection = RunService.Stepped:Connect(function()
		if not FlyEnabled or not char.Parent then
			return
		end

		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("BasePart") then
				if SavedCollisions[obj] == nil then
					SavedCollisions[obj] = obj.CanCollide
				end
				if obj.CanCollide then
					obj.CanCollide = false
				end
			end
		end
	end)
end

-- FLY + NOCLIP

local function SetFly(state)
	FlyEnabled = state

	if FlyConnection then
		FlyConnection:Disconnect()
		FlyConnection = nil
	end

	if BodyVelocity then
		BodyVelocity:Destroy()
		BodyVelocity = nil
	end

	if BodyGyro then
		BodyGyro:Destroy()
		BodyGyro = nil
	end

	if not state then
		SetNoclip(false)
		return
	end

	local char = LP.Character

	local root = char and
		char:FindFirstChild("HumanoidRootPart")

	if not root then
		FlyEnabled = false
		SetNoclip(false)
		return
	end

	SetNoclip(true, char)

	BodyVelocity = Instance.new("BodyVelocity")
	BodyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	BodyVelocity.Parent = root

	BodyGyro = Instance.new("BodyGyro")
	BodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
	BodyGyro.P = 10000
	BodyGyro.Parent = root

	FlyConnection = RunService.RenderStepped:Connect(function()
		if not root.Parent then
			return
		end

		Camera = workspace.CurrentCamera
		if not Camera then
			return
		end

		local move = Vector3.zero

		if UIS:IsKeyDown(Enum.KeyCode.W) then
			move += Camera.CFrame.LookVector
		end

		if UIS:IsKeyDown(Enum.KeyCode.S) then
			move -= Camera.CFrame.LookVector
		end

		if UIS:IsKeyDown(Enum.KeyCode.A) then
			move -= Camera.CFrame.RightVector
		end

		if UIS:IsKeyDown(Enum.KeyCode.D) then
			move += Camera.CFrame.RightVector
		end

		if UIS:IsKeyDown(Enum.KeyCode.Space) then
			move += Vector3.yAxis
		end

		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
			move -= Vector3.yAxis
		end

		BodyVelocity.Velocity =
			move.Magnitude > 0
			and move.Unit * FlySpeed
			or Vector3.zero

		BodyGyro.CFrame = Camera.CFrame
	end)
end

-- BUTTONS

local AimButton
local FlyButton
local SpeedButton
local ESPButton

AimButton = MakeButton("AIMBOT: OFF", 55, function()
	SetAim(not AimEnabled)

	AimButton.Text = "AIMBOT: " ..
		(AimEnabled and "ON" or "OFF")
end)

FlyButton = MakeButton("FLY: OFF", 100, function()
	SetFly(not FlyEnabled)

	FlyButton.Text = "FLY: " ..
		(FlyEnabled and "ON" or "OFF")
end)

SpeedButton = MakeButton("SPEED: 16", 145, function()
	Speed = Speed == 16 and 32
		or Speed == 32 and 50
		or 16

	SpeedButton.Text = "SPEED: " .. Speed

	local char = LP.Character

	local hum = char and
		char:FindFirstChildOfClass("Humanoid")

	if hum then
		hum.WalkSpeed = Speed
	end
end)

ESPButton = MakeButton("ESP: OFF", 190, function()
	SetESP(not ESPEnabled)

	ESPButton.Text = "ESP: " ..
		(ESPEnabled and "ON" or "OFF")
end)

MakeButton("STOP ALL", 235, function()
	SetAim(false)
	SetFly(false)
	SetESP(false)

	AimButton.Text = "AIMBOT: OFF"
	FlyButton.Text = "FLY: OFF"
	ESPButton.Text = "ESP: OFF"

	local char = LP.Character

	local hum = char and
		char:FindFirstChildOfClass("Humanoid")

	if hum then
		hum.WalkSpeed = 16
	end
end)

MakeButton("CLOSE UI", 280, function()
	SetAim(false)
	SetFly(false)
	SetESP(false)

	GUI:Destroy()
	ESPGui:Destroy()
end)

-- RESPAWN

LP.CharacterAdded:Connect(function(char)
	table.clear(SavedCollisions)
	SetNoclip(false)

	task.wait(0.5)

	local hum = char:WaitForChild("Humanoid")
	hum.WalkSpeed = Speed

	if FlyEnabled then
		SetFly(true)
	end
end)

print("NONSAN ARMY HUB LOADED")
print("TEAM FILTER READY")
print("ARMY EXCLUSION READY")
print("VISIBLE TARGET CHECK READY")
print("INSTANT CAMERA TRACKING READY")
print("FLY NOCLIP READY")
print("ESP READY")
