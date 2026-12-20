--!strict
--[[ Client-side once-per-run gates for Missing Signal zone / street remotes. ]]
export type Gate = {
	houseZones: { [string]: boolean },
	msStreetEntered: boolean,
	cemeteryGuideSent: boolean,
}

local ClientMsZoneGate = {}

function ClientMsZoneGate.new(): Gate
	return {
		houseZones = {},
		msStreetEntered = false,
		cemeteryGuideSent = false,
	}
end

function ClientMsZoneGate.reset(gate: Gate)
	gate.houseZones = {}
	gate.msStreetEntered = false
	gate.cemeteryGuideSent = false
end

function ClientMsZoneGate.tryHouseZone(gate: Gate, zoneId: string): boolean
	if gate.houseZones[zoneId] then
		return false
	end
	gate.houseZones[zoneId] = true
	return true
end

function ClientMsZoneGate.tryMsStreet(gate: Gate): boolean
	if gate.msStreetEntered then
		return false
	end
	gate.msStreetEntered = true
	return true
end

function ClientMsZoneGate.tryCemeteryGuide(gate: Gate): boolean
	if gate.cemeteryGuideSent then
		return false
	end
	gate.cemeteryGuideSent = true
	return true
end

return ClientMsZoneGate
