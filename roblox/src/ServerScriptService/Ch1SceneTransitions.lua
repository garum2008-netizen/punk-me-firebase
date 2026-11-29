--!strict
--[[
	Chapter 1 scene anchors + teleports (Missing Signal steps).
	Positions account for House13 offset at street end (house interior).
]]
local Ch1SpawnVista = require(script.Parent.Ch1SpawnVista)

local Ch1SceneTransitions = {}

local hc = Ch1SpawnVista.houseCenter()
local HOUSE_DELTA = Vector3.new(hc.X + 5, hc.Y, hc.Z + 5)

local function house(localPos: Vector3): Vector3
	return localPos + HOUSE_DELTA
end

export type Anchor = {
	position: Vector3,
	lookAt: Vector3,
	streetCam: boolean?,
}

local byStep: { [string]: Anchor } = {
	ms_cold_open = { position = house(Vector3.new(-5, 4, -5)), lookAt = house(Vector3.new(-8, 5, -12)), streetCam = false },
	ms_phone = { position = house(Vector3.new(-10, 4, -14)), lookAt = house(Vector3.new(-12, 5, -17)), streetCam = false },
	ms_blackout = { position = house(Vector3.new(-4, 4, -8)), lookAt = house(Vector3.new(6, 6, -8)), streetCam = false },
	ms_lamp = { position = house(Vector3.new(2, 4, -8)), lookAt = house(Vector3.new(6, 6, -8)), streetCam = false },
	ms_street = { position = Vector3.new(0, 4, -68), lookAt = hc + Vector3.new(0, 12, -6), streetCam = true },
	ms_chains = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(70, 5, 8), streetCam = true },
	ms_sparks = { position = Vector3.new(85, 4, -55), lookAt = Vector3.new(88, 6, -52), streetCam = false },
	ms_conflict = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(80, 5, -50), streetCam = true },
	ms_razor_choice = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(70, 5, 5), streetCam = true },
	ms_razor_resolved = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(40, 5, 60), streetCam = true },
	ms_crypt = { position = Vector3.new(5, 4, 118), lookAt = Vector3.new(5, 5, 125), streetCam = false },
	ms_symbols = { position = Vector3.new(-8, 4, 135), lookAt = Vector3.new(-8, 5, 135), streetCam = false },
	ms_cctv = { position = Vector3.new(12, 4, 128), lookAt = Vector3.new(12, 5, 130), streetCam = false },
	ms_comms = { position = Vector3.new(0, 4, 132), lookAt = Vector3.new(5, 5, 128), streetCam = false },
	ms_fork = { position = house(Vector3.new(0, 4, 0)), lookAt = Vector3.new(80, 8, -65), streetCam = false },
	ms_companion = { position = Vector3.new(78, 4, -58), lookAt = Vector3.new(78, 5, -55), streetCam = false },
	ms_radio = { position = Vector3.new(78, 4, -58), lookAt = Vector3.new(82, 5, -70), streetCam = false },
	ms_generator = { position = Vector3.new(82, 4, -72), lookAt = Vector3.new(88, 12, -65), streetCam = false },
	ms_tower_duel = { position = Vector3.new(88, 4, -68), lookAt = Vector3.new(88, 10, -65), streetCam = false },
	ms_warning = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(88, 10, -65), streetCam = true },
	ms_twist = { position = Vector3.new(88, 6, -65), lookAt = Vector3.new(88, 14, -65), streetCam = false },
	ms_finale = { position = Vector3.new(86, 4, -62), lookAt = Vector3.new(88, 14, -65), streetCam = false },
}

local eventToStep: { [string]: string } = {
	ms_cold_open_done = "ms_phone",
	ms_phone_done = "ms_blackout",
	ms_blackout_done = "ms_lamp",
	ms_lamp_done = "ms_street",
	ms_enter_street = "ms_chains",
	ms_chains_heard = "ms_sparks",
	ms_sparks_heard = "ms_conflict",
	ms_conflict_done = "ms_razor_choice",
	ms_razor_path_picked = "ms_razor_resolved",
	ms_razor_resolved = "ms_crypt",
	ms_crypt_entered = "ms_symbols",
	ms_symbols_ok = "ms_cctv",
	ms_cctv_seen = "ms_comms",
	ms_comms_done = "ms_fork",
	ms_fork_chosen = "ms_companion",
	ms_companion_meet = "ms_radio",
	ms_radio_found = "ms_generator",
	ms_generator_on = "ms_tower_duel",
	ms_tower_duel_done = "ms_warning",
	ms_warning_heard = "ms_twist",
	ms_twist_seen = "ms_finale",
	ms_ch1_complete = "ms_finale",
}

function Ch1SceneTransitions.anchorForStep(stepId: string): Anchor?
	return byStep[stepId]
end

function Ch1SceneTransitions.positionForStep(stepId: string): Vector3?
	local a = byStep[stepId]
	return if a then a.position else nil
end

local function setStreetSpawns(world: Folder, streetActive: boolean)
	local vista = world:FindFirstChild("Ch1SpawnVista")
	local house = world:FindFirstChild("House13")
	if vista then
		local vs = vista:FindFirstChildWhichIsA("SpawnLocation")
		if vs then
			vs.Enabled = streetActive
		end
	end
	if house then
		local hs = house:FindFirstChildWhichIsA("SpawnLocation")
		if hs then
			hs.Enabled = not streetActive
		end
	end
	world:SetAttribute("Ch1StreetSpawn", streetActive)
end

local function applyCameraAttrs(world: Folder, anchor: Anchor)
	world:SetAttribute("Ch1CamEye", anchor.position + Vector3.new(0, 1.6, 0))
	world:SetAttribute("Ch1CamLookAt", anchor.lookAt)
	world:SetAttribute("Ch1StreetCam", anchor.streetCam == true)
end

local function teleportPlayer(player: Player, pos: Vector3)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then
		hrp.CFrame = CFrame.new(pos)
	end
end

local HOUSE_STEPS: { [string]: boolean } = {
	ms_cold_open = true,
	ms_phone = true,
	ms_blackout = true,
	ms_lamp = true,
	ms_fork = true,
}

function Ch1SceneTransitions.applyForStep(player: Player, world: Folder, stepId: string)
	local anchor = byStep[stepId]
	if not anchor then
		return
	end
	setStreetSpawns(world, HOUSE_STEPS[stepId] ~= true)
	applyCameraAttrs(world, anchor)
	teleportPlayer(player, anchor.position)
end

function Ch1SceneTransitions.afterQuestEvent(player: Player, world: Folder, story: any, eventId: string)
	local nextStep = eventToStep[eventId]
	if not nextStep then
		return
	end
	Ch1SceneTransitions.applyForStep(player, world, nextStep)
end

function Ch1SceneTransitions.onPlayerJoin(player: Player, world: Folder, story: any)
	local step = story.activeStepId
	if story.activeQuestId ~= "q_ms_missing_signal" then
		return
	end
	local anchor = byStep[step]
	if anchor then
		setStreetSpawns(world, anchor.streetCam == true)
		applyCameraAttrs(world, anchor)
	end
end

return Ch1SceneTransitions