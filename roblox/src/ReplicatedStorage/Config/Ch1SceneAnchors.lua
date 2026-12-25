--!strict
--[[ Shared Ch1 step anchors — client + server must match for camera / QA. ]]
local HOUSE_CENTER = Vector3.new(0, 0, 52)

export type Anchor = {
	position: Vector3,
	lookAt: Vector3,
	streetCam: boolean?,
}

local function house(localPos: Vector3): Vector3
	local delta = Vector3.new(5, 0, 57)
	return localPos + delta
end

local STREET_SPAWN = Vector3.new(0, 4, -68)
local ROAD_SURFACE_Y = 0.275
local STREET_LOOK = Vector3.new(0, ROAD_SURFACE_Y + 11, 50)
local STREET_CAM_EYE = Vector3.new(0, ROAD_SURFACE_Y + 5, -76)

local byStep: { [string]: Anchor } = {
	ms_cold_open = {
		position = house(Vector3.new(-10, 4, -14)),
		lookAt = house(Vector3.new(-12, 5, -17)),
		streetCam = false,
	},
	ms_phone = {
		position = house(Vector3.new(-10, 4, -14)),
		lookAt = house(Vector3.new(-12, 5, -17)),
		streetCam = false,
	},
	ms_blackout = { position = house(Vector3.new(-4, 4, -8)), lookAt = house(Vector3.new(6, 6, -8)), streetCam = false },
	ms_lamp = { position = house(Vector3.new(2, 4, -8)), lookAt = house(Vector3.new(6, 6, -8)), streetCam = false },
	ms_street = { position = STREET_SPAWN, lookAt = STREET_LOOK, streetCam = true },
	ms_chains = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(70, 5, 12), streetCam = true },
	ms_sparks = { position = Vector3.new(85, 4, -55), lookAt = Vector3.new(88, 6, -50), streetCam = true },
	ms_conflict = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(80, 5, -50), streetCam = true },
	ms_razor_choice = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(70, 6, 5), streetCam = true },
	ms_razor_resolved = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(40, 8, 44), streetCam = true },
	ms_crypt = { position = Vector3.new(5, 4, 118), lookAt = Vector3.new(5, 6, 125), streetCam = false },
	ms_symbols = { position = Vector3.new(-8, 4, 135), lookAt = Vector3.new(-8, 6, 135), streetCam = false },
	ms_cctv = { position = Vector3.new(12, 4, 128), lookAt = Vector3.new(12, 6, 130), streetCam = false },
	ms_comms = { position = Vector3.new(0, 4, 132), lookAt = Vector3.new(5, 6, 128), streetCam = false },
	ms_fork = { position = Vector3.new(78, 4, -58), lookAt = Vector3.new(88, 14, -65), streetCam = true },
	ms_companion = { position = Vector3.new(78, 4, -58), lookAt = Vector3.new(78, 6, -54), streetCam = true },
	ms_radio = { position = Vector3.new(78, 4, -58), lookAt = Vector3.new(82, 6, -70), streetCam = true },
	ms_generator = { position = Vector3.new(82, 4, -72), lookAt = Vector3.new(88, 16, -65), streetCam = true },
	ms_tower_duel = { position = Vector3.new(88, 4, -68), lookAt = Vector3.new(88, 12, -65), streetCam = true },
	ms_warning = { position = Vector3.new(70, 4, 5), lookAt = Vector3.new(88, 14, -65), streetCam = true },
	ms_twist = { position = Vector3.new(88, 6, -65), lookAt = Vector3.new(88, 18, -65), streetCam = true },
	ms_finale = { position = Vector3.new(86, 4, -62), lookAt = Vector3.new(88, 18, -65), streetCam = true },
}

return {
	HOUSE_CENTER = HOUSE_CENTER,
	STREET_SPAWN = STREET_SPAWN,
	STREET_LOOK = STREET_LOOK,
	STREET_CAM_EYE = STREET_CAM_EYE,
	ROAD_SURFACE_Y = ROAD_SURFACE_Y,
	byStep = byStep,
	get = function(stepId: string): Anchor?
		return byStep[stepId]
	end,
}
