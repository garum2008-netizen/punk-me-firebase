--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AngelinaC2GuideCatalog = require(ReplicatedStorage.Config.AngelinaC2GuideCatalog)
local AngelinaC2VoiceManifest = require(ReplicatedStorage.Config.AngelinaC2VoiceManifest)
local AngelinaC2EmotionManifest = require(ReplicatedStorage.Config.AngelinaC2EmotionManifest)
local MsCh1ObjectiveGuide = require(ReplicatedStorage.Config.MsCh1ObjectiveGuide)
local QuestTable = require(ReplicatedStorage.Config.QuestTable)

export type PlayedMap = { [string]: boolean }

local AngelinaC2GuideService = {}

local playedByUser: { [number]: PlayedMap } = {}
local remoteLine: RemoteEvent? = nil

local function guideLang(profileLang: string): "ru" | "en"
	if profileLang == "en" then
		return "en"
	end
	return "ru"
end

local function ensureRemotes(): (RemoteEvent, RemoteEvent)
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
	end
	for _, name in { "AngelinaGuideLine", "AngelinaGuideSkip" } do
		if not folder:FindFirstChild(name) then
			local ev = Instance.new("RemoteEvent")
			ev.Name = name
			ev.Parent = folder
		end
	end
	local line = folder:WaitForChild("AngelinaGuideLine") :: RemoteEvent
	local skip = folder:WaitForChild("AngelinaGuideSkip") :: RemoteEvent
	return line, skip
end

function AngelinaC2GuideService.resetRun(userId: number)
	playedByUser[userId] = {}
end

function AngelinaC2GuideService.markPlayed(userId: number, lineId: string)
	local m = playedByUser[userId]
	if not m then
		m = {}
		playedByUser[userId] = m
	end
	m[lineId] = true
end

function AngelinaC2GuideService.hasPlayed(userId: number, lineId: string): boolean
	local m = playedByUser[userId]
	return m ~= nil and m[lineId] == true
end

local function emotionImageId(emotion: string): string
	for _, row in AngelinaC2EmotionManifest.slots do
		if row.emotion == emotion and row.robloxImageId ~= "" then
			return row.robloxImageId
		end
	end
	return ""
end

function AngelinaC2GuideService.pushLineReplay(player: Player, lineId: string, lang: "ru" | "en")
	local line = AngelinaC2GuideCatalog.get(lineId)
	if not line then
		return
	end
	local audioId = AngelinaC2VoiceManifest.audioId(lineId, lang)
	local duration = AngelinaC2VoiceManifest.duration(lineId, lang)
	local ev = remoteLine
	if ev then
		ev:FireClient(player, {
			lineId = lineId,
			emotion = line.emotion,
			text = AngelinaC2GuideCatalog.text(line, lang),
			lang = lang,
			audioId = audioId,
			durationSec = duration,
			imageId = emotionImageId(line.emotion),
			replay = true,
		})
	end
end

function AngelinaC2GuideService.pushLine(player: Player, lineId: string, lang: "ru" | "en")
	local line = AngelinaC2GuideCatalog.get(lineId)
	if not line then
		return
	end
	if AngelinaC2GuideService.hasPlayed(player.UserId, lineId) then
		return
	end
	AngelinaC2GuideService.markPlayed(player.UserId, lineId)
	local audioId = AngelinaC2VoiceManifest.audioId(lineId, lang)
	local duration = AngelinaC2VoiceManifest.duration(lineId, lang)
	local ev = remoteLine
	if ev then
		ev:FireClient(player, {
			lineId = lineId,
			emotion = line.emotion,
			text = AngelinaC2GuideCatalog.text(line, lang),
			lang = lang,
			audioId = audioId,
			durationSec = duration,
			imageId = emotionImageId(line.emotion),
		})
	end
end

function AngelinaC2GuideService.tryTrigger(player: Player, trigger: string, lang: "ru" | "en")
	for _, line in AngelinaC2GuideCatalog.forTrigger(trigger) do
		if not AngelinaC2GuideService.hasPlayed(player.UserId, line.lineId) then
			AngelinaC2GuideService.pushLine(player, line.lineId, lang)
		end
	end
end

function AngelinaC2GuideService.onProfileReady(player: Player, profile: any)
	local story = profile.story
	if story == nil or story.activeQuestId ~= QuestTable.MS_CH1 then
		return
	end
	local msDone = story.completedQuests[QuestTable.MS_CH1] == true or story.flags["ms_ch1_done"] == true
	if msDone then
		return
	end
	local lang = guideLang(profile.language or "ru")
	AngelinaC2GuideService.tryTrigger(player, "guide:play", lang)
end

function AngelinaC2GuideService.onQuestEvent(player: Player, eventId: string, profile: any)
	local lang = guideLang(profile.language or "ru")
	if eventId == "ms_enter_street" then
		AngelinaC2GuideService.tryTrigger(player, "event:ms_enter_street", lang)
	elseif eventId == "ms_crypt_entered" then
		AngelinaC2GuideService.tryTrigger(player, "zone:zone_cemetery", lang)
	elseif eventId == "ms_ch1_complete" then
		AngelinaC2GuideService.pushLineReplay(player, "ch1_cemetery_shift", lang)
	end
end

function AngelinaC2GuideService.onHouseZone(player: Player, zoneId: string, profile: any)
	local story = profile.story
	if story == nil or story.activeQuestId ~= QuestTable.MS_CH1 then
		return
	end
	local trigger = "zone:" .. zoneId
	if zoneId == "zone_hall" or zoneId == "zone_room" then
		local lang = guideLang(profile.language or "ru")
		AngelinaC2GuideService.tryTrigger(player, trigger, lang)
	end
end

function AngelinaC2GuideService.onGuideZone(player: Player, zoneId: string, profile: any)
	if zoneId ~= "zone_cemetery" then
		return
	end
	local story = profile.story
	if story == nil or story.activeQuestId ~= QuestTable.MS_CH1 then
		return
	end
	local lang = guideLang(profile.language or "ru")
	AngelinaC2GuideService.tryTrigger(player, "zone:zone_cemetery", lang)
end

function AngelinaC2GuideService.helpForStep(player: Player, profile: any)
	local story = profile.story
	if not story or story.activeQuestId ~= QuestTable.MS_CH1 then
		return
	end
	local guide = MsCh1ObjectiveGuide.forStep(story.activeStepId)
	local lineId = guide and guide.helpLineId
	if lineId then
		local lang = guideLang(profile.language or "ru")
		AngelinaC2GuideService.pushLineReplay(player, lineId, lang)
	end
	local ev = remoteLine
	if ev then
		ev:FireClient(player, { action = "pulse_guide" })
	end
end

function AngelinaC2GuideService.start()
	local lineEv, skipEv = ensureRemotes()
	remoteLine = lineEv
	skipEv.OnServerEvent:Connect(function(player)
		lineEv:FireClient(player, { action = "skip" })
	end)
	Players.PlayerRemoving:Connect(function(player)
		playedByUser[player.UserId] = nil
	end)
end

return AngelinaC2GuideService
