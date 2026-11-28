--!strict
-- LocalScript in StarterPlayer > StarterPlayerScripts.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local Config = require(ReplicatedStorage:WaitForChild("MonetizationConfig"))
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "SupportShop"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(1, 0.5)
panel.Position = UDim2.new(1, -220, 0.5, 0)
panel.Size = UDim2.fromOffset(200, 0)
panel.AutomaticSize = Enum.AutomaticSize.Y
panel.BackgroundTransparency = 1
panel.Visible = false
panel.Parent = gui

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = panel

local function button(text: string, parent: Instance): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(200, 36)
	b.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.Text = text
	b.Parent = parent
	return b
end

local toggle = button("Support the game", gui)
-- Right edge, middle: clear of the menu buttons, unit card and combat log
toggle.AnchorPoint = Vector2.new(1, 0.5)
toggle.Position = UDim2.new(1, -12, 0.5, 0)
toggle.Activated:Connect(function()
	panel.Visible = not panel.Visible
end)

if Config.SupporterPassId > 0 then
	button("Supporter pass", panel).Activated:Connect(function()
		if not player:GetAttribute("Supporter") then
			MarketplaceService:PromptGamePassPurchase(player, Config.SupporterPassId)
		end
	end)
end

if Config.ArmyManPassId > 0 then
	local skin = button("Green Army Man skin (R$500)", panel)
	local function refreshSkin()
		if player:GetAttribute("OwnsArmyMan") then
			skin.Text = "Green Army Man: owned"
		end
	end
	player:GetAttributeChangedSignal("OwnsArmyMan"):Connect(refreshSkin)
	refreshSkin()
	skin.Activated:Connect(function()
		if not player:GetAttribute("OwnsArmyMan") then
			MarketplaceService:PromptGamePassPurchase(player, Config.ArmyManPassId)
		end
	end)
end

for _, tip in Config.Tips do
	if tip.ProductId > 0 then
		button(tip.Label, panel).Activated:Connect(function()
			MarketplaceService:PromptProductPurchase(player, tip.ProductId)
		end)
	end
end

-- Hide the shop entirely until at least one ID has been filled in.
toggle.Visible = panel:FindFirstChildOfClass("TextButton") ~= nil

player:GetAttributeChangedSignal("TipCount"):Connect(function()
	toggle.Text = "Thank you!"
	task.delay(3, function()
		toggle.Text = "Support the game"
	end)
end)

-- Chat tag for supporters (works even with no avatar spawned).
TextChatService.OnIncomingMessage = function(message: TextChatMessage)
	local props = Instance.new("TextChatMessageProperties")
	local source = message.TextSource
	local sender = source and Players:GetPlayerByUserId(source.UserId)
	if sender and sender:GetAttribute("Supporter") then
		props.PrefixText = "[Supporter] " .. message.PrefixText
	end
	return props
end
