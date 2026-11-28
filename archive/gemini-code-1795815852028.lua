local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UnitData = require(ReplicatedStorage:WaitForChild("UnitData"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local S = UnitData.STUDS_PER_INCH
local PHASES = { "Movement", "Shooting", "Assault" }

local currentRound = 1
local currentPhaseIndex = 1
local activeFaction = "Green"
local victoryPoints = { Green = 0, Tan = 0 }

-- Helper: Roll a d6
local function rollD6()
	return math.random(1, 6)
end

-- Helper: Roll a d3 for Blast Rule (1-2 = 1, 3-4 = 2, 5-6 = 3)
local function rollD3()
	return math.ceil(rollD6() / 2)
end

-- Check True Eye-Level Line of Sight
local function hasLineOfSight(attackerModel, targetModel)
	local origin = attackerModel.PrimaryPart.Position + Vector3.new(0, 1.5, 0)
	local targetPos = targetModel.PrimaryPart.Position + Vector3.new(0, 1.5, 0)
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

-- Check if shooter is behind a Vehicle's rear bumper
local function isRearShot(attackerModel, targetModel)
	local targetForward = targetModel.PrimaryPart.CFrame.LookVector
	local dirToAttacker = (attackerModel.PrimaryPart.Position - targetModel.PrimaryPart.Position).Unit
	-- Dot product < -0.5 means the attacker is squarely behind the target
	return targetForward:Dot(dirToAttacker) < -0.5
end

-- Resolve Cover & Saves
local function resolveSave(targetModel, attackerStats, attackerModel)
	local targetStats = UnitData.Units[targetModel:GetAttribute("UnitType")]
	local targetFaction = targetModel:GetAttribute("Faction")
	local saveNeeded = targetStats.Save

	-- Vehicle Rear Armor Rule
	if targetStats.HasFacing and isRearShot(attackerModel, targetModel) then
		saveNeeded = 5
	end

	-- Cover Modifiers
	local coverType = targetModel:GetAttribute("InCover") -- Set during movement
	local coverBonus = 0

	if coverType == "Light" then
		-- Green Republic "Dug In" Passive: Light Cover = Heavy Cover (+2)
		coverBonus = (targetFaction == "Green") and 2 or 1
	elseif coverType == "Heavy" then
		if not attackerStats.ArmorPiercing then
			coverBonus = 2
		end
	end

	local roll = rollD6()
	local total = roll + coverBonus
	return total >= saveNeeded
end

-- Handle Shooting Phase Remote
Remotes.ShootUnit.OnServerEvent:Connect(function(player, attackerModel, targetModel)
	if PHASES[currentPhaseIndex] ~= "Shooting" then return end
	if attackerModel:GetAttribute("Faction") ~= activeFaction then return end

	local stats = UnitData.Units[attackerModel:GetAttribute("UnitType")]
	local distance = (attackerModel.PrimaryPart.Position - targetModel.PrimaryPart.Position).Magnitude

	-- Range & Line of Sight Check
	if distance > (stats.Range * S) then return end
	if not hasLineOfSight(attackerModel, targetModel) then return end

	-- Roll to Hit
	local hitRoll = rollD6()
	if hitRoll >= stats.Shoot then
		local casualties = stats.Blast and rollD3() or 1
		
		-- Apply hit to primary target
		if not resolveSave(targetModel, stats, attackerModel) then
			targetModel:Destroy()
		end

		-- Blast Rule: Splash to nearby models within 2"
		if casualties > 1 then
			local extraHits = casualties - 1
			for _, otherUnit in ipairs(workspace.Units:GetChildren()) do
				if extraHits <= 0 then break end
				if otherUnit ~= targetModel and otherUnit:GetAttribute("Faction") ~= activeFaction then
					local splashDist = (otherUnit.PrimaryPart.Position - targetModel.PrimaryPart.Position).Magnitude
					if splashDist <= (2 * S) then
						if not resolveSave(otherUnit, stats, attackerModel) then
							otherUnit:Destroy()
						end
						extraHits -= 1
					end
				end
			end
		end
	end
end)

-- Score Objectives at End of Round (Rounds 2-5)
local function scoreObjectives()
	if currentRound < 2 then return end

	for _, obj in ipairs(workspace.Objectives:GetChildren()) do
		local greenCount, tanCount = 0, 0
		for _, unit in ipairs(workspace.Units:GetChildren()) do
			local dist = (unit.PrimaryPart.Position - obj.Position).Magnitude
			if dist <= (3 * S) then
				if unit:GetAttribute("Faction") == "Green" then
					greenCount += 1
				else
					tanCount += 1
				end
			end
		end

		if greenCount > tanCount then
			victoryPoints.Green += 1
		elseif tanCount > greenCount then
			victoryPoints.Tan += 1
		end
	end
	print("Round " .. currentRound .. " VPs — Green: " .. victoryPoints.Green .. " | Tan: " .. victoryPoints.Tan)
end

-- Advance Phases & Turns
Remotes.EndPhase.OnServerEvent:Connect(function(player)
	currentPhaseIndex += 1
	if currentPhaseIndex > #PHASES then
		currentPhaseIndex = 1
		if activeFaction == "Green" then
			activeFaction = "Tan"
		else
			activeFaction = "Green"
			scoreObjectives()
			currentRound += 1
			if currentRound > 5 then
				print("GAME OVER! Final Score — Green: " .. victoryPoints.Green .. " | Tan: " .. victoryPoints.Tan)
			end
		end
	end
	print("Active Faction: " .. activeFaction .. " | Phase: " .. PHASES[currentPhaseIndex])
end)
