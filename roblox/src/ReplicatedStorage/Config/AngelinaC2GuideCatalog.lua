--!strict
--[[
	Angelina C-v2 story guide — Chapter 1 beats (Play → House 13 → Punk Room → Razor → cemetery).
	Sync with content/angelina_c2_guide.json for TTS builds.
]]
export type Emotion = "neutral" | "interest" | "surprise" | "fear" | "joy" | "laugh"
export type GuideLang = "ru" | "en"

export type GuideLine = {
	lineId: string,
	trigger: string,
	emotion: Emotion,
	ru: string,
	en: string,
}

local lines: { GuideLine } = {
	{
		lineId = "ch1_play_welcome",
		trigger = "guide:play",
		emotion = "joy",
		ru = "Привет! Я Ангелина — твой гид в PUNK ME. Нажми Play — и мы идём в дом номер тринадцать.",
		en = "Hi! I'm Angelina, your guide in PUNK ME. Hit Play and we're heading to House Thirteen.",
	},
	{
		lineId = "ch1_play_signal",
		trigger = "guide:play",
		emotion = "fear",
		ru = "В игре написано: Ангелина пропала. Последний сигнал — дом тринадцать. Запомним.",
		en = "The game says Angelina is missing. Last signal — House Thirteen. Remember that.",
	},
	{
		lineId = "ch1_house_entrance",
		trigger = "zone:zone_hall",
		emotion = "surprise",
		ru = "Дом номер тринадцать. Дверь открылась сама — не шутка.",
		en = "House Thirteen. The door opened by itself — not a joke.",
	},
	{
		lineId = "ch1_punk_room",
		trigger = "zone:zone_room",
		emotion = "joy",
		ru = "Панк-рум! Неон PUNK ME, диваны, огоньки. Лучшая стартовая точка.",
		en = "Punk Room! PUNK ME neon, sofas, little lights. Best starting spot.",
	},
	{
		lineId = "ch1_punk_room_wait",
		trigger = "zone:zone_room",
		emotion = "interest",
		ru = "Осмотри комнату. Если что-то сдвинется — мы заметим.",
		en = "Look around the room. If anything moves, we'll notice.",
	},
	{
		lineId = "ch1_street_razor",
		trigger = "event:ms_enter_street",
		emotion = "surprise",
		ru = "Мы на Гэнг-стрит. Это Рейзор — с ним поговорим о цепи и пропаже.",
		en = "We're on Gang Street. That's Razor — we'll talk chains and the missing signal.",
	},
	{
		lineId = "ch1_street_razor_hoodie",
		trigger = "event:ms_enter_street",
		emotion = "interest",
		ru = "Смотри на худи: черепа и крестики. Нашивку с цепью ищем внимательно.",
		en = "Check his hoodie: skulls and crosses. Watch for a chain patch.",
	},
	{
		lineId = "ch1_cemetery_gate",
		trigger = "zone:zone_cemetery",
		emotion = "fear",
		ru = "Ночная смена. Кладбище банды — на воротах REST IN PUNK.",
		en = "Night shift. The gang cemetery — the gate says REST IN PUNK.",
	},
	{
		lineId = "ch1_cemetery_shift",
		trigger = "zone:zone_cemetery",
		emotion = "joy",
		ru = "Скамейка, огоньки у ограды. Смена наша — выдержим вместе.",
		en = "A bench, lights by the fence. Our shift — we'll get through it together.",
	},
}

local byId: { [string]: GuideLine } = {}
for _, row in lines do
	byId[row.lineId] = row
end

local AngelinaC2GuideCatalog = {}

function AngelinaC2GuideCatalog.all(): { GuideLine }
	return lines
end

function AngelinaC2GuideCatalog.get(lineId: string): GuideLine?
	return byId[lineId]
end

function AngelinaC2GuideCatalog.forTrigger(trigger: string): { GuideLine }
	local out: { GuideLine } = {}
	for _, row in lines do
		if row.trigger == trigger then
			table.insert(out, row)
		end
	end
	return out
end

function AngelinaC2GuideCatalog.text(line: GuideLine, lang: GuideLang): string
	if lang == "ru" then
		return line.ru
	end
	return line.en
end

return AngelinaC2GuideCatalog
