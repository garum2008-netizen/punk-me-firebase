--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local AngelinaLines = require(ReplicatedStorage.Shared.AngelinaLines)
local ClientTouch = require(ReplicatedStorage.Shared.ClientTouch)
local QuestTable = require(ReplicatedStorage.Config.QuestTable)
local AvatarPresets = require(ReplicatedStorage.Config.AvatarPresets)
local EndingLogic = require(ReplicatedStorage.Shared.EndingLogic)
local FlyerEngine = require(ReplicatedStorage.Shared.FlyerEngine)
local ShopCatalog = require(ReplicatedStorage.Config.ShopCatalog)
local QuestEngine = require(ReplicatedStorage.Shared.QuestEngine)
local ClientMsZoneGate = require(ReplicatedStorage.Shared.ClientMsZoneGate)
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local profile: any = nil
local interactDone = false
local coldOpenDone = false
local onboardTimerStarted = false
local msZoneGate = ClientMsZoneGate.new()

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local profileUpdated = remotes:WaitForChild("ProfileUpdated") :: RemoteEvent
local requestAction = remotes:WaitForChild("RequestAction") :: RemoteEvent

local screen = Instance.new("ScreenGui")
screen.Name = "PunkMeHUD"
screen.ResetOnSpawn = false
screen.Parent = playerGui

local questLabel = Instance.new("TextLabel")
questLabel.Size = UDim2.new(0, 360, 0, 88)
questLabel.Position = UDim2.new(0, 10, 0, 10)
questLabel.Name = "QuestObjective"
questLabel.BackgroundTransparency = 0.25
questLabel.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
questLabel.TextColor3 = Color3.new(1, 1, 1)
questLabel.TextWrapped = true
questLabel.Font = Enum.Font.GothamBold
questLabel.TextSize = 15
questLabel.Text = ""
questLabel.Parent = screen

local coinsLabel = Instance.new("TextLabel")
coinsLabel.Size = UDim2.new(0, 180, 0, 28)
coinsLabel.Position = UDim2.new(0, 10, 0, 88)
coinsLabel.BackgroundTransparency = 0.2
coinsLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
coinsLabel.Font = Enum.Font.GothamBold
coinsLabel.TextSize = 16
coinsLabel.Text = ""
coinsLabel.Visible = false
coinsLabel.Parent = screen

local flyerLabel = Instance.new("TextLabel")
flyerLabel.Size = UDim2.new(0, 200, 0, 24)
flyerLabel.Position = UDim2.new(0, 10, 0, 118)
flyerLabel.BackgroundTransparency = 0.3
flyerLabel.TextColor3 = Color3.fromRGB(255, 180, 220)
flyerLabel.Font = Enum.Font.Gotham
flyerLabel.TextSize = 14
flyerLabel.Visible = false
flyerLabel.Parent = screen

local duelHint = Instance.new("TextLabel")
duelHint.Size = UDim2.new(0, 280, 0, 40)
duelHint.Position = UDim2.new(0.5, -140, 0.2, 0)
duelHint.BackgroundTransparency = 0.2
duelHint.TextColor3 = Color3.fromRGB(255, 120, 120)
duelHint.Text =
	"Дуэль: иди на арену (красная площадка) и поговори с Рейзором"
duelHint.Visible = false
duelHint.Parent = screen

local angelinaFrame = Instance.new("Frame")
angelinaFrame.Size = UDim2.new(0, 300, 0, 110)
angelinaFrame.Position = UDim2.new(1, -310, 1, -170)
angelinaFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 35)
angelinaFrame.Parent = screen

local angelinaText = Instance.new("TextLabel")
angelinaText.Size = UDim2.new(1, -10, 1, -36)
angelinaText.Position = UDim2.new(0, 5, 0, 4)
angelinaText.BackgroundTransparency = 1
angelinaText.TextColor3 = Color3.fromRGB(240, 220, 255)
angelinaText.TextWrapped = true
angelinaText.TextXAlignment = Enum.TextXAlignment.Left
angelinaText.Font = Enum.Font.Gotham
angelinaText.TextSize = 14
angelinaText.Text = ""
angelinaText.Parent = angelinaFrame

local helpBtn = Instance.new("TextButton")
helpBtn.Size = UDim2.new(0, 90, 0, 28)
helpBtn.Position = UDim2.new(0, 5, 1, -32)
helpBtn.Text = "Помоги"
helpBtn.Visible = false
helpBtn.Parent = angelinaFrame

local questStepSince = tick()
local questStepKey = ""

local picker = Instance.new("Frame")
picker.Size = UDim2.new(0, 280, 0, 220)
picker.Position = UDim2.new(0.5, -140, 0.5, -110)
picker.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
picker.Visible = false
picker.Parent = screen

for i, preset in AvatarPresets.list do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 36)
	btn.Position = UDim2.new(0, 10, 0, 10 + (i - 1) * 42)
	btn.Text = preset.id
	btn.Parent = picker
	btn.MouseButton1Click:Connect(function()
		requestAction:FireServer("set_avatar", preset.id)
		picker.Visible = false
	end)
end

local msChoiceFrame = Instance.new("Frame")
msChoiceFrame.Size = UDim2.new(0, 320, 0, 150)
msChoiceFrame.Position = UDim2.new(0.5, -160, 0.55, 0)
msChoiceFrame.BackgroundColor3 = Color3.fromRGB(28, 18, 40)
msChoiceFrame.Visible = false
msChoiceFrame.Parent = screen

local msChoiceButtons: { TextButton } = {}
local msChoicePaths = { "beat", "outwit", "negotiate" }
local function refreshMsChoiceLocale(langCode: AngelinaLines.Lang)
	local labels = if langCode == "en"
		then { "Fight (duel)", "Outsmart (patch)", "Show lamp recording" }
		else { "Бить (дуэль)", "Перехитрить (нашивка)", "Показать запись с лампы" }
	for i, b in msChoiceButtons do
		b.Text = labels[i] or b.Text
	end
end
local function addMsChoice(path: string)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 36)
	b.Position = UDim2.new(0, 8, 0, 8 + (#msChoiceButtons) * 40)
	b.Parent = msChoiceFrame
	ClientTouch.stylePrimaryButton(b)
	table.insert(msChoiceButtons, b)
	b.MouseButton1Click:Connect(function()
		requestAction:FireServer("ms_razor_choice", path)
		msChoiceFrame.Visible = false
	end)
end
for _, path in msChoicePaths do
	addMsChoice(path)
end
refreshMsChoiceLocale("ru")

local msForkFrame = Instance.new("Frame")
msForkFrame.Size = UDim2.new(0, 300, 0, 100)
msForkFrame.Position = UDim2.new(0.5, -150, 0.6, 0)
msForkFrame.BackgroundColor3 = Color3.fromRGB(20, 15, 30)
msForkFrame.Visible = false
msForkFrame.Parent = screen
local msForkButtons: { TextButton } = {}
local msForkChoices = { { "wrong" }, { "right" } }
for _, pair in msForkChoices do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -12, 0, 36)
	b.Parent = msForkFrame
	ClientTouch.stylePrimaryButton(b)
	table.insert(msForkButtons, b)
	b.MouseButton1Click:Connect(function()
		requestAction:FireServer("ms_fork", pair[1])
		msForkFrame.Visible = false
	end)
end
local function refreshMsForkLocale(langCode: AngelinaLines.Lang)
	local labels = if langCode == "en"
		then { "Check the kitchen (detour)", "To the plaza / tower" }
		else { "Проверить кухню", "К площади / башне" }
	for i, b in msForkButtons do
		b.Text = labels[i] or b.Text
	end
end
refreshMsForkLocale("ru")

local msSymbolFrame = Instance.new("Frame")
msSymbolFrame.Size = UDim2.new(0, 280, 0, 120)
msSymbolFrame.Position = UDim2.new(0.5, -140, 0.5, 0)
msSymbolFrame.BackgroundColor3 = Color3.fromRGB(18, 15, 28)
msSymbolFrame.Visible = false
msSymbolFrame.Parent = screen
for i, sym in { "house", "chain", "spark" } do
	local labels = { house = "Дом", chain = "Цепь", spark = "Искра" }
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.3, -8, 0, 40)
	b.Position = UDim2.new((i - 1) * 0.33, 6, 0, 40)
	b.Text = labels[sym]
	b.Parent = msSymbolFrame
	ClientTouch.stylePrimaryButton(b)
	b.MouseButton1Click:Connect(function()
		requestAction:FireServer("ms_symbol", sym)
	end)
end

local choiceFrame = Instance.new("Frame")
choiceFrame.Size = UDim2.new(0, 300, 0, 120)
choiceFrame.Position = UDim2.new(0.5, -150, 0.7, 0)
choiceFrame.BackgroundColor3 = Color3.fromRGB(20, 15, 30)
choiceFrame.Visible = false
choiceFrame.Parent = screen

local function lang(): AngelinaLines.Lang
	if profile and profile.language then
		return profile.language
	end
	return "ru"
end

local function say(ctx: AngelinaLines.Context)
	angelinaText.Text = AngelinaLines.forContext(ctx, lang())
end

helpBtn.MouseButton1Click:Connect(function()
	say("stuck")
end)

local langRow = Instance.new("Frame")
langRow.Size = UDim2.new(0, 200, 0, 28)
langRow.Position = UDim2.new(0, 10, 0, 146)
langRow.BackgroundTransparency = 1
langRow.Visible = false
langRow.Parent = screen
for i, code in { "ru", "uk", "en", "da" } do
	local lb = Instance.new("TextButton")
	lb.Size = UDim2.new(0, 46, 1, 0)
	lb.Position = UDim2.new(0, (i - 1) * 48, 0, 0)
	lb.Text = string.upper(code)
	lb.Parent = langRow
	lb.MouseButton1Click:Connect(function()
		requestAction:FireServer("set_language", code)
	end)
end

local shopFrame = Instance.new("Frame")
shopFrame.Size = UDim2.new(0, 260, 0, 120)
shopFrame.Position = UDim2.new(1, -270, 0.35, 0)
shopFrame.BackgroundColor3 = Color3.fromRGB(25, 15, 35)
shopFrame.Visible = false
shopFrame.Parent = screen
for i, item in ShopCatalog.list do
	local sb = Instance.new("TextButton")
	sb.Size = UDim2.new(1, -12, 0, 32)
	sb.Position = UDim2.new(0, 6, 0, 6 + (i - 1) * 36)
	sb.Text = string.format("%s — %d🪙", item.id, item.price)
	sb.Parent = shopFrame
	sb.MouseButton1Click:Connect(function()
		requestAction:FireServer("shop_buy", item.id)
	end)
end

local coldFrame = Instance.new("Frame")
coldFrame.Size = UDim2.new(0.85, 0, 0, 140)
coldFrame.Position = UDim2.new(0.075, 0, 0.35, 0)
coldFrame.BackgroundColor3 = Color3.fromRGB(10, 8, 18)
coldFrame.BackgroundTransparency = 0.35
coldFrame.Visible = false
coldFrame.Parent = screen

local coldTitle = Instance.new("TextLabel")
coldTitle.Size = UDim2.new(1, -16, 0, 80)
coldTitle.Position = UDim2.new(0, 8, 0, 8)
coldTitle.BackgroundTransparency = 1
coldTitle.TextWrapped = true
coldTitle.TextColor3 = Color3.fromRGB(255, 120, 150)
coldTitle.Font = Enum.Font.GothamBold
coldTitle.TextSize = 20
coldTitle.Text = "АНГЕЛИНА ПРОПАЛА.\nПОСЛЕДНИЙ СИГНАЛ — ДОМ 13"
coldTitle.Parent = coldFrame

local coldBtn = Instance.new("TextButton")
coldBtn.Size = UDim2.new(0, 160, 0, 40)
coldBtn.Position = UDim2.new(0.5, -80, 1, -48)
coldBtn.Text = "Дальше"
coldBtn.AutoButtonColor = false
coldBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
coldBtn.Parent = coldFrame
ClientTouch.stylePrimaryButton(coldBtn)

task.delay(7, function()
	coldBtn.AutoButtonColor = true
	coldBtn.BackgroundColor3 = Color3.fromRGB(90, 50, 120)
end)

local narratorBar = Instance.new("TextLabel")
narratorBar.Size = UDim2.new(1, -32, 0, 34)
narratorBar.Position = UDim2.new(0, 16, 1, -44)
narratorBar.BackgroundColor3 = Color3.fromRGB(6, 5, 12)
narratorBar.BackgroundTransparency = 0.35
narratorBar.TextColor3 = Color3.fromRGB(220, 210, 255)
narratorBar.TextWrapped = true
narratorBar.Font = Enum.Font.GothamMedium
narratorBar.TextSize = 14
narratorBar.Text = ""
narratorBar.Visible = false
narratorBar.Parent = screen

local function seedHudFromQuestDefaults()
	local langCode: AngelinaLines.Lang = "ru"
	local ms = QuestTable.get(QuestTable.MS_CH1)
	local step = if ms and ms.steps[1] then ms.steps[1] else nil
	if step then
		questLabel.Text = step.objective[langCode] or step.objective.en or step.id
		questLabel.Visible = true
	end
	coldFrame.Visible = false
	narratorBar.Visible = false
	angelinaFrame.Visible = false
end
seedHudFromQuestDefaults()

local function autoAdvanceColdOpenStep()
	task.delay(2.5, function()
		if coldOpenDone then
			return
		end
		local st = profile and profile.story
		if st and st.activeStepId ~= "ms_cold_open" then
			coldOpenDone = true
			return
		end
		coldOpenDone = true
		coldFrame.Visible = false
		narratorBar.Visible = false
		requestAction:FireServer("quest_event", "ms_cold_open_done")
	end)
end
autoAdvanceColdOpenStep()

workspace:GetAttributeChangedSignal("PunkMeDiagReport"):Connect(function()
	local report = workspace:GetAttribute("PunkMeDiagReport")
	if type(report) == "string" and report ~= "" then
		print("[PunkMeClient]\n" .. report)
	end
end)
if workspace:GetAttribute("PunkMeDiagReport") then
	print("[PunkMeClient]\n" .. workspace:GetAttribute("PunkMeDiagReport"))
end

coldBtn.MouseButton1Click:Connect(function()
	if coldBtn.AutoButtonColor == false then
		return
	end
	if coldOpenDone then
		return
	end
	coldOpenDone = true
	coldFrame.Visible = false
	requestAction:FireServer("quest_event", "ms_cold_open_done")
end)

local touchInteract = Instance.new("TextButton")
touchInteract.Size = UDim2.new(0, 88, 0, 88)
touchInteract.Position = UDim2.new(0, 16, 1, -104)
touchInteract.Text = "E"
touchInteract.Visible = false
touchInteract.Parent = screen
ClientTouch.stylePrimaryButton(touchInteract)

local function nearestPrompt(): ProximityPrompt?
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return nil
	end
	local best: ProximityPrompt? = nil
	local bestDist = math.huge
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("ProximityPrompt") and inst.Enabled then
			local attach = inst.Parent
			if attach and attach:IsA("BasePart") then
				local d = (hrp.Position - attach.Position).Magnitude
				if d <= inst.MaxActivationDistance + 1 and d < bestDist then
					bestDist = d
					best = inst
				end
			end
		end
	end
	return best
end

touchInteract.MouseButton1Click:Connect(function()
	local prompt = nearestPrompt()
	if not prompt then
		return
	end
	prompt:InputHoldBegin()
	if prompt.HoldDuration <= 0 then
		prompt:InputHoldEnd()
	end
end)

local function startOnboardTimer()
	if onboardTimerStarted then
		return
	end
	onboardTimerStarted = true
	say("ms_cold")
	task.delay(12, function()
		say("ms_controls")
	end)
	task.delay(50, function()
		say("ms_goal")
	end)
end

local ch1EndFrame = Instance.new("Frame")
ch1EndFrame.Size = UDim2.new(0.92, 0, 0, 220)
ch1EndFrame.Position = UDim2.new(0.04, 0, 0.32, 0)
ch1EndFrame.BackgroundColor3 = Color3.fromRGB(12, 8, 22)
ch1EndFrame.Visible = false
ch1EndFrame.Parent = screen
local ch1EndStroke = Instance.new("UIStroke")
ch1EndStroke.Color = Color3.fromRGB(255, 100, 180)
ch1EndStroke.Thickness = 2
ch1EndStroke.Parent = ch1EndFrame
local ch1EndTitle = Instance.new("TextLabel")
ch1EndTitle.Size = UDim2.new(1, -24, 0, 56)
ch1EndTitle.Position = UDim2.new(0, 12, 0, 16)
ch1EndTitle.BackgroundTransparency = 1
ch1EndTitle.Font = Enum.Font.GothamBlack
ch1EndTitle.TextSize = 26
ch1EndTitle.TextColor3 = Color3.fromRGB(255, 140, 200)
ch1EndTitle.Text = "ГЛАВА 1 ЗАВЕРШЕНА"
ch1EndTitle.Parent = ch1EndFrame
local ch1EndSub = Instance.new("TextLabel")
ch1EndSub.Size = UDim2.new(1, -24, 0, 72)
ch1EndSub.Position = UDim2.new(0, 12, 0, 78)
ch1EndSub.BackgroundTransparency = 1
ch1EndSub.Font = Enum.Font.GothamBold
ch1EndSub.TextSize = 18
ch1EndSub.TextWrapped = true
ch1EndSub.TextColor3 = Color3.fromRGB(240, 230, 255)
ch1EndSub.Text =
	"ГЛАВА 2 — КТО НАСТОЯЩАЯ АНГЕЛИНА?\nСигнал восстановлен. Ангелина ждёт на следующем этаже сюжета."
ch1EndSub.Parent = ch1EndFrame
local ch1EndHint = Instance.new("TextLabel")
ch1EndHint.Size = UDim2.new(1, -24, 0, 40)
ch1EndHint.Position = UDim2.new(0, 12, 1, -52)
ch1EndHint.BackgroundTransparency = 1
ch1EndHint.Font = Enum.Font.Gotham
ch1EndHint.TextSize = 14
ch1EndHint.TextColor3 = Color3.fromRGB(180, 160, 200)
ch1EndHint.Text =
	"Награда за главу 1 начислена. Продолжение — в главе 2 (M2)."
ch1EndHint.Parent = ch1EndFrame

local ch1EndReward = Instance.new("TextLabel")
ch1EndReward.Size = UDim2.new(1, -24, 0, 28)
ch1EndReward.Position = UDim2.new(0, 12, 0, 152)
ch1EndReward.BackgroundTransparency = 1
ch1EndReward.Font = Enum.Font.GothamBold
ch1EndReward.TextSize = 16
ch1EndReward.TextColor3 = Color3.fromRGB(255, 220, 120)
ch1EndReward.Text = ""
ch1EndReward.Parent = ch1EndFrame

local ch1ReplayBtn = Instance.new("TextButton")
ch1ReplayBtn.Size = UDim2.new(0, 220, 0, 44)
ch1ReplayBtn.Position = UDim2.new(0.5, -110, 1, -56)
ch1ReplayBtn.Font = Enum.Font.GothamBold
ch1ReplayBtn.TextSize = 16
ch1ReplayBtn.TextColor3 = Color3.new(1, 1, 1)
ch1ReplayBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 140)
ch1ReplayBtn.Text = "Начать заново"
ch1ReplayBtn.Parent = ch1EndFrame
ClientTouch.stylePrimaryButton(ch1ReplayBtn)

ch1ReplayBtn.MouseButton1Click:Connect(function()
	requestAction:FireServer("ms_ch1_replay")
	ch1EndFrame.Visible = false
	coldOpenDone = false
	onboardTimerStarted = false
	ClientMsZoneGate.reset(msZoneGate)
end)

local function refreshCh1EndLocale(langCode: AngelinaLines.Lang)
	if langCode == "en" then
		ch1EndTitle.Text = "CHAPTER 1 COMPLETE"
		ch1EndSub.Text =
			"CHAPTER 2 — WHO IS THE REAL ANGELINA?\nSignal restored. Angelina waits on the next story floor."
		ch1EndHint.Text = "Chapter 1 reward granted. Continue in Chapter 2 (M2)."
		ch1ReplayBtn.Text = "Play Again"
	else
		ch1EndTitle.Text = "ГЛАВА 1 ЗАВЕРШЕНА"
		ch1EndSub.Text =
			"ГЛАВА 2 — КТО НАСТОЯЩАЯ АНГЕЛИНА?\nСигнал восстановлен. Ангелина ждёт на следующем этаже сюжета."
		ch1EndHint.Text = "Награда за главу 1 начислена. Продолжение — в главе 2 (M2)."
		ch1ReplayBtn.Text = "Начать заново"
	end
end

local endingFrame = Instance.new("Frame")
endingFrame.Size = UDim2.new(0, 320, 0, 140)
endingFrame.Position = UDim2.new(0.5, -160, 0.55, 0)
endingFrame.BackgroundColor3 = Color3.fromRGB(25, 10, 35)
endingFrame.Visible = false
endingFrame.Parent = screen

local endingButtons: { [string]: TextButton } = {}
for id, def in QuestTable.endings do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -12, 0, 36)
	b.Text = def.title.ru
	b.Parent = endingFrame
	b.Visible = false
	endingButtons[id] = b
	b.MouseButton1Click:Connect(function()
		requestAction:FireServer("pick_ending", id)
		endingFrame.Visible = false
	end)
end

local function refreshEndings()
	if not profile or not profile.story then
		return
	end
	local st = profile.story
	local rec = EndingLogic.recommended(st)
	for id, b in endingButtons do
		local can = EndingLogic.canPick(st, id :: EndingLogic.EndingId)
		b.Visible = can
		local star = if id == rec then " ★" else ""
		b.Text = QuestTable.endings[id].title.ru .. star
	end
end

local bullyFrame: Frame
local concertFrame: Frame

local function refreshQuest()
	if not profile or not profile.story then
		return
	end
	local st = profile.story
	local step = QuestTable.stepDef(st.activeQuestId, st.activeStepId)
	local langCode = lang()
	local msDone = st.completedQuests[QuestTable.MS_CH1] == true
		or st.flags["ms_ch1_done"] == true
		or (st.chapterComplete and st.chapterComplete[1] == true)
	ch1EndFrame.Visible = msDone
	refreshMsChoiceLocale(langCode)
	refreshMsForkLocale(langCode)
	if msDone then
		refreshCh1EndLocale(langCode)
		if st.grantedRewards["reward_ms_ch1"] then
			ch1EndReward.Text = if langCode == "en" then "+50 coins · +120 XP · Chapter 1 reward" else "+50 монет · +120 XP · награда главы 1"
		else
			ch1EndReward.Text = if langCode == "en" then "Chapter 1 reward granted" else "Награда главы 1 начислена"
		end
		local fin = QuestTable.stepDef(QuestTable.MS_CH1, "ms_finale")
		if fin then
			ch1EndSub.Text = fin.objective[langCode] or fin.objective.en or ch1EndSub.Text
		end
		questLabel.Text = ""
		narratorBar.Visible = false
		coinsLabel.Text = "🪙 " .. tostring(profile.coins)
		return
	end
	if step then
		local isCold = st.activeStepId == "ms_cold_open"
		questLabel.Visible = true
		questLabel.Text = step.objective[langCode] or step.objective.en or st.activeStepId
		coldFrame.Visible = false
		if not isCold then
			coldOpenDone = true
		end
		narratorBar.Visible = false
		if step.angelina and not isCold then
			angelinaText.Text = AngelinaLines.forContext(step.angelina :: AngelinaLines.Context, langCode)
		end
		touchInteract.Visible = ClientTouch.isTouch() or game:GetService("UserInputService").TouchEnabled
		msChoiceFrame.Visible = st.activeStepId == "ms_razor_choice"
		msForkFrame.Visible = st.activeStepId == "ms_fork"
		msSymbolFrame.Visible = st.activeStepId == "ms_symbols"
		if st.activeStepId == "ms_phone" and not onboardTimerStarted then
			startOnboardTimer()
		end
	else
		questLabel.Text = st.activeQuestId .. " / " .. st.activeStepId
	end
	coinsLabel.Text = "🪙 " .. tostring(profile.coins)
	coinsLabel.Visible = true
	langRow.Visible = profile ~= nil
	local stepKey = st.activeQuestId .. "/" .. st.activeStepId
	if stepKey ~= questStepKey then
		questStepKey = stepKey
		questStepSince = tick()
	end
	helpBtn.Visible = (tick() - questStepSince) > 60
	local useC2Guide = st.activeQuestId == QuestTable.MS_CH1 and not msDone
	angelinaFrame.Visible = not useC2Guide and (tick() - questStepSince) > 60
	-- Street/interior camera handled by Ch1ClientWorldGate (third-person) + server teleport.
	if st.activeQuestId == "q_initiation_graffiti" then
		flyerLabel.Visible = true
		local n = FlyerEngine.count(st.flyersPosted)
		flyerLabel.Text = string.format("Флаеры: %d / %d", n, #FlyerEngine.SPOT_IDS)
	else
		flyerLabel.Visible = false
	end
	duelHint.Visible = st.activeQuestId == "q_initiation_duel"
	shopFrame.Visible = st.activeStepId == "s1" and st.activeQuestId == "q_initiation_pay"
	if st.activeStepId == "ch0_s_avatar" then
		picker.Visible = true
	end
	if st.activeStepId == "ch1_s_choice" then
		choiceFrame.Visible = true
	end
	if bullyFrame then
		bullyFrame.Visible = st.activeQuestId == "q_ch2_antibully"
	end
	if concertFrame then
		concertFrame.Visible = st.activeStepId == "ch4_s_concert"
	end
end

profileUpdated.OnClientEvent:Connect(function(p)
	profile = p
	if p and p.story and p.story.activeQuestId == QuestTable.MS_CH1 and p.story.activeStepId == "ms_cold_open" then
		ClientMsZoneGate.reset(msZoneGate)
		onboardTimerStarted = false
	end
	refreshQuest()
	refreshEndings()
end)

local function fireMsEvent(st: any, parent: Instance?)
	local msEvent = parent and parent:GetAttribute("MsEvent")
	if type(msEvent) ~= "string" then
		return false
	end
	if parent and parent.Name == "ms_stall" and st.activeStepId == "ms_companion" then
		requestAction:FireServer("quest_event", "ms_companion_meet")
		return true
	end
	if QuestEngine.stepExpectsEvent(st, msEvent) then
		requestAction:FireServer("quest_event", msEvent)
		return true
	end
	return false
end

local function bindPrompt(prompt: ProximityPrompt)
	if prompt:GetAttribute("Bound") then
		return
	end
	prompt:SetAttribute("Bound", true)
	prompt.Triggered:Connect(function()
		if not profile or not profile.story then
			return
		end
		local st = profile.story
		local parent = prompt.Parent
		if st.activeQuestId == QuestTable.MS_CH1 and fireMsEvent(st, parent) then
			return
		end
		local npcId = parent and parent:GetAttribute("NpcId")
		if st.activeQuestId == QuestTable.CH0 and not interactDone then
			interactDone = true
			requestAction:FireServer("quest_event", "ch0_interact_done")
		end
		if npcId == "npc_mom" then
			requestAction:FireServer("quest_event", "ch0_mom_talk")
		elseif npcId == "npc_shnurok" then
			requestAction:FireServer("quest_event", "ch0_pet_shnurok")
		elseif npcId == "npc_razor" then
			if st.activeQuestId == QuestTable.MS_CH1 then
				if st.activeStepId == "ms_chains" then
					requestAction:FireServer("quest_event", "ms_chains_heard")
				elseif st.activeStepId == "ms_conflict" then
					requestAction:FireServer("quest_event", "ms_conflict_done")
				elseif st.activeStepId == "ms_warning" then
					requestAction:FireServer("quest_event", "ms_warning_heard")
				elseif st.activeStepId == "ms_razor_resolved" then
					local path = st.decisions and st.decisions["ms_razor_path"]
					if path == "outwit" or path == "negotiate" then
						requestAction:FireServer("quest_event", "ms_razor_resolved")
					elseif path == "beat" then
						requestAction:FireServer("duel_start")
					end
				elseif st.activeStepId == "ms_tower_duel" then
					requestAction:FireServer("duel_start")
				end
			elseif st.activeStepId == "ch0_s_razor" then
				requestAction:FireServer("quest_event", "ch0_razor_talk")
			elseif st.activeQuestId == "q_initiation_pay" and st.activeStepId == "s2" then
				requestAction:FireServer("pay_initiation")
			elseif st.activeQuestId == "q_initiation_duel" then
				requestAction:FireServer("duel_start")
			end
		elseif npcId == "npc_spark" and st.activeQuestId == QuestTable.MS_CH1 and st.activeStepId == "ms_sparks" then
			requestAction:FireServer("quest_event", "ms_sparks_heard")
		elseif npcId == "npc_gravedigger" then
			requestAction:FireServer("cemetery_job")
		elseif npcId == "npc_zoya" then
			requestAction:FireServer("bell_tongue", "zoya")
		elseif npcId == "npc_count" then
			if st.activeStepId == "ch4_s_confession" then
				requestAction:FireServer("graph_confession")
			elseif st.activeStepId == "ch4_s_ending" then
				refreshEndings()
				endingFrame.Visible = true
			end
		end
		local flyerId = parent and parent:GetAttribute("FlyerSpotId")
		if flyerId then
			requestAction:FireServer("flyer_post", flyerId)
		end
	end)
end

workspace.DescendantAdded:Connect(function(inst)
	if inst:IsA("ProximityPrompt") then
		bindPrompt(inst)
	end
end)
for _, inst in workspace:GetDescendants() do
	if inst:IsA("ProximityPrompt") then
		bindPrompt(inst)
	end
end

local function addChoice(text: string, action: string, payload: string?)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 32)
	b.Position = UDim2.new(0, 8, 0, 8 + #choiceFrame:GetChildren() * 36)
	b.Text = text
	b.Parent = choiceFrame
	b.MouseButton1Click:Connect(function()
		requestAction:FireServer(action, payload)
		choiceFrame.Visible = false
	end)
end

addChoice("Взнос 150", "initiation_choice", "pay")
addChoice("Дуэль", "initiation_choice", "duel")
addChoice("Флаеры", "initiation_choice", "graffiti")

bullyFrame = Instance.new("Frame")
bullyFrame.Size = UDim2.new(0, 280, 0, 90)
bullyFrame.Position = UDim2.new(0.5, -140, 0.65, 0)
bullyFrame.BackgroundColor3 = Color3.fromRGB(30, 20, 40)
bullyFrame.Visible = false
bullyFrame.Parent = screen
local standBtn = Instance.new("TextButton")
standBtn.Size = UDim2.new(0.45, 0, 0, 32)
standBtn.Position = UDim2.new(0.05, 0, 0.5, 0)
standBtn.Text = "Заступиться"
standBtn.Parent = bullyFrame
standBtn.MouseButton1Click:Connect(function()
	requestAction:FireServer("ch2_antibully", "stand")
	bullyFrame.Visible = false
end)
local joinBtn = Instance.new("TextButton")
joinBtn.Size = UDim2.new(0.45, 0, 0, 32)
joinBtn.Position = UDim2.new(0.5, 0, 0.5, 0)
joinBtn.Text = "Поддержать насмешки"
joinBtn.Parent = bullyFrame
joinBtn.MouseButton1Click:Connect(function()
	requestAction:FireServer("ch2_antibully", "join")
	bullyFrame.Visible = false
end)

concertFrame = Instance.new("Frame")
concertFrame.Size = UDim2.new(0, 300, 0, 120)
concertFrame.Position = UDim2.new(0.5, -150, 0.55, 0)
concertFrame.BackgroundColor3 = Color3.fromRGB(25, 15, 35)
concertFrame.Visible = false
concertFrame.Parent = screen
for i, head in { "vienna", "razor", "count", "ghost" } do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.45, 0, 0, 28)
	b.Position = UDim2.new((i - 1) % 2 * 0.5, 8, 0, 8 + math.floor((i - 1) / 2) * 34)
	b.Text = head
	b.Parent = concertFrame
	b.MouseButton1Click:Connect(function()
		requestAction:FireServer("concert_prepare", head)
		concertFrame.Visible = false
	end)
end

RunService.Heartbeat:Connect(function()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp or not profile or not profile.story then
		return
	end
	local st = profile.story
	if st.activeStepId == "ch0_s_move" then
		local marker = workspace:FindFirstChild("World", true)
		local house = marker and workspace.World:FindFirstChild("House13")
		local m = house and house:FindFirstChild("marker_move") :: BasePart?
		if m and (hrp.Position - m.Position).Magnitude < 8 then
			requestAction:FireServer("quest_event", "ch0_move_done")
		end
	end
	if st.activeStepId == "ch0_s_street" and hrp.Position.X > 55 then
		requestAction:FireServer("quest_event", "ch0_enter_street")
	end
	if
		st.activeQuestId == QuestTable.MS_CH1
		and st.activeStepId == "ms_street"
		and hrp.Position.X > 55
		and ClientMsZoneGate.tryMsStreet(msZoneGate)
	then
		requestAction:FireServer("quest_event", "ms_enter_street")
	end
	if st.activeQuestId == "q_ch4_castle" and st.activeStepId == "ch4_s_enter" and hrp.Position.X < -50 then
		requestAction:FireServer("ch4_enter")
	end
	if st.activeStepId == "ch4_s_tongue" and hrp.Position.X > -60 and hrp.Position.X < -50 and hrp.Position.Z > 85 then
		requestAction:FireServer("bell_tongue", "zombie")
	end
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("BasePart") and inst:GetAttribute("ZoneId") then
			local zoneId = inst:GetAttribute("ZoneId") :: string
			local rel = hrp.Position - inst.Position
			if
				math.abs(rel.X) < inst.Size.X / 2
				and math.abs(rel.Y) < inst.Size.Y / 2
				and math.abs(rel.Z) < inst.Size.Z / 2
			then
				if zoneId == "zone_room" or zoneId == "zone_hall" then
					if ClientMsZoneGate.tryHouseZone(msZoneGate, zoneId) then
						requestAction:FireServer("house_zone", zoneId)
					end
				end
			end
		end
	end
end)
