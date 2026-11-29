# Матрица готовности — Roblox-ТЗ §14 + t104u (Колокол, 3 концовки)

Обновлено: 2026-11-28 · ветка `cursor/roblox-missing-signal-ch1-4a5c` · продолжение PR #44 + синхрон Missing Signal (PR #79 @ `eb99c18`). **Не RELEASE READY.**

Легенда: **Код** — в репозитории и lune; **Studio** — не проверялось агентом; **Частично** — логика есть, нет полных кат-сцен/озвучки.

| # | Требование | Статус | Факт |
|---|------------|--------|------|
| 1 | Запуск в Studio | Studio | `roblox/release/PunkMeAngel_Ep1.rbxlx` |
| 2 | Прохождение без разработчика | Studio | Гл.0–4: серверные механики + клиентский UI; полный UX не верифицирован |
| 3 | 2 игрока | Studio / lune | `SessionRegistry` по UserId (lune PASS); Studio NOT RUN |
| 4 | 4 языка | Частично | Переключатель RU/UK/EN/DA; не все реплики |
| 5 | Ангелина | Частично | Текст, «Помоги»; озвучка — пустые id |
| 6 | Работа, покупки, дуэль, флаеры | Код | Дуэль turn-based; 8 флаеров; магазин в зоне Shop |
| 7 | Сохранение | Studio | Профиль v5, `story.*`; DataStore `_TEST` в Studio |
| 8 | Мобильный | Частично | Touch «E», крупные кнопки `ClientTouch`; не верифицировано на iPad |
| 9 | Изоляция TEST | Код | `DataStoreScope` |
| 10 | К публикации | Нет | |

## Сюжет t104u

| Блок | Статус |
|------|--------|
| Гл.0 | R15 NPC, idle/talk, аватар, 9 шагов — **код** |
| Гл.1 | `DuelEngine` + арена; 8 `FlyerEngine` spot; взнос — **код** |
| Гл.2 | 4 этапа + `HangoutMinigame`; антибуллинг — **код** |
| Гл.3 | Смена; 3 загадки призрака; 3 фазы склепа — **код** |
| Гл.4 | Язык Zoya/zombie; башня свечи+орган; концерт; Граф; `EndingLogic` + `WorldState` — **код** |
| 3 концовки | `SceneDirector` (камера, диалог, муз. слоты) + `WorldState`; озвучка — **нет** |

## Автотесты

`lune` — **17/17** (агент t1780u: **lune not on PATH**, не перезапускалось). `rojo build` → `release/PunkMeAngel_Ep1_port.rbxlx`. Edit: `EditPreview` + пустой `World`; Play: `WorldBuilder`. Studio Play: см. evidence `roblox-port-t1780u/`.

## Блокеры приёмки

- Нет Experience владельца / Open Cloud у агента.
- Озвучка `VoiceManifest.lua` — пустые id.
- Полные кат-сцены, липсинк, мобильный — не сделаны.
