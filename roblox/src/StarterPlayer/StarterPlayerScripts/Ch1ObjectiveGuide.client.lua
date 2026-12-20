--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MsCh1ObjectiveGuide = require(ReplicatedStorage.Config.MsCh1ObjectiveGuide)
local QuestTable = require(ReplicatedStorage.Config.QuestTable)
local MissingSignalQuest = require(ReplicatedStorage.Config.MissingSignalQuest)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local profileUpdated = remotes:WaitForChild("ProfileUpdated") :: RemoteEvent
local guideLine = remotes:WaitForChild("AngelinaGuideLine") :: RemoteEvent
local requestAction = remotes:WaitForChild("RequestAction") :: RemoteEvent

local guideLang: "ru" | "en" = "ru"
local activeStepId: string? = nil
local msActive = false
local msDone = false
local autoVoicePlayed: { [string]: boolean } = {}
local boostUntil = 0.0

local highlight = Instance.new("Highlight")
highlight.Name = "Ch1ObjectiveHighlight"
highlight.FillTransparency = 0.65
highlight.OutlineTransparency = 0
highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
highlight.Enabled = false
highlight.Parent = workspace

local beamA0: Attachment? = nil
local beamA1: Attachment? = nil
local beam: Beam? = nil
local billboard: BillboardGui? = nil

local function ensureBeam()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return nil
	end
	if not beamA0 or beamA0.Parent ~= hrp then
		if beamA0 then
			beamA0:Destroy()
		end
		beamA0 = Instance.new("Attachment")
		beamA0.Name = "Ch1GuideA0"
		beamA0.Position = Vector3.new(0, 1.5, 0)
		beamA0.Parent = hrp
	end
	return hrp
end

local function clearTargetAttachments()
	if beamA1 then
		beamA1:Destroy()
		beamA1 = nil
	end
	if billboard then
		billboard:Destroy()
		billboard = nil
	end
end

local function findBeaconPart(spec: MsCh1ObjectiveGuide.StepGuide): BasePart?
	if spec.beaconKind == "zone" then
		for _, inst in workspace:GetDescendants() do
			if inst:IsA("BasePart") and inst:GetAttribute("ZoneId") == spec.beaconName then
				return inst
			end
		end
	elseif spec.beaconKind == "npc" then
		for _, inst in workspace:GetDescendants() do
			if inst:IsA("Model") and inst:GetAttribute("NpcId") == spec.beaconName then
				local hrp = inst:FindFirstChild("HumanoidRootPart") :: BasePart?
				if hrp then
					return hrp
				end
			end
		end
	else
		local p = workspace:FindFirstChild(spec.beaconName, true)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	return nil
end

local function resolveGuide(stepId: string): MsCh1ObjectiveGuide.StepGuide?
	local g = MsCh1ObjectiveGuide.forStep(stepId)
	if g then
		return g
	end
	for _, step in MissingSignalQuest.def.steps do
		if step.id == stepId and step.beacon then
			return MsCh1ObjectiveGuide.fallbackFromBeacon(step.beacon)
		end
	end
	return nil
end

local function makeBillboard(target: BasePart, label: string)
	clearTargetAttachments()
	billboard = Instance.new("BillboardGui")
	billboard.Name = "Ch1ObjectiveArrow"
	billboard.Size = UDim2.new(0, 120, 0, 72)
	billboard.StudsOffset = Vector3.new(0, 4, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = target
	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(1, 0, 0, 36)
	arrow.BackgroundTransparency = 1
	arrow.Text = "▼"
	arrow.TextColor3 = Color3.fromRGB(255, 220, 80)
	arrow.TextSize = 42
	arrow.Font = Enum.Font.GothamBlack
	arrow.Parent = billboard
	local cap = Instance.new("TextLabel")
	cap.Size = UDim2.new(1, 0, 0, 32)
	cap.Position = UDim2.new(0, 0, 0, 36)
	cap.BackgroundColor3 = Color3.fromRGB(25, 12, 35)
	cap.BackgroundTransparency = 0.25
	cap.Text = label
	cap.TextColor3 = Color3.fromRGB(255, 240, 255)
	cap.TextWrapped = true
	cap.TextSize = 14
	cap.Font = Enum.Font.GothamBold
	cap.Parent = billboard
end

local function setTarget(target: BasePart?, spec: MsCh1ObjectiveGuide.StepGuide?)
	if not target or not spec then
		highlight.Enabled = false
		highlight.Adornee = nil
		if beam then
			beam.Enabled = false
		end
		clearTargetAttachments()
		return
	end
	local hrp = ensureBeam()
	if not hrp then
		return
	end
	beamA1 = Instance.new("Attachment")
	beamA1.Name = "Ch1GuideA1"
	beamA1.Parent = target
	if not beam then
		beam = Instance.new("Beam")
		beam.Name = "Ch1ObjectiveBeam"
		beam.Attachment0 = beamA0
		beam.FaceCamera = true
		beam.Texture = "rbxassetid://446111271"
		beam.TextureLength = 2
		beam.TextureSpeed = 2
		beam.Parent = hrp
	end
	beam.Attachment1 = beamA1
	beam.Enabled = true
	beam.Width0 = 0.35
	beam.Width1 = 0.9
	beam.LightEmission = 0.85
	beam.LightInfluence = 0.2
	local boost = tick() < boostUntil
	beam.Color = ColorSequence.new(if boost then Color3.fromRGB(255, 100, 255) else Color3.fromRGB(80, 255, 220))
	beam.Transparency = NumberSequence.new(if boost then 0.05 else 0.15)
	highlight.Adornee = target
	highlight.Enabled = true
	highlight.OutlineColor = if boost then Color3.fromRGB(255, 220, 80) else Color3.fromRGB(0, 255, 220)
	makeBillboard(target, MsCh1ObjectiveGuide.label(spec, guideLang))
end

local function refreshObjective()
	if not msActive or msDone or not activeStepId then
		setTarget(nil, nil)
		return
	end
	local spec = resolveGuide(activeStepId)
	if not spec then
		setTarget(nil, nil)
		return
	end
	local target = findBeaconPart(spec)
	setTarget(target, spec)
end

local function pulseGuide(seconds: number)
	boostUntil = tick() + seconds
	refreshObjective()
	task.delay(seconds, refreshObjective)
end

guideLine.OnClientEvent:Connect(function(payload: any)
	if payload and payload.action == "pulse_guide" then
		pulseGuide(4)
	end
end)

local function maybeAutoVoice(stepId: string)
	local spec = MsCh1ObjectiveGuide.forStep(stepId)
	if not spec or not spec.autoVoice or not spec.helpLineId then
		return
	end
	if autoVoicePlayed[stepId] then
		return
	end
	autoVoicePlayed[stepId] = true
	requestAction:FireServer("angelina_guide_help")
end

profileUpdated.OnClientEvent:Connect(function(profile: any)
	if not profile or not profile.story then
		return
	end
	local st = profile.story
	msDone = st.completedQuests[QuestTable.MS_CH1] == true or st.flags["ms_ch1_done"] == true
		or (st.chapterComplete and st.chapterComplete[1] == true)
	msActive = st.activeQuestId == QuestTable.MS_CH1 and not msDone
	guideLang = if profile.language == "en" then "en" else "ru"
	if msActive and st.activeStepId ~= activeStepId then
		activeStepId = st.activeStepId
		maybeAutoVoice(activeStepId)
	end
	if not msActive then
		activeStepId = nil
	end
	refreshObjective()
end)

player.CharacterAdded:Connect(function()
	task.wait(0.5)
	refreshObjective()
end)

local lastBeaconScan = 0.0
RunService.Heartbeat:Connect(function()
	if msActive and tick() - lastBeaconScan > 0.4 then
		lastBeaconScan = tick()
		refreshObjective()
	end
end)

-- Expose help pulse for Angelina C-v2 Help button (same module pattern via remote)
_G.PunkMePulseCh1Guide = pulseGuide