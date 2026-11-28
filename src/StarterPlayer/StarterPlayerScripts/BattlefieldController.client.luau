local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local UnitData = require(ReplicatedStorage:WaitForChild("UnitData"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local MoveUnitEvent = Remotes:WaitForChild("MoveUnit")
local ShootUnitEvent = Remotes:WaitForChild("ShootUnit")
local ChargeUnitEvent = Remotes:WaitForChild("ChargeUnit")
local EndPhaseEvent = Remotes:WaitForChild("EndPhase")
local CombatLogEvent = Remotes:WaitForChild("CombatLog")
local ActivateStrategyEvent = Remotes:WaitForChild("ActivateStrategy")
local MedicReviveEvent = Remotes:WaitForChild("MedicRevive")
local RequestRematchEvent = Remotes:WaitForChild("RequestRematch")
local DiceRollEvent = Remotes:WaitForChild("DiceRoll")
local VisualFXEvent = Remotes:WaitForChild("VisualFX")

local S = UnitData.STUDS_PER_INCH

local COLORS = {
	DarkBg = Color3.fromRGB(18, 20, 17),
	PanelBg = Color3.fromRGB(28, 32, 26),
	Border = Color3.fromRGB(90, 98, 82),
	AccentRed = Color3.fromRGB(185, 38, 32),
	GreenFaction = Color3.fromRGB(64, 102, 54),
	TanFaction = Color3.fromRGB(178, 146, 92),
	TextMain = Color3.fromRGB(242, 238, 224),
	TextMuted = Color3.fromRGB(175, 178, 165),
	MoveRing = Color3.fromRGB(70, 175, 95),
	ShootRing = Color3.fromRGB(210, 65, 55),
	ChargeRing = Color3.fromRGB(230, 165, 45),
	SuccessGreen = Color3.fromRGB(65, 165, 85),
	FailRed = Color3.fromRGB(195, 45, 40)
}

-- ==========================================
-- SOUND EFFECTS (SFX)
-- ==========================================
local sfxFolder = Instance.new("Folder")
sfxFolder.Name = "PlasticFrontSFX"
sfxFolder.Parent = SoundService

local function createSound(name, soundId, volume, pitch)
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = soundId
	s.Volume = volume or 0.5
	s.PlaybackSpeed = pitch or 1
	s.Parent = sfxFolder
	return s
end

local sounds = {
	Click = createSound("Click", "rbxassetid://12221967", 0.35, 1.15),
	Move = createSound("Move", "rbxassetid://12222005", 0.35, 1.0),
	Hit = createSound("Hit", "rbxassetid://12222084", 0.65, 0.9),
	Save = createSound("Save", "rbxassetid://12221944", 0.45, 1.25),
	Miss = createSound("Miss", "rbxassetid://12222200", 0.35, 0.85),
	Dice = createSound("Dice", "rbxassetid://12221967", 0.45, 1.45),
	Phase = createSound("Phase", "rbxassetid://12222076", 0.45, 1.05),
	Strategy = createSound("Strategy", "rbxassetid://12222076", 0.55, 1.2),
	Success = createSound("Success", "rbxassetid://12221944", 0.55, 1.35),
	Error = createSound("Error", "rbxassetid://12222200", 0.3, 0.65)
}

local function playSFX(soundKey)
	local s = sounds[soundKey] or sounds.Click
	if s then
		s:Play()
	end
end

local selectedUnit = nil
local selectionHighlight = nil
local rangeRingPart = nil
local moveGhostPart = nil

-- ==========================================
-- 3D PROJECTILE TRACERS, BLAST RINGS & GHOST PREVIEW
-- ==========================================
local fxFolder = workspace:FindFirstChild("PlasticFrontFX")
if not fxFolder then
	fxFolder = Instance.new("Folder")
	fxFolder.Name = "PlasticFrontFX"
	fxFolder.Parent = workspace
end

local function spawnTracerBeam(startPos, endPos, faction, hit)
	local dist = (endPos - startPos).Magnitude
	if dist < 0.05 then return end

	local tracer = Instance.new("Part")
	tracer.Name = "TracerBeam"
	tracer.Anchored = true
	tracer.CanCollide = false
	tracer.CanQuery = false
	tracer.Material = Enum.Material.Neon
	tracer.Color = hit and Color3.fromRGB(255, 200, 55)
		or ((faction == "Green") and Color3.fromRGB(115, 215, 95) or Color3.fromRGB(240, 185, 95))
	tracer.Size = Vector3.new(0.18, 0.18, dist)
	tracer.CFrame = CFrame.lookAt(startPos, endPos) * CFrame.new(0, 0, -dist * 0.5)
	tracer.Transparency = 0.15
	tracer.Parent = fxFolder

	local tween = TweenService:Create(tracer, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1,
		Size = Vector3.new(0.04, 0.04, dist)
	})
	tween:Play()
	tween.Completed:Connect(function()
		tracer:Destroy()
	end)
end

local function spawnBlastWave(centerPos, maxRadiusStuds, colorType)
	local ringColor = Color3.fromRGB(245, 95, 35)
	if colorType == "Impact" then
		ringColor = Color3.fromRGB(255, 195, 50)
	elseif colorType == "Charge" then
		ringColor = COLORS.ChargeRing
	elseif colorType == "Danger" then
		ringColor = COLORS.FailRed
	end

	local wave = Instance.new("Part")
	wave.Name = "BlastWave"
	wave.Shape = Enum.PartType.Cylinder
	wave.Size = Vector3.new(0.2, 0.8, 0.8)
	wave.Anchored = true
	wave.CanCollide = false
	wave.CanQuery = false
	wave.Material = Enum.Material.Neon
	wave.Color = ringColor
	wave.Transparency = 0.25
	wave.CFrame = CFrame.new(centerPos.X, 0.2, centerPos.Z) * CFrame.Angles(0, 0, math.rad(90))
	wave.Parent = fxFolder

	local targetDiam = math.max(1.5, maxRadiusStuds * 2)
	local tween = TweenService:Create(wave, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.08, targetDiam, targetDiam),
		Transparency = 1
	})
	tween:Play()
	tween.Completed:Connect(function()
		wave:Destroy()
	end)
end

local function spawnMoveMarker(pos, faction)
	local marker = Instance.new("Part")
	marker.Name = "MoveWaypoint"
	marker.Shape = Enum.PartType.Cylinder
	marker.Size = Vector3.new(0.12, 2.4, 2.4)
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.Material = Enum.Material.Neon
	marker.Color = (faction == "Green") and COLORS.MoveRing or COLORS.TanFaction
	marker.Transparency = 0.35
	marker.CFrame = CFrame.new(pos.X, 0.14, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
	marker.Parent = fxFolder

	local tween = TweenService:Create(marker, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.06, 0.4, 0.4),
		Transparency = 1
	})
	tween:Play()
	tween.Completed:Connect(function()
		marker:Destroy()
	end)
end

VisualFXEvent.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then return end
	if data.Type == "Tracer" and data.StartPos and data.EndPos then
		spawnTracerBeam(data.StartPos, data.EndPos, data.Faction, data.Hit)
	elseif data.Type == "Blast" and data.Position then
		spawnBlastWave(data.Position, data.RadiusStuds or 3, data.ColorType)
	elseif data.Type == "MoveMarker" and data.Position then
		spawnMoveMarker(data.Position, data.Faction)
	elseif data.Type == "SpawnBurst" and data.Position then
		spawnBlastWave(data.Position, 3.5, "Impact")
	end
end)

local function ensureMoveGhost()
	if moveGhostPart then return moveGhostPart end
	local ghost = Instance.new("Part")
	ghost.Name = "PlasticFrontMoveGhost"
	ghost.Shape = Enum.PartType.Cylinder
	ghost.Size = Vector3.new(0.18, 2.3, 2.3)
	ghost.Anchored = true
	ghost.CanCollide = false
	ghost.CanQuery = false
	ghost.Material = Enum.Material.Neon
	ghost.Color = COLORS.MoveRing
	ghost.Transparency = 0.45
	ghost.Parent = fxFolder
	moveGhostPart = ghost
	return ghost
end

local function clearMoveGhost()
	if moveGhostPart then
		moveGhostPart:Destroy()
		moveGhostPart = nil
	end
end

-- ==========================================
-- TOP-DOWN RTS CAMERA (WASD + SCROLL + RMB ORBIT)
-- ==========================================
local rtsEnabled = false
local camFocus = Vector3.new(0, 0, 0)
local camYaw = 0
local camPitch = math.rad(55)
local camDistance = 75
local isOrbiting = false
local lastMousePos = nil

local function updateMoveGhostPreview()
	local phase = ReplicatedStorage:GetAttribute("CurrentPhase") or "Movement"
	if not selectedUnit or not selectedUnit.Parent or not selectedUnit.PrimaryPart or phase ~= "Movement" then
		clearMoveGhost()
		return
	end

	local mousePos = UserInputService:GetMouseLocation()
	local unitRay = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { rangeRingPart, moveGhostPart, fxFolder }

	local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, params)
	if not result then
		clearMoveGhost()
		return
	end

	local unitType = selectedUnit:GetAttribute("UnitType")
	local stats = UnitData.Units[unitType]
	if not stats then
		clearMoveGhost()
		return
	end

	local maxInches = stats.Move
	if selectedUnit:GetAttribute("FactionUpgrade") == "Juggernaut" then
		maxInches = 3
	end
	if selectedUnit:GetAttribute("Faction") == "Tan" and ReplicatedStorage:GetAttribute("RunAndGunActive")
		and (unitType == "Rifleman" or unitType == "Support") then
		maxInches += 2
	end

	local startPos = selectedUnit.PrimaryPart.Position
	local flatHit = Vector3.new(result.Position.X, startPos.Y, result.Position.Z)
	local delta = flatHit - startPos
	local maxStuds = maxInches * S
	local clampedPos = (delta.Magnitude > maxStuds) and (startPos + delta.Unit * maxStuds) or flatHit
	local inRange = delta.Magnitude <= (maxStuds + 0.5)

	local ghost = ensureMoveGhost()
	ghost.CFrame = CFrame.new(clampedPos.X, 0.16, clampedPos.Z) * CFrame.Angles(0, 0, math.rad(90))
	ghost.Color = inRange and COLORS.MoveRing or COLORS.FailRed
end

local function updateRTSCamera(dt)
	if rtsEnabled then
		camera.CameraType = Enum.CameraType.Scriptable

		local moveSpeed = 42 * dt
		local flatLook = Vector3.new(-math.sin(camYaw), 0, -math.cos(camYaw))
		local flatRight = Vector3.new(math.cos(camYaw), 0, -math.sin(camYaw))
		local pan = Vector3.zero

		if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
			pan += flatLook
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
			pan -= flatLook
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
			pan += flatRight
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
			pan -= flatRight
		end

		if pan.Magnitude > 0 then
			camFocus += pan.Unit * moveSpeed
			camFocus = Vector3.new(
				math.clamp(camFocus.X, -90, 90),
				0,
				math.clamp(camFocus.Z, -90, 90)
			)
		end

		local horizDist = math.cos(camPitch) * camDistance
		local vertDist = math.sin(camPitch) * camDistance
		local camPos = camFocus + Vector3.new(
			math.sin(camYaw) * horizDist,
			vertDist,
			math.cos(camYaw) * horizDist
		)
		camera.CFrame = CFrame.lookAt(camPos, camFocus)
	end

	updateMoveGhostPreview()
end

RunService.RenderStepped:Connect(updateRTSCamera)

UserInputService.InputChanged:Connect(function(input, gameProcessed)
	if not rtsEnabled then return end
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		camDistance = math.clamp(camDistance - input.Position.Z * 6, 22, 150)
	elseif input.UserInputType == Enum.UserInputType.MouseMovement and isOrbiting and lastMousePos then
		local delta = input.Position - lastMousePos
		camYaw -= delta.X * 0.006
		camPitch = math.clamp(camPitch + delta.Y * 0.005, math.rad(25), math.rad(82))
		lastMousePos = input.Position
	end
end)

-- ==========================================
-- BATTLEFIELD TACTICAL HUD
-- ==========================================
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "PlasticFrontHUD"
hudGui.IgnoreGuiInset = true
hudGui.ResetOnSpawn = false
hudGui.Enabled = false
hudGui.Parent = playerGui

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(0, 770, 0, 64)
topBar.Position = UDim2.new(0.5, -385, 0, 12)
topBar.BackgroundColor3 = COLORS.DarkBg
topBar.BackgroundTransparency = 0.08
topBar.Parent = hudGui
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 8)
local topStroke = Instance.new("UIStroke", topBar)
topStroke.Color = COLORS.Border
topStroke.Thickness = 2

local roundPhaseLabel = Instance.new("TextLabel")
roundPhaseLabel.Size = UDim2.new(0, 310, 0, 28)
roundPhaseLabel.Position = UDim2.new(0, 16, 0, 6)
roundPhaseLabel.BackgroundTransparency = 1
roundPhaseLabel.Font = Enum.Font.GothamBlack
roundPhaseLabel.TextSize = 16
roundPhaseLabel.TextColor3 = COLORS.TextMain
roundPhaseLabel.TextXAlignment = Enum.TextXAlignment.Left
roundPhaseLabel.Text = "ROUND 1/5  •  MOVEMENT PHASE"
roundPhaseLabel.Parent = topBar

local scoreLabel = Instance.new("TextLabel")
scoreLabel.Size = UDim2.new(0, 310, 0, 22)
scoreLabel.Position = UDim2.new(0, 16, 0, 34)
scoreLabel.BackgroundTransparency = 1
scoreLabel.Font = Enum.Font.Code
scoreLabel.TextSize = 13
scoreLabel.TextColor3 = COLORS.TextMuted
scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
scoreLabel.Text = "ACTIVE: GREEN  |  VP: Green 0 - Tan 0"
scoreLabel.Parent = topBar

local strategyBtn = Instance.new("TextButton")
strategyBtn.Size = UDim2.new(0, 255, 0, 42)
strategyBtn.Position = UDim2.new(1, -430, 0.5, -21)
strategyBtn.BackgroundColor3 = COLORS.GreenFaction
strategyBtn.Font = Enum.Font.GothamBold
strategyBtn.TextSize = 12
strategyBtn.TextColor3 = COLORS.TextMain
strategyBtn.Text = "STRATEGY: HOLD THE LINE (1/GAME)"
strategyBtn.Parent = topBar
Instance.new("UICorner", strategyBtn).CornerRadius = UDim.new(0, 4)

local endPhaseBtn = Instance.new("TextButton")
endPhaseBtn.Size = UDim2.new(0, 150, 0, 42)
endPhaseBtn.Position = UDim2.new(1, -164, 0.5, -21)
endPhaseBtn.BackgroundColor3 = COLORS.AccentRed
endPhaseBtn.Font = Enum.Font.GothamBlack
endPhaseBtn.TextSize = 14
endPhaseBtn.TextColor3 = COLORS.TextMain
endPhaseBtn.Text = "END PHASE >>"
endPhaseBtn.Parent = topBar
Instance.new("UICorner", endPhaseBtn).CornerRadius = UDim.new(0, 4)

-- ==========================================
-- ANIMATED D6 DICE ROLLER WIDGET
-- ==========================================
local diceWidget = Instance.new("Frame")
diceWidget.Size = UDim2.new(0, 220, 0, 76)
diceWidget.Position = UDim2.new(1, -238, 0, 88)
diceWidget.BackgroundColor3 = COLORS.DarkBg
diceWidget.BackgroundTransparency = 0.08
diceWidget.Visible = false
diceWidget.Parent = hudGui
Instance.new("UICorner", diceWidget).CornerRadius = UDim.new(0, 8)
local diceStroke = Instance.new("UIStroke", diceWidget)
diceStroke.Color = COLORS.Border
diceStroke.Thickness = 2

local dieBox = Instance.new("TextLabel")
dieBox.Size = UDim2.new(0, 52, 0, 52)
dieBox.Position = UDim2.new(0, 12, 0.5, -26)
dieBox.BackgroundColor3 = COLORS.TextMain
dieBox.Font = Enum.Font.GothamBlack
dieBox.TextSize = 26
dieBox.TextColor3 = COLORS.DarkBg
dieBox.Text = "6"
dieBox.Parent = diceWidget
Instance.new("UICorner", dieBox).CornerRadius = UDim.new(0, 6)

local diceTitle = Instance.new("TextLabel")
diceTitle.Size = UDim2.new(1, -76, 0, 24)
diceTitle.Position = UDim2.new(0, 72, 0, 10)
diceTitle.BackgroundTransparency = 1
diceTitle.Font = Enum.Font.GothamBlack
diceTitle.TextSize = 12
diceTitle.TextColor3 = COLORS.TextMain
diceTitle.TextXAlignment = Enum.TextXAlignment.Left
diceTitle.TextTruncate = Enum.TextTruncate.AtEnd
diceTitle.Text = "D6 ROLL"
diceTitle.Parent = diceWidget

local diceOutcome = Instance.new("TextLabel")
diceOutcome.Size = UDim2.new(1, -76, 0, 26)
diceOutcome.Position = UDim2.new(0, 72, 0, 36)
diceOutcome.BackgroundTransparency = 1
diceOutcome.Font = Enum.Font.Code
diceOutcome.TextSize = 13
diceOutcome.TextColor3 = COLORS.TextMuted
diceOutcome.TextXAlignment = Enum.TextXAlignment.Left
diceOutcome.Text = "Need 4+"
diceOutcome.Parent = diceWidget

local diceAnimToken = 0
DiceRollEvent.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then return end
	diceAnimToken += 1
	local myToken = diceAnimToken
	diceWidget.Visible = true
	diceTitle.Text = tostring(data.Label or "D6 ROLL")
	diceOutcome.Text = "Rolling..."
	diceStroke.Color = COLORS.Border
	playSFX("Dice")

	task.spawn(function()
		local elapsed = 0
		while elapsed < 0.35 and diceAnimToken == myToken do
			dieBox.Text = tostring(math.random(1, 6))
			dieBox.Rotation = math.random(-14, 14)
			task.wait(0.05)
			elapsed += 0.05
		end
		if diceAnimToken ~= myToken then return end

		local finalRoll = tonumber(data.Roll) or 1
		local target = tonumber(data.Target) or 4
		local ok = data.Success == true
		dieBox.Text = tostring(finalRoll)
		dieBox.Rotation = 0
		dieBox.BackgroundColor3 = ok and COLORS.SuccessGreen or COLORS.FailRed
		dieBox.TextColor3 = COLORS.TextMain
		diceStroke.Color = ok and COLORS.SuccessGreen or COLORS.FailRed
		diceOutcome.Text = string.format("Rolled %d (Need %d+) %s", finalRoll, target, ok and "✓" or "✕")

		task.delay(2.2, function()
			if diceAnimToken == myToken then
				diceWidget.Visible = false
				dieBox.BackgroundColor3 = COLORS.TextMain
				dieBox.TextColor3 = COLORS.DarkBg
			end
		end)
	end)
end)

-- Bottom Left Selected Unit Card
local unitCard = Instance.new("Frame")
unitCard.Size = UDim2.new(0, 310, 0, 134)
unitCard.Position = UDim2.new(0, 18, 1, -152)
unitCard.BackgroundColor3 = COLORS.DarkBg
unitCard.BackgroundTransparency = 0.08
unitCard.Visible = false
unitCard.Parent = hudGui
Instance.new("UICorner", unitCard).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", unitCard).Color = COLORS.Border

local unitCardTitle = Instance.new("TextLabel")
unitCardTitle.Size = UDim2.new(1, -20, 0, 24)
unitCardTitle.Position = UDim2.new(0, 10, 0, 6)
unitCardTitle.BackgroundTransparency = 1
unitCardTitle.Font = Enum.Font.GothamBlack
unitCardTitle.TextSize = 15
unitCardTitle.TextColor3 = COLORS.TextMain
unitCardTitle.TextXAlignment = Enum.TextXAlignment.Left
unitCardTitle.Parent = unitCard

local unitCardStats = Instance.new("TextLabel")
unitCardStats.Size = UDim2.new(1, -20, 0, 40)
unitCardStats.Position = UDim2.new(0, 10, 0, 30)
unitCardStats.BackgroundTransparency = 1
unitCardStats.Font = Enum.Font.Code
unitCardStats.TextSize = 12
unitCardStats.TextColor3 = COLORS.TextMuted
unitCardStats.TextWrapped = true
unitCardStats.TextXAlignment = Enum.TextXAlignment.Left
unitCardStats.TextYAlignment = Enum.TextYAlignment.Top
unitCardStats.Parent = unitCard

local unitCardHint = Instance.new("TextLabel")
unitCardHint.Size = UDim2.new(1, -20, 0, 20)
unitCardHint.Position = UDim2.new(0, 10, 0, 72)
unitCardHint.BackgroundTransparency = 1
unitCardHint.Font = Enum.Font.GothamBold
unitCardHint.TextSize = 12
unitCardHint.TextColor3 = COLORS.TanFaction
unitCardHint.TextXAlignment = Enum.TextXAlignment.Left
unitCardHint.Parent = unitCard

local medicBtn = Instance.new("TextButton")
medicBtn.Size = UDim2.new(1, -20, 0, 28)
medicBtn.Position = UDim2.new(0, 10, 1, -34)
medicBtn.BackgroundColor3 = COLORS.GreenFaction
medicBtn.Font = Enum.Font.GothamBold
medicBtn.TextSize = 12
medicBtn.TextColor3 = COLORS.TextMain
medicBtn.Text = "MEDIC REVIVE (4+)"
medicBtn.Visible = false
medicBtn.Parent = unitCard
Instance.new("UICorner", medicBtn).CornerRadius = UDim.new(0, 4)

medicBtn.MouseButton1Click:Connect(function()
	if selectedUnit and selectedUnit.Parent then
		MedicReviveEvent:FireServer(selectedUnit)
	end
end)

-- Bottom Right Combat Log
local logFrame = Instance.new("Frame")
logFrame.Size = UDim2.new(0, 360, 0, 128)
logFrame.Position = UDim2.new(1, -378, 1, -146)
logFrame.BackgroundColor3 = COLORS.DarkBg
logFrame.BackgroundTransparency = 0.15
logFrame.Parent = hudGui
Instance.new("UICorner", logFrame).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", logFrame).Color = COLORS.Border

local logLayout = Instance.new("UIListLayout")
logLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
logLayout.Padding = UDim.new(0, 2)
logLayout.Parent = logFrame

local logPad = Instance.new("UIPadding")
logPad.PaddingLeft = UDim.new(0, 8)
logPad.PaddingRight = UDim.new(0, 8)
logPad.PaddingTop = UDim.new(0, 6)
logPad.PaddingBottom = UDim.new(0, 6)
logPad.Parent = logFrame

local logEntries = {}
local function pushLog(msg, soundType)
	if soundType then
		playSFX(soundType)
	end
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 18)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 12
	lbl.TextColor3 = COLORS.TextMain
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Text = "> " .. tostring(msg)
	lbl.Parent = logFrame
	table.insert(logEntries, lbl)
	if #logEntries > 6 then
		local old = table.remove(logEntries, 1)
		old:Destroy()
	end
end

CombatLogEvent.OnClientEvent:Connect(pushLog)

-- ==========================================
-- GAME-OVER SUMMARY MODAL & REMATCH
-- ==========================================
local gameOverModal = Instance.new("Frame")
gameOverModal.Size = UDim2.new(0, 480, 0, 260)
gameOverModal.Position = UDim2.new(0.5, -240, 0.5, -130)
gameOverModal.BackgroundColor3 = COLORS.DarkBg
gameOverModal.BackgroundTransparency = 0.04
gameOverModal.Visible = false
gameOverModal.Parent = hudGui
Instance.new("UICorner", gameOverModal).CornerRadius = UDim.new(0, 8)
local goStroke = Instance.new("UIStroke", gameOverModal)
goStroke.Color = COLORS.AccentRed
goStroke.Thickness = 2.5

local goTitle = Instance.new("TextLabel")
goTitle.Size = UDim2.new(1, -24, 0, 40)
goTitle.Position = UDim2.new(0, 12, 0, 18)
goTitle.BackgroundTransparency = 1
goTitle.Font = Enum.Font.GothamBlack
goTitle.TextSize = 26
goTitle.TextColor3 = COLORS.TextMain
goTitle.Text = "BATTLE COMPLETE"
goTitle.Parent = gameOverModal

local goWinner = Instance.new("TextLabel")
goWinner.Size = UDim2.new(1, -24, 0, 32)
goWinner.Position = UDim2.new(0, 12, 0, 62)
goWinner.BackgroundTransparency = 1
goWinner.Font = Enum.Font.GothamBlack
goWinner.TextSize = 18
goWinner.TextColor3 = COLORS.TanFaction
goWinner.Text = "VICTORY: THE GREEN REPUBLIC"
goWinner.Parent = gameOverModal

local goScores = Instance.new("TextLabel")
goScores.Size = UDim2.new(1, -24, 0, 48)
goScores.Position = UDim2.new(0, 12, 0, 100)
goScores.BackgroundTransparency = 1
goScores.Font = Enum.Font.Code
goScores.TextSize = 15
goScores.TextColor3 = COLORS.TextMuted
goScores.Text = "Final Score — Green: 0 VP  |  Tan: 0 VP"
goScores.Parent = gameOverModal

local rematchBtn = Instance.new("TextButton")
rematchBtn.Size = UDim2.new(0, 210, 0, 44)
rematchBtn.Position = UDim2.new(0.5, -222, 1, -64)
rematchBtn.BackgroundColor3 = COLORS.GreenFaction
rematchBtn.Font = Enum.Font.GothamBlack
rematchBtn.TextSize = 15
rematchBtn.TextColor3 = COLORS.TextMain
rematchBtn.Text = "PLAY REMATCH"
rematchBtn.Parent = gameOverModal
Instance.new("UICorner", rematchBtn).CornerRadius = UDim.new(0, 4)

local openBuilderFromGoBtn = Instance.new("TextButton")
openBuilderFromGoBtn.Size = UDim2.new(0, 210, 0, 44)
openBuilderFromGoBtn.Position = UDim2.new(0.5, 12, 1, -64)
openBuilderFromGoBtn.BackgroundColor3 = COLORS.AccentRed
openBuilderFromGoBtn.Font = Enum.Font.GothamBlack
openBuilderFromGoBtn.TextSize = 15
openBuilderFromGoBtn.TextColor3 = COLORS.TextMain
openBuilderFromGoBtn.Text = "EDIT 200-PT ARMY"
openBuilderFromGoBtn.Parent = gameOverModal
Instance.new("UICorner", openBuilderFromGoBtn).CornerRadius = UDim.new(0, 4)

rematchBtn.MouseButton1Click:Connect(function()
	playSFX("Click")
	gameOverModal.Visible = false
	RequestRematchEvent:FireServer()
end)

openBuilderFromGoBtn.MouseButton1Click:Connect(function()
	playSFX("Click")
	player:SetAttribute("OpenArmyBuilder", true)
end)

-- ==========================================
-- SELECTION VISUALS & RANGE RINGS
-- ==========================================
local function clearSelection()
	selectedUnit = nil
	unitCard.Visible = false
	medicBtn.Visible = false
	clearMoveGhost()
	if selectionHighlight then
		selectionHighlight:Destroy()
		selectionHighlight = nil
	end
	if rangeRingPart then
		rangeRingPart:Destroy()
		rangeRingPart = nil
	end
end

local function updateMedicButton()
	if not selectedUnit or not selectedUnit.Parent or selectedUnit:GetAttribute("UnitType") ~= "Support" then
		medicBtn.Visible = false
		return
	end
	medicBtn.Visible = true
	local faction = selectedUnit:GetAttribute("Faction") or "Green"
	local fallenCount = (faction == "Green")
		and (ReplicatedStorage:GetAttribute("GreenFallenCount") or 0)
		or (ReplicatedStorage:GetAttribute("TanFallenCount") or 0)
	local alreadyUsed = selectedUnit:GetAttribute("HasRevived")
	if alreadyUsed then
		medicBtn.Text = "MEDIC REVIVE (USED THIS TURN)"
		medicBtn.BackgroundColor3 = COLORS.PanelBg
	else
		medicBtn.Text = string.format("MEDIC REVIVE (4+) • %d FALLEN", fallenCount)
		medicBtn.BackgroundColor3 = COLORS.GreenFaction
	end
end

local function updateRangeRing()
	if rangeRingPart then
		rangeRingPart:Destroy()
		rangeRingPart = nil
	end
	if not selectedUnit or not selectedUnit.PrimaryPart then return end

	local phase = ReplicatedStorage:GetAttribute("CurrentPhase") or "Movement"
	local unitType = selectedUnit:GetAttribute("UnitType")
	local stats = UnitData.Units[unitType]
	if not stats then return end

	local radiusInches = stats.Move
	local ringColor = COLORS.MoveRing
	if phase == "Movement" then
		if selectedUnit:GetAttribute("FactionUpgrade") == "Juggernaut" then
			radiusInches = 3
		end
		if selectedUnit:GetAttribute("Faction") == "Tan" and ReplicatedStorage:GetAttribute("RunAndGunActive")
			and (unitType == "Rifleman" or unitType == "Support") then
			radiusInches += 2
		end
		unitCardHint.Text = "LEFT-CLICK GROUND TO MOVE (" .. radiusInches .. "\")"
	elseif phase == "Shooting" then
		radiusInches = stats.Range
		ringColor = COLORS.ShootRing
		unitCardHint.Text = "LEFT-CLICK ENEMY TO SHOOT (" .. radiusInches .. "\")"
	elseif phase == "Assault" then
		radiusInches = 4
		ringColor = COLORS.ChargeRing
		unitCardHint.Text = "LEFT-CLICK ENEMY TO CHARGE (4\")"
	end

	local diameter = radiusInches * S * 2
	local ring = Instance.new("Part")
	ring.Name = "PlasticFrontRangeRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.15, diameter, diameter)
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.Material = Enum.Material.Neon
	ring.Color = ringColor
	ring.Transparency = 0.82
	local pos = selectedUnit.PrimaryPart.Position
	ring.CFrame = CFrame.new(pos.X, 0.12, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = workspace
	rangeRingPart = ring
end

local function selectUnit(unitModel)
	clearSelection()
	if not unitModel or not unitModel.PrimaryPart then return end
	playSFX("Click")

	selectedUnit = unitModel
	local unitType = unitModel:GetAttribute("UnitType")
	local stats = UnitData.Units[unitType]
	local melee = unitModel:GetAttribute("MeleeWeapon") or "None"
	local cover = unitModel:GetAttribute("InCover") or "None"

	selectionHighlight = Instance.new("Highlight")
	selectionHighlight.FillColor = (unitModel:GetAttribute("Faction") == "Green") and COLORS.GreenFaction or COLORS.TanFaction
	selectionHighlight.FillTransparency = 0.65
	selectionHighlight.OutlineColor = COLORS.TextMain
	selectionHighlight.Parent = unitModel

	unitCardTitle.Text = string.upper(unitModel:GetAttribute("Faction")) .. " " .. string.upper(unitType)
	unitCardStats.Text = string.format(
		"Move: %d\" | Shoot: %d+ | Save: %d+ | Range: %d\"\nMelee: %s | Cover: %s",
		stats.Move, stats.Shoot, stats.Save, stats.Range, melee, cover
	)
	unitCard.Visible = true
	updateMedicButton()
	updateRangeRing()
end

local function canLocalPlayerActForActiveFaction()
	local active = ReplicatedStorage:GetAttribute("ActiveFaction") or "Green"
	local ownerId = (active == "Green")
		and (ReplicatedStorage:GetAttribute("GreenCommanderId") or 0)
		or (ReplicatedStorage:GetAttribute("TanCommanderId") or 0)
	if ownerId == 0 then
		return true
	end
	return ownerId == player.UserId
end

local function updateHUD()
	local round = ReplicatedStorage:GetAttribute("CurrentRound") or 1
	local phase = ReplicatedStorage:GetAttribute("CurrentPhase") or "Movement"
	local active = ReplicatedStorage:GetAttribute("ActiveFaction") or "Green"
	local gVP = ReplicatedStorage:GetAttribute("GreenVP") or 0
	local tVP = ReplicatedStorage:GetAttribute("TanVP") or 0
	local over = ReplicatedStorage:GetAttribute("GameOver")
	local winner = ReplicatedStorage:GetAttribute("MatchWinner") or ""
	local myTurn = canLocalPlayerActForActiveFaction()

	if over then
		roundPhaseLabel.Text = "MATCH COMPLETE"
		endPhaseBtn.Visible = false
		strategyBtn.Visible = false
		gameOverModal.Visible = true
		goWinner.Text = (winner == "DRAW") and "RESULT: DRAW" or ("VICTORY: " .. winner)
		goScores.Text = string.format("Final Score — Green: %d VP  |  Tan: %d VP", gVP, tVP)
	else
		local turnTag = myTurn and "" or " (OPPONENT TURN)"
		roundPhaseLabel.Text = string.format("ROUND %d/5  •  %s PHASE%s", round, string.upper(phase), turnTag)
		endPhaseBtn.Visible = true
		endPhaseBtn.BackgroundColor3 = myTurn and COLORS.AccentRed or COLORS.PanelBg
		strategyBtn.Visible = true
		gameOverModal.Visible = false
	end

	scoreLabel.Text = string.format("ACTIVE: %s  |  VP: Green %d - Tan %d", string.upper(active), gVP, tVP)
	topStroke.Color = (active == "Green") and COLORS.GreenFaction or COLORS.TanFaction

	local playerFaction = player:GetAttribute("Faction")
	local stratFaction = (playerFaction == "Green" or playerFaction == "Tan") and playerFaction or active
	if stratFaction == "Green" then
		strategyBtn.BackgroundColor3 = COLORS.GreenFaction
		local used = ReplicatedStorage:GetAttribute("GreenStrategyUsed")
		strategyBtn.Text = used and "HOLD THE LINE (USED)" or "HOLD THE LINE! (1/GAME)"
		strategyBtn.Active = not used
	else
		strategyBtn.BackgroundColor3 = COLORS.TanFaction
		local used = ReplicatedStorage:GetAttribute("TanStrategyUsed")
		strategyBtn.Text = used and "RUN & GUN (USED)" or "RUN & GUN (1/GAME)"
		strategyBtn.Active = not used
	end

	if selectedUnit and selectedUnit.Parent then
		updateMedicButton()
		updateRangeRing()
	else
		clearSelection()
	end
end

for _, attr in ipairs({
	"CurrentRound", "CurrentPhase", "ActiveFaction", "GreenVP", "TanVP",
	"GameOver", "MatchWinner", "GreenStrategyUsed", "TanStrategyUsed", "RunAndGunActive",
	"GreenFallenCount", "TanFallenCount", "GreenCommanderId", "TanCommanderId"
}) do
	ReplicatedStorage:GetAttributeChangedSignal(attr):Connect(updateHUD)
end
updateHUD()

strategyBtn.MouseButton1Click:Connect(function()
	local playerFaction = player:GetAttribute("Faction")
	local stratFaction = (playerFaction == "Green" or playerFaction == "Tan") and playerFaction or (ReplicatedStorage:GetAttribute("ActiveFaction") or "Green")
	ActivateStrategyEvent:FireServer(stratFaction)
end)

endPhaseBtn.MouseButton1Click:Connect(function()
	clearSelection()
	EndPhaseEvent:FireServer()
end)

local function activateBattlefield()
	hudGui.Enabled = true
	rtsEnabled = true
	pushLog("Living room battlefield loaded! WASD pan • Scroll zoom • Right-drag orbit.", "Phase")
end

if player:GetAttribute("Deployed") then
	activateBattlefield()
else
	player:GetAttributeChangedSignal("Deployed"):Connect(function()
		if player:GetAttribute("Deployed") then
			activateBattlefield()
		end
	end)
end

-- ==========================================
-- MOUSE CLICK CONTROLLER (MOVE / SHOOT / CHARGE)
-- ==========================================
local function getUnitFromHit(hitInstance)
	local unitsFolder = workspace:FindFirstChild("Units")
	if not unitsFolder or not hitInstance then return nil end
	local current = hitInstance
	while current and current ~= workspace do
		if current.Parent == unitsFolder and current:IsA("Model") then
			return current
		end
		current = current.Parent
	end
	return nil
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not hudGui.Enabled or gameOverModal.Visible then return end

	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isOrbiting = true
		lastMousePos = input.Position
		clearSelection()
		return
	end

	if gameProcessed then return end

	if input.KeyCode == Enum.KeyCode.Escape then
		clearSelection()
		return
	end

	if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

	local mousePos = UserInputService:GetMouseLocation()
	local unitRay = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { rangeRingPart, moveGhostPart, fxFolder }

	local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, params)
	if not result then return end

	local clickedUnit = getUnitFromHit(result.Instance)
	local activeFaction = ReplicatedStorage:GetAttribute("ActiveFaction") or "Green"
	local currentPhase = ReplicatedStorage:GetAttribute("CurrentPhase") or "Movement"

	if clickedUnit and clickedUnit:GetAttribute("Faction") == activeFaction then
		selectUnit(clickedUnit)
		return
	end

	if not selectedUnit or not selectedUnit.Parent then return end

	if currentPhase == "Movement" and not clickedUnit then
		MoveUnitEvent:FireServer(selectedUnit, result.Position)
		task.delay(0.15, function()
			if selectedUnit and selectedUnit.Parent then
				updateRangeRing()
			end
		end)
	elseif currentPhase == "Shooting" and clickedUnit and clickedUnit:GetAttribute("Faction") ~= activeFaction then
		ShootUnitEvent:FireServer(selectedUnit, clickedUnit)
	elseif currentPhase == "Assault" and clickedUnit and clickedUnit:GetAttribute("Faction") ~= activeFaction then
		ChargeUnitEvent:FireServer(selectedUnit, clickedUnit)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isOrbiting = false
		lastMousePos = nil
	end
end)
