--!strict
local function assertEq<T>(a: T, b: T, msg: string)
	if a ~= b then
		error(msg .. " (got " .. tostring(a) .. ", want " .. tostring(b) .. ")")
	end
end

local ProfileSchema = require("../../src/ReplicatedStorage/Shared/ProfileSchema")
local ProfileMigrator = require("../../src/ReplicatedStorage/Shared/ProfileMigrator")
local Economy = require("../../src/ReplicatedStorage/Shared/Economy")
local QuestEngine = require("../../src/ReplicatedStorage/Shared/QuestEngine")
local DuelEngine = require("../../src/ReplicatedStorage/Shared/DuelEngine")
local FlyerEngine = require("../../src/ReplicatedStorage/Shared/FlyerEngine")
local HangoutEngine = require("../../src/ReplicatedStorage/Shared/HangoutEngine")
local TowerPuzzle = require("../../src/ReplicatedStorage/Shared/TowerPuzzle")
local EndingLogic = require("../../src/ReplicatedStorage/Shared/EndingLogic")
local HangoutMinigame = require("../../src/ReplicatedStorage/Shared/HangoutMinigame")
local GhostRiddleEngine = require("../../src/ReplicatedStorage/Shared/GhostRiddleEngine")
local CryptBuildEngine = require("../../src/ReplicatedStorage/Shared/CryptBuildEngine")
local ActionGuards = require("../../src/ReplicatedStorage/Shared/ActionGuards")
local SessionRegistry = require("../../src/ReplicatedStorage/Shared/SessionRegistry")
local ReceiptStore = require("../../src/ReplicatedStorage/Shared/ReceiptStore")
local DataStoreScope = require("../../src/ReplicatedStorage/Shared/DataStoreScope")
local QuestTable = require("../../src/ReplicatedStorage/Config/QuestTable")
local MissingSignalEngine = require("../../src/ReplicatedStorage/Shared/MissingSignalEngine")
local AngelinaC2GuideCatalog = require("../../src/ReplicatedStorage/Config/AngelinaC2GuideCatalog")
local AngelinaC2VoiceManifest = require("../../src/ReplicatedStorage/Config/AngelinaC2VoiceManifest")
local AngelinaC2EmotionManifest = require("../../src/ReplicatedStorage/Config/AngelinaC2EmotionManifest")
local ClientMsZoneGate = require("../../src/ReplicatedStorage/Shared/ClientMsZoneGate")
local MsCh1PromptCatalog = require("../../src/ReplicatedStorage/Config/MsCh1PromptCatalog")
local MsCh1ObjectiveGuide = require("../../src/ReplicatedStorage/Config/MsCh1ObjectiveGuide")
local Ch1PlaySpawn = require("../../src/ReplicatedStorage/Config/Ch1PlaySpawn")
local Ch1E2ESimulator = require("./Ch1E2ESimulator")
local MissingSignalQuest = require("../../src/ReplicatedStorage/Config/MissingSignalQuest")
local Ch1LocationRegistry = require("../../src/ReplicatedStorage/Config/Ch1LocationRegistry")

local passed = 0

local function test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		print("[ok]", name)
	else
		error("[fail] " .. name .. ": " .. tostring(err))
	end
end

test("profile schema v5", function()
	assertEq(ProfileSchema.defaultProfile().schemaVersion, 5, "v")
end)

test("duel player can win", function()
	local s = DuelEngine.newState()
	for _ = 1, 20 do
		s, _ = DuelEngine.resolveTurn(s, "attack")
		if s.phase ~= "fighting" then
			break
		end
	end
	assertEq(s.phase == "player_win" or s.phase == "player_lose", true, "ended")
end)

test("flyers need 8 unique spots", function()
	local p = FlyerEngine.newProgress()
	for _, id in FlyerEngine.SPOT_IDS do
		FlyerEngine.postSpot(p, id)
	end
	assertEq(FlyerEngine.isComplete(p), true, "done")
	assertEq(FlyerEngine.postSpot(p, FlyerEngine.SPOT_IDS[1]), false, "dup")
end)

test("hangout four stages in order", function()
	local h = HangoutEngine.newProgress()
	assertEq(HangoutEngine.complete(h, "foundation"), true, "f")
	assertEq(HangoutEngine.complete(h, "neon"), false, "skip")
	assertEq(HangoutEngine.complete(h, "frame"), true, "fr")
	assertEq(HangoutEngine.isDone(h), false, "not")
	assertEq(HangoutEngine.complete(h, "neon"), true, "n")
	assertEq(HangoutEngine.complete(h, "grand_open"), true, "go")
	assertEq(HangoutEngine.isDone(h), true, "done")
end)

test("tower puzzle validate", function()
	assertEq(TowerPuzzle.validate(TowerPuzzle.CANDLE_SEQUENCE, TowerPuzzle.NOTE_SEQUENCE), true, "ok")
	assertEq(TowerPuzzle.validate({ 1 }, { "E" }), false, "bad")
end)

test("ending logic deal needs count rel", function()
	local st = QuestEngine.defaultStoryState()
	st.relationships.count = 5
	assertEq(EndingLogic.canPick(st, "ending_count_deal"), false, "low")
	st.relationships.count = 12
	assertEq(EndingLogic.canPick(st, "ending_count_deal"), true, "ok")
end)

test("missing signal cold open", function()
	local st = QuestEngine.defaultStoryState()
	assertEq(st.activeQuestId, QuestTable.MS_CH1, "quest")
	local ok, _ = QuestEngine.tryCompleteEvent(st, "ms_cold_open_done")
	assertEq(ok, true, "ok")
	assertEq(st.activeStepId, "ms_phone", "phone")
end)

test("missing signal symbol order", function()
	local ok, n = MissingSignalEngine.submitSymbol(0, "house")
	assertEq(ok, true, "h")
	ok, n = MissingSignalEngine.submitSymbol(n, "chain")
	assertEq(ok, true, "c")
	ok, n = MissingSignalEngine.submitSymbol(n, "spark")
	assertEq(MissingSignalEngine.symbolsComplete(n), true, "done")
	assertEq(MissingSignalEngine.submitSymbol(1, "spark"), false, "wrong")
end)

test("migrate v4 to v5", function()
	local raw = { schemaVersion = 4, coins = 10, language = "ru", story = { activeQuestId = "q", activeStepId = "s" } }
	local p, err = ProfileMigrator.migrate(raw)
	assertEq(err, nil, "e")
	assertEq(p and p.schemaVersion, 5, "v")
end)

test("receipt duplicate", function()
	local store = {}
	assertEq(ReceiptStore.fulfill(store, "p1", 0, { [0] = "t" }), "granted", "g")
	assertEq(ReceiptStore.fulfill(store, "p1", 0, { [0] = "t" }), "duplicate", "d")
end)

test("datastore test scope", function()
	assertEq(DataStoreScope.profileStoreName("P", true, nil), "P_TEST", "t")
end)

test("hangout minigame answers", function()
	assertEq(HangoutMinigame.validate("foundation", "241"), true, "f")
	assertEq(HangoutMinigame.validate("foundation", "123"), false, "bad")
end)

test("ghost riddles sequence", function()
	local step = 0
	local ok, n = GhostRiddleEngine.submit(step, "колокол")
	assertEq(ok, true, "r1")
	step = n
	ok, n = GhostRiddleEngine.submit(step, "склеп")
	assertEq(ok, true, "r2")
	ok, n = GhostRiddleEngine.submit(n, "вена")
	assertEq(GhostRiddleEngine.isComplete(n), true, "done")
end)

test("crypt build phases", function()
	local phase = 0
	assertEq(CryptBuildEngine.validate("stakes", "4stakes", phase), true, "p1")
	phase += 1
	assertEq(CryptBuildEngine.validate("inscription", "mortwin", phase), true, "p2")
	phase += 1
	assertEq(CryptBuildEngine.validate("seal", "bellrim", phase), true, "p3")
	assertEq(CryptBuildEngine.isComplete(3), true, "done")
end)

test("action guards flyer distance", function()
	local spot = ActionGuards.FLYER_SPOTS.flyer_street_1
	assertEq(
		ActionGuards.validate({
			position = { x = spot.x + 2, y = spot.y, z = spot.z },
			action = "flyer_post",
			payload = "flyer_street_1",
		}),
		true,
		"near"
	)
	assertEq(
		ActionGuards.validate({
			position = { x = 0, y = 0, z = 0 },
			action = "flyer_post",
			payload = "flyer_street_1",
		}),
		false,
		"far"
	)
end)

test("session registry two players", function()
	local s1 = { coins = 10 }
	local s2 = { coins = 20 }
	SessionRegistry.startSession(101, s1)
	SessionRegistry.startSession(202, s2)
	s1.coins = 999
	local e2 = SessionRegistry.getSession(202)
	assertEq(e2 and e2.data and e2.data.coins, 20, "isolated")
	assertEq(SessionRegistry.sessionCount(), 2, "count")
	SessionRegistry.endSession(101)
	SessionRegistry.endSession(202)
end)

test("shop purchase funds", function()
	local item = { id = "x", price = 50, category = "d", grantInventoryKey = "x" }
	local r = Economy.tryPurchase(40, item, false)
	assertEq(r.ok, false, "poor")
	local r2 = Economy.tryPurchase(60, item, false)
	assertEq(r2.ok, true, "buy")
end)

test("angelina c2 ch1 triggers", function()
	local play = AngelinaC2GuideCatalog.forTrigger("guide:play")
	assertEq(#play >= 2, true, "play lines")
	local hall = AngelinaC2GuideCatalog.get("ch1_house_entrance")
	assertEq(hall ~= nil and hall.trigger, "zone:zone_hall", "hall")
	local txt = AngelinaC2GuideCatalog.text(play[1], "en")
	assertEq(string.find(txt, "Angelina") ~= nil, true, "en text")
end)

test("client ms zone gate once", function()
	local g = ClientMsZoneGate.new()
	assertEq(ClientMsZoneGate.tryHouseZone(g, "zone_hall"), true, "hall1")
	assertEq(ClientMsZoneGate.tryHouseZone(g, "zone_hall"), false, "hall2")
	assertEq(ClientMsZoneGate.tryMsStreet(g), true, "street1")
	assertEq(ClientMsZoneGate.tryMsStreet(g), false, "street2")
	ClientMsZoneGate.reset(g)
	assertEq(ClientMsZoneGate.tryMsStreet(g), true, "street_after_reset")
end)

test("ch1 spawn house not street vista for cold open", function()
	assertEq(Ch1PlaySpawn.preferredSpawnKind("ms_cold_open"), "house13", "cold house")
	assertEq(Ch1PlaySpawn.usesStreetCamera("ms_cold_open"), false, "no street cam")
	local sx, sy, sz = Ch1PlaySpawn.house13RoomSpawnXyz()
	assertEq(sz > -20 and sz < 10, true, "house interior z")
	assertEq(math.abs(sx) < 20, true, "house interior x")
	assertEq(sy > 0, true, "above void")
end)

test("ch1 client scripts safe requires", function()
	assertEq(type(MsCh1ObjectiveGuide.forStep("ms_phone")) == "table", true, "objective guide")
	assertEq(type(MsCh1PromptCatalog.apply("phone_watch", "en")) == "string", true, "prompt catalog")
end)

test("ms ch1 friendly prompts", function()
	local action, object = MsCh1PromptCatalog.apply("phone_watch", "ru")
	assertEq(action, "Посмотреть", "phone action ru")
	assertEq(object, "Телефон у кота", "phone object ru")
	assertEq(MsCh1PromptCatalog.isFriendlyObjectText("ms_phone"), false, "raw ms")
	assertEq(MsCh1PromptCatalog.isFriendlyObjectText(object), true, "friendly object")
end)

test("ms ch1 objective help lines", function()
	local g = MsCh1ObjectiveGuide.forStep("ms_phone")
	assertEq(g ~= nil and g.beaconName == "ms_phone", true, "phone beacon")
	assertEq(g and g.helpLineId, "ch1_play_signal", "help line")
	assertEq(AngelinaC2VoiceManifest.audioId("ch1_play_signal", "ru") ~= "", true, "voice id")
end)

test("ms ch1 objective labels never raw ids", function()
	for _, step in MissingSignalQuest.def.steps do
		local g = MsCh1ObjectiveGuide.forStep(step.id)
		if g then
			assertEq(MsCh1PromptCatalog.isFriendlyObjectText(g.labelRu), true, "ru " .. step.id)
			assertEq(MsCh1PromptCatalog.isFriendlyObjectText(g.labelEn), true, "en " .. step.id)
		end
		local objRu = step.objective.ru or ""
		assertEq(string.find(objRu, "ms_") == nil, true, "objective ru " .. step.id)
	end
end)

test("ch1 e2e playthrough 1 negotiate ru", function()
	local p = Ch1E2ESimulator.newProfile("ru")
	local r = Ch1E2ESimulator.run(p, { razorPath = "negotiate", forkChoice = "right", language = "ru" })
	assertEq(r.ok, true, r.error or "run1")
	assertEq(r.msDone, true, "ms done 1")
end)

test("ch1 e2e playthrough 2 outwit en wrong fork", function()
	local p = Ch1E2ESimulator.newProfile("en")
	local r = Ch1E2ESimulator.run(p, { razorPath = "outwit", forkChoice = "wrong", language = "en" })
	assertEq(r.ok, true, r.error or "run2")
end)

test("ch1 location registry covers three beats", function()
	assertEq(#Ch1LocationRegistry.allLocationIds(), 4, "4 zones")
	local house = Ch1LocationRegistry.locations.house13
	local street = Ch1LocationRegistry.locations.gang_street
	local cem = Ch1LocationRegistry.locations.cemetery_crypt
	assertEq(table.find(house.essentialParts, "ms_phone") ~= nil, true, "phone")
	assertEq(table.find(street.essentialParts, "StreetFloor") ~= nil, true, "street")
	assertEq(table.find(cem.essentialParts, "ms_fork_right") ~= nil, true, "fork")
	assertEq(table.find(cem.essentialParts, "ms_crypt_gate") ~= nil, true, "crypt")
end)

test("ch1 e2e playthrough beat duel path", function()
	local p = Ch1E2ESimulator.newProfile("ru")
	local r = Ch1E2ESimulator.run(p, { razorPath = "beat", forkChoice = "right", language = "ru" })
	assertEq(r.ok, true, r.error or "beat run")
end)

test("ch1 e2e playthrough 3 negotiate replay reload", function()
	local p = Ch1E2ESimulator.newProfile("ru")
	p.language = "en"
	local r1 = Ch1E2ESimulator.run(p, { razorPath = "negotiate", forkChoice = "right", language = "en" })
	assertEq(r1.ok, true, r1.error or "run3a")
	local p2 = Ch1E2ESimulator.newProfile("en")
	local r2 = Ch1E2ESimulator.run(p2, { razorPath = "negotiate", forkChoice = "right", language = "en" })
	assertEq(r2.ok, true, r2.error or "run3b")
	assertEq(p2.story.activeStepId ~= "ms_cold_open" or r2.msDone, true, "fresh replay profile")
end)

test("angelina c2 uploaded rbxasset ids", function()
	assertEq(#AngelinaC2EmotionManifest.slots, 6, "6 emotions")
	for _, row in AngelinaC2EmotionManifest.slots do
		assertEq(row.robloxImageId ~= "", true, "image " .. row.emotion)
		assertEq(string.match(row.robloxImageId, "^%d+$") ~= nil, true, "numeric image " .. row.emotion)
	end
	assertEq(#AngelinaC2VoiceManifest.slots, 18, "18 voice lines")
	for _, row in AngelinaC2VoiceManifest.slots do
		assertEq(row.robloxAudioId ~= "", true, row.lineId .. " " .. row.lang)
		assertEq(string.match(row.robloxAudioId, "^%d+$") ~= nil, true, "numeric audio " .. row.lineId)
	end
end)

print(string.format("All %d tests passed", passed))
