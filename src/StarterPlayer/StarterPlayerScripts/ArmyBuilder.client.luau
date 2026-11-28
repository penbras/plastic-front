local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local UnitData = require(ReplicatedStorage:WaitForChild("UnitData"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local SubmitRosterEvent = Remotes:WaitForChild("SubmitRoster")

local COLORS = {
	DarkBg = Color3.fromRGB(18, 20, 17),
	PanelBg = Color3.fromRGB(28, 32, 26),
	CardBg = Color3.fromRGB(36, 41, 33),
	Border = Color3.fromRGB(90, 98, 82),
	AccentRed = Color3.fromRGB(185, 38, 32),
	GreenFaction = Color3.fromRGB(64, 102, 54),
	TanFaction = Color3.fromRGB(178, 146, 92),
	TextMain = Color3.fromRGB(242, 238, 224),
	TextMuted = Color3.fromRGB(175, 178, 165)
}

local UNIT_ORDER = { "Rifleman", "Support", "HeavyWeapon", "VehicleCommander" }
local UNIT_LABELS = {
	Rifleman = { Name = "Rifleman / Scout", Desc = "Move 9\" | Shoot 4+ | Save 5+ | Range 12\"" },
	Support = { Name = "Support (Medic / Radio)", Desc = "Move 9\" | Shoot 5+ | Save 5+ | Range 12\"" },
	HeavyWeapon = { Name = "Heavy Weapon", Desc = "Move 6\" | Shoot 3+ | Save 6+ | Range 24\" | AP & Blast" },
	VehicleCommander = { Name = "Vehicle / Commander", Desc = "Move 12\" | Shoot 3+ | Save 4+ | Range 24\" | Aura & Blast" }
}
local MELEE_CYCLE = { "None", "Bayonet", "Shovel", "RifleButt" }

local selectedFaction = "Green"
local roster = {}

local builderGui = Instance.new("ScreenGui")
builderGui.Name = "PlasticFrontArmyBuilder"
builderGui.IgnoreGuiInset = true
builderGui.DisplayOrder = 50
builderGui.ResetOnSpawn = false
builderGui.Enabled = false
builderGui.Parent = playerGui

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(8, 10, 8)
backdrop.BackgroundTransparency = 0.25
backdrop.Parent = builderGui

local window = Instance.new("Frame")
window.Size = UDim2.new(0, 920, 0, 560)
window.Position = UDim2.new(0.5, -460, 0.5, -280)
window.BackgroundColor3 = COLORS.DarkBg
window.Parent = backdrop
Instance.new("UICorner", window).CornerRadius = UDim.new(0, 8)
local winStroke = Instance.new("UIStroke", window)
winStroke.Color = COLORS.Border
winStroke.Thickness = 2

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 74)
header.BackgroundColor3 = COLORS.PanelBg
header.BorderSizePixel = 0
header.Parent = window
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 290, 0, 34)
title.Position = UDim2.new(0, 20, 0, 8)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextSize = 22
title.TextColor3 = COLORS.TextMain
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "ARMY BUILDER (200 PTS)"
title.Parent = header

local greenTab = Instance.new("TextButton")
greenTab.Size = UDim2.new(0, 145, 0, 28)
greenTab.Position = UDim2.new(0, 20, 0, 40)
greenTab.BackgroundColor3 = COLORS.GreenFaction
greenTab.Font = Enum.Font.GothamBold
greenTab.TextSize = 13
greenTab.TextColor3 = COLORS.TextMain
greenTab.Text = "GREEN REPUBLIC"
greenTab.Parent = header
Instance.new("UICorner", greenTab).CornerRadius = UDim.new(0, 4)

local tanTab = Instance.new("TextButton")
tanTab.Size = UDim2.new(0, 135, 0, 28)
tanTab.Position = UDim2.new(0, 173, 0, 40)
tanTab.BackgroundColor3 = COLORS.CardBg
tanTab.Font = Enum.Font.GothamBold
tanTab.TextSize = 13
tanTab.TextColor3 = COLORS.TextMuted
tanTab.Text = "TAN EMPIRE"
tanTab.Parent = header
Instance.new("UICorner", tanTab).CornerRadius = UDim.new(0, 4)

local pointsLabel = Instance.new("TextLabel")
pointsLabel.Size = UDim2.new(0, 280, 0, 26)
pointsLabel.Position = UDim2.new(1, -350, 0, 10)
pointsLabel.BackgroundTransparency = 1
pointsLabel.Font = Enum.Font.GothamBlack
pointsLabel.TextSize = 18
pointsLabel.TextColor3 = COLORS.TextMain
pointsLabel.TextXAlignment = Enum.TextXAlignment.Right
pointsLabel.Text = "0 / 200 PTS  (0 Models)"
pointsLabel.Parent = header

local barTrack = Instance.new("Frame")
barTrack.Size = UDim2.new(0, 280, 0, 12)
barTrack.Position = UDim2.new(1, -350, 0, 42)
barTrack.BackgroundColor3 = COLORS.DarkBg
barTrack.BorderSizePixel = 0
barTrack.Parent = header
Instance.new("UICorner", barTrack).CornerRadius = UDim.new(0, 4)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = COLORS.GreenFaction
barFill.BorderSizePixel = 0
barFill.Parent = barTrack
Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 4)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 38, 0, 38)
closeBtn.Position = UDim2.new(1, -52, 0, 18)
closeBtn.BackgroundColor3 = COLORS.AccentRed
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextSize = 18
closeBtn.TextColor3 = COLORS.TextMain
closeBtn.Text = "X"
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)

local leftPanel = Instance.new("Frame")
leftPanel.Size = UDim2.new(0, 500, 1, -142)
leftPanel.Position = UDim2.new(0, 18, 0, 86)
leftPanel.BackgroundTransparency = 1
leftPanel.Parent = window

local leftLayout = Instance.new("UIListLayout")
leftLayout.Padding = UDim.new(0, 10)
leftLayout.Parent = leftPanel

local rightPanel = Instance.new("Frame")
rightPanel.Size = UDim2.new(0, 370, 1, -142)
rightPanel.Position = UDim2.new(1, -388, 0, 86)
rightPanel.BackgroundColor3 = COLORS.PanelBg
rightPanel.Parent = window
Instance.new("UICorner", rightPanel).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", rightPanel).Color = COLORS.Border

local rosterTitle = Instance.new("TextLabel")
rosterTitle.Size = UDim2.new(1, -20, 0, 32)
rosterTitle.Position = UDim2.new(0, 10, 0, 4)
rosterTitle.BackgroundTransparency = 1
rosterTitle.Font = Enum.Font.GothamBlack
rosterTitle.TextSize = 14
rosterTitle.TextColor3 = COLORS.TextMuted
rosterTitle.TextXAlignment = Enum.TextXAlignment.Left
rosterTitle.Text = "ACTIVE PLATOON ROSTER"
rosterTitle.Parent = rightPanel

local rosterScroll = Instance.new("ScrollingFrame")
rosterScroll.Size = UDim2.new(1, -16, 1, -44)
rosterScroll.Position = UDim2.new(0, 8, 0, 36)
rosterScroll.BackgroundTransparency = 1
rosterScroll.BorderSizePixel = 0
rosterScroll.ScrollBarThickness = 6
rosterScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
rosterScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
rosterScroll.Parent = rightPanel

local rosterLayout = Instance.new("UIListLayout")
rosterLayout.Padding = UDim.new(0, 6)
rosterLayout.Parent = rosterScroll

local footer = Instance.new("Frame")
footer.Size = UDim2.new(1, -36, 0, 42)
footer.Position = UDim2.new(0, 18, 1, -50)
footer.BackgroundTransparency = 1
footer.Parent = window

local function makeFooterBtn(text, xPos, width, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, width, 1, 0)
	b.Position = UDim2.new(0, xPos, 0, 0)
	b.BackgroundColor3 = color
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = COLORS.TextMain
	b.Text = text
	b.Parent = footer
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
	return b
end

local mechBtn = makeFooterBtn("PRESET: MECHANIZED (200)", 0, 195, COLORS.CardBg)
local swarmBtn = makeFooterBtn("PRESET: GRUNT SWARM (200)", 205, 200, COLORS.CardBg)
local clearBtn = makeFooterBtn("CLEAR ALL", 415, 95, COLORS.CardBg)

local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(0, 240, 1, 0)
saveBtn.Position = UDim2.new(1, -240, 0, 0)
saveBtn.BackgroundColor3 = COLORS.AccentRed
saveBtn.Font = Enum.Font.GothamBlack
saveBtn.TextSize = 15
saveBtn.TextColor3 = COLORS.TextMain
saveBtn.Text = "LOCK & SAVE ROSTER"
saveBtn.Parent = footer
Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 4)

local function getTotalPoints()
	local total = 0
	for _, entry in ipairs(roster) do total += entry.Cost end
	return total
end

local function calculateUnitCost(unitType, melee, factionUpgrade)
	local cost = UnitData.Units[unitType].Cost
	if melee and melee ~= "None" then cost += UnitData.MeleeUpgrades[melee].Cost end
	if factionUpgrade and UnitData.FactionUpgrades[factionUpgrade] then cost += UnitData.FactionUpgrades[factionUpgrade].Cost end
	return cost
end

local function refreshUI()
	local totalPts = getTotalPoints()
	pointsLabel.Text = string.format("%d / %d PTS  (%d Models)", totalPts, UnitData.BUDGET, #roster)

	local fillRatio = math.clamp(totalPts / UnitData.BUDGET, 0, 1)
	local barColor = (selectedFaction == "Green") and COLORS.GreenFaction or COLORS.TanFaction
	TweenService:Create(barFill, TweenInfo.new(0.2), {
		Size = UDim2.new(fillRatio, 0, 1, 0),
		BackgroundColor3 = barColor
	}):Play()

	for _, child in ipairs(rosterScroll:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	for index, entry in ipairs(roster) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 36)
		row.BackgroundColor3 = COLORS.CardBg
		row.Parent = rosterScroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

		local extras = {}
		if entry.Melee and entry.Melee ~= "None" then table.insert(extras, entry.Melee) end
		if entry.FactionUpgrade then table.insert(extras, entry.FactionUpgrade) end
		local extraStr = (#extras > 0) and (" [" .. table.concat(extras, ", ") .. "]") or ""

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -92, 1, 0)
		lbl.Position = UDim2.new(0, 10, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextSize = 13
		lbl.TextColor3 = COLORS.TextMain
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Text = UNIT_LABELS[entry.UnitType].Name .. extraStr
		lbl.Parent = row

		local costLbl = Instance.new("TextLabel")
		costLbl.Size = UDim2.new(0, 46, 1, 0)
		costLbl.Position = UDim2.new(1, -80, 0, 0)
		costLbl.BackgroundTransparency = 1
		costLbl.Font = Enum.Font.GothamBold
		costLbl.TextSize = 13
		costLbl.TextColor3 = COLORS.TextMuted
		costLbl.Text = entry.Cost .. " pts"
		costLbl.Parent = row

		local remBtn = Instance.new("TextButton")
		remBtn.Size = UDim2.new(0, 26, 0, 24)
		remBtn.Position = UDim2.new(1, -30, 0.5, -12)
		remBtn.BackgroundColor3 = COLORS.AccentRed
		remBtn.Font = Enum.Font.GothamBold
		remBtn.TextSize = 12
		remBtn.TextColor3 = COLORS.TextMain
		remBtn.Text = "-"
		remBtn.Parent = row
		Instance.new("UICorner", remBtn).CornerRadius = UDim.new(0, 4)

		remBtn.MouseButton1Click:Connect(function()
			table.remove(roster, index)
			refreshUI()
		end)
	end
end

local refreshCardUpgrades = {}

for _, unitKey in ipairs(UNIT_ORDER) do
	local stats = UnitData.Units[unitKey]
	local canMelee = (unitKey == "Rifleman" or unitKey == "Support")

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 96)
	card.BackgroundColor3 = COLORS.PanelBg
	card.Parent = leftPanel
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", card).Color = COLORS.Border

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, -130, 0, 24)
	nameLbl.Position = UDim2.new(0, 14, 0, 8)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Font = Enum.Font.GothamBlack
	nameLbl.TextSize = 16
	nameLbl.TextColor3 = COLORS.TextMain
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.Text = string.format("%s (%d PTS)", UNIT_LABELS[unitKey].Name, stats.Cost)
	nameLbl.Parent = card

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.new(1, -130, 0, 20)
	descLbl.Position = UDim2.new(0, 14, 0, 32)
	descLbl.BackgroundTransparency = 1
	descLbl.Font = Enum.Font.Code
	descLbl.TextSize = 12
	descLbl.TextColor3 = COLORS.TextMuted
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.Text = UNIT_LABELS[unitKey].Desc
	descLbl.Parent = card

	local meleeIndex = 1
	local useFactionUpgrade = false

	if canMelee then
		local meleeBtn = Instance.new("TextButton")
		meleeBtn.Size = UDim2.new(0, 165, 0, 28)
		meleeBtn.Position = UDim2.new(0, 14, 1, -36)
		meleeBtn.BackgroundColor3 = COLORS.CardBg
		meleeBtn.Font = Enum.Font.GothamBold
		meleeBtn.TextSize = 12
		meleeBtn.TextColor3 = COLORS.TextMain
		meleeBtn.Text = "MELEE: NONE"
		meleeBtn.Parent = card
		Instance.new("UICorner", meleeBtn).CornerRadius = UDim.new(0, 4)

		meleeBtn.MouseButton1Click:Connect(function()
			meleeIndex = (meleeIndex % #MELEE_CYCLE) + 1
			local choice = MELEE_CYCLE[meleeIndex]
			meleeBtn.Text = (choice == "None") and "MELEE: NONE" or ("MELEE: " .. string.upper(choice) .. " (+2)")
		end)
	end

	local specialBtn = Instance.new("TextButton")
	specialBtn.Size = UDim2.new(0, 180, 0, 28)
	specialBtn.Position = UDim2.new(0, canMelee and 188 or 14, 1, -36)
	specialBtn.BackgroundColor3 = COLORS.CardBg
	specialBtn.Font = Enum.Font.GothamBold
	specialBtn.TextSize = 12
	specialBtn.TextColor3 = COLORS.TextMain
	specialBtn.Visible = false
	specialBtn.Parent = card
	Instance.new("UICorner", specialBtn).CornerRadius = UDim.new(0, 4)

	local function getEligibleFactionUpgrade()
		if selectedFaction == "Green" and unitKey == "HeavyWeapon" then
			return "Juggernaut"
		elseif selectedFaction == "Tan" and unitKey == "Rifleman" then
			return "Saboteur"
		end
		return nil
	end

	local function updateSpecialButton()
		local upg = getEligibleFactionUpgrade()
		if upg then
			specialBtn.Visible = true
			local cost = UnitData.FactionUpgrades[upg].Cost
			specialBtn.Text = (useFactionUpgrade and "[X] " or "[ ] ") .. string.upper(upg) .. " (+" .. cost .. ")"
			specialBtn.BackgroundColor3 = useFactionUpgrade
				and ((selectedFaction == "Green") and COLORS.GreenFaction or COLORS.TanFaction)
				or COLORS.CardBg
		else
			useFactionUpgrade = false
			specialBtn.Visible = false
		end
	end

	specialBtn.MouseButton1Click:Connect(function()
		useFactionUpgrade = not useFactionUpgrade
		updateSpecialButton()
	end)

	table.insert(refreshCardUpgrades, updateSpecialButton)
	updateSpecialButton()

	local addBtn = Instance.new("TextButton")
	addBtn.Size = UDim2.new(0, 100, 0, 46)
	addBtn.Position = UDim2.new(1, -114, 0.5, -23)
	addBtn.BackgroundColor3 = COLORS.GreenFaction
	addBtn.Font = Enum.Font.GothamBlack
	addBtn.TextSize = 14
	addBtn.TextColor3 = COLORS.TextMain
	addBtn.Text = "+ RECRUIT"
	addBtn.Parent = card
	Instance.new("UICorner", addBtn).CornerRadius = UDim.new(0, 4)

	addBtn.MouseButton1Click:Connect(function()
		local meleeChoice = canMelee and MELEE_CYCLE[meleeIndex] or "None"
		local factionUpg = useFactionUpgrade and getEligibleFactionUpgrade() or nil
		local unitCost = calculateUnitCost(unitKey, meleeChoice, factionUpg)

		if getTotalPoints() + unitCost > UnitData.BUDGET then
			addBtn.Text = "OVER 200!"
			addBtn.BackgroundColor3 = COLORS.AccentRed
			task.delay(0.8, function()
				addBtn.Text = "+ RECRUIT"
				addBtn.BackgroundColor3 = COLORS.GreenFaction
			end)
			return
		end

		table.insert(roster, {
			UnitType = unitKey,
			Melee = meleeChoice,
			FactionUpgrade = factionUpg,
			Cost = unitCost
		})
		refreshUI()
	end)
end

local function setFaction(faction)
	selectedFaction = faction
	greenTab.BackgroundColor3 = (faction == "Green") and COLORS.GreenFaction or COLORS.CardBg
	greenTab.TextColor3 = (faction == "Green") and COLORS.TextMain or COLORS.TextMuted
	tanTab.BackgroundColor3 = (faction == "Tan") and COLORS.TanFaction or COLORS.CardBg
	tanTab.TextColor3 = (faction == "Tan") and COLORS.TextMain or COLORS.TextMuted

	for _, entry in ipairs(roster) do
		if entry.FactionUpgrade then
			local upgData = UnitData.FactionUpgrades[entry.FactionUpgrade]
			if upgData.Faction ~= faction then
				entry.FactionUpgrade = nil
				entry.Cost = calculateUnitCost(entry.UnitType, entry.Melee, nil)
			end
		end
	end

	for _, fn in ipairs(refreshCardUpgrades) do fn() end
	refreshUI()
end

greenTab.MouseButton1Click:Connect(function() setFaction("Green") end)
tanTab.MouseButton1Click:Connect(function() setFaction("Tan") end)

local function addBatch(unitType, count)
	for _ = 1, count do
		table.insert(roster, {
			UnitType = unitType,
			Melee = "None",
			FactionUpgrade = nil,
			Cost = UnitData.Units[unitType].Cost
		})
	end
end

mechBtn.MouseButton1Click:Connect(function()
	roster = {}
	addBatch("VehicleCommander", 2)
	addBatch("HeavyWeapon", 4)
	addBatch("Support", 4)
	addBatch("Rifleman", 10)
	refreshUI()
end)

swarmBtn.MouseButton1Click:Connect(function()
	roster = {}
	addBatch("VehicleCommander", 1)
	addBatch("HeavyWeapon", 2)
	addBatch("Rifleman", 29)
	refreshUI()
end)

clearBtn.MouseButton1Click:Connect(function()
	roster = {}
	refreshUI()
end)

saveBtn.MouseButton1Click:Connect(function()
	if #roster == 0 then
		saveBtn.Text = "ADD UNITS FIRST!"
		task.delay(1.2, function() saveBtn.Text = "LOCK & SAVE ROSTER" end)
		return
	end

	SubmitRosterEvent:FireServer(selectedFaction, roster)
	saveBtn.Text = "ROSTER SAVED!"
	task.delay(0.8, function()
		saveBtn.Text = "LOCK & SAVE ROSTER"
		builderGui.Enabled = false
		player:SetAttribute("OpenArmyBuilder", false)
	end)
end)

closeBtn.MouseButton1Click:Connect(function()
	builderGui.Enabled = false
	player:SetAttribute("OpenArmyBuilder", false)
end)

player:GetAttributeChangedSignal("OpenArmyBuilder"):Connect(function()
	if player:GetAttribute("OpenArmyBuilder") == true then
		builderGui.Enabled = true
		refreshUI()
	end
end)
