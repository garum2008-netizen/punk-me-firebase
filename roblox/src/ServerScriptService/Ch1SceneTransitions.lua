--!strict
local Ch1SceneAnchors = require(game:GetService("ReplicatedStorage").Config.Ch1SceneAnchors)

local Ch1SceneTransitions = {}

local HOUSE_INTERIOR: { [string]: boolean } = {
	ms_phone = true,
	ms_blackout = true,
	ms_lamp = true,
}

local function setStreetSpawns(world: Folder, useStreet: boolean)
	local vista = workspace:FindFirstChild("Ch1SpawnVista", true)
		or world:FindFirstChild("Ch1SpawnVista", true)
	local house = workspace:FindFirstChild("House13", true) or world:FindFirstChild("House13", true)
	if vista then
		local vs = vista:FindFirstChildWhichIsA("SpawnLocation", true)
		if vs then
			vs.Enabled = useStreet
		end
	end
	if house then
		local hs = house:FindFirstChildWhichIsA("SpawnLocation", true)
		if hs then
			hs.Enabled = not useStreet
		end
	end
	world:SetAttribute("Ch1StreetSpawn", useStreet)
end

local function applyCameraAttrs(world: Folder, anchor: Ch1SceneAnchors.Anchor)
	local eye: Vector3
	local lookAt: Vector3
	if anchor.streetCam == true then
		local roadY = world:GetAttribute("Ch1RoadSurfaceY")
		if typeof(roadY) ~= "number" then
			roadY = Ch1SceneAnchors.ROAD_SURFACE_Y
		end
		eye = Vector3.new(0, roadY + 5, -76)
		lookAt = Vector3.new(0, roadY + 11, 50)
	else
		eye = anchor.position + Vector3.new(0, 1.65, 0)
		lookAt = anchor.lookAt
	end
	world:SetAttribute("Ch1CamEye", eye)
	world:SetAttribute("Ch1CamLookAt", lookAt)
	world:SetAttribute("Ch1StreetCam", anchor.streetCam == true)
	workspace:SetAttribute("PunkMeCh1StreetCam", anchor.streetCam == true)
	world:SetAttribute("Ch1CamStep", workspace:GetServerTimeNow())
end

local function teleportPlayer(player: Player, pos: Vector3)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then
		hrp.CFrame = CFrame.new(pos)
	end
end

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

function Ch1SceneTransitions.applyForStep(player: Player, world: Folder, stepId: string)
	local anchor = Ch1SceneAnchors.get(stepId)
	if not anchor then
		return
	end
	local useStreet = not (HOUSE_INTERIOR[stepId] == true)
	setStreetSpawns(world, useStreet)
	applyCameraAttrs(world, anchor)
	teleportPlayer(player, anchor.position)
	print("[PunkMeServer] Ch1 scene", stepId, "->", anchor.position)
end

function Ch1SceneTransitions.afterQuestEvent(player: Player, world: Folder, _story: any, eventId: string)
	local nextStep = eventToStep[eventId]
	if not nextStep then
		return
	end
	Ch1SceneTransitions.applyForStep(player, world, nextStep)
end

function Ch1SceneTransitions.onPlayerJoin(player: Player, world: Folder, story: any)
	if story.activeQuestId ~= "q_ms_missing_signal" then
		return
	end
	local step = story.activeStepId
	local anchor = Ch1SceneAnchors.get(step)
	if anchor then
		local useStreet = not (HOUSE_INTERIOR[step] == true)
		setStreetSpawns(world, useStreet)
		applyCameraAttrs(world, anchor)
	end
end

return Ch1SceneTransitions