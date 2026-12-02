--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local AngelinaC2EmotionManifest = require(ReplicatedStorage.Config.AngelinaC2EmotionManifest)
local AngelinaC2GuideCatalog = require(ReplicatedStorage.Config.AngelinaC2GuideCatalog)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local guideLine = remotes:WaitForChild("AngelinaGuideLine") :: RemoteEvent
local guideSkip = remotes:WaitForChild("AngelinaGuideSkip") :: RemoteEvent
local requestAction = remotes:WaitForChild("RequestAction") :: RemoteEvent

local guideLang: "ru" | "en" = "ru"
local queue: { any } = {}
local active = false
local currentSound: Sound? = nil
local skipRequested = false

local gui = Instance.new("ScreenGui")
gui.Name = "AngelinaC2Guide"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = playerGui

local card = Instance.new("Frame")
card.Name = "HostCard"
card.Size = UDim2.new(0, 340, 0, 148)
card.Position = UDim2.new(1, -350, 1, -168)
card.BackgroundColor3 = Color3.fromRGB(32, 18, 38)
card.BorderSizePixel = 0
card.Parent = gui

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 90, 180)
stroke.Thickness = 2
stroke.Parent = card

local portrait = Instance.new("ImageLabel")
portrait.Name = "Portrait"
portrait.Size = UDim2.new(0, 96, 0, 96)
portrait.Position = UDim2.new(0, 8, 0, 8)
portrait.BackgroundColor3 = Color3.fromRGB(50, 35, 55)
portrait.BorderSizePixel = 0
portrait.ScaleType = Enum.ScaleType.Fit
portrait.Parent = card

local emotionBadge = Instance.new("TextLabel")
emotionBadge.Size = UDim2.new(0, 96, 0, 18)
emotionBadge.Position = UDim2.new(0, 8, 0, 106)
emotionBadge.BackgroundTransparency = 0.35
emotionBadge.BackgroundColor3 = Color3.fromRGB(80, 40, 90)
emotionBadge.TextColor3 = Color3.fromRGB(255, 200, 240)
emotionBadge.Font = Enum.Font.GothamBold
emotionBadge.TextSize = 11
emotionBadge.Text = ""
emotionBadge.Parent = card

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -120, 0, 88)
subtitle.Position = UDim2.new(0, 112, 0, 8)
subtitle.BackgroundTransparency = 1
subtitle.TextColor3 = Color3.fromRGB(245, 230, 255)
subtitle.TextWrapped = true
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.TextYAlignment = Enum.TextYAlignment.Top
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 14
subtitle.Text = ""
subtitle.Parent = card

local nameTag = Instance.new("TextLabel")
nameTag.Size = UDim2.new(0, 140, 0, 20)
nameTag.Position = UDim2.new(0, 112, 0, 96)
nameTag.BackgroundTransparency = 1
nameTag.Text = "Angelina C-v2"
nameTag.TextColor3 = Color3.fromRGB(255, 120, 200)
nameTag.Font = Enum.Font.GothamBold
nameTag.TextSize = 13
nameTag.TextXAlignment = Enum.TextXAlignment.Left
nameTag.Parent = card

local btnRow = Instance.new("Frame")
btnRow.Size = UDim2.new(1, -16, 0, 28)
btnRow.Position = UDim2.new(0, 8, 1, -34)
btnRow.BackgroundTransparency = 1
btnRow.Parent = card

local function mkBtn(text: string, x: number): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 72, 1, 0)
	b.Position = UDim2.new(0, x, 0, 0)
	b.BackgroundColor3 = Color3.fromRGB(55, 35, 65)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Text = text
	b.Parent = btnRow
	return b
end

local btnRu = mkBtn("RU", 0)
local btnEn = mkBtn("EN", 78)
local btnSkip = mkBtn("Skip", 156)

card.Visible = false

local speakPhase = 0.0
local portraitHasAsset = false
local currentLineId: string? = nil

local function imageForEmotion(emotion: string, payloadImage: string?): string
	if payloadImage and payloadImage ~= "" then
		return "rbxassetid://" .. payloadImage
	end
	for _, row in AngelinaC2EmotionManifest.slots do
		if row.emotion == emotion and row.robloxImageId ~= "" then
			return "rbxassetid://" .. row.robloxImageId
		end
	end
	return ""
end

local function stopAudio()
	if currentSound then
		currentSound:Stop()
		currentSound:Destroy()
		currentSound = nil
	end
end

local function finishActive()
	stopAudio()
	active = false
	skipRequested = false
	currentLineId = nil
	card.Visible = #queue > 0
end

local function applyGuideLang()
	if currentLineId then
		local line = AngelinaC2GuideCatalog.get(currentLineId)
		if line then
			subtitle.Text = AngelinaC2GuideCatalog.text(line, guideLang)
		end
	end
end

local function playNext()
	if active then
		return
	end
	local payload = table.remove(queue, 1)
	if not payload then
		card.Visible = false
		return
	end
	active = true
	skipRequested = false
	card.Visible = true
	currentLineId = payload.lineId :: string
	local emotion = payload.emotion :: string
	emotionBadge.Text = string.upper(emotion)
	subtitle.Text = payload.text :: string
	local img = imageForEmotion(emotion, payload.imageId)
	portraitHasAsset = img ~= ""
	if portraitHasAsset then
		portrait.Image = img
		portrait.ImageTransparency = 0
	else
		portrait.Image = ""
		portrait.ImageTransparency = 0.15
	end

	stopAudio()
	local audioId = payload.audioId :: string
	local duration = (payload.durationSec :: number?) or 4
	if audioId ~= "" then
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://" .. audioId
		s.Volume = 1
		s.Parent = SoundService
		currentSound = s
		s:Play()
	else
		currentSound = nil
	end

	task.spawn(function()
		local t0 = tick()
		while active and not skipRequested and tick() - t0 < duration do
			task.wait(0.05)
		end
		finishActive()
		playNext()
	end)
end

local function enqueue(payload: any)
	if payload.action == "skip" then
		skipRequested = true
		return
	end
	table.insert(queue, payload)
	if not active then
		playNext()
	end
end

guideLine.OnClientEvent:Connect(enqueue)

btnSkip.MouseButton1Click:Connect(function()
	skipRequested = true
	stopAudio()
	guideSkip:FireServer()
	finishActive()
	playNext()
end)

btnRu.MouseButton1Click:Connect(function()
	guideLang = "ru"
	applyGuideLang()
	requestAction:FireServer("set_language", "ru")
end)

btnEn.MouseButton1Click:Connect(function()
	guideLang = "en"
	applyGuideLang()
	requestAction:FireServer("set_language", "en")
end)

local profileUpdated = remotes:WaitForChild("ProfileUpdated") :: RemoteEvent
profileUpdated.OnClientEvent:Connect(function(profile: any)
	if profile and profile.language == "en" then
		guideLang = "en"
	elseif profile and profile.language == "ru" then
		guideLang = "ru"
	end
	applyGuideLang()
end)

RunService.RenderStepped:Connect(function(dt)
	if not card.Visible then
		return
	end
	speakPhase += dt
	local speaking = currentSound ~= nil and currentSound.IsPlaying
	local pulse = if speaking then 1 + math.sin(speakPhase * 14) * 0.025 else 1
	portrait.Size = UDim2.new(0, 96 * pulse, 0, 96 * pulse)
	portrait.Position = UDim2.new(0, 8 - (96 * pulse - 96) / 2, 0, 8 - (96 * pulse - 96) / 2)

	local blink = math.floor(tick() * 2.2) % 11 == 0
	if portraitHasAsset then
		portrait.ImageTransparency = if blink then 0.14 else 0
	elseif speaking then
		portrait.ImageTransparency = 0.05
	else
		portrait.ImageTransparency = 0.15
	end
end)

-- Cemetery zone trigger (once server dedupes line ids)
local cemeteryFired = false
RunService.Heartbeat:Connect(function()
	if cemeteryFired then
		return
	end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return
	end
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("BasePart") and inst:GetAttribute("ZoneId") == "zone_cemetery" then
			local rel = hrp.Position - inst.Position
			if
				math.abs(rel.X) < inst.Size.X / 2
				and math.abs(rel.Y) < inst.Size.Y / 2
				and math.abs(rel.Z) < inst.Size.Z / 2
			then
				cemeteryFired = true
				requestAction:FireServer("angelina_guide_zone", "zone_cemetery")
				return
			end
		end
	end
end)
