local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")

ReplicatedFirst:RemoveDefaultLoadingScreen()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local COVER_IMAGE_ID = "rbxassetid://77868974792236" -- Paste your uploaded cover ID here

local TIPS = {
	"TIP: The Green Republic treats Light Cover as Heavy Cover (+2 Save).",
	"TIP: The Tan Empire ignores movement penalties on Rough Country like shag rugs.",
	"TIP: Flanking a Vehicle's rear bumper drops its Save from 4+ to 5+.",
	"TIP: Heavy Weapons and Vehicles inflict d3 Blast casualties within 2 inches.",
	"TIP: Watch out for Dangerous Terrain—rolling a 1 trips your model for the turn.",
	"TIP: Control Objectives within 3 inches at the end of Rounds 2–5 to score VPs."
}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlasticFrontLoading"
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 100
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local background = Instance.new("ImageLabel")
background.Size = UDim2.fromScale(1, 1)
background.BackgroundColor3 = Color3.fromRGB(15, 17, 14)
background.Image = COVER_IMAGE_ID
background.ScaleType = Enum.ScaleType.Crop
background.Parent = screenGui

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.25
overlay.BorderSizePixel = 0
overlay.Parent = background

local gradient = Instance.new("UIGradient")
gradient.Rotation = 90
gradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.75),
	NumberSequenceKeypoint.new(0.65, 0.55),
	NumberSequenceKeypoint.new(1, 0.05)
})
gradient.Parent = overlay

local bottomBar = Instance.new("Frame")
bottomBar.Size = UDim2.new(0.6, 0, 0, 80)
bottomBar.Position = UDim2.new(0.2, 0, 1, -110)
bottomBar.BackgroundTransparency = 1
bottomBar.Parent = overlay

local tipLabel = Instance.new("TextLabel")
tipLabel.Size = UDim2.new(1, 0, 0, 26)
tipLabel.BackgroundTransparency = 1
tipLabel.Font = Enum.Font.GothamMedium
tipLabel.TextSize = 16
tipLabel.TextColor3 = Color3.fromRGB(225, 220, 200)
tipLabel.Text = TIPS[math.random(1, #TIPS)]
tipLabel.Parent = bottomBar

local track = Instance.new("Frame")
track.Size = UDim2.new(1, 0, 0, 12)
track.Position = UDim2.new(0, 0, 0, 34)
track.BackgroundColor3 = Color3.fromRGB(30, 34, 28)
track.BorderSizePixel = 0
track.Parent = bottomBar
Instance.new("UICorner", track).CornerRadius = UDim.new(0, 4)
local trackStroke = Instance.new("UIStroke", track)
trackStroke.Color = Color3.fromRGB(95, 105, 85)
trackStroke.Thickness = 1.5

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0.05, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(185, 38, 32)
fill.BorderSizePixel = 0
fill.Parent = track
Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 22)
statusLabel.Position = UDim2.new(0, 0, 0, 52)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.Code
statusLabel.TextSize = 14
statusLabel.TextColor3 = Color3.fromRGB(180, 185, 170)
statusLabel.Text = "DEPLOYING BATTLEFIELD ASSETS..."
statusLabel.Parent = bottomBar

local function setProgress(alpha, text)
	statusLabel.Text = text
	TweenService:Create(fill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(math.clamp(alpha, 0, 1), 0, 1, 0)
	}):Play()
end

ContentProvider:PreloadAsync({ background })
setProgress(0.35, "PREPARING 200-POINT ROSTERS...")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

setProgress(0.75, "CHECKING LINE OF SIGHT...")
task.wait(0.8)

setProgress(1, "READY FOR DEPLOYMENT")
task.wait(0.6)

local fadeTween = TweenService:Create(background, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
	ImageTransparency = 1,
	BackgroundTransparency = 1
})
TweenService:Create(overlay, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
TweenService:Create(tipLabel, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
TweenService:Create(statusLabel, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
TweenService:Create(track, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
TweenService:Create(fill, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
TweenService:Create(trackStroke, TweenInfo.new(0.4), { Transparency = 1 }):Play()

player:SetAttribute("LoadingComplete", true)
fadeTween:Play()
fadeTween.Completed:Wait()
screenGui:Destroy()
