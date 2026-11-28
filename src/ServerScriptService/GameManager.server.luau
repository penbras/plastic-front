local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UnitData = require(ReplicatedStorage:WaitForChild("UnitData"))

-- Ensure Remotes folder and all required RemoteEvents exist
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not Remotes then
	Remotes = Instance.new("Folder")
	Remotes.Name = "Remotes"
	Remotes.Parent = ReplicatedStorage
end

local REQUIRED_REMOTES = {
	"MoveUnit",
	"ShootUnit",
	"ChargeUnit",
	"EndPhase",
	"SelectFaction",
	"SubmitRoster",
	"CombatLog",
	"ActivateStrategy",
	"MedicRevive",
	"RequestRematch",
	"DiceRoll",
	"VisualFX",
	"EnterLobby",
	"LeaveLobby"
}

for _, remoteName in ipairs(REQUIRED_REMOTES) do
	if not Remotes:FindFirstChild(remoteName) then
		local ev = Instance.new("RemoteEvent")
		ev.Name = remoteName
		ev.Parent = Remotes
	end
end

-- Ensure Workspace folders exist
local unitsFolder = workspace:FindFirstChild("Units")
if not unitsFolder then
	unitsFolder = Instance.new("Folder")
	unitsFolder.Name = "Units"
	unitsFolder.Parent = workspace
end

local terrainFolder = workspace:FindFirstChild("TerrainCover")
if not terrainFolder then
	terrainFolder = Instance.new("Folder")
	terrainFolder.Name = "TerrainCover"
	terrainFolder.Parent = workspace
end

local objectivesFolder = workspace:FindFirstChild("Objectives")
if not objectivesFolder then
	objectivesFolder = Instance.new("Folder")
	objectivesFolder.Name = "Objectives"
	objectivesFolder.Parent = workspace
end

local S = UnitData.STUDS_PER_INCH
local PHASES = { "Movement", "Shooting", "Assault" }

local currentRound = 1
local currentPhaseIndex = 1
local activeFaction = "Green"
local victoryPoints = { Green = 0, Tan = 0 }
local matchWinner = ""
local gameOver = false
local playerRosters = {} -- [player.UserId] = { Faction, Units, TotalPoints }
local factionControllers = { Green = nil, Tan = nil }
local pendingSaboteurs = {}
local saboteursDeployed = false
local fallenPool = { Green = {}, Tan = {} }

local strategyUsed = { Green = false, Tan = false }
local strategyActive = {
	HoldTheLine = false,
	RunAndGun = false
}

local function isPlayerTurnOwner(player, factionOverride)
	local targetFaction = factionOverride or activeFaction
	local controllerId = factionControllers[targetFaction]
	if controllerId == nil then
		return true
	end
	return player and player.UserId == controllerId
end

local function syncGameState()
	ReplicatedStorage:SetAttribute("CurrentRound", currentRound)
	ReplicatedStorage:SetAttribute("CurrentPhase", PHASES[currentPhaseIndex])
	ReplicatedStorage:SetAttribute("ActiveFaction", activeFaction)
	ReplicatedStorage:SetAttribute("GreenVP", victoryPoints.Green)
	ReplicatedStorage:SetAttribute("TanVP", victoryPoints.Tan)
	ReplicatedStorage:SetAttribute("MatchWinner", matchWinner)
	ReplicatedStorage:SetAttribute("GameOver", gameOver)
	ReplicatedStorage:SetAttribute("GreenStrategyUsed", strategyUsed.Green)
	ReplicatedStorage:SetAttribute("TanStrategyUsed", strategyUsed.Tan)
	ReplicatedStorage:SetAttribute("HoldTheLineActive", strategyActive.HoldTheLine)
	ReplicatedStorage:SetAttribute("RunAndGunActive", strategyActive.RunAndGun)
	ReplicatedStorage:SetAttribute("GreenFallenCount", #fallenPool.Green)
	ReplicatedStorage:SetAttribute("TanFallenCount", #fallenPool.Tan)
	ReplicatedStorage:SetAttribute("GreenCommanderId", factionControllers.Green or 0)
	ReplicatedStorage:SetAttribute("TanCommanderId", factionControllers.Tan or 0)
end

local function logCombat(message, soundType)
	print("[Plastic Front] " .. message)
	Remotes.CombatLog:FireAllClients(message, soundType or "Click")
end

local function emitDiceRoll(label, rollValue, targetNeeded, success)
	Remotes.DiceRoll:FireAllClients({
		Label = label,
		Roll = rollValue,
		Target = targetNeeded,
		Success = success
	})
end

local function emitVisualFX(fxType, payload)
	payload = payload or {}
	payload.Type = fxType
	Remotes.VisualFX:FireAllClients(payload)
end

local function buildLivingRoomBattlefield()
	if #terrainFolder:GetChildren() > 0 or #objectivesFolder:GetChildren() > 0 then
		return
	end

	local floor = Instance.new("Part")
	floor.Name = "HardwoodFloor"
	floor.Size = Vector3.new(180, 1, 180)
	floor.Position = Vector3.new(0, -0.5, 0)
	floor.Anchored = true
	floor.Material = Enum.Material.WoodPlanks
	floor.Color = Color3.fromRGB(146, 98, 56)
	floor.Parent = terrainFolder

	local rug = Instance.new("Part")
	rug.Name = "ShagRug_Rough"
	rug.Size = Vector3.new(28, 0.35, 22)
	rug.Position = Vector3.new(-16, 0.175, -2)
	rug.Anchored = true
	rug.Material = Enum.Material.Fabric
	rug.Color = Color3.fromRGB(122, 46, 42)
	rug.Parent = terrainFolder
	rug:SetAttribute("CoverType", "Rough")

	local book1 = Instance.new("Part")
	book1.Name = "HardcoverBook_Heavy"
	book1.Size = Vector3.new(10, 3.2, 7)
	book1.Position = Vector3.new(-6, 1.6, 12)
	book1.Anchored = true
	book1.Material = Enum.Material.SmoothPlastic
	book1.Color = Color3.fromRGB(36, 68, 118)
	book1.Parent = terrainFolder
	book1:SetAttribute("CoverType", "Heavy")

	local block1 = Instance.new("Part")
	block1.Name = "WoodenBlock_Heavy"
	block1.Size = Vector3.new(9, 3.5, 6)
	block1.Position = Vector3.new(12, 1.75, -12)
	block1.Anchored = true
	block1.Material = Enum.Material.Wood
	block1.Color = Color3.fromRGB(184, 134, 78)
	block1.Parent = terrainFolder
	block1:SetAttribute("CoverType", "Heavy")

	local cup1 = Instance.new("Part")
	cup1.Name = "PlasticCup_Light"
	cup1.Shape = Enum.PartType.Cylinder
	cup1.Size = Vector3.new(3.2, 2.8, 2.8)
	cup1.CFrame = CFrame.new(8, 1.6, 10) * CFrame.Angles(0, 0, math.rad(90))
	cup1.Anchored = true
	cup1.Material = Enum.Material.SmoothPlastic
	cup1.Color = Color3.fromRGB(70, 145, 195)
	cup1.Parent = terrainFolder
	cup1:SetAttribute("CoverType", "Light")

	local box1 = Instance.new("Part")
	box1.Name = "CardboardBox_Light"
	box1.Size = Vector3.new(8, 2.4, 7)
	box1.Position = Vector3.new(-20, 1.2, 14)
	box1.Anchored = true
	box1.Material = Enum.Material.Cardboard
	box1.Color = Color3.fromRGB(168, 132, 92)
	box1.Parent = terrainFolder
	box1:SetAttribute("CoverType", "Light")

	for i, xPos in ipairs({ -4, 4, 18 }) do
		local lego = Instance.new("Part")
		lego.Name = "LegoHazard_" .. i .. "_Dangerous"
		lego.Size = Vector3.new(4.5, 1.4, 3.5)
		lego.Position = Vector3.new(xPos, 0.7, 2 + (i % 2) * 4 - 2)
		lego.Anchored = true
		lego.Material = Enum.Material.Plastic
		lego.Color = Color3.fromRGB(225, 45, 45)
		lego.Parent = terrainFolder
		lego:SetAttribute("CoverType", "Dangerous")
	end

	for i, xPos in ipairs({ -24, 0, 24 }) do
		local marker = Instance.new("Part")
		marker.Name = "Objective_" .. i
		marker.Shape = Enum.PartType.Cylinder
		marker.Size = Vector3.new(0.4, 3, 3)
		marker.CFrame = CFrame.new(xPos, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90))
		marker.Anchored = true
		marker.CanCollide = false
		marker.Material = Enum.Material.SmoothPlastic
		marker.Color = Color3.fromRGB(212, 175, 55)
		marker.Parent = objectivesFolder
	end
end

buildLivingRoomBattlefield()
syncGameState()

Players.PlayerRemoving:Connect(function(leavingPlayer)
	if factionControllers.Green == leavingPlayer.UserId then
		factionControllers.Green = nil
	end
	if factionControllers.Tan == leavingPlayer.UserId then
		factionControllers.Tan = nil
	end
	syncGameState()
end)

local function rollD6()
	return math.random(1, 6)
end

local function rollD3()
	return math.ceil(rollD6() / 2)
end

local function createPlasticUnitModel(unitType, faction, melee, factionUpgrade, position, ownerName)
	local model = Instance.new("Model")
	model.Name = faction .. "_" .. unitType

	local color = (faction == "Green") and Color3.fromRGB(64, 108, 52) or Color3.fromRGB(194, 160, 102)
	local isVehicle = (unitType == "VehicleCommander")

	local base = Instance.new("Part")
	base.Name = "Base"
	base.Shape = Enum.PartType.Cylinder
	base.Size = isVehicle and Vector3.new(0.4, 4.2, 4.2) or Vector3.new(0.3, 2.2, 2.2)
	base.CFrame = CFrame.new(position.X, 0.2, position.Z) * CFrame.Angles(0, 0, math.rad(90))
	base.Anchored = true
	base.Material = Enum.Material.SmoothPlastic
	base.Color = color
	base.Parent = model

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = isVehicle and Vector3.new(2.8, 1.8, 4.0) or Vector3.new(1.1, 2.2, 0.8)
	body.CFrame = CFrame.new(position.X, isVehicle and 1.3 or 1.45, position.Z)
	body.Anchored = true
	body.Material = Enum.Material.SmoothPlastic
	body.Color = color
	body.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = isVehicle and Enum.PartType.Block or Enum.PartType.Ball
	head.Size = isVehicle and Vector3.new(1.6, 1.0, 1.8) or Vector3.new(0.85, 0.85, 0.85)
	head.CFrame = CFrame.new(position.X, isVehicle and 2.5 or 2.9, position.Z)
	head.Anchored = true
	head.Material = Enum.Material.SmoothPlastic
	head.Color = color
	head.Parent = model

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 120, 0, 26)
	bb.StudsOffset = Vector3.new(0, isVehicle and 2.2 or 1.4, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 70
	bb.Parent = head

	local tag = Instance.new("TextLabel")
	tag.Size = UDim2.fromScale(1, 1)
	tag.BackgroundColor3 = Color3.fromRGB(18, 20, 17)
	tag.BackgroundTransparency = 0.35
	tag.Font = Enum.Font.GothamBold
	tag.TextSize = 11
	tag.TextColor3 = Color3.fromRGB(242, 238, 224)
	local suffix = ""
	if factionUpgrade and factionUpgrade ~= "" then
		suffix = " (" .. factionUpgrade .. ")"
	elseif melee and melee ~= "None" then
		suffix = " [" .. melee .. "]"
	end
	tag.Text = unitType .. suffix
	tag.Parent = bb
	Instance.new("UICorner", tag).CornerRadius = UDim.new(0, 4)

	model.PrimaryPart = body
	model:SetAttribute("Faction", faction)
	model:SetAttribute("UnitType", unitType)
	model:SetAttribute("MeleeWeapon", melee or "None")
	model:SetAttribute("FactionUpgrade", factionUpgrade or "")
	model:SetAttribute("Owner", ownerName or "")
	model:SetAttribute("HasMoved", false)
	model:SetAttribute("HasShot", false)
	model:SetAttribute("HasCharged", false)
	model:SetAttribute("HasRevived", false)
	model:SetAttribute("Tripped", false)
	model:SetAttribute("Panicked", false)
	model:SetAttribute("Concussed", false)
	model:SetAttribute("InCover", "None")

	local lookDir = (faction == "Green") and Vector3.new(0, 0, -1) or Vector3.new(0, 0, 1)
	model:PivotTo(CFrame.lookAt(body.Position, body.Position + lookDir))
	model.Parent = unitsFolder
	return model
end

local function eliminateUnitModel(unitModel)
	if not unitModel or not unitModel.Parent then return end
	local faction = unitModel:GetAttribute("Faction")
	local unitType = unitModel:GetAttribute("UnitType")
	local melee = unitModel:GetAttribute("MeleeWeapon") or "None"
	local owner = unitModel:GetAttribute("Owner") or ""
	local pos = unitModel.PrimaryPart and unitModel.PrimaryPart.Position or Vector3.new(0, 0, 0)

	if (faction == "Green" or faction == "Tan") and unitType == "Rifleman" then
		table.insert(fallenPool[faction], {
			UnitType = unitType,
			Melee = melee,
			Owner = owner,
			LastPos = pos
		})
		syncGameState()
	end
	unitModel:Destroy()
end

local function getCommandRadiusInches(faction)
	for _, unit in ipairs(unitsFolder:GetChildren()) do
		if unit:GetAttribute("Faction") == faction and unit:GetAttribute("UnitType") == "Support" then
			return 12
		end
	end
	return 6
end

local function isNearCommander(unitModel)
	local faction = unitModel:GetAttribute("Faction")
	if not unitModel.PrimaryPart then return false end
	local pos = unitModel.PrimaryPart.Position
	local cmdRadius = getCommandRadiusInches(faction) * S
	for _, ally in ipairs(unitsFolder:GetChildren()) do
		if ally ~= unitModel and ally.PrimaryPart
			and ally:GetAttribute("Faction") == faction
			and ally:GetAttribute("UnitType") == "VehicleCommander" then
			if (ally.PrimaryPart.Position - pos).Magnitude <= cmdRadius then
				return true
			end
		end
	end
	return false
end

local function spawnRosterForFaction(faction, rosterUnits, ownerName)
	for _, u in ipairs(unitsFolder:GetChildren()) do
		if u:GetAttribute("Faction") == faction then
			u:Destroy()
		end
	end
	fallenPool[faction] = {}

	local zStart = (faction == "Green") and 28 or -28
	local cols = 10
	local spacing = 4.2
	local idx = 0

	for _, entry in ipairs(rosterUnits) do
		if entry.FactionUpgrade == "Saboteur" then
			table.insert(pendingSaboteurs, {
				Faction = faction,
				Melee = entry.Melee,
				OwnerName = ownerName
			})
		else
			idx += 1
			local row = math.floor((idx - 1) / cols)
			local col = (idx - 1) % cols
			local x = (col - (cols - 1) / 2) * spacing
			local z = zStart + ((faction == "Green") and (row * spacing) or (-row * spacing))
			createPlasticUnitModel(entry.UnitType, faction, entry.Melee, entry.FactionUpgrade, Vector3.new(x, 0, z), ownerName)
		end
	end
	syncGameState()
end

local function deployRoundTwoSaboteurs()
	if saboteursDeployed or #pendingSaboteurs == 0 then return end
	saboteursDeployed = true

	for i, sab in ipairs(pendingSaboteurs) do
		local chosenPos = nil
		for _ = 1, 20 do
			local candidateX = math.random(-36, 36) + (i - 1) * 4
			local candidateZ = (sab.Faction == "Tan") and 34 or -34
			local candidate = Vector3.new(candidateX, 0, candidateZ)
			local safe = true
			for _, u in ipairs(unitsFolder:GetChildren()) do
				if u.PrimaryPart and u:GetAttribute("Faction") ~= sab.Faction then
					if (u.PrimaryPart.Position - candidate).Magnitude < (6 * S) then
						safe = false
						break
					end
				end
			end
			if safe then
				chosenPos = candidate
				break
			end
		end

		if chosenPos then
			createPlasticUnitModel("Rifleman", sab.Faction, sab.Melee, "Saboteur", chosenPos, sab.OwnerName)
			emitVisualFX("SpawnBurst", { Position = chosenPos, Faction = sab.Faction })
			logCombat("INFILTRATE: " .. sab.Faction .. " Saboteur deployed on the board edge!", "Strategy")
		end
	end
end

local function resetFactionTurnFlags(faction)
	for _, unit in ipairs(unitsFolder:GetChildren()) do
		if unit:GetAttribute("Faction") == faction then
			unit:SetAttribute("HasMoved", false)
			unit:SetAttribute("HasShot", false)
			unit:SetAttribute("HasCharged", false)
			unit:SetAttribute("HasRevived", false)
			unit:SetAttribute("Tripped", false)
			if unit:GetAttribute("ClearStatusNextTurn") then
				unit:SetAttribute("Panicked", false)
				unit:SetAttribute("Concussed", false)
				unit:SetAttribute("ClearStatusNextTurn", false)
			elseif unit:GetAttribute("Panicked") or unit:GetAttribute("Concussed") then
				unit:SetAttribute("ClearStatusNextTurn", true)
			end
		end
	end
end

local function getTerrainAtPosition(worldPos)
	local cover = "None"
	local inRough = false
	local inDangerous = false

	for _, part in ipairs(terrainFolder:GetDescendants()) do
		if part:IsA("BasePart") then
			local coverType = part:GetAttribute("CoverType")
			if coverType then
				local dist = (Vector3.new(part.Position.X, 0, part.Position.Z) - Vector3.new(worldPos.X, 0, worldPos.Z)).Magnitude
				local radius = math.max(part.Size.X, part.Size.Z) * 0.5 + 2.5
				if dist <= radius then
					if coverType == "Heavy" then
						cover = "Heavy"
					elseif coverType == "Light" and cover ~= "Heavy" then
						cover = "Light"
					elseif coverType == "Rough" then
						inRough = true
					elseif coverType == "Dangerous" then
						inDangerous = true
					end
				end
			end
		end
	end
	return cover, inRough, inDangerous
end

local function hasLineOfSight(attackerModel, targetModel)
	local origin = attackerModel.PrimaryPart.Position + Vector3.new(0, 1.2, 0)
	local targetPos = targetModel.PrimaryPart.Position + Vector3.new(0, 1.2, 0)
	local direction = targetPos - origin

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { attackerModel }
	params.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Raycast(origin, direction, params)
	if result and result.Instance:IsDescendantOf(targetModel) then
		return true
	end
	return false
end

local function isRearShot(attackerModel, targetModel)
	local targetForward = targetModel.PrimaryPart.CFrame.LookVector
	local dirToAttacker = (attackerModel.PrimaryPart.Position - targetModel.PrimaryPart.Position).Unit
	return targetForward:Dot(dirToAttacker) < -0.5
end

local function resolveSave(targetModel, attackerStats, attackerModel, isMelee, meleePenalty)
	local targetStats = UnitData.Units[targetModel:GetAttribute("UnitType")]
	local targetFaction = targetModel:GetAttribute("Faction")
	local saveNeeded = targetStats.Save

	if targetModel:GetAttribute("FactionUpgrade") == "Juggernaut" then
		saveNeeded = 4
	end

	if not isMelee and targetStats.HasFacing and isRearShot(attackerModel, targetModel) then
		saveNeeded = 5
	end

	local modifier = 0
	if isMelee then
		modifier = meleePenalty or 0
	else
		local coverType = targetModel:GetAttribute("InCover")
		if coverType == "Light" then
			modifier = (targetFaction == "Green") and 2 or 1
		elseif coverType == "Heavy" then
			if not attackerStats.ArmorPiercing then
				modifier = 2
			end
		end
	end

	local roll = rollD6()
	local cmdRadius = getCommandRadiusInches(targetFaction) * S
	local nearCmd = false
	if targetModel.PrimaryPart then
		for _, ally in ipairs(unitsFolder:GetChildren()) do
			if ally ~= targetModel and ally.PrimaryPart
				and ally:GetAttribute("Faction") == targetFaction
				and ally:GetAttribute("UnitType") == "VehicleCommander"
				and (ally.PrimaryPart.Position - targetModel.PrimaryPart.Position).Magnitude <= cmdRadius then
				nearCmd = true
				break
			end
		end
	end

	if not isMelee and targetFaction == "Green" and strategyActive.HoldTheLine and roll == 1 and nearCmd then
		local reroll = rollD6()
		logCombat("HOLD THE LINE! " .. targetModel.Name .. " re-rolled a 1 -> " .. reroll, "Dice")
		roll = reroll
	end

	local effectiveNeeded = math.max(2, saveNeeded - modifier)
	local success = (roll + modifier) >= saveNeeded
	emitDiceRoll(targetModel.Name .. " SAVE", roll, effectiveNeeded, success)
	return success, roll
end

-- ==========================================
-- MEDIC REVIVE (4+ ON D6)
-- ==========================================
Remotes.MedicRevive.OnServerEvent:Connect(function(player, medicModel)
	if gameOver then return end
	if not isPlayerTurnOwner(player) then
		logCombat("Not your turn to command " .. activeFaction .. "!", "Error")
		return
	end
	if not medicModel or not medicModel.PrimaryPart then return end
	if medicModel:GetAttribute("Faction") ~= activeFaction then return end
	if medicModel:GetAttribute("UnitType") ~= "Support" then return end
	if medicModel:GetAttribute("HasRevived") then
		logCombat(medicModel.Name .. " already attempted a revive this turn.", "Error")
		return
	end

	local pool = fallenPool[activeFaction]
	if not pool or #pool == 0 then
		logCombat("No fallen " .. activeFaction .. " Riflemen available for Medic revive.", "Error")
		return
	end

	medicModel:SetAttribute("HasRevived", true)
	local reviveRoll = rollD6()
	local ok = reviveRoll >= 4
	emitDiceRoll("MEDIC REVIVE", reviveRoll, 4, ok)

	if ok then
		local fallen = table.remove(pool)
		local spawnPos = medicModel.PrimaryPart.Position + Vector3.new(2.5, 0, 0)
		createPlasticUnitModel("Rifleman", activeFaction, fallen.Melee, "", spawnPos, fallen.Owner)
		emitVisualFX("SpawnBurst", { Position = spawnPos, Faction = activeFaction })
		syncGameState()
		logCombat("MEDIC REVIVE! Rolled " .. reviveRoll .. " (4+) — returned a " .. activeFaction .. " Rifleman to duty!", "Success")
	else
		logCombat("MEDIC REVIVE FAILED: Rolled " .. reviveRoll .. " (needed 4+).", "Miss")
	end
end)

-- ==========================================
-- ONCE-PER-GAME COMMANDER STRATEGIES
-- ==========================================
Remotes.ActivateStrategy.OnServerEvent:Connect(function(player, requestedFaction)
	if gameOver then return end
	local faction = requestedFaction or activeFaction
	if faction ~= "Green" and faction ~= "Tan" then return end
	if not isPlayerTurnOwner(player, faction) then
		logCombat("Only the " .. faction .. " commander can trigger that strategy.", "Error")
		return
	end
	if strategyUsed[faction] then return end

	if faction == "Green" then
		if activeFaction ~= "Green" and PHASES[currentPhaseIndex] == "Shooting" then
			strategyUsed.Green = true
			strategyActive.HoldTheLine = true
			syncGameState()
			logCombat("COMMANDER STRATEGY: Green Republic activates 'HOLD THE LINE!'", "Strategy")
		else
			logCombat("Hold the Line! can only be called during the opponent's Shooting phase.", "Error")
		end
	elseif faction == "Tan" then
		if activeFaction == "Tan" and PHASES[currentPhaseIndex] == "Movement" then
			strategyUsed.Tan = true
			strategyActive.RunAndGun = true
			syncGameState()
			logCombat("COMMANDER STRATEGY: Tan Empire activates 'RUN & GUN!' (+2\" Move & full accuracy)", "Strategy")
		else
			logCombat("Run & Gun can only be called during the Tan Movement phase.", "Error")
		end
	end
end)

-- ==========================================
-- PHASE 1: MOVEMENT
-- ==========================================
Remotes.MoveUnit.OnServerEvent:Connect(function(player, unitModel, targetPos)
	if gameOver or PHASES[currentPhaseIndex] ~= "Movement" then return end
	if not isPlayerTurnOwner(player) then
		logCombat("Wait for your turn — " .. activeFaction .. " is currently active.", "Error")
		return
	end
	if typeof(targetPos) ~= "Vector3" or not unitModel or not unitModel.PrimaryPart then return end
	if unitModel:GetAttribute("Faction") ~= activeFaction then return end
	if unitModel:GetAttribute("HasMoved") or unitModel:GetAttribute("Tripped") then return end

	local unitType = unitModel:GetAttribute("UnitType")
	local stats = UnitData.Units[unitType]
	if not stats then return end

	local moveInches = stats.Move
	if unitModel:GetAttribute("FactionUpgrade") == "Juggernaut" then
		moveInches = 5
	end

	if activeFaction == "Tan" and strategyActive.RunAndGun
		and (unitType == "Rifleman" or unitType == "Support")
		and isNearCommander(unitModel) then
		moveInches += 2
	end

	local startPos = unitModel.PrimaryPart.Position
	local flatTarget = Vector3.new(targetPos.X, startPos.Y, targetPos.Z)
	local cover, inRough, inDangerous = getTerrainAtPosition(flatTarget)

	if inRough and activeFaction ~= "Tan" then
		moveInches = moveInches * 0.5
	end

	local distance = (flatTarget - startPos).Magnitude
	if distance > (moveInches * S) + 0.5 then
		logCombat(unitModel.Name .. " cannot move that far (Max " .. moveInches .. "\").", "Error")
		return
	end

	if inDangerous then
		local dangerRoll = rollD6()
		local tripped = (dangerRoll == 1)
		emitDiceRoll("DANGEROUS TERRAIN", dangerRoll, 2, not tripped)
		if tripped then
			unitModel:SetAttribute("Tripped", true)
			unitModel:SetAttribute("HasMoved", true)
			emitVisualFX("Blast", { Position = flatTarget, RadiusStuds = 3, ColorType = "Danger" })
			logCombat(unitModel.Name .. " tripped on Dangerous Terrain (rolled 1)!", "Miss")
			return
		end
	end

	local newCFrame = CFrame.lookAt(flatTarget, flatTarget + (flatTarget - startPos).Unit)
	if distance < 0.1 then
		newCFrame = unitModel:GetPivot()
	end
	unitModel:PivotTo(newCFrame)
	unitModel:SetAttribute("HasMoved", true)
	unitModel:SetAttribute("InCover", cover)
	emitVisualFX("MoveMarker", { Position = flatTarget, Faction = activeFaction })
	logCombat(string.format("%s moved %.1f\" (Cover: %s).", unitModel.Name, distance / S, cover), "Move")
end)

-- ==========================================
-- PHASE 2: SHOOTING
-- ==========================================
Remotes.ShootUnit.OnServerEvent:Connect(function(player, attackerModel, targetModel)
	if gameOver or PHASES[currentPhaseIndex] ~= "Shooting" then return end
	if not isPlayerTurnOwner(player) then
		logCombat("Wait for your turn — " .. activeFaction .. " is currently active.", "Error")
		return
	end
	if not attackerModel or not targetModel or not attackerModel.PrimaryPart or not targetModel.PrimaryPart then return end
	if attackerModel:GetAttribute("Faction") ~= activeFaction then return end
	if targetModel:GetAttribute("Faction") == activeFaction then return end
	if attackerModel:GetAttribute("HasShot") or attackerModel:GetAttribute("Tripped") or attackerModel:GetAttribute("Panicked") then return end

	local stats = UnitData.Units[attackerModel:GetAttribute("UnitType")]
	if not stats then return end

	local distance = (attackerModel.PrimaryPart.Position - targetModel.PrimaryPart.Position).Magnitude
	if distance > (stats.Range * S) then
		logCombat(attackerModel.Name .. " target out of range (" .. stats.Range .. "\").", "Error")
		return
	end
	if not hasLineOfSight(attackerModel, targetModel) then
		logCombat(attackerModel.Name .. " has no Line of Sight to " .. targetModel.Name .. ".", "Error")
		return
	end

	attackerModel:SetAttribute("HasShot", true)
	local aPos = attackerModel.PrimaryPart.Position
	local tPos = targetModel.PrimaryPart.Position
	attackerModel:PivotTo(CFrame.lookAt(aPos, Vector3.new(tPos.X, aPos.Y, tPos.Z)))

	local shootNeeded = attackerModel:GetAttribute("Concussed") and 6 or stats.Shoot
	local hitRoll = rollD6()
	if hitRoll < shootNeeded and isNearCommander(attackerModel) then
		local reroll = rollD6()
		logCombat(attackerModel.Name .. " missed (" .. hitRoll .. "), Commander Aura re-roll: " .. reroll, "Dice")
		hitRoll = reroll
	end

	local hitSuccess = hitRoll >= shootNeeded
	emitDiceRoll(attackerModel.Name .. " HIT", hitRoll, shootNeeded, hitSuccess)
	emitVisualFX("Tracer", {
		StartPos = aPos + Vector3.new(0, 1.5, 0),
		EndPos = tPos + Vector3.new(0, 1.2, 0),
		Faction = activeFaction,
		Hit = hitSuccess
	})

	if hitSuccess then
		if stats.Blast then
			emitVisualFX("Blast", { Position = tPos, RadiusStuds = 2 * S, ColorType = "Blast" })
		else
			emitVisualFX("Blast", { Position = tPos, RadiusStuds = 2.2, ColorType = "Impact" })
		end

		local casualties = stats.Blast and rollD3() or 1
		local saved = resolveSave(targetModel, stats, attackerModel, false, 0)
		if not saved then
			logCombat(attackerModel.Name .. " eliminated " .. targetModel.Name .. " (Hit " .. hitRoll .. ")!", "Hit")
			eliminateUnitModel(targetModel)
		else
			logCombat(targetModel.Name .. " saved the shot from " .. attackerModel.Name .. "!", "Save")
		end

		if casualties > 1 then
			local extraHits = casualties - 1
			for _, otherUnit in ipairs(unitsFolder:GetChildren()) do
				if extraHits <= 0 then break end
				if otherUnit ~= targetModel and otherUnit.PrimaryPart and otherUnit:GetAttribute("Faction") ~= activeFaction then
					local splashDist = (otherUnit.PrimaryPart.Position - tPos).Magnitude
					if splashDist <= (2 * S) then
						if not resolveSave(otherUnit, stats, attackerModel, false, 0) then
							logCombat("BLAST splashed and eliminated " .. otherUnit.Name .. "!", "Hit")
							eliminateUnitModel(otherUnit)
						end
						extraHits -= 1
					end
				end
			end
		end
	else
		logCombat(attackerModel.Name .. " missed " .. targetModel.Name .. " (rolled " .. hitRoll .. ", needed " .. shootNeeded .. "+).", "Miss")
	end
end)

-- ==========================================
-- PHASE 3: ASSAULT (CHARGE, MELEE & MORALE)
-- ==========================================
Remotes.ChargeUnit.OnServerEvent:Connect(function(player, attackerModel, targetModel)
	if gameOver or PHASES[currentPhaseIndex] ~= "Assault" then return end
	if not isPlayerTurnOwner(player) then
		logCombat("Wait for your turn — " .. activeFaction .. " is currently active.", "Error")
		return
	end
	if not attackerModel or not targetModel or not attackerModel.PrimaryPart or not targetModel.PrimaryPart then return end
	if attackerModel:GetAttribute("Faction") ~= activeFaction then return end
	if targetModel:GetAttribute("Faction") == activeFaction then return end
	if attackerModel:GetAttribute("HasCharged") or attackerModel:GetAttribute("Tripped") or attackerModel:GetAttribute("Panicked") then return end

	local aPos = attackerModel.PrimaryPart.Position
	local tPos = targetModel.PrimaryPart.Position
	local dist = (tPos - aPos).Magnitude
	if dist > (4 * S) then
		logCombat(attackerModel.Name .. " is too far to Charge (Max 4\").", "Error")
		return
	end

	attackerModel:SetAttribute("HasCharged", true)

	local dir = (Vector3.new(tPos.X, aPos.Y, tPos.Z) - aPos)
	if dir.Magnitude > 0.1 then
		local contactPos = Vector3.new(tPos.X, aPos.Y, tPos.Z) - dir.Unit * 2.4
		attackerModel:PivotTo(CFrame.lookAt(contactPos, Vector3.new(tPos.X, aPos.Y, tPos.Z)))
	end
	emitVisualFX("Blast", { Position = tPos, RadiusStuds = 3, ColorType = "Charge" })

	local function resolveMeleeStrike(striker, defender)
		local sStats = UnitData.Units[striker:GetAttribute("UnitType")]
		local meleeType = striker:GetAttribute("MeleeWeapon") or "None"
		local meleeData = UnitData.MeleeUpgrades[meleeType]

		local needed = striker:GetAttribute("Concussed") and 6 or sStats.Shoot
		local roll = rollD6()
		if roll < needed and isNearCommander(striker) then
			roll = rollD6()
		end

		local strikeHit = roll >= needed
		emitDiceRoll(striker.Name .. " MELEE", roll, needed, strikeHit)

		if not strikeHit then
			return false, false
		end

		if meleeData and meleeData.Concussive then
			defender:SetAttribute("Concussed", true)
		end

		local wounds = (meleeData and meleeData.CritDoubleWound and roll == 6) and 2 or 1
		local penalty = (meleeData and meleeData.SavePenalty) or 0

		for _ = 1, wounds do
			local saved = resolveSave(defender, sStats, striker, true, penalty)
			if not saved then
				return true, true
			end
		end
		return true, false
	end

	local _, defenderKilled = resolveMeleeStrike(attackerModel, targetModel)
	local _, attackerKilled = resolveMeleeStrike(targetModel, attackerModel)

	if defenderKilled then
		logCombat("MELEE: " .. attackerModel.Name .. " cut down " .. targetModel.Name .. "!", "Hit")
		eliminateUnitModel(targetModel)
	end
	if attackerKilled then
		logCombat("MELEE: " .. targetModel.Name .. " struck down " .. attackerModel.Name .. "!", "Hit")
		eliminateUnitModel(attackerModel)
	end

	if not defenderKilled and not attackerKilled then
		logCombat("MELEE: " .. attackerModel.Name .. " and " .. targetModel.Name .. " traded blows—both survived!", "Save")
	elseif defenderKilled and not attackerKilled then
		local defenderFaction = (activeFaction == "Green") and "Tan" or "Green"
		for _, ally in ipairs(unitsFolder:GetChildren()) do
			if ally.PrimaryPart and ally:GetAttribute("Faction") == defenderFaction then
				if (ally.PrimaryPart.Position - tPos).Magnitude <= (3 * S) then
					local moraleRoll = rollD6()
					local panicked = moraleRoll < 2
					emitDiceRoll("MORALE CHECK", moraleRoll, 2, not panicked)
					if panicked then
						local retreatZ = (defenderFaction == "Green") and (6 * S) or (-6 * S)
						local cur = ally.PrimaryPart.Position
						ally:PivotTo(CFrame.new(cur.X, cur.Y, cur.Z + retreatZ))
						ally:SetAttribute("Panicked", true)
						logCombat("MORALE: " .. ally.Name .. " panicked and Fell Back 6\"!", "Miss")
					end
					break
				end
			end
		end
	end
end)

-- ==========================================
-- OBJECTIVES, TURN PROGRESSION & REMATCH
-- ==========================================
local function scoreObjectives()
	if currentRound < 2 then return end

	for _, obj in ipairs(objectivesFolder:GetChildren()) do
		if obj:IsA("BasePart") then
			local greenCount, tanCount = 0, 0
			for _, unit in ipairs(unitsFolder:GetChildren()) do
				if unit.PrimaryPart then
					local dist = (unit.PrimaryPart.Position - obj.Position).Magnitude
					if dist <= (3 * S) then
						if unit:GetAttribute("Faction") == "Green" then
							greenCount += 1
						else
							tanCount += 1
						end
					end
				end
			end

			if greenCount > tanCount then
				victoryPoints.Green += 1
			elseif tanCount > greenCount then
				victoryPoints.Tan += 1
			end
		end
	end
	logCombat(string.format("Round %d Objectives — Green: %d VP | Tan: %d VP", currentRound, victoryPoints.Green, victoryPoints.Tan), "Strategy")
end

Remotes.EndPhase.OnServerEvent:Connect(function(player)
	if gameOver then return end
	if not isPlayerTurnOwner(player) then
		logCombat("Only " .. activeFaction .. " can end the current phase.", "Error")
		return
	end

	if PHASES[currentPhaseIndex] == "Shooting" then
		strategyActive.HoldTheLine = false
	end

	currentPhaseIndex += 1
	if currentPhaseIndex > #PHASES then
		currentPhaseIndex = 1
		strategyActive.RunAndGun = false

		if activeFaction == "Green" then
			activeFaction = "Tan"
			resetFactionTurnFlags("Tan")
		else
			activeFaction = "Green"
			scoreObjectives()
			currentRound += 1
			if currentRound > 5 then
				gameOver = true
				currentRound = 5
				matchWinner = (victoryPoints.Green > victoryPoints.Tan) and "THE GREEN REPUBLIC"
					or (victoryPoints.Tan > victoryPoints.Green) and "THE TAN EMPIRE"
					or "DRAW"
				logCombat(string.format("GAME OVER! Winner: %s (Green %d - Tan %d)", matchWinner, victoryPoints.Green, victoryPoints.Tan), "Strategy")
			else
				resetFactionTurnFlags("Green")
			end
		end
	end

	if currentRound == 2 and PHASES[currentPhaseIndex] == "Shooting" then
		deployRoundTwoSaboteurs()
	end

	syncGameState()
	if not gameOver then
		logCombat(string.format("Round %d | %s — %s Phase", currentRound, activeFaction, PHASES[currentPhaseIndex]), "Phase")
	end
end)

local function getDefaultStarterSquad()
	return {
		{ UnitType = "VehicleCommander", Melee = "None" },
		{ UnitType = "HeavyWeapon", Melee = "None" },
		{ UnitType = "Support", Melee = "None" },
		{ UnitType = "Rifleman", Melee = "Bayonet" },
		{ UnitType = "Rifleman", Melee = "None" },
		{ UnitType = "Rifleman", Melee = "None" }
	}
end

local function startFreshMatch(player, faction)
	currentRound = 1
	currentPhaseIndex = 1
	activeFaction = faction
	victoryPoints = { Green = 0, Tan = 0 }
	matchWinner = ""
	gameOver = false
	pendingSaboteurs = {}
	saboteursDeployed = false
	fallenPool = { Green = {}, Tan = {} }
	strategyUsed = { Green = false, Tan = false }
	strategyActive = { HoldTheLine = false, RunAndGun = false }

	factionControllers[faction] = player.UserId
	player:SetAttribute("Faction", faction)

	local saved = playerRosters[player.UserId]
	local unitsToSpawn = (saved and saved.Faction == faction) and saved.Units or getDefaultStarterSquad()
	spawnRosterForFaction(faction, unitsToSpawn, player.Name)

	local otherFaction = (faction == "Green") and "Tan" or "Green"
	local otherControlledByHuman = (factionControllers[otherFaction] ~= nil and factionControllers[otherFaction] ~= player.UserId)
	if not otherControlledByHuman then
		spawnRosterForFaction(otherFaction, getDefaultStarterSquad(), "AI_Test")
	end

	syncGameState()
	logCombat(string.format("NEW MATCH: %s commands %s! Round 1 | %s — Movement Phase", player.Name, faction, faction), "Phase")
end

Remotes.RequestRematch.OnServerEvent:Connect(function(player)
	local faction = player:GetAttribute("Faction")
	if faction ~= "Green" and faction ~= "Tan" then
		faction = "Green"
	end
	startFreshMatch(player, faction)
end)

Remotes.SelectFaction.OnServerEvent:Connect(function(player, faction)
	if faction ~= "Green" and faction ~= "Tan" then return end
	startFreshMatch(player, faction)
end)

Remotes.SubmitRoster.OnServerEvent:Connect(function(player, faction, submittedRoster)
	if faction ~= "Green" and faction ~= "Tan" then return end
	if type(submittedRoster) ~= "table" or #submittedRoster == 0 then return end

	local totalCost = 0
	local validatedUnits = {}

	for _, entry in ipairs(submittedRoster) do
		local unitStats = UnitData.Units[entry.UnitType]
		if not unitStats then return end

		local cost = unitStats.Cost
		local melee = "None"
		if entry.Melee and entry.Melee ~= "None" then
			if (entry.UnitType == "Rifleman" or entry.UnitType == "Support") and UnitData.MeleeUpgrades[entry.Melee] then
				melee = entry.Melee
				cost += UnitData.MeleeUpgrades[melee].Cost
			else
				return
			end
		end

		local factionUpg = nil
		if entry.FactionUpgrade then
			local upgData = UnitData.FactionUpgrades[entry.FactionUpgrade]
			if upgData and upgData.Faction == faction and upgData.AllowedUnits[entry.UnitType] then
				factionUpg = entry.FactionUpgrade
				cost += upgData.Cost
			else
				return
			end
		end

		totalCost += cost
		if totalCost > UnitData.BUDGET then return end

		table.insert(validatedUnits, {
			UnitType = entry.UnitType,
			Melee = melee,
			FactionUpgrade = factionUpg
		})
	end

	player:SetAttribute("Faction", faction)
	playerRosters[player.UserId] = {
		Faction = faction,
		Units = validatedUnits,
		TotalPoints = totalCost
	}

	logCombat(string.format("%s locked in a %d-pt %s army (%d models).", player.Name, totalCost, faction, #validatedUnits), "Strategy")
end)
