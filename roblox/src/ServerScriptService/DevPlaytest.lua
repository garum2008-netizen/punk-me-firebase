--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StoryHandlers = require(script.Parent.StoryHandlers)
local ProfileService = require(script.Parent.ProfileService)
local DuelService = require(script.Parent.DuelService)
local QuestTable = require(ReplicatedStorage.Config.QuestTable)
local Ch1SceneTransitions = require(script.Parent.Ch1SceneTransitions)

local DevPlaytest = {}

local logFolder: Folder

local function beatWait()
	local waitSec = if workspace:GetAttribute("PunkMeFastAcceptance") == true then 0.75 else 2.5
	task.wait(waitSec)
end

local function log(line: string)
	print("[PunkMePlaytest]", line)
	if logFolder then
		local v = Instance.new("StringValue")
		v.Name = "line_" .. tostring(#logFolder:GetChildren() + 1)
		v.Value = line
		v.Parent = logFolder
	end
	workspace:SetAttribute("PlaytestStep", line)
end

local function sync(player: Player)
	local session = ProfileService.getSession(player.UserId)
	if not session then
		return
	end
	ProfileService.saveSession(session)
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local ev = remotes:WaitForChild("ProfileUpdated") :: RemoteEvent
	ev:FireClient(player, session.profile)
end

local function waitPlayer(): Player
	local p = Players:GetPlayers()[1]
	while not p do
		p = Players.PlayerAdded:Wait()
	end
	if not p.Character then
		p.CharacterAdded:Wait()
	end
	task.wait(1)
	return p
end

local function prof(player: Player)
	local session = ProfileService.getSession(player.UserId)
	return if session then session.profile else nil
end

local function worldFolder(): Folder
	return workspace:WaitForChild("World") :: Folder
end

local function go(player: Player, stepId: string)
	Ch1SceneTransitions.applyForStep(player, worldFolder(), stepId)
	beatWait()
end

local function fire(player: Player, eventId: string)
	local p = prof(player)
	if not p then
		return
	end
	local ok = StoryHandlers.handleEvent(p, eventId)
	sync(player)
	log(p.story.activeQuestId .. "/" .. p.story.activeStepId .. " evt=" .. eventId .. " ok=" .. tostring(ok))
	if ok then
		Ch1SceneTransitions.afterQuestEvent(player, worldFolder(), p.story, eventId)
	end
	beatWait()
end

local function runDuel(player: Player)
	DuelService.startDuel(player.UserId, "npc_razor")
	for _ = 1, 30 do
		local ok, state = DuelService.action(player.UserId, "attack")
		if ok and state and state.phase ~= "fighting" then
			break
		end
		task.wait(0.12)
	end
	local p = prof(player)
	if p then
		StoryHandlers.handleDuelWin(p)
		sync(player)
	end
	log("duel_complete")
	beatWait()
end

function DevPlaytest.run()
	logFolder = Instance.new("Folder")
	logFolder.Name = "PlaytestLog"
	logFolder.Parent = ReplicatedStorage
	task.wait(3)
	local player = waitPlayer()
	log("start")
	go(player, "ms_cold_open")
	fire(player, "ms_cold_open_done")
	go(player, "ms_phone")
	fire(player, "ms_phone_done")
	fire(player, "ms_blackout_done")
	fire(player, "ms_lamp_done")
	go(player, "ms_street")
	fire(player, "ms_enter_street")
	go(player, "ms_chains")
	fire(player, "ms_chains_heard")
	go(player, "ms_sparks")
	fire(player, "ms_sparks_heard")
	go(player, "ms_conflict")
	fire(player, "ms_conflict_done")
	go(player, "ms_razor_choice")
	local p = prof(player)
	if p then
		StoryHandlers.handleMsRazorChoice(p, "negotiate")
		sync(player)
		log("razor_negotiate")
		Ch1SceneTransitions.afterQuestEvent(player, worldFolder(), p.story, "ms_razor_path_picked")
		beatWait()
	end
	go(player, "ms_razor_resolved")
	fire(player, "ms_razor_resolved")
	go(player, "ms_crypt")
	fire(player, "ms_crypt_entered")
	p = prof(player)
	if p then
		for _, mark in { "house", "chain", "spark" } do
			StoryHandlers.handleMsSymbol(p, mark)
			sync(player)
			beatWait()
		end
	end
	go(player, "ms_cctv")
	fire(player, "ms_cctv_seen")
	go(player, "ms_comms")
	fire(player, "ms_comms_done")
	go(player, "ms_fork")
	p = prof(player)
	if p then
		StoryHandlers.handleMsFork(p, "right")
		sync(player)
		Ch1SceneTransitions.afterQuestEvent(player, worldFolder(), p.story, "ms_fork_chosen")
		beatWait()
	end
	go(player, "ms_companion")
	fire(player, "ms_companion_meet")
	fire(player, "ms_radio_found")
	go(player, "ms_generator")
	fire(player, "ms_generator_on")
	runDuel(player)
	go(player, "ms_warning")
	fire(player, "ms_warning_heard")
	go(player, "ms_twist")
	fire(player, "ms_twist_seen")
	go(player, "ms_finale")
	fire(player, "ms_ch1_complete")
	log("finale_done")
	workspace:SetAttribute("PlaytestComplete", true)
end

return DevPlaytest