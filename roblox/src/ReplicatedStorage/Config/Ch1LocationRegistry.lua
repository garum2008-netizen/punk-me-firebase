--!strict
--[[ Chapter 1 location anchors for QA / Lune — part & beacon names must exist in built world. ]]

export type LocationId = "house13" | "gang_street" | "cemetery_crypt" | "city_finale"

local Ch1LocationRegistry = {}

Ch1LocationRegistry.locations = {
	house13 = {
		folder = "House13",
		essentialParts = {
			"Floor",
			"Ceiling",
			"ms_phone",
			"ms_lamp",
			"window_cat",
			"house13_street_exit",
			"sign_dom13",
			"zone_room",
			"zone_hall",
		},
	},
	gang_street = {
		folder = "Street",
		essentialParts = {
			"StreetFloor",
			"street_lamp",
			"lamp_bulb",
			"razor_mark",
			"zone_street",
		},
		essentialNpcs = { "npc_razor" },
	},
	cemetery_crypt = {
		folder = "Cemetery",
		essentialParts = {
			"CemeteryGround",
			"ms_crypt_gate",
			"ms_fork_left",
			"ms_fork_right",
			"cem_path",
			"cem_gate",
			"ms_symbols",
			"crypt_tunnel",
		},
		essentialNpcs = { "npc_gravedigger" },
	},
	city_finale = {
		folder = "City",
		essentialParts = {
			"CityFloor",
			"ms_stall",
			"ms_generator",
			"ms_tower_screen",
			"ms_finale",
		},
		essentialNpcs = { "npc_spark" },
	},
}

function Ch1LocationRegistry.allLocationIds(): { LocationId }
	return { "house13", "gang_street", "cemetery_crypt", "city_finale" }
end

return Ch1LocationRegistry