--!strict
--[[
	House 13: The Missing Signal — глава 1 Roblox.
	Синхрон с data/story/missing-signal/screenplay.json @ PR #79.
]]

export type Lang = "ru" | "uk" | "en" | "da"

local QUEST_ID = "q_ms_missing_signal"

local function obj(ru: string, en: string, da: string): { [Lang]: string }
	return { ru = ru, uk = ru, en = en, da = da }
end

local def = {
	id = QUEST_ID,
	chapter = 1,
	startWhen = "new_player",
	rewardGrantKey = "reward_ms_ch1",
	nextQuestId = "q_ch2_hangout",
	steps = {
		{
			id = "ms_cold_open",
			completeEvent = "ms_cold_open_done",
			objective = obj(
				"АНГЕЛИНА ПРОПАЛА. Последний сигнал — Дом 13. Слушай запись.",
				"ANGELINA IS MISSING. Last signal — House 13. Listen to the recording.",
				"ANGELINA ER FORSVUNDET. Sidste signal — Hus 13. Lyt til optagelsen."
			),
			beacon = "zone_room",
			angelina = "ms_cold",
		},
		{
			id = "ms_phone",
			completeEvent = "ms_phone_done",
			objective = obj(
				"Ангелины нет. На окне кот сторожит телефон. Посмотри запись.",
				"No Angelina. A cat guards her phone on the sill. Watch the recording.",
				"Ingen Angelina. En kat vogter telefonen. Se optagelsen."
			),
			beacon = "ms_phone",
			angelina = "ms_goal",
		},
		{
			id = "ms_blackout",
			completeEvent = "ms_blackout_done",
			objective = obj(
				"Свет погас. В темноте найди лампу, о которой она говорила.",
				"Lights out. In the dark find the lamp she named.",
				"Lyset er slukket. Find lampen i mørket."
			),
			beacon = "ms_lamp",
		},
		{
			id = "ms_lamp",
			completeEvent = "ms_lamp_done",
			objective = obj(
				"Зажги лампу и прочитай запись под абажуром: дом, цепь, искра.",
				"Light the lamp. Read the writing: house, chain, spark.",
				"Tænd lampen. Læs tegnene: hus, kæde, gnist."
			),
			beacon = "ms_lamp",
		},
		{
			id = "ms_street",
			completeEvent = "ms_enter_street",
			objective = obj(
				"Выйди на улицу Тыквограда. Рейзор уже смотрит на тебя.",
				"Go out to Pumpkingrad. Razor already sees you.",
				"Gå ud i Græskarby. Razor ser dig allerede."
			),
			beacon = "zone_street",
			angelina = "ms_controls",
		},
		{
			id = "ms_chains",
			completeEvent = "ms_chains_heard",
			objective = obj(
				"Слушай версию Ржавых Цепей у Рейзора.",
				"Hear the Rusty Chains' version from Razor.",
				"Hør De Rustne Kæders version fra Razor."
			),
			beacon = "npc_razor",
		},
		{
			id = "ms_sparks",
			completeEvent = "ms_sparks_heard",
			objective = obj(
				"На площади — Искра. Услышь вторую версию.",
				"On the square — Spark. Hear the other side.",
				"På pladsen — Gnist. Hør den anden side."
			),
			beacon = "npc_spark",
		},
		{
			id = "ms_conflict",
			completeEvent = "ms_conflict_done",
			objective = obj(
				"Две версии не сходятся. Вернись к Рейзору.",
				"The two stories clash. Go back to Razor.",
				"De to historier strider. Gå tilbage til Razor."
			),
			beacon = "npc_razor",
		},
		{
			id = "ms_razor_choice",
			completeEvent = "ms_razor_path_picked",
			objective = obj(
				"Ударить, перехитрить или показать запись с лампы?",
				"Beat, outwit, or show the lamp writing?",
				"Slå, overlist eller vis skriften fra lampen?"
			),
			beacon = "npc_razor",
		},
		{
			id = "ms_razor_resolved",
			completeEvent = "ms_razor_resolved",
			objective = obj(
				"Рейзор открыл проход под кладбище.",
				"Razor gave you the passage under the cemetery.",
				"Razor gav dig passagen under kirkegården."
			),
			beacon = "npc_razor",
		},
		{
			id = "ms_crypt",
			completeEvent = "ms_crypt_entered",
			objective = obj(
				"Войди в ход под кладбищем.",
				"Enter the passage under the cemetery.",
				"Gå ind i gangen under kirkegården."
			),
			beacon = "ms_crypt_gate",
		},
		{
			id = "ms_symbols",
			completeEvent = "ms_symbols_ok",
			objective = obj(
				"Три знака с лампы: дом, потом цепь, потом искра.",
				"Three marks: house, then chain, then spark.",
				"Tre tegn: hus, så kæde, så gnist."
			),
			beacon = "ms_symbols",
		},
		{
			id = "ms_cctv",
			completeEvent = "ms_cctv_seen",
			objective = obj(
				"Смотри запись камеры до конца.",
				"Watch the camera recording to the end.",
				"Se kameraoptagelsen til ende."
			),
			beacon = "ms_cctv",
		},
		{
			id = "ms_comms",
			completeEvent = "ms_comms_done",
			objective = obj(
				"Ответь в наушник — это живая Ангелина, тела ещё нет рядом.",
				"Answer the earpiece — Angelina is alive, her body is not here yet.",
				"Svar i øresneglen — Angelina er i live, kroppen er ikke her endnu."
			),
			beacon = "ms_earpiece",
		},
		{
			id = "ms_fork",
			completeEvent = "ms_fork_chosen",
			objective = obj(
				"Кухня дома 13 или площадь с башней?",
				"House 13 kitchen or the square tower?",
				"Hus 13s køkken eller pladsens tårn?"
			),
			beacon = "ms_fork",
		},
		{
			id = "ms_companion",
			completeEvent = "ms_companion_meet",
			objective = obj(
				"Настоящая Ангелина выходит из-за ларька — первое её тело за ночь.",
				"The real Angelina steps out — her body for the first time tonight.",
				"Den rigtige Angelina træder frem — første gang i nat."
			),
			beacon = "ms_stall",
			angelina = "ms_companion",
		},
		{
			id = "ms_radio",
			completeEvent = "ms_radio_found",
			objective = obj(
				"Подними ткань ларька — под ней радио, не магазин.",
				"Lift the stall cloth — radio underneath, not a shop.",
				"Løft bodens stof — radioen gemmer sig der."
			),
			beacon = "ms_stall",
		},
		{
			id = "ms_generator",
			completeEvent = "ms_generator_on",
			objective = obj(
				"00:13. Включи генератор у башни — без монет и карт.",
				"00:13. Start the tower generator — no coins or cards.",
				"00:13. Start generatoren — ingen mønter."
			),
			beacon = "ms_generator",
		},
		{
			id = "ms_tower_duel",
			completeEvent = "ms_tower_duel_done",
			objective = obj(
				"Рейзор у башни. Смотри замах цепи — блок в миг взмаха.",
				"Razor by the tower. Watch the chain wind-up — block in that moment.",
				"Razor ved tårnet. Se kæde-opløbet — blokér i det øjeblik."
			),
			beacon = "npc_razor",
			angelina = "duel",
		},
		{
			id = "ms_warning",
			completeEvent = "ms_warning_heard",
			objective = obj(
				"После боя слушай предупреждение Рейзора.",
				"After the fight hear Razor's warning.",
				"Efter kampen: hør Razors advarsel."
			),
			beacon = "npc_razor",
		},
		{
			id = "ms_twist",
			completeEvent = "ms_twist_seen",
			objective = obj(
				"На башне её лицо. Рядом стоит настоящая — это не один голос.",
				"Her face on the tower. The real one beside you — not the same voice.",
				"Hendes ansigt på tårnet. Den rigtige ved siden af dig."
			),
			beacon = "ms_tower_screen",
		},
		{
			id = "ms_finale",
			completeEvent = "ms_ch1_complete",
			objective = obj(
				"ГЛАВА 2 — КТО НАСТОЯЩАЯ АНГЕЛИНА?",
				"CHAPTER 2 — WHO IS THE REAL ANGELINA?",
				"KAPITEL 2 — HVEM ER DEN RIGTIGE ANGELINA?"
			),
			beacon = "ms_tower_screen",
		},
	},
}

return {
	QUEST_ID = QUEST_ID,
	def = def,
}