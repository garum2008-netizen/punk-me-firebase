--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StoryHandlers = require(script.Parent.StoryHandlers)
local ProfileService = require(script.Parent.ProfileService)
local DuelService = require(script.Parent.DuelService)
local QuestTable = require(ReplicatedStorage.Config.QuestTable)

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

local function teleport(player: Player, pos: Vector3)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then
		hrp.CFrame = CFrame.new(pos)
	end
end

local function prof(player: Player)
	local session = ProfileService.getSession(player.UserId)
	return if session then session.profile else nil
end

local function fire(player: Player, eventId: string)
	local p = prof(player)
	if not p then
		return
	end
	local ok = StoryHandlers.handleEvent(p, eventId)
	sync(player)
	log(p.story.activeQuestId .. "/" .. p.story.activeStepId .. " evt=" .. eventId .. " ok=" .. tostring(ok))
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
	teleport(player, Vector3.new(-5, 4, -5))
	fire(player, "ms_cold_open_done")
	teleport(player, Vector3.new(-10, 4, -14))
	fire(player, "ms_phone_done")
	fire(player, "ms_blackout_done")
	fire(player, "ms_lamp_done")
	teleport(player, Vector3.new(70, 4, 5))
	fire(player, "ms_enter_street")
	fire(player, "ms_chains_heard")
	teleport(player, Vector3.new(85, 4, -55))
	fire(player, "ms_sparks_heard")
	fire(player, "ms_conflict_done")
	local p = prof(player)
	if p then
		StoryHandlers.handleMsRazorChoice(p, "negotiate")
		sync(player)
		log("razor_negotiate")
		beatWait()
	end
	teleport(player, Vector3.new(70, 4, 5))
	fire(player, "ms_razor_resolved")
	teleport(player, Vector3.new(5, 4, 118))
	fire(player, "ms_crypt_entered")
	p = prof(player)
	if p then
		for _, mark in { "house", "chain", "spark" } do
			StoryHandlers.handleMsSymbol(p, mark)
			sync(player)
			beatWait()
		end
	end
	fire(player, "ms_cctv_seen")
	fire(player, "ms_comms_done")
	p = prof(player)
	if p then
		StoryHandlers.handleMsFork(p, "right")
		sync(player)
		beatWait()
	end
	teleport(player, Vector3.new(78, 4, -58))
	fire(player, "ms_companion_meet")
	fire(player, "ms_radio_found")
	fire(player, "ms_generator_on")
	runDuel(player)
	teleport(player, Vector3.new(70, 4, 5))
	fire(player, "ms_warning_heard")
	teleport(player, Vector3.new(88, 8, -65))
	fire(player, "ms_twist_seen")
	fire(player, "ms_ch1_complete")
	log("finale_done")
	workspace:SetAttribute("PlaytestComplete", true)
end

return DevPlaytest