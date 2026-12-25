--!strict
--[[ Chapter 1 objective beam targets + Angelina C-v2 help voice line per step. ]]
export type StepGuide = {
	beaconName: string,
	beaconKind: "part" | "zone" | "npc",
	labelRu: string,
	labelEn: string,
	helpLineId: string?,
	autoVoice: boolean?,
}

local guides: { [string]: StepGuide } = {
	ms_cold_open = {
		beaconName = "ms_phone",
		beaconKind = "part",
		labelRu = "Кот и телефон",
		labelEn = "Cat & phone",
		helpLineId = "ch1_play_welcome",
		autoVoice = true,
	},
	ms_phone = {
		beaconName = "ms_phone",
		beaconKind = "part",
		labelRu = "Кот и телефон",
		labelEn = "Cat & phone",
		helpLineId = "ch1_play_signal",
		autoVoice = true,
	},
	ms_blackout = {
		beaconName = "ms_lamp",
		beaconKind = "part",
		labelRu = "Лампа",
		labelEn = "The lamp",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_lamp = {
		beaconName = "ms_lamp",
		beaconKind = "part",
		labelRu = "Лампа",
		labelEn = "The lamp",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_street = {
		beaconName = "house13_street_exit",
		beaconKind = "part",
		labelRu = "На улицу!",
		labelEn = "To the street!",
		helpLineId = "ch1_street_razor",
		autoVoice = true,
	},
	ms_chains = {
		beaconName = "npc_razor",
		beaconKind = "npc",
		labelRu = "Рейзор",
		labelEn = "Razor",
		helpLineId = "ch1_street_razor",
		autoVoice = false,
	},
	ms_sparks = {
		beaconName = "npc_spark",
		beaconKind = "npc",
		labelRu = "Искра",
		labelEn = "Spark",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_conflict = {
		beaconName = "npc_razor",
		beaconKind = "npc",
		labelRu = "Рейзор",
		labelEn = "Razor",
		helpLineId = "ch1_street_razor_hoodie",
		autoVoice = false,
	},
	ms_razor_choice = {
		beaconName = "npc_razor",
		beaconKind = "npc",
		labelRu = "Рейзор",
		labelEn = "Razor",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_razor_resolved = {
		beaconName = "ms_crypt_gate",
		beaconKind = "part",
		labelRu = "В ход",
		labelEn = "Passage",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_crypt = {
		beaconName = "ms_crypt_gate",
		beaconKind = "part",
		labelRu = "Кладбище",
		labelEn = "Crypt",
		helpLineId = "ch1_cemetery_gate",
		autoVoice = true,
	},
	ms_symbols = {
		beaconName = "ms_symbols",
		beaconKind = "part",
		labelRu = "Знаки",
		labelEn = "Symbols",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_cctv = {
		beaconName = "ms_cctv",
		beaconKind = "part",
		labelRu = "Камера",
		labelEn = "Camera",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_comms = {
		beaconName = "ms_earpiece",
		beaconKind = "part",
		labelRu = "Наушник",
		labelEn = "Earpiece",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_fork = {
		beaconName = "ms_fork",
		beaconKind = "part",
		labelRu = "Выбор пути",
		labelEn = "Choose path",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_companion = {
		beaconName = "ms_stall",
		beaconKind = "part",
		labelRu = "Ларёк",
		labelEn = "Stall",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_radio = {
		beaconName = "ms_stall",
		beaconKind = "part",
		labelRu = "Радио",
		labelEn = "Radio",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_generator = {
		beaconName = "ms_generator",
		beaconKind = "part",
		labelRu = "Генератор",
		labelEn = "Generator",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_tower_duel = {
		beaconName = "npc_razor",
		beaconKind = "npc",
		labelRu = "Дуэль",
		labelEn = "Duel",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_warning = {
		beaconName = "npc_razor",
		beaconKind = "npc",
		labelRu = "Рейзор",
		labelEn = "Razor",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_twist = {
		beaconName = "ms_tower_screen",
		beaconKind = "part",
		labelRu = "Башня",
		labelEn = "Tower",
		helpLineId = nil,
		autoVoice = false,
	},
	ms_finale = {
		beaconName = "ms_finale",
		beaconKind = "part",
		labelRu = "Финал",
		labelEn = "Finale",
		helpLineId = "ch1_cemetery_shift",
		autoVoice = false,
	},
}

local MsCh1ObjectiveGuide = {}

function MsCh1ObjectiveGuide.forStep(stepId: string): StepGuide?
	return guides[stepId]
end

function MsCh1ObjectiveGuide.label(guide: StepGuide, lang: "ru" | "en"): string
	return if lang == "en" then guide.labelEn else guide.labelRu
end

function MsCh1ObjectiveGuide.fallbackFromBeacon(beacon: string?): StepGuide?
	if not beacon or beacon == "" then
		return nil
	end
	if string.sub(beacon, 1, 4) == "npc_" then
		local npcLabels: { [string]: { ru: string, en: string } } = {
			npc_razor = { ru = "Рейзор", en = "Razor" },
			npc_spark = { ru = "Искра", en = "Spark" },
			npc_gravedigger = { ru = "Смотритель", en = "Gravedigger" },
			npc_mom = { ru = "Мама", en = "Mom" },
		}
		local row = npcLabels[beacon]
		return {
			beaconName = beacon,
			beaconKind = "npc",
			labelRu = if row then row.ru else "Друг",
			labelEn = if row then row.en else "Friend",
			helpLineId = nil,
			autoVoice = false,
		}
	end
	local kind: "part" | "zone" = if string.sub(beacon, 1, 5) == "zone_" then "zone" else "part"
	return {
		beaconName = beacon,
		beaconKind = kind,
		labelRu = "Цель",
		labelEn = "Goal",
		helpLineId = nil,
		autoVoice = false,
	}
end

return MsCh1ObjectiveGuide