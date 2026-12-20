--!strict
--[[ Ch1 spawn / camera policy — shared by server, client tests, and scene transitions. ]]

export type SpawnKind = "house13" | "street_vista"

local HOUSE_INTERIOR_STEPS: { [string]: boolean } = {
	ms_cold_open = true,
	ms_phone = true,
	ms_blackout = true,
	ms_lamp = true,
}

local STREET_CAMERA_STEPS: { [string]: boolean } = {
	ms_street = true,
	ms_chains = true,
	ms_sparks = true,
	ms_conflict = true,
	ms_razor_choice = true,
	ms_razor_resolved = true,
	ms_fork = true,
	ms_companion = true,
	ms_radio = true,
	ms_generator = true,
	ms_tower_duel = true,
	ms_warning = true,
	ms_twist = true,
	ms_finale = true,
}

local Ch1PlaySpawn = {}

function Ch1PlaySpawn.isHouseInteriorStep(stepId: string): boolean
	return HOUSE_INTERIOR_STEPS[stepId] == true
end

function Ch1PlaySpawn.preferredSpawnKind(stepId: string): SpawnKind
	if Ch1PlaySpawn.isHouseInteriorStep(stepId) then
		return "house13"
	end
	return "street_vista"
end

function Ch1PlaySpawn.usesStreetCamera(stepId: string): boolean
	if Ch1PlaySpawn.isHouseInteriorStep(stepId) then
		return false
	end
	return STREET_CAMERA_STEPS[stepId] == true
end

function Ch1PlaySpawn.house13RoomSpawnXyz(): (number, number, number)
	return -5, 3, -5
end

function Ch1PlaySpawn.house13RoomSpawn(): Vector3
	return Vector3.new(Ch1PlaySpawn.house13RoomSpawnXyz())
end

function Ch1PlaySpawn.teleportPosition(anchorPosition: Vector3): Vector3
	return anchorPosition + Vector3.new(0, 4, 0)
end

return Ch1PlaySpawn