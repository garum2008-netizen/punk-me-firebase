--!strict
--[[ Friendly RU/EN proximity prompt copy — never show raw part/MsEvent ids to players. ]]
export type PromptCopy = {
	actionRu: string,
	actionEn: string,
	objectRu: string,
	objectEn: string,
}

local PromptCopyByKey: { [string]: PromptCopy } = {
	phone_watch = {
		actionRu = "Посмотреть",
		actionEn = "Watch",
		objectRu = "Телефон у кота",
		objectEn = "Cat's Phone",
	},
	lamp_use = {
		actionRu = "Зажечь",
		actionEn = "Light",
		objectRu = "Лампа",
		objectEn = "Lamp",
	},
	blackout = {
		actionRu = "Искать",
		actionEn = "Search",
		objectRu = "Темнота",
		objectEn = "Darkness",
	},
	house_exit = {
		actionRu = "Выйти",
		actionEn = "Exit",
		objectRu = "Дверь на улицу",
		objectEn = "Door to Street",
	},
	npc_talk = {
		actionRu = "Поговорить",
		actionEn = "Talk",
		objectRu = "Друг",
		objectEn = "Friend",
	},
	ms_prop = {
		actionRu = "Взаимодействовать",
		actionEn = "Interact",
		objectRu = "Подсказка",
		objectEn = "Clue",
	},
	crypt_enter = {
		actionRu = "Войти",
		actionEn = "Enter",
		objectRu = "Ход под кладбищем",
		objectEn = "Cemetery passage",
	},
	finale = {
		actionRu = "Завершить",
		actionEn = "Finish",
		objectRu = "Финал главы 1",
		objectEn = "Chapter 1 finale",
	},
	tower = {
		actionRu = "Смотреть",
		actionEn = "Watch",
		objectRu = "Башня",
		objectEn = "Tower",
	},
	generator = {
		actionRu = "Включить",
		actionEn = "Power on",
		objectRu = "Генератор",
		objectEn = "Generator",
	},
	stall_radio = {
		actionRu = "Радио",
		actionEn = "Radio",
		objectRu = "Ларёк",
		objectEn = "Stall",
	},
	symbols = {
		actionRu = "Знаки",
		actionEn = "Symbols",
		objectRu = "Три отметки",
		objectEn = "Three marks",
	},
	cctv = {
		actionRu = "Смотреть",
		actionEn = "Watch",
		objectRu = "Камера",
		objectEn = "Security cam",
	},
	comms = {
		actionRu = "Слушать",
		actionEn = "Listen",
		objectRu = "Наушник",
		objectEn = "Earpiece",
	},
}

local NpcObject: { [string]: PromptCopy } = {
	npc_razor = { actionRu = "Поговорить", actionEn = "Talk", objectRu = "Рейзор", objectEn = "Razor" },
	npc_spark = { actionRu = "Поговорить", actionEn = "Talk", objectRu = "Искра", objectEn = "Spark" },
	npc_gravedigger = {
		actionRu = "Работа",
		actionEn = "Job",
		objectRu = "Смотритель",
		objectEn = "Gravedigger",
	},
	npc_mom = { actionRu = "Поговорить", actionEn = "Talk", objectRu = "Мама", objectEn = "Mom" },
	npc_shnurok = { actionRu = "Погладить", actionEn = "Pet", objectRu = "Шнурок", objectEn = "Shnurok" },
}

local MsCh1PromptCatalog = {}

function MsCh1PromptCatalog.get(promptKey: string): PromptCopy?
	return PromptCopyByKey[promptKey]
end

function MsCh1PromptCatalog.forNpc(npcId: string): PromptCopy?
	return NpcObject[npcId]
end

function MsCh1PromptCatalog.apply(promptKey: string, lang: "ru" | "en"): (string, string)
	local row = PromptCopyByKey[promptKey]
	if not row then
		return if lang == "en" then "Interact" else "Взаимодействовать", if lang == "en" then "Something" else "Что-то"
	end
	if lang == "en" then
		return row.actionEn, row.objectEn
	end
	return row.actionRu, row.objectRu
end

function MsCh1PromptCatalog.applyNpc(npcId: string, lang: "ru" | "en"): (string, string)
	local row = NpcObject[npcId]
	if not row then
		return MsCh1PromptCatalog.apply("npc_talk", lang)
	end
	if lang == "en" then
		return row.actionEn, row.objectEn
	end
	return row.actionRu, row.objectRu
end

function MsCh1PromptCatalog.isFriendlyObjectText(text: string): boolean
	if text == "" then
		return true
	end
	if string.match(text, "^ms_") then
		return false
	end
	if string.match(text, "^npc_") then
		return false
	end
	if text == "Missing Signal" then
		return false
	end
	return true
end

return MsCh1PromptCatalog