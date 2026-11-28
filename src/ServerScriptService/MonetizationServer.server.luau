--!strict
-- Script in ServerScriptService. A game can have only ONE ProcessReceipt handler.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("MonetizationConfig"))

local tipIds: { [number]: boolean } = {}
for _, tip in Config.Tips do
	if tip.ProductId > 0 then
		tipIds[tip.ProductId] = true
	end
end

local function refreshSupporter(player: Player)
	if Config.SupporterPassId == 0 then
		return
	end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Config.SupporterPassId)
	end)
	if ok and owns then
		player:SetAttribute("Supporter", true)
	elseif not ok then
		warn("Supporter check failed:", owns)
	end
end

Players.PlayerAdded:Connect(refreshSupporter)
for _, player in Players:GetPlayers() do
	task.spawn(refreshSupporter, player)
end

-- Ownership is re-checked on the server rather than trusting the event's flag.
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	if purchased and passId == Config.SupporterPassId then
		refreshSupporter(player)
	end
end)

MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player or not tipIds[receipt.ProductId] then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	-- Tips grant no items, only a thank-you message.
	player:SetAttribute("TipCount", ((player:GetAttribute("TipCount") :: number?) or 0) + 1)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
