--!strict
local AngelinaLines = {}

export type Lang = "ru" | "uk" | "en" | "da"
export type Context =
	"welcome"
	| "move"
	| "interact"
	| "job"
	| "shop"
	| "duel"
	| "save"
	| "stuck"
	| "ms_cold"
	| "ms_goal"
	| "ms_controls"
	| "ms_companion"

local lines: { [Context]: { [Lang]: string } } = {
	ms_cold = {
		ru = "Если ты это слышишь — они уже нашли меня. Не верь нашивке с цепью. Цель вверху экрана.",
		uk = "Якщо ти це чуєш — вони вже знайшли мене. Не вір нашивці з ланцюгом. Ціль зверху.",
		en = "If you hear this — they already found me. Do not trust the chain patch. Your goal is at the top.",
		da = "Hvis du hører det — har de allerede fundet mig. Stol ikke på kæde-mærket. Målet står øverst.",
	},
	ms_goal = {
		ru = "Ангелины нет в комнате. Подойди к телефону на окне и нажми E или круглую кнопку.",
		uk = "Ангеліни немає. Підійди до телефону на вікні й натисни E або круглу кнопку.",
		en = "Angelina is not here. Go to the phone on the windowsill and press E or the round button.",
		da = "Angelina er her ikke. Gå til telefonen og tryk E eller den runde knap.",
	},
	ms_controls = {
		ru = "W A S D — идти, Space — прыжок, E — делать то, что написано в цели. На телефоне — джойстик и кнопка слева внизу.",
		uk = "W A S D — рух, Space — стрибок, E — робити те, що в цілі. На телефоні — джойстик і кнопка зліва внизу.",
		en = "W A S D — walk, Space — jump, E — do what the objective says. On phone — joystick and button bottom-left.",
		da = "W A S D — gå, Space — hop, E — gør det målet siger. På mobil — joystick og knap nederst til venstre.",
	},
	ms_companion = {
		ru = "Вот я. Не экран. Если увидишь моё лицо на башне — это не эти ноги и не этот голос.",
		uk = "Ось я. Не екран. Якщо побачиш моє обличчя на башті — це не ці ноги й не цей голос.",
		en = "Here I am. Not a screen. If you see my face on the tower, that is not these legs and not this voice.",
		da = "Her er jeg. Ikke en skærm. Hvis du ser mit ansigt på tårnet, er det ikke de her ben.",
	},
	welcome = {
		ru = "Привет! Я Ангелина. Следуй цели вверху — я подскажу, если нажмёшь «Помоги».",
		uk = "Привіт! Я Ангеліна. Спочатку обери образ — панки люблять індивідуальність.",
		en = "Hi! I'm Angelina. Pick a look first — punks love personality.",
		da = "Hej! Jeg er Angelina. Vælg et look først — punks elsker personlighed.",
	},
	move = {
		ru = "Сначала подойдём поближе. На расстоянии через всю комнату даже панки пока не телепаты.",
		uk = "Спочатку підійдемо ближче. На відстані через усю кімнату навіть панки поки не телепати.",
		en = "Let's get closer first. Even punks aren't telepaths across the room.",
		da = "Lad os komme tættere på først. Selv punks er ikke telepater på tværs af rummet.",
	},
	interact = {
		ru = "Нажми кнопку взаимодействия, когда увидишь подсказку. На телефоне — круглая кнопка.",
		uk = "Натисни кнопку взаємодії, коли побачиш підказку. На телефоні — кругла кнопка.",
		en = "Press interact when you see the prompt. On mobile — the round button.",
		da = "Tryk på interager, når du ser prompten. På mobil — den runde knap.",
	},
	job = {
		ru = "Монет маловато. Давай найдём работу — диван, к сожалению, зарплату не выдаёт.",
		uk = "Монет замало. Знайдемо роботу — диван, на жаль, зарплату не видає.",
		en = "Short on coins. Let's find work — couches don't pay, sadly.",
		da = "Få mønter. Lad os finde arbejde — sofaer betaler desværre ikke.",
	},
	shop = {
		ru = "В магазине на улице можно купить декор. Сначала проверь цену.",
		uk = "У магазині на вулиці можна купити декор. Спочатку перевір ціну.",
		en = "The street shop sells decor. Check the price first.",
		da = "Butikken på gaden sælger dekoration. Tjek prisen først.",
	},
	duel = {
		ru = "В дуэли: атака, блок, уклон. Рейзор сдержится — это учебный бой.",
		uk = "У дуелі: атака, блок, ухилення. Рейзор стриматиметься — це навчальний бій.",
		en = "In duels: attack, block, dodge. Razor holds back — training fight.",
		da = "I dueller: angreb, blok, undvig. Razor holder igen — træningskamp.",
	},
	save = {
		ru = "Получилось! Теперь сохраним успех. Красивый выход тоже часть плана.",
		uk = "Вийшло! Тепер збережемо успіх. Гарний вихід теж частина плану.",
		en = "Nice! Let's save that win. A clean exit is part of the plan.",
		da = "Fedt! Lad os gemme det. En pæn afslutning er også en del af planen.",
	},
	stuck = {
		ru = "Застряла цель? Открой журнал — там текущий шаг.",
		uk = "Застрягла ціль? Відкрий журнал — там поточний крок.",
		en = "Stuck? Open the journal — your current step is there.",
		da = "Fast? Åbn journalen — dit nuværende trin står der.",
	},
}

function AngelinaLines.forContext(ctx: Context, lang: Lang): string
	local row = lines[ctx]
	if row == nil then
		return ""
	end
	return row[lang] or row.en or ""
end

return AngelinaLines
