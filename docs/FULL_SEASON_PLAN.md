# FULL_SEASON_PLAN — PUNK ME ANGEL (сезон 5 глав)

Документ t1828u/t1829u: **остановка точечного Roblox-фикса**; один честный план сезона для решения владельца.  
Дата: 2026-11-29.

---

## 0. Текущая правда (без приукрашивания)

- **Roblox-порт Ch1 не готов как «игра»:** у Inna в Studio — звёздное небо, кубы, UI `Label`, шум 2–3 с; файлы вроде `backup/...210035` — **битая** разметка bootstrap, не продакшен.
- **Веб Ch1 (punk-me-firebase, PR #76 / #79)** — **рабочий** интерактивный «Missing Signal» (Three.js), сюжет, экран, VO-слоты; это единственный **играбельный** прототип гл.1 сейчас.
- **Roblox** содержит **логику квестов на 5 глав** (QuestTable), но **мир — процедурные Part-заглушки**, меши Meshy **не в игре** без upload в Roblox (owner GO).
- Дальнейшие микропатчи Rojo **без сезонной дисциплины = трата токенов** — согласно решению владельца останавливаемся и планируем сезон.

---

## 1. Инвентарь: что реально есть

### 1.1 punk-me-firebase (веб, PR #76 / #79)

| Актив | Статус | Лицензия / примечание |
|-------|--------|------------------------|
| **Сюжет «House 13: The Missing Signal»** | **Готовое направление**, шаги, диалоги | `MissingSignalQuest.lua` зеркалит screenplay; `screenplay.json` — **на GitHub PR #79**, локально может отсутствовать |
| **chapter1-story art** (6 PNG: title, skyline, house13, street, cemetery, climax) | **Готовы**, ~300–400 KB каждый | Original PUNK ME; в Roblox **не подключены** (только референс цветов) |
| **voice-samples** ru_*.mp3 (5 шт.) | **Пробы** | Edge-TTS / не для коммерческого upload без GO; **не** финальный сезонный VO |
| **intro_slide1.ogg** (RU welcome) | **Файл есть** | Original recorded VO; в манифесте Roblox |
| **Three.js Ch1 flow** (`js/story/chapter1-flow.mjs`) | **Играбельный веб-Ch1** | Нет ограничений Roblox |
| **Meshy GLB** (punk_pink, cobalt, mohawk, razor) | **На диске** | CC BY 4.0 (Meshy); **razor** — LICENSE.txt неполный; **upload в Roblox только с GO** |
| **spark.glb** | **MISSING** | Упоминается в порт-доках |
| Квесты гл. 2–5 (веб / data) | **Частично** в репо / docs | Не доведены до «15 мин полированного» как Ch1 web |

**Плейсхолдер / void:** процедурные Part в Roblox, пустой viewport при сломанном `.rbxlx`, UI `Label` при несрабатывании клиента/сервера, TTS-пробы вместо сезонного VO.

### 1.2 punk-me-roblox

| Актив | Статус |
|-------|--------|
| **QuestTable / MissingSignalQuest** | 5 глав **на уровне данных** (CH0, MS Ch1, initiation, hangout, cemetery, castle + MS) |
| **AngelinaLines, VoiceManifest, диалоги, выборы** | В коде; **VO id пустые** без upload |
| **4 upload-ready** (~14 MB) + razor unconfirmed | См. `ASSET_UPLOAD_SHORTLIST_PUNKME.md` |
| **Порт `.rbxlx`** | Требует `scripts/build_port.sh` + `verify_port_rbxlx.py`; **не** финальная графика |
| **Lune-тесты** (17) | Shared-логика; **не** заменяют playthrough |

---

## 2. Платформа: Roblox vs веб — что реалистично для **полного** сезона

Критерий: **5 глав × 10–15 мин**, Angel City, Angelina-NPC, narrator, выборы, tutorial, озвучка, **без** `Label`/void, при **free + ограничении: нет upload без GO**.

| | **Веб (существующий Three.js)** | **Roblox** |
|--|--------------------------------|------------|
| **Ch1 сейчас** | **Играбельно**, art + flow | **Не прошёл** приёмку Inna |
| **Графика Ch1** | Art plates, сцены | Part-кубы / незагруженные GLB |
| **Озвучка** | Локальные ogg/mp3, без модерации Roblox | Audio **upload** + лимиты; GO на каждый пакет |
| **Меши персонажей** | GLB в браузере | **Upload** Meshy (4–5 GLB) + атрибуция |
| **Главы 2–5** | Нужна веб-разработка сцен | Квесты **в Lua есть**, мир/VO/полировка — **ещё не** |
| **Полированный сезон бесплатно** | **Реалистичнее** (один стек, нет Studio-риска bootstrap) | Возможно **после GO** на ассеты и **жёсткого** milestone-процесса |
| **Монетизация / масштаб Roblox** | Нет | Да (если позже нужна) |

**Рекомендация (с доказательствами):**

1. **Закончить сезон сначала на веб** как *Interactive Life Story Simulator* (инструмент уже играет Ch1).  
2. **Roblox** — **порт сезона 2-го этапа** только после: (а) owner GO на upload мешей/аудио, (б) один **UNCUT playthrough Ch1** на Roblox принят по критериям §4, (в) frozen screenplay + VO manifest на главу.  
   Иначе повтор: void, `Label`, 2–3 с шума.

---

## 3. Дизайн сезона (5 глав, 10–15 мин каждая)

| Глава | Название / линия | Локации (Angel City) | Квест / дуга | Кульминация | Крючок в след. главу |
|-------|------------------|----------------------|--------------|-------------|---------------------|
| **1** | **Missing Signal** (Дом 13) | House 13, Pumpkingrad, ларёк, башня | `q_ms_missing_signal` | Лицо Angelina на башне vs живая рядом | Кто настоящая Angelina? (гл.2) |
| **2** | Hangout / улица | Клуб-стройка, антибуллинг | `q_ch2_hangout`, `q_ch2_antibully` | Открытие/защита точки банды | Ночь на кладбище |
| **3** | Cemetery night | Кладбище, крипта, призрак | `q_ch3_cemetery_night` | Головоломка призрака, вход в склеп | Замок на горизонте |
| **4** | Castle | Башня, орган, свечи, дуэль | `q_ch4_castle` | Тайминг башни / дуэль / концерт | Истинный выбор концовки |
| **5** | Finale thread (из endings) | Замок, концерт, исповедь | `ch4_s_*` → endings | Граф / замок / сделка | Сезонный финал (owner picks ending canon) |

**Ch1 (утверждённое направление):** cold open «АНГЕЛИНА ПРОПАЛА», телефон → лампа → символы дом/цепь/искра → Рейзор → twist башня — как screenplay PR #79 и `MissingSignalQuest.lua`.

**Механики сезона:** tutorial (Ch0/выбор аватара), Angelina подсказки, выборы (Razor, ending), voiced lines (RU/UK/EN/DA), narrator cards.

---

## 4. Производство: milestones и приёмка

### M0 — Заморозка (owner, 1 раз)
- Выбор **primary платформы** для сезона (веб рекомендован).
- GO или NO-GO на **Roblox upload** (GLB + audio pack).
- Frozen `screenplay.json` + VO manifest per chapter.

### M1 — **Глава 1 ГОТОВА** (первый и обязательный)
**Поставка:** играбельный Ch1 10–15 мин, все шаги MS, тексты локализованы, VO на ключевые биты, мир/арт с первого кадра.  
**Приёмка (только видео для Inna):** агент сдаёт **один UNCUT playthrough** (screen capture), звук **чистый** (без 2–3 с мусорного шума), **нет** `Label`, мир виден **с первого кадра**, прохождение до финала гл.1. Owner **не** смотрит Studio/Rojo — только видео.

### M2 — Глава 2 (Hangout)
Те же критерии видео; reuse Angelina host + 1 новая локация полированная.

### M3 — Глава 3 (Cemetery)
Видео + головоломка без softlock.

### M4 — Глава 4–5 (Castle + endings)
Видео полного замкового акта + минимум 3 ending paths показаны в отдельных коротких клипах или одном ветвящемся прогоне (owner выберет).

### M5 — Сезон (опционально Roblox)
Параллельный порт **только** если M1–M4 на primary платформе приняты; Roblox = тот же screenplay + uploaded assets.

---

## 5. Оценка усилий и затрат (нужен owner GO)

Оценки — **агент-часы** (включённый Cursor Ultra), не календарь.

| Milestone | Агент-часы (порядок) | Платные / GO |
|-----------|----------------------|--------------|
| M0 freeze | 2–4 | — |
| M1 Ch1 веб **полировка до видео** | 40–70 | VO: запись vs лицензия; **0$** если only existing ogg + owner voice |
| M1 Ch1 Roblox **альтернатива** | 80–120 | **GO upload** ~5 GLB + ~20–40 audio; Meshy attrib. обязательна |
| M2 | 50–80 | Музыка CC0 / owner |
| M3 | 50–80 | — |
| M4–M5 | 80–120 | — |
| **Сезон веб (M1–M4)** | **~220–350 ч** | Без upload Roblox |
| **Сезон Roblox после веб** | **+150–250 ч** | **Все** mesh/audio upload — **owner GO** |

**Флаги GO:** Roblox Creator Store upload; коммерческий VO (не Edge-TTS probe); paid asset marketplace.

---

## 6. Концепт: первый кадр Ch1 (целевой вид)

**Файл:** `docs/season/CH1_CONCEPT_FIRST_SCENE.png`  
Композит из утверждённого art plate **«03-house13»** (punk-me-firebase `docs/chapter1-story/art/03-house13.png`) — целевой look для House 13 (не текущие Roblox-кубы).

**В кадре:** фиолетовая комната, неон, окно/телефон, силуэт игрока, UI: цель «АНГЕЛИНА ПРОПАЛА…», панель Angelina, без `Label`.

---

## 7. Что **не** делаем без нового решения Inna

- Автоматический Roblox Studio / Play / upload / publish.
- Новые Edge-TTS прогоны «на сдачу».
- Удаление backup, rbxlx, assets.
- Дальнейшие микрофиксы порта без принятого M1 видео.

---

*Следующий шаг владельца:* выбрать **веб-first** или **Roblox-first**; дать **GO upload** или явный **parts-only** режим; утвердить M1 acceptance = UNCUT видео Ch1.