--!strict
-- Script in ServerScriptService. Walk-around lobby so avatars (and the Green Army Man
-- skin) can be seen. The board never spawns avatars; the lobby is the only place they appear.
-- Players.CharacterAutoLoads stays false: avatars are spawned only on "Enter Lobby".
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("MonetizationConfig"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local EnterLobby = Remotes:WaitForChild("EnterLobby") :: RemoteEvent
local LeaveLobby = Remotes:WaitForChild("LeaveLobby") :: RemoteEvent
local SelectFaction = Remotes:WaitForChild("SelectFaction") :: RemoteEvent

-- Far from the 180x180 board at the origin and outside the RTS camera's pan limits.
local LOBBY_CENTER = Vector3.new(0, 0, 600)
local LOBBY_SIZE = 70
local PLASTIC_GREEN = Color3.fromRGB(74, 103, 45)

local lobbyFolder = Instance.new("Folder")
lobbyFolder.Name = "Lobby"
lobbyFolder.Parent = workspace

local function block(name: string, size: Vector3, offset: Vector3, color: Color3, material: Enum.Material?, parent: Instance?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = LOBBY_CENTER + offset
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = parent or lobbyFolder
	return p
end

local function sign(part: BasePart, face: Enum.NormalId, text: string, textSize: number)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = textSize
	label.TextWrapped = true
	label.TextColor3 = Color3.fromRGB(242, 238, 224)
	label.Text = text
	label.Parent = gui
	return label
end

-- Toy-shelf room: wooden floor, low walls of stacked "books" and blocks
block("LobbyFloor", Vector3.new(LOBBY_SIZE, 1, LOBBY_SIZE), Vector3.new(0, -0.5, 0), Color3.fromRGB(146, 98, 56), Enum.Material.WoodPlanks)
local half = LOBBY_SIZE / 2
local wallColors = { Color3.fromRGB(120, 40, 36), Color3.fromRGB(40, 70, 120), Color3.fromRGB(178, 146, 92) }
for i, spec in { { Vector3.new(LOBBY_SIZE, 8, 2), Vector3.new(0, 4, half) }, { Vector3.new(LOBBY_SIZE, 8, 2), Vector3.new(0, 4, -half) },
	{ Vector3.new(2, 8, LOBBY_SIZE), Vector3.new(half, 4, 0) }, { Vector3.new(2, 8, LOBBY_SIZE), Vector3.new(-half, 4, 0) } } do
	block("LobbyWall" .. i, spec[1], spec[2], wallColors[(i - 1) % #wallColors + 1])
end
-- Invisible ceiling-height barrier so nobody jumps out
for i, spec in { { Vector3.new(LOBBY_SIZE, 30, 1), Vector3.new(0, 23, half) }, { Vector3.new(LOBBY_SIZE, 30, 1), Vector3.new(0, 23, -half) },
	{ Vector3.new(1, 30, LOBBY_SIZE), Vector3.new(half, 23, 0) }, { Vector3.new(1, 30, LOBBY_SIZE), Vector3.new(-half, 23, 0) } } do
	block("LobbyBarrier" .. i, spec[1], spec[2], Color3.new(1, 1, 1)).Transparency = 1
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "LobbySpawn"
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Size = Vector3.new(6, 1, 6)
spawn.Position = LOBBY_CENTER + Vector3.new(0, 0.5, -20)
spawn.Orientation = Vector3.new(0, 180, 0) -- face the statue and sign
spawn.Color = Color3.fromRGB(90, 98, 82)
spawn.Material = Enum.Material.SmoothPlastic
spawn.Parent = lobbyFolder

local title = block("LobbySign", Vector3.new(30, 6, 1), Vector3.new(0, 11, half - 1.5), Color3.fromRGB(26, 30, 24))
sign(title, Enum.NormalId.Front, "PLASTIC FRONT - LOBBY", 120)

-- Showcase: an original green toy soldier statue on a pedestal
local showcase = Instance.new("Model")
showcase.Name = "ArmyManShowcase"
showcase.Parent = lobbyFolder
local pedestal = block("Pedestal", Vector3.new(8, 3, 8), Vector3.new(0, 1.5, 12), Color3.fromRGB(26, 30, 24), nil, showcase)
local function statuePart(name: string, shape: Enum.PartType, size: Vector3, offset: Vector3)
	local p = block(name, size, Vector3.new(0, 3, 12) + offset, PLASTIC_GREEN, nil, showcase)
	p.Shape = shape
	return p
end
statuePart("StatueBase", Enum.PartType.Cylinder, Vector3.new(0.4, 5, 5), Vector3.new(0, 0.2, 0)).Orientation = Vector3.new(0, 0, 90)
statuePart("LeftLeg", Enum.PartType.Block, Vector3.new(1, 3, 1), Vector3.new(-0.6, 1.9, 0))
statuePart("RightLeg", Enum.PartType.Block, Vector3.new(1, 3, 1), Vector3.new(0.6, 1.9, 0.4))
statuePart("Torso", Enum.PartType.Block, Vector3.new(2.4, 3, 1.2), Vector3.new(0, 4.9, 0))
statuePart("LeftArm", Enum.PartType.Block, Vector3.new(0.9, 2.8, 0.9), Vector3.new(-1.65, 5, -0.4)).Orientation = Vector3.new(-40, 0, 0)
statuePart("RightArm", Enum.PartType.Block, Vector3.new(0.9, 2.8, 0.9), Vector3.new(1.65, 5, -0.4)).Orientation = Vector3.new(-40, 0, 0)
statuePart("Rifle", Enum.PartType.Block, Vector3.new(0.4, 0.4, 4), Vector3.new(0, 5.6, -1.6))
statuePart("Head", Enum.PartType.Ball, Vector3.new(1.4, 1.4, 1.4), Vector3.new(0, 7.1, 0))
statuePart("Helmet", Enum.PartType.Ball, Vector3.new(1.8, 1.8, 1.8), Vector3.new(0, 7.45, 0))
statuePart("HelmetBrim", Enum.PartType.Cylinder, Vector3.new(0.1, 2.2, 2.2), Vector3.new(0, 7.35, 0)).Orientation = Vector3.new(0, 0, 90)

local plaque = block("Plaque", Vector3.new(8, 2, 0.4), Vector3.new(0, 1.5, 7.8), Color3.fromRGB(26, 30, 24), nil, showcase)
local passOn = Config.ArmyManPassId > 0
sign(plaque, Enum.NormalId.Front, passOn and "GREEN ARMY MAN SKIN - R$500\nCosmetic only" or "GREEN ARMY MAN SKIN\nComing soon", 28)

if passOn then
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Buy skin (R$500)"
	prompt.ObjectText = "Green Army Man"
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = pedestal
	prompt.Triggered:Connect(function(player)
		if player:GetAttribute("OwnsArmyMan") then
			return
		end
		MarketplaceService:PromptGamePassPurchase(player, Config.ArmyManPassId)
	end)
end

-- Spawning and despawning avatars
local function removeAvatar(player: Player)
	local character = player.Character
	if character then
		player.Character = nil
		character:Destroy()
	end
end

local function spawnInLobby(player: Player)
	if not player:GetAttribute("InLobby") or not player.Parent then
		return
	end
	player:LoadCharacter() -- the lobby SpawnLocation is the only spawn in the place
	local character = player.Character
	if not character then
		return
	end
	-- Fallback in case the spawn is ever disabled
	character:PivotTo(CFrame.new(spawn.Position + Vector3.new(0, 4, 0)) * CFrame.Angles(0, math.pi, 0))
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Died:Connect(function()
			task.wait(2)
			if player.Character == character then
				spawnInLobby(player)
			end
		end)
	end
end

EnterLobby.OnServerEvent:Connect(function(player)
	if player:GetAttribute("InLobby") then
		return
	end
	player:SetAttribute("InLobby", true)
	spawnInLobby(player)
end)

LeaveLobby.OnServerEvent:Connect(function(player)
	player:SetAttribute("InLobby", false)
	removeAvatar(player)
end)

-- Starting a match always clears the avatar so nothing walks onto the board.
SelectFaction.OnServerEvent:Connect(function(player)
	player:SetAttribute("InLobby", false)
	removeAvatar(player)
end)
