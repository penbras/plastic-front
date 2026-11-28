local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local SelectFactionEvent = Remotes:WaitForChild("SelectFaction")

local COVER_IMAGE_ID = "rbxassetid://77868974792236" -- Paste your uploaded cover ID here

if not player:GetAttribute("LoadingComplete") then
	player:GetAttributeChangedSignal("LoadingComplete"):Wait()
end

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
end)

local COLORS = {
	DarkBg = Color3.fromRGB(18, 20, 17),
	PanelBg = Color3.fromRGB(26, 30, 24),
	Border = Color3.fromRGB(90, 98, 82),
	AccentRed = Color3.fromRGB(185, 38, 32),
	GreenFaction = Color3.fromRGB(64, 102, 54),
	TanFaction = Color3.fromRGB(178, 146, 92),
	TextMain = Color3.fromRGB(242, 238, 224),
	TextMuted = Color3.fromRGB(175, 178, 165)
}

local menuGui = Instance.new("ScreenGui")
menuGui.Name = "PlasticFrontMainMenu"
menuGui.IgnoreGuiInset = true
menuGui.ResetOnSpawn = false
menuGui.Parent = playerGui

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = COLORS.DarkBg
backdrop.BorderSizePixel = 0
backdrop.ZIndex = 0
backdrop.Parent = menuGui

-- Cover art sits to the right of the menu and is never cropped
local bgImage = Instance.new("ImageLabel")
bgImage.Position = UDim2.new(0, 400, 0, 0)
bgImage.Size = UDim2.new(1, -420, 1, 0)
bgImage.BackgroundTransparency = 1
bgImage.Image = COVER_IMAGE_ID
bgImage.ScaleType = Enum.ScaleType.Fit
bgImage.Parent = menuGui

local vignette = Instance.new("Frame")
vignette.Size = UDim2.fromScale(1, 1)
vignette.BackgroundColor3 = Color3.fromRGB(10, 12, 10)
vignette.BorderSizePixel = 0
vignette.Parent = menuGui

local vigGradient = Instance.new("UIGradient")
vigGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.12),
	NumberSequenceKeypoint.new(0.45, 0.45),
	NumberSequenceKeypoint.new(1, 0.8)
})
vigGradient.Parent = vignette

local function createTacticalButton(parent, text, accentColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 52)
	btn.BackgroundColor3 = COLORS.PanelBg
	btn.BackgroundTransparency = 0.15
	btn.AutoButtonColor = false
	btn.Font = Enum.Font.GothamBlack
	btn.TextSize = 18
	btn.TextColor3 = COLORS.TextMain
	btn.Text = "   " .. text
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Parent = parent

	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Color = COLORS.Border
	stroke.Thickness = 1.5

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 6, 1, 0)
	bar.BackgroundColor3 = accentColor or COLORS.AccentRed
	bar.BorderSizePixel = 0
	bar.Parent = btn

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = accentColor or COLORS.AccentRed }):Play()
		TweenService:Create(stroke, TweenInfo.new(0.15), { Color = COLORS.TextMain }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = COLORS.PanelBg }):Play()
		TweenService:Create(stroke, TweenInfo.new(0.15), { Color = COLORS.Border }):Play()
	end)
	return btn
end

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 340, 1, 0)
sidebar.Position = UDim2.new(0, 48, 0, 0)
sidebar.BackgroundTransparency = 1
sidebar.Parent = menuGui

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 64)
titleLabel.Position = UDim2.new(0, 0, 0.14, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 44
titleLabel.TextColor3 = COLORS.TextMain
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "PLASTIC"
titleLabel.Parent = sidebar

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Size = UDim2.new(1, 0, 0, 54)
subtitleLabel.Position = UDim2.new(0, 0, 0.14, 44)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Font = Enum.Font.GothamBlack
subtitleLabel.TextSize = 44
subtitleLabel.TextColor3 = COLORS.AccentRed
subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
subtitleLabel.Text = "FRONT"
subtitleLabel.Parent = sidebar

local tagline = Instance.new("TextLabel")
tagline.Size = UDim2.new(1, 0, 0, 24)
tagline.Position = UDim2.new(0, 0, 0.14, 102)
tagline.BackgroundTransparency = 1
tagline.Font = Enum.Font.Code
tagline.TextSize = 14
tagline.TextColor3 = COLORS.TextMuted
tagline.TextXAlignment = Enum.TextXAlignment.Left
tagline.Text = "200-POINT TABLETOP WARGAME"
tagline.Parent = sidebar

local buttonStack = Instance.new("Frame")
buttonStack.Size = UDim2.new(1, 0, 0, 260)
buttonStack.Position = UDim2.new(0, 0, 0.42, 0)
buttonStack.BackgroundTransparency = 1
buttonStack.Parent = sidebar

local stackLayout = Instance.new("UIListLayout")
stackLayout.Padding = UDim.new(0, 14)
stackLayout.Parent = buttonStack

local deployBtn = createTacticalButton(buttonStack, "DEPLOY TO BATTLEFIELD", COLORS.AccentRed)
local armyBtn = createTacticalButton(buttonStack, "ARMY BUILDER (200 PTS)", COLORS.GreenFaction)
local rulesBtn = createTacticalButton(buttonStack, "FIELD MANUAL (RULES)", COLORS.TanFaction)
local lobbyBtn = createTacticalButton(buttonStack, "LOBBY (SHOW YOUR AVATAR)", COLORS.Border)

-- Shrink the sidebar in short windows so all four buttons and the tagline stay visible.
local sidebarScale = Instance.new("UIScale")
sidebarScale.Parent = sidebar
local function fitSidebar()
	local height = menuGui.AbsoluteSize.Y
	if height <= 0 then
		return
	end
	local stackY = math.max(height * 0.42, height * 0.14 + 136)
	buttonStack.Position = UDim2.fromOffset(0, stackY)
	sidebarScale.Scale = math.min(1, (height - 12) / (stackY + 250))
end
menuGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitSidebar)
fitSidebar()

-- Lobby: hide the menu, spawn the avatar in the walk-around lobby, show a way back.
local EnterLobbyEvent = Remotes:WaitForChild("EnterLobby")
local LeaveLobbyEvent = Remotes:WaitForChild("LeaveLobby")

local lobbyHud = Instance.new("ScreenGui")
lobbyHud.Name = "LobbyHud"
lobbyHud.ResetOnSpawn = false
lobbyHud.Enabled = false
lobbyHud.Parent = playerGui

local backBtn = Instance.new("TextButton")
backBtn.AnchorPoint = Vector2.new(0.5, 0)
backBtn.Position = UDim2.new(0.5, 0, 0, 12)
backBtn.Size = UDim2.fromOffset(220, 40)
backBtn.BackgroundColor3 = COLORS.AccentRed
backBtn.Font = Enum.Font.GothamBold
backBtn.TextSize = 16
backBtn.TextColor3 = COLORS.TextMain
backBtn.Text = "BACK TO MENU"
backBtn.Parent = lobbyHud
Instance.new("UICorner", backBtn).CornerRadius = UDim.new(0, 4)

lobbyBtn.MouseButton1Click:Connect(function()
	menuGui.Enabled = false
	lobbyHud.Enabled = true
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
	end)
	EnterLobbyEvent:FireServer()
end)

backBtn.Activated:Connect(function()
	LeaveLobbyEvent:FireServer()
	lobbyHud.Enabled = false
	menuGui.Enabled = true
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
end)

local factionModal = Instance.new("Frame")
factionModal.Size = UDim2.new(0, 680, 0, 390)
factionModal.Position = UDim2.new(0.5, -340, 0.5, -195)
factionModal.BackgroundColor3 = COLORS.DarkBg
factionModal.BackgroundTransparency = 0.05
factionModal.Visible = false
factionModal.Parent = menuGui
Instance.new("UICorner", factionModal).CornerRadius = UDim.new(0, 8)
local fStroke = Instance.new("UIStroke", factionModal)
fStroke.Color = COLORS.Border
fStroke.Thickness = 2

local fTitle = Instance.new("TextLabel")
fTitle.Size = UDim2.new(1, 0, 0, 54)
fTitle.BackgroundTransparency = 1
fTitle.Font = Enum.Font.GothamBlack
fTitle.TextSize = 24
fTitle.TextColor3 = COLORS.TextMain
fTitle.Text = "CHOOSE YOUR FACTION"
fTitle.Parent = factionModal

local function createFactionCard(name, factionKey, xOffset, accent, passiveText, strategyText)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(0, 305, 0, 270)
	card.Position = UDim2.new(0, xOffset, 0, 64)
	card.BackgroundColor3 = COLORS.PanelBg
	card.Parent = factionModal
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
	local cStroke = Instance.new("UIStroke", card)
	cStroke.Color = accent
	cStroke.Thickness = 2

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, 0, 0, 44)
	header.BackgroundColor3 = accent
	header.Font = Enum.Font.GothamBlack
	header.TextSize = 18
	header.TextColor3 = COLORS.TextMain
	header.Text = name
	header.Parent = card
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 6)

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(1, -24, 0, 150)
	body.Position = UDim2.new(0, 12, 0, 54)
	body.BackgroundTransparency = 1
	body.Font = Enum.Font.GothamMedium
	body.TextSize = 14
	body.TextColor3 = COLORS.TextMain
	body.TextWrapped = true
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.Text = passiveText .. "\n\n" .. strategyText
	body.Parent = card

	local selectBtn = Instance.new("TextButton")
	selectBtn.Size = UDim2.new(1, -24, 0, 42)
	selectBtn.Position = UDim2.new(0, 12, 1, -54)
	selectBtn.BackgroundColor3 = accent
	selectBtn.Font = Enum.Font.GothamBlack
	selectBtn.TextSize = 16
	selectBtn.TextColor3 = COLORS.TextMain
	selectBtn.Text = "DEPLOY AS " .. string.upper(factionKey)
	selectBtn.Parent = card
	Instance.new("UICorner", selectBtn).CornerRadius = UDim.new(0, 4)

	selectBtn.MouseButton1Click:Connect(function()
		SelectFactionEvent:FireServer(factionKey)
		player:SetAttribute("Deployed", true)
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
		end)
		menuGui:Destroy()
	end)
end

createFactionCard(
	"THE GREEN REPUBLIC",
	"Green",
	24,
	COLORS.GreenFaction,
	"PASSIVE — DUG IN:\nLight Cover counts as Heavy Cover (+2 to Save rolls).",
	"STRATEGY — HOLD THE LINE (1/game):\nAllies within command range of Commander re-roll failed Save rolls of 1."
)

createFactionCard(
	"THE TAN EMPIRE",
	"Tan",
	350,
	COLORS.TanFaction,
	"PASSIVE — DESERT VIPERS:\nIgnore Rough Country movement penalties.",
	"STRATEGY — RUN & GUN (1/game):\nAllies within command range of Commander gain +2\" Move and shoot at full accuracy."
)

local closeFaction = Instance.new("TextButton")
closeFaction.Size = UDim2.new(0, 120, 0, 32)
closeFaction.Position = UDim2.new(0.5, -60, 1, -44)
closeFaction.BackgroundColor3 = COLORS.PanelBg
closeFaction.Font = Enum.Font.GothamBold
closeFaction.TextSize = 14
closeFaction.TextColor3 = COLORS.TextMuted
closeFaction.Text = "BACK"
closeFaction.Parent = factionModal
Instance.new("UICorner", closeFaction).CornerRadius = UDim.new(0, 4)

local rulesModal = Instance.new("Frame")
rulesModal.Size = UDim2.new(0, 620, 0, 420)
rulesModal.Position = UDim2.new(0.5, -310, 0.5, -210)
rulesModal.BackgroundColor3 = COLORS.DarkBg
rulesModal.BackgroundTransparency = 0.04
rulesModal.Visible = false
rulesModal.Parent = menuGui
Instance.new("UICorner", rulesModal).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", rulesModal).Color = COLORS.Border

local rTitle = Instance.new("TextLabel")
rTitle.Size = UDim2.new(1, 0, 0, 50)
rTitle.BackgroundTransparency = 1
rTitle.Font = Enum.Font.GothamBlack
rTitle.TextSize = 22
rTitle.TextColor3 = COLORS.TextMain
rTitle.Text = "FIELD MANUAL — QUICK REFERENCE"
rTitle.Parent = rulesModal

local rBody = Instance.new("TextLabel")
rBody.Size = UDim2.new(1, -48, 1, -110)
rBody.Position = UDim2.new(0, 24, 0, 56)
rBody.BackgroundTransparency = 1
rBody.Font = Enum.Font.Code
rBody.TextSize = 14
rBody.TextColor3 = COLORS.TextMain
rBody.TextWrapped = true
rBody.TextXAlignment = Enum.TextXAlignment.Left
rBody.TextYAlignment = Enum.TextYAlignment.Top
rBody.Text = [[
ARMY BUDGET: 200 Points
• Rifleman (5 pts)       — Move 9" | Shoot 4+ | Save 5+ | Range 12"
• Support (10 pts)       — Move 9" | Shoot 5+ | Save 5+ | Medic (4+) / Radio (12" cmd)
• Heavy Weapon (15 pts)  — Move 6" | Shoot 3+ | Save 6+ | Range 24" | AP & Blast
• Vehicle/Cmdr (25 pts)  — Move 12" | Shoot 3+ | Save 4+ | Range 24" | Leader Aura
• Melee Upgrades (+2 pts)— Bayonet (-1 Save), Shovel (6 = 2 wounds), Rifle Butt

TURN PHASES (5 ROUNDS):
1. MOVEMENT: Rough Country halves Move. Dangerous Terrain trips on a 1.
2. SHOOTING: True Line of Sight. Heavy/Vehicle hits deal d3 Blast within 2".
3. SAVES & COVER: Light Cover (+1), Heavy Cover (+2). Rear Vehicle hits = 5+.
4. ASSAULT: Charge 4". Simultaneous melee rolls. Loser takes Morale Test.

VICTORY: Control the 3 center Objectives (within 3") from Rounds 2–5 for 1 VP each.
]]
rBody.Parent = rulesModal

local closeRules = Instance.new("TextButton")
closeRules.Size = UDim2.new(0, 120, 0, 34)
closeRules.Position = UDim2.new(0.5, -60, 1, -48)
closeRules.BackgroundColor3 = COLORS.AccentRed
closeRules.Font = Enum.Font.GothamBold
closeRules.TextSize = 14
closeRules.TextColor3 = COLORS.TextMain
closeRules.Text = "CLOSE"
closeRules.Parent = rulesModal
Instance.new("UICorner", closeRules).CornerRadius = UDim.new(0, 4)

deployBtn.MouseButton1Click:Connect(function()
	rulesModal.Visible = false
	factionModal.Visible = true
end)
rulesBtn.MouseButton1Click:Connect(function()
	factionModal.Visible = false
	rulesModal.Visible = true
end)
armyBtn.MouseButton1Click:Connect(function()
	factionModal.Visible = false
	rulesModal.Visible = false
	player:SetAttribute("OpenArmyBuilder", true)
end)
closeFaction.MouseButton1Click:Connect(function() factionModal.Visible = false end)
closeRules.MouseButton1Click:Connect(function() rulesModal.Visible = false end)
