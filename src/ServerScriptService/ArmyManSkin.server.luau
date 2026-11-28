--!strict
-- Script in ServerScriptService. Green Army Man skin (Game Pass, 500 Robux).
-- Cosmetic only: recolors the avatar as one-piece green molded plastic and adds a
-- helmet and a toy-soldier display base. No stat or gameplay changes.
-- Note: Players.CharacterAutoLoads is false in this place, so the skin only shows
-- once the game spawns avatars (for example in a lobby).
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("MonetizationConfig"))
local PASS_ID: number = Config.ArmyManPassId
local PLASTIC_GREEN = Color3.fromRGB(74, 103, 45)

local function decoration(name: string, shape: Enum.PartType, size: Vector3, target: BasePart, offset: CFrame)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.Color = PLASTIC_GREEN
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CFrame = target.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = target
	weld.Part1 = part
	weld.Parent = part
	part.Parent = target.Parent
end

local function applySkin(character: Model)
	if character:FindFirstChild("ArmyManSkin") then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	for _, item in character:GetDescendants() do
		if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("Accessory") then
			item:Destroy()
		elseif item:IsA("Decal") and item.Parent and item.Parent.Name == "Head" then
			item.Transparency = 0.6 -- faint molded-face look
		end
	end

	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors.HeadColor3 = PLASTIC_GREEN
		bodyColors.TorsoColor3 = PLASTIC_GREEN
		bodyColors.LeftArmColor3 = PLASTIC_GREEN
		bodyColors.RightArmColor3 = PLASTIC_GREEN
		bodyColors.LeftLegColor3 = PLASTIC_GREEN
		bodyColors.RightLegColor3 = PLASTIC_GREEN
	end
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.Material = Enum.Material.SmoothPlastic
			part.Color = PLASTIC_GREEN
		end
	end

	local head = character:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		decoration("ArmyHelmet", Enum.PartType.Ball, Vector3.new(1.45, 1.45, 1.45), head, CFrame.new(0, 0.35, 0))
		decoration("ArmyHelmetBrim", Enum.PartType.Cylinder, Vector3.new(0.08, 1.7, 1.7), head,
			CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.rad(90)))
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		local drop = humanoid.HipHeight + root.Size.Y / 2
		decoration("ArmyBase", Enum.PartType.Cylinder, Vector3.new(0.25, 3, 3), root,
			CFrame.new(0, -drop + 0.12, 0) * CFrame.Angles(0, 0, math.rad(90)))
	end

	local tag = Instance.new("BoolValue")
	tag.Name = "ArmyManSkin"
	tag.Parent = character
end

local function refreshOwnership(player: Player)
	if PASS_ID == 0 then
		return
	end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, PASS_ID)
	end)
	if ok and owns then
		player:SetAttribute("OwnsArmyMan", true)
		if player.Character then
			applySkin(player.Character)
		end
	elseif not ok then
		warn("Army Man pass check failed:", owns)
	end
end

local function onPlayer(player: Player)
	player.CharacterAppearanceLoaded:Connect(function(character)
		if player:GetAttribute("OwnsArmyMan") then
			applySkin(character)
		end
	end)
	refreshOwnership(player)
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end

-- Ownership is re-checked on the server rather than trusting the event's flag.
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	if purchased and passId == PASS_ID then
		refreshOwnership(player)
	end
end)
