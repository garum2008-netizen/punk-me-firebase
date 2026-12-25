--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local AngelinaC2EmotionManifest = require(ReplicatedStorage.Config.AngelinaC2EmotionManifest)
local AngelinaC2GuideCatalog = require(ReplicatedStorage.Config.AngelinaC2GuideCatalog)
local AngelinaC2VoiceManifest = require(ReplicatedStorage.Config.AngelinaC2VoiceManifest)
local ClientMsZoneGate = require(ReplicatedStorage.Shared.ClientMsZoneGate)
local ClientTouch = require(ReplicatedStorage.Shared.ClientTouch)
local QuestTable = require(ReplicatedStorage.Config.QuestTable)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local guideLine = remotes:WaitForChild("AngelinaGuideLine") :: RemoteEvent
local guideSkip = remotes:WaitForChild("AngelinaGuideSkip") :: RemoteEvent
local requestAction = remotes:WaitForChild("RequestAction") :: RemoteEvent

local NEUTRAL_EMOTION = "neutral"

local guideLang: "ru" | "en" = "ru"
local queue: { any } = {}
local active = false
local currentSound: Sound? = nil
local skipRequested = false
local hostPinned = false
local lineEndsAt = 0.0

local zoneGate = ClientMsZoneGate.new()

local gui = Instance.new("ScreenGui")
gui.Name = "AngelinaC2Guide"
gui.ResetOnSpawn = false
gui.DisplayOrder = 55
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local card = Instance.new("Frame")
card.Name = "HostCard"
card.AnchorPoint = Vector2.new(1, 1)
card.Size = UDim2.new(0, 340, 0, 148)
card.Position = UDim2.new(1, -10, 1, -10)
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
	b.Size = UDim2.new(0, 72, 0, 28)
	b.Position = UDim2.new(0, x, 0, 0)
	b.BackgroundColor3 = Color3.fromRGB(55, 35, 65)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Text = text
	b.Parent = btnRow
	ClientTouch.stylePrimaryButton(b)
	return b
end

local btnRu = mkBtn("RU", 0)
local btnEn = mkBtn("EN", 62)
local btnHelp = mkBtn("Help", 124)
local btnSkip = mkBtn("Skip", 188)

card.Visible = false

local speakPhase = 0.0
local portraitHasAsset = false
local currentLineId: string? = nil

local function emotionImageId(emotion: string): string
	for _, row in AngelinaC2EmotionManifest.slots do
		if row.emotion == emotion and row.robloxImageId ~= "" then
			return row.robloxImageId
		end
	end
	return ""
end

local function imageForEmotion(emotion: string, payloadImage: string?): string
	local id = payloadImage
	if id == nil or id == "" then
		id = emotionImageId(emotion)
	end
	if id == nil or id == "" then
		return ""
	end
	return "rbxassetid://" .. id
end

local function stopAudio()
	if currentSound then
		currentSound:Stop()
		currentSound:Destroy()
		currentSound = nil
	end
end

local function applyPortraitEmotion(emotion: string, payloadImage: string?)
	local img = imageForEmotion(emotion, payloadImage)
	portraitHasAsset = img ~= ""
	if portraitHasAsset then
		portrait.Image = img
		portrait.ImageTransparency = 0
	else
		portrait.Image = ""
		portrait.ImageTransparency = 0.15
	end
	emotionBadge.Text = string.upper(emotion)
end

local function showNeutralIdle()
	hostPinned = true
	card.Visible = true
	active = false
	currentLineId = nil
	lineEndsAt = 0
	subtitle.Text = ""
	applyPortraitEmotion(NEUTRAL_EMOTION, emotionImageId(NEUTRAL_EMOTION))
end

local function playAudioForLine(lineId: string, lang: "ru" | "en", duration: number)
	stopAudio()
	local audioId = AngelinaC2VoiceManifest.audioId(lineId, lang)
	if audioId == "" then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. audioId
	s.Volume = 1
	s.Parent = SoundService
	currentSound = s
	s:Play()
	lineEndsAt = tick() + math.max(duration, AngelinaC2VoiceManifest.duration(lineId, lang))
end

local function finishActive()
	stopAudio()
	active = false
	skipRequested = false
	currentLineId = nil
	lineEndsAt = 0
	if hostPinned then
		showNeutralIdle()
	else
		card.Visible = #queue > 0
	end
end

local function applyGuideLang()
	if currentLineId then
		local line = AngelinaC2GuideCatalog.get(currentLineId)
		if line then
			subtitle.Text = AngelinaC2GuideCatalog.text(line, guideLang)
			if active then
				local remain = math.max(0.5, lineEndsAt - tick())
				playAudioForLine(currentLineId, guideLang, remain)
			end
		end
	end
end

local function applyLayout()
	local camera = workspace.CurrentCamera
	local vh = if camera then camera.ViewportSize.Y else 720
	local mobile = ClientTouch.isTouch() or vh < 640
	local inset = GuiService:GetGuiInset()
	if mobile then
		card.AnchorPoint = Vector2.new(0.5, 1)
		card.Size = UDim2.new(0.94, 0, 0, 140)
		card.Position = UDim2.new(0.5, 0, 1, -(inset.Y + 120))
	else
		card.AnchorPoint = Vector2.new(1, 1)
		card.Size = UDim2.new(0, 340, 0, 148)
		card.Position = UDim2.new(1, -12, 1, -(inset.Y + 12))
	end
end

applyLayout()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout)
end

local function playNext()
	if active then
		return
	end
	local payload = table.remove(queue, 1)
	if not payload then
		if hostPinned then
			showNeutralIdle()
		else
			card.Visible = false
		end
		return
	end
	active = true
	skipRequested = false
	card.Visible = true
	hostPinned = true
	currentLineId = payload.lineId :: string
	local emotion = payload.emotion :: string
	local lineDef = AngelinaC2GuideCatalog.get(currentLineId :: string)
	subtitle.Text = if lineDef then AngelinaC2GuideCatalog.text(lineDef, guideLang) else payload.text :: string
	applyPortraitEmotion(emotion, payload.imageId)
	local duration = payload.durationSec :: number?
		or AngelinaC2VoiceManifest.duration(currentLineId :: string, guideLang)
	playAudioForLine(currentLineId :: string, guideLang, duration)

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

local function skipAll()
	skipRequested = true
	table.clear(queue)
	stopAudio()
	active = false
	guideSkip:FireServer()
	showNeutralIdle()
end

guideLine.OnClientEvent:Connect(enqueue)

btnSkip.MouseButton1Click:Connect(skipAll)

btnHelp.MouseButton1Click:Connect(function()
	requestAction:FireServer("angelina_guide_help")
	local pulse = (_G :: any).PunkMePulseCh1Guide
	if type(pulse) == "function" then
		pulse(4)
	end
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
	if profile and profile.story then
		local st = profile.story
		local msDone = st.completedQuests[QuestTable.MS_CH1] == true
			or st.flags["ms_ch1_done"] == true
			or (st.chapterComplete and st.chapterComplete[1] == true)
		if msDone then
			hostPinned = false
			table.clear(queue)
			stopAudio()
			card.Visible = false
		elseif st.activeQuestId == QuestTable.MS_CH1 and st.activeStepId == "ms_cold_open" then
			ClientMsZoneGate.reset(zoneGate)
		end
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if not card.Visible then
		return
	end
	speakPhase += dt
	local speaking = currentSound ~= nil and currentSound.Parent ~= nil and currentSound.IsPlaying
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

RunService.Heartbeat:Connect(function()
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
				if ClientMsZoneGate.tryCemeteryGuide(zoneGate) then
					requestAction:FireServer("angelina_guide_zone", "zone_cemetery")
				end
				return
			end
		end
	end
end)
