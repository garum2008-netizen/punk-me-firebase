--!strict
local ProfileSchema = require("../../src/ReplicatedStorage/Shared/ProfileSchema")
local QuestTable = require("../../src/ReplicatedStorage/Config/QuestTable")
local QuestEngine = require("../../src/ReplicatedStorage/Shared/QuestEngine")
local MissingSignalEngine = require("../../src/ReplicatedStorage/Shared/MissingSignalEngine")
local Economy = require("../../src/ReplicatedStorage/Shared/Economy")

export type RunOptions = {
	razorPath: "negotiate" | "beat" | "outwit",
	forkChoice: "right" | "wrong",
	language: "ru" | "en",
}

export type RunResult = {
	ok: boolean,
	error: string?,
	finalStepId: string?,
	finalQuestId: string?,
	msDone: boolean,
}

local MS = QuestTable.MS_CH1

local Ch1E2ESimulator = {}

local function applyGrants(profile: ProfileSchema.Profile, grant: QuestEngine.GrantResult)
	if grant.granted then
		profile.coins += grant.coinsDelta
		if grant.xpDelta > 0 then
			profile.xp, profile.level = Economy.applyXp(profile.xp + grant.xpDelta, profile.level)
		end
	end
end

local function touchMsFlags(story: QuestEngine.StoryState, eventId: string)
	if eventId == "ms_lamp_done" then
		story.flags["writing_seen"] = true
	elseif eventId == "ms_companion_meet" then
		story.flags["companion"] = true
	elseif eventId == "ms_twist_seen" then
		story.flags["twist_seen"] = true
	elseif eventId == "ms_generator_on" then
		story.flags["generator_on"] = true
	elseif eventId == "ms_ch1_complete" then
		story.flags["ms_ch1_done"] = true
	end
end

local function fire(profile: ProfileSchema.Profile, eventId: string): boolean
	local story = profile.story
	touchMsFlags(story, eventId)
	if eventId == "ms_razor_resolved" then
		if story.activeStepId ~= "ms_razor_resolved" then
			return false
		end
		local path = story.decisions["ms_razor_path"]
		if path == "beat" and not story.flags["ms_duel_won"] then
			return false
		end
		if path == "negotiate" and not story.flags["writing_seen"] then
			return false
		end
	end
	local ok, grant = QuestEngine.trySpecial(story, eventId, { coins = profile.coins })
	if grant then
		applyGrants(profile, grant)
	end
	return ok
end

local function razorChoice(profile: ProfileSchema.Profile, path: string): boolean
	local story = profile.story
	if story.activeQuestId ~= MS or story.activeStepId ~= "ms_razor_choice" then
		return false
	end
	if not MissingSignalEngine.isRazorPath(path) then
		return false
	end
	if not QuestEngine.setDecision(story, "ms_razor_path", path) then
		return false
	end
	local ok, grant = QuestEngine.tryCompleteEvent(story, "ms_razor_path_picked")
	if ok and grant then
		applyGrants(profile, grant)
	end
	return ok
end

local function symbol(profile: ProfileSchema.Profile, mark: string): boolean
	local story = profile.story
	if story.activeQuestId ~= MS or story.activeStepId ~= "ms_symbols" then
		return false
	end
	local ok, progress = MissingSignalEngine.submitSymbol(story.msSymbolProgress, mark)
	if not ok then
		story.msSymbolProgress = 0
		return false
	end
	story.msSymbolProgress = progress
	if MissingSignalEngine.symbolsComplete(progress) then
		return fire(profile, "ms_symbols_ok")
	end
	return true
end

local function fork(profile: ProfileSchema.Profile, choice: string): boolean
	local story = profile.story
	if story.activeQuestId ~= MS or story.activeStepId ~= "ms_fork" then
		return false
	end
	if choice ~= "wrong" and choice ~= "right" then
		return false
	end
	QuestEngine.setDecision(story, "ms_fork", choice)
	return fire(profile, "ms_fork_chosen")
end

local function duelWin(profile: ProfileSchema.Profile): boolean
	local story = profile.story
	if story.activeQuestId ~= MS then
		return false
	end
	story.flags["ms_duel_won"] = true
	if story.activeStepId == "ms_razor_resolved" then
		return fire(profile, "ms_razor_resolved")
	end
	if story.activeStepId == "ms_tower_duel" then
		return fire(profile, "ms_tower_duel_done")
	end
	return false
end

local function fail(profile: ProfileSchema.Profile, why: string): RunResult
	return {
		ok = false,
		error = why .. " at quest=" .. profile.story.activeQuestId .. " step=" .. profile.story.activeStepId,
		finalStepId = profile.story.activeStepId,
		finalQuestId = profile.story.activeQuestId,
		msDone = profile.story.flags["ms_ch1_done"] == true,
	}
end

local function success(profile: ProfileSchema.Profile): RunResult
	return {
		ok = true,
		error = nil,
		finalStepId = profile.story.activeStepId,
		finalQuestId = profile.story.activeQuestId,
		msDone = profile.story.flags["ms_ch1_done"] == true or profile.story.chapterComplete[1] == true,
	}
end

function Ch1E2ESimulator.newProfile(lang: "ru" | "en"): ProfileSchema.Profile
	local p = ProfileSchema.defaultProfile()
	p.language = lang
	return p
end

function Ch1E2ESimulator.run(profile: ProfileSchema.Profile, opts: RunOptions): RunResult
	local st = profile.story
	if st.activeQuestId ~= MS then
		return fail(profile, "expected MS_CH1 start")
	end

	for _, ev in {
		"ms_cold_open_done",
		"ms_phone_done",
		"ms_blackout_done",
		"ms_lamp_done",
		"ms_enter_street",
		"ms_chains_heard",
		"ms_sparks_heard",
		"ms_conflict_done",
	} do
		if not fire(profile, ev) then
			return fail(profile, "event " .. ev)
		end
	end

	if not razorChoice(profile, opts.razorPath) then
		return fail(profile, "razor_choice " .. opts.razorPath)
	end

	if opts.razorPath == "beat" and st.activeStepId == "ms_razor_resolved" then
		if not duelWin(profile) then
			return fail(profile, "razor_beat_duel")
		end
	elseif st.activeStepId == "ms_razor_resolved" then
		if not fire(profile, "ms_razor_resolved") then
			return fail(profile, "razor_resolved")
		end
	end

	if not fire(profile, "ms_crypt_entered") then
		return fail(profile, "event ms_crypt_entered")
	end

	if st.activeStepId == "ms_symbols" then
		for _, mark in { "house", "chain", "spark" } do
			if not symbol(profile, mark) then
				return fail(profile, "symbol " .. mark)
			end
		end
	end

	for _, ev in { "ms_cctv_seen", "ms_comms_done" } do
		if not fire(profile, ev) then
			return fail(profile, "event " .. ev)
		end
	end

	if not fork(profile, opts.forkChoice) then
		return fail(profile, "fork " .. opts.forkChoice)
	end

	for _, ev in { "ms_companion_meet", "ms_radio_found", "ms_generator_on" } do
		if not fire(profile, ev) then
			return fail(profile, "event " .. ev)
		end
	end

	if st.activeStepId == "ms_tower_duel" then
		if not duelWin(profile) then
			return fail(profile, "tower_duel")
		end
	end

	for _, ev in { "ms_warning_heard", "ms_twist_seen", "ms_ch1_complete" } do
		if not fire(profile, ev) then
			return fail(profile, "event " .. ev)
		end
	end

	if profile.story.completedQuests[MS] ~= true and profile.story.flags["ms_ch1_done"] ~= true then
		return fail(profile, "chapter1 not marked complete")
	end

	return success(profile)
end

return Ch1E2ESimulator