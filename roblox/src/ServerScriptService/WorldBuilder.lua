--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RigFactory = require(script.Parent.RigFactory)
local FlyerEngine = require(ReplicatedStorage.Shared.FlyerEngine)
local WorldTheme = require(script.Parent.WorldTheme)
local WorldDiagnostics = require(script.Parent.WorldDiagnostics)
local Ch1SpawnVista = require(script.Parent.Ch1SpawnVista)
local Ch1SceneEnvironments = require(script.Parent.Ch1SceneEnvironments)

local WorldBuilder = {}

function WorldBuilder.isPrebuilt(parent: Folder): boolean
	local parts = 0
	for _, d in parent:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("SpawnLocation") then
			parts += 1
		end
	end
	local hasHouse = parent:FindFirstChild("House13", true) ~= nil
	local hasVista = parent:FindFirstChild("Ch1SpawnVista", true) ~= nil
	-- Dense static bake: never ClearAllChildren when file already materialized (attribute may be missing in rbxlx).
	if parts >= 800 and hasHouse and hasVista then
		parent:SetAttribute("PunkMePrebaked", true)
		return true
	end
	if parent:GetAttribute("PunkMePrebaked") == true and parts >= 80 and hasHouse then
		return true
	end
	return false
end

local function makePart(props: {
	Name: string,
	Size: Vector3,
	Position: Vector3,
	Color: Color3,
	Parent: Instance,
	Anchored: boolean?,
}): Part
	local p = Instance.new("Part")
	p.Name = props.Name
	p.Size = props.Size
	p.Position = props.Position
	p.Color = props.Color
	p.Anchored = if props.Anchored == nil then true else props.Anchored
	p.Material = Enum.Material.Concrete
	p.Parent = props.Parent
	return p
end

local function addZone(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3)
	local z = makePart({ Name = name, Size = size, Position = position, Color = color, Parent = parent })
	z.Transparency = 0.85
	z.CanCollide = false
	z:SetAttribute("ZoneId", name)
	return z
end

local function addSurfaceText(parent: BasePart, text: string)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.Parent = parent
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = WorldTheme.NeonPink
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.Parent = sg
end

local function buildNeonWindow(parent: Instance, position: Vector3, size: Vector3)
	local frame = makePart({
		Name = "neon_window",
		Size = size,
		Position = position,
		Color = WorldTheme.VioletWall,
		Parent = parent,
	})
	frame.Material = Enum.Material.SmoothPlastic
	for x = 0, 2 do
		for y = 0, 2 do
			local tile = makePart({
				Name = "win_tile",
				Size = Vector3.new(size.X / 4, size.Y / 4, 0.2),
				Position = position
					+ Vector3.new(-size.X / 3 + x * (size.X / 3.2), -size.Y / 3 + y * (size.Y / 3.2), -size.Z / 2),
				Color = if (x + y) % 2 == 0 then WorldTheme.NeonCyan else WorldTheme.NeonYellow,
				Parent = parent,
			})
			tile.Material = Enum.Material.Neon
			tile.Transparency = 0.1
		end
	end
	return frame
end

local function addFlyerSpot(parent: Instance, spotId: string, position: Vector3)
	local post = makePart({
		Name = spotId,
		Size = Vector3.new(2, 4, 0.2),
		Position = position,
		Color = Color3.fromRGB(255, 120, 200),
		Parent = parent,
	})
	post:SetAttribute("FlyerSpotId", spotId)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Post flyer"
	prompt.ObjectText = "Flyer spot"
	prompt.MaxActivationDistance = 10
	prompt.Parent = post
end

function WorldBuilder.build(parent: Folder)
	if WorldBuilder.isPrebuilt(parent) then
		print("[PunkMeServer] WorldBuilder: pre-baked world present, skip rebuild")
			WorldBuilder.afterStaticLoad(parent)
		WorldDiagnostics.publish(parent)
		return
	end
	print("[PunkMeServer] WorldBuilder.build")
	parent:ClearAllChildren()

	local vista = Instance.new("Folder")
	vista.Name = "Ch1SpawnVista"
	vista.Parent = parent
	Ch1SpawnVista.build(vista, parent)
	RigFactory.spawnNpc(vista, "npc_vienna", Vector3.new(6, 0, -58), "Ангелина")
	RigFactory.spawnNpc(vista, "npc_razor", Vector3.new(-7, 0, -52), "Razor")

	local house = Instance.new("Folder")
	house.Name = "House13"
	house.Parent = parent
	local hc = Ch1SpawnVista.houseCenter()
	local houseDelta = Vector3.new(hc.X + 5, hc.Y, hc.Z + 5)
	local sign = makePart({
		Name = "sign_dom13",
		Size = Vector3.new(6, 2, 0.4),
		Position = Vector3.new(-5, 7, -20),
		Color = WorldTheme.VioletDark,
		Parent = house,
	})
	sign.Material = Enum.Material.Neon
	addSurfaceText(sign, "ДОМ 13")
	local floor = makePart({
		Name = "Floor",
		Size = Vector3.new(40, 1, 40),
		Position = Vector3.new(0, 0, 0),
		Color = WorldTheme.VioletDark,
		Parent = house,
	})
	floor.Material = Enum.Material.SmoothPlastic
	makePart({
		Name = "Ceiling",
		Size = Vector3.new(40, 1, 40),
		Position = Vector3.new(0, 14, 0),
		Color = WorldTheme.VioletDark,
		Parent = house,
	}).Material = Enum.Material.SmoothPlastic
	makePart({
		Name = "rug",
		Size = Vector3.new(14, 0.2, 10),
		Position = Vector3.new(-2, 0.6, -6),
		Color = WorldTheme.FloorMagenta,
		Parent = house,
	})
	for _, wall in {
		{ "wall_back", Vector3.new(40, 14, 1), Vector3.new(0, 7, -20) },
		{ "wall_left", Vector3.new(1, 14, 40), Vector3.new(-20, 7, 0) },
		{ "wall_right", Vector3.new(1, 14, 40), Vector3.new(20, 7, 0) },
	} do
		makePart({
			Name = wall[1],
			Size = wall[2],
			Position = wall[3],
			Color = WorldTheme.VioletWall,
			Parent = house,
		})
	end
	buildNeonWindow(house, Vector3.new(-14, 8, -19.5), Vector3.new(6, 8, 0.4))
	buildNeonWindow(house, Vector3.new(8, 8, -19.5), Vector3.new(4, 6, 0.4))
	local bed = makePart({
		Name = "bed",
		Size = Vector3.new(6, 1, 8),
		Position = Vector3.new(10, 1.5, -12),
		Color = Color3.fromRGB(40, 20, 60),
		Parent = house,
	})
	local shelf = makePart({
		Name = "shelf",
		Size = Vector3.new(5, 0.4, 1),
		Position = Vector3.new(-14, 6, -18),
		Color = Color3.fromRGB(30, 20, 40),
		Parent = house,
	})
	for i, c in { WorldTheme.NeonCyan, WorldTheme.NeonPink, WorldTheme.PlayerCobalt } do
		makePart({
			Name = "book_" .. i,
			Size = Vector3.new(0.4, 1, 0.6),
			Position = Vector3.new(-15 + i, 6.8, -18),
			Color = c,
			Parent = house,
		})
	end
	local lampBase = makePart({
		Name = "ms_lamp_post",
		Size = Vector3.new(0.4, 5, 0.4),
		Position = Vector3.new(6, 2.5, -8),
		Color = Color3.fromRGB(20, 20, 25),
		Parent = house,
	})
	local lampShade = makePart({
		Name = "ms_lamp",
		Size = Vector3.new(2.2, 1.4, 2.2),
		Position = Vector3.new(6, 5.2, -8),
		Color = Color3.fromRGB(255, 255, 240),
		Parent = house,
	})
	lampShade.Material = Enum.Material.Neon
	lampShade.Shape = Enum.PartType.Ball
	local lampLight = Instance.new("PointLight")
	lampLight.Brightness = 2
	lampLight.Range = 14
	lampLight.Color = Color3.fromRGB(255, 200, 255)
	lampLight.Parent = lampShade
	local phone = makePart({
		Name = "ms_phone",
		Size = Vector3.new(1.2, 0.2, 2),
		Position = Vector3.new(-12, 5, -17),
		Color = Color3.fromRGB(30, 30, 35),
		Parent = house,
	})
	addSurfaceText(phone, "ТЕЛЕФОН / запись")
	local cat = makePart({
		Name = "window_cat",
		Size = Vector3.new(1.2, 1, 1.8),
		Position = Vector3.new(-13, 6, -18),
		Color = Color3.fromRGB(10, 10, 12),
		Parent = house,
	})
	for _, eye in { -0.2, 0.2 } do
		makePart({
			Name = "cat_eye",
			Size = Vector3.new(0.2, 0.2, 0.2),
			Position = Vector3.new(-13 + eye, 6.3, -17.4),
			Color = Color3.fromRGB(80, 255, 120),
			Parent = house,
		}).Material = Enum.Material.Neon
	end
	addZone(house, "zone_room", Vector3.new(18, 8, 18), Vector3.new(-12, 4, -12), WorldTheme.NeonPink)
	addZone(house, "zone_hall", Vector3.new(20, 8, 20), Vector3.new(8, 4, 0), WorldTheme.NeonCyan)
	makePart({
		Name = "marker_move",
		Size = Vector3.new(4, 1, 4),
		Position = Vector3.new(15, 1, 0),
		Color = WorldTheme.NeonYellow,
		Parent = house,
	})
	makePart({
		Name = "hall_neon_strip",
		Size = Vector3.new(18, 0.4, 0.4),
		Position = Vector3.new(6, 9, -4),
		Color = WorldTheme.NeonCyan,
		Parent = house,
	}).Material = Enum.Material.Neon
	for i, txt in { "PUNK", "ME", "13" } do
		local poster = makePart({
			Name = "punk_poster_" .. i,
			Size = Vector3.new(3, 4, 0.15),
			Position = Vector3.new(-18 + i * 4, 7, -19.2),
			Color = if i % 2 == 0 then WorldTheme.NeonPink else WorldTheme.NeonCyan,
			Parent = house,
		})
		poster.Material = Enum.Material.Neon
	end
	makePart({
		Name = "ms_writing_clue",
		Size = Vector3.new(1.2, 0.05, 0.8),
		Position = Vector3.new(6, 4.5, -8),
		Color = Color3.fromRGB(255, 240, 200),
		Parent = house,
	}).Material = Enum.Material.Neon
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = Vector3.new(-5, 3, -5)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Enabled = true
	spawn.BrickColor = BrickColor.new("Hot pink")
	spawn.Parent = house
	RigFactory.spawnNpc(house, "npc_mom", Vector3.new(14, 0, -10), "Talk")
	RigFactory.spawnNpc(house, "npc_vienna", Vector3.new(-14, 0, -14), "Ангелина")
	local signLight = Instance.new("PointLight")
	signLight.Brightness = 3
	signLight.Range = 22
	signLight.Color = WorldTheme.NeonPink
	signLight.Parent = sign
	RigFactory.spawnNpc(house, "npc_shnurok", Vector3.new(-16, 0, -6), "Pet")

	local function addMsProp(parent: Instance, name: string, position: Vector3, eventId: string, label: string)
		local post = makePart({
			Name = name,
			Size = Vector3.new(3, 3, 1),
			Position = position,
			Color = WorldTheme.NeonPink,
			Parent = parent,
		})
		post.Material = Enum.Material.Neon
		post:SetAttribute("MsEvent", eventId)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = label
		prompt.ObjectText = "Missing Signal"
		prompt.MaxActivationDistance = 12
		prompt.Parent = post
	end
	phone:SetAttribute("MsEvent", "ms_phone_done")
	local phonePrompt = Instance.new("ProximityPrompt")
	phonePrompt.ActionText = "Смотреть телефон"
	phonePrompt.ObjectText = "Missing Signal"
	phonePrompt.MaxActivationDistance = 12
	phonePrompt.Parent = phone
	lampShade:SetAttribute("MsEvent", "ms_lamp_done")
	local lampPrompt = Instance.new("ProximityPrompt")
	lampPrompt.ActionText = "Лампа"
	lampPrompt.ObjectText = "Missing Signal"
	lampPrompt.MaxActivationDistance = 12
	lampPrompt.Parent = lampShade
	addMsProp(house, "ms_blackout_trigger", Vector3.new(0, 2, 0), "ms_blackout_done", "Темнота")

	local street = Instance.new("Folder")
	street.Name = "Street"
	street.Parent = parent
	local streetFloor = makePart({
		Name = "StreetFloor",
		Size = Vector3.new(80, 1, 36),
		Position = Vector3.new(80, 0, 0),
		Color = WorldTheme.StreetAsphalt,
		Parent = street,
	})
	streetFloor.Material = Enum.Material.Asphalt
	for idx, pos in ipairs({ Vector3.new(65, 8, 12), Vector3.new(95, 10, -8) }) do
		local building = makePart({
			Name = "building_" .. idx,
			Size = Vector3.new(18, 16, 14),
			Position = pos,
			Color = WorldTheme.VioletWall,
			Parent = street,
		})
		buildNeonWindow(street, pos + Vector3.new(0, 2, -7), Vector3.new(6, 6, 0.3))
		local awning = makePart({
			Name = "awning_" .. idx,
			Size = Vector3.new(18, 0.4, 3),
			Position = pos + Vector3.new(0, -6, 9),
			Color = WorldTheme.NeonPink,
			Parent = street,
		})
		awning.Material = Enum.Material.Neon
		local shopSign = makePart({
			Name = "shop_sign_" .. idx,
			Size = Vector3.new(8, 2, 0.4),
			Position = pos + Vector3.new(0, 4, -7.5),
			Color = WorldTheme.NeonCyan,
			Parent = street,
		})
		shopSign.Material = Enum.Material.Neon
		addSurfaceText(shopSign, if idx == 1 then "ТЫКВОГРАД" else "КЛУБ")
	end
	for _, x in { 62, 75, 88, 100 } do
		makePart({
			Name = "street_lamp",
			Size = Vector3.new(0.7, 12, 0.7),
			Position = Vector3.new(x, 6, 6),
			Color = Color3.fromRGB(45, 45, 52),
			Parent = street,
		})
		local bulb = makePart({
			Name = "lamp_bulb",
			Size = Vector3.new(1.6, 0.9, 1.6),
			Position = Vector3.new(x, 12.5, 6),
			Color = WorldTheme.NeonYellow,
			Parent = street,
		})
		bulb.Material = Enum.Material.Neon
	end
	Ch1SceneEnvironments.buildStreet(street)
	addZone(street, "zone_street", Vector3.new(55, 10, 28), Vector3.new(80, 5, 0), WorldTheme.NeonPink)
	RigFactory.spawnNpc(street, "npc_razor", Vector3.new(70, 0, 5), "Talk")
	local shop = makePart({
		Name = "Shop",
		Size = Vector3.new(14, 10, 14),
		Position = Vector3.new(100, 5, -10),
		Color = Color3.fromRGB(90, 40, 120),
		Parent = street,
	})
	shop:SetAttribute("ZoneId", "zone_shop")

	local city = Instance.new("Folder")
	city.Name = "City"
	city.Parent = parent
	makePart({
		Name = "CityFloor",
		Size = Vector3.new(40, 1, 40),
		Position = Vector3.new(80, 0, -60),
		Color = Color3.fromRGB(50, 50, 55),
		Parent = city,
	})
	Ch1SceneEnvironments.buildCity(city)
	RigFactory.spawnNpc(city, "npc_spark", Vector3.new(85, 0, -55), "Talk")
	local stall = makePart({
		Name = "ms_stall",
		Size = Vector3.new(5, 4, 4),
		Position = Vector3.new(78, 2, -58),
		Color = WorldTheme.NeonPink,
		Parent = city,
	})
	stall.Material = Enum.Material.Neon
	addSurfaceText(stall, "ЛАРЁК")
	stall:SetAttribute("MsEvent", "ms_radio_found")
	local stallPrompt = Instance.new("ProximityPrompt")
	stallPrompt.ActionText = "Ларёк / радио"
	stallPrompt.ObjectText = "Missing Signal"
	stallPrompt.MaxActivationDistance = 12
	stallPrompt.Parent = stall
	addMsProp(city, "ms_generator", Vector3.new(82, 2, -72), "ms_generator_on", "Генератор")
	addMsProp(city, "ms_tower_screen", Vector3.new(88, 6, -65), "ms_twist_seen", "Башня")
	addMsProp(city, "ms_finale", Vector3.new(86, 2, -62), "ms_ch1_complete", "Финал гл.1")

	local flyers = Instance.new("Folder")
	flyers.Name = "FlyerSpots"
	flyers.Parent = parent
	local spots = {
		{ "flyer_street_1", Vector3.new(65, 2, 8) },
		{ "flyer_street_2", Vector3.new(90, 2, 12) },
		{ "flyer_street_3", Vector3.new(75, 2, -5) },
		{ "flyer_city_1", Vector3.new(70, 2, -55) },
		{ "flyer_city_2", Vector3.new(90, 2, -70) },
		{ "flyer_city_3", Vector3.new(95, 2, -50) },
		{ "flyer_cemetery_gate", Vector3.new(5, 2, 105) },
		{ "flyer_shop_wall", Vector3.new(108, 4, -8) },
	}
	for _, pair in spots do
		if table.find(FlyerEngine.SPOT_IDS, pair[1]) then
			addFlyerSpot(flyers, pair[1], pair[2])
		end
	end

	local cemetery = Instance.new("Folder")
	cemetery.Name = "Cemetery"
	cemetery.Parent = parent
	makePart({
		Name = "CemeteryGround",
		Size = Vector3.new(50, 1, 50),
		Position = Vector3.new(0, 0, 120),
		Color = Color3.fromRGB(35, 50, 40),
		Parent = cemetery,
	})
	RigFactory.spawnNpc(cemetery, "npc_gravedigger", Vector3.new(-5, 0, 125), "Work")
	RigFactory.spawnNpc(cemetery, "npc_ghost", Vector3.new(10, 0, 130), "Help")
	addMsProp(cemetery, "ms_crypt_gate", Vector3.new(5, 2, 118), "ms_crypt_entered", "Войти в ход")
	makePart({
		Name = "ms_symbols",
		Size = Vector3.new(6, 4, 1),
		Position = Vector3.new(-8, 2, 135),
		Color = Color3.fromRGB(120, 100, 180),
		Parent = cemetery,
	}):SetAttribute("ZoneId", "ms_symbols")
	addMsProp(cemetery, "ms_cctv", Vector3.new(12, 3, 128), "ms_cctv_seen", "Камера")
	addMsProp(cemetery, "ms_earpiece", Vector3.new(0, 2, 132), "ms_comms_done", "Наушник")
	Ch1SceneEnvironments.buildCemetery(cemetery)
	local crypt = makePart({
		Name = "obj_crypt_site",
		Size = Vector3.new(12, 2, 12),
		Position = Vector3.new(-15, 1, 140),
		Color = Color3.fromRGB(50, 45, 55),
		Parent = cemetery,
	})
	local cp = Instance.new("ProximityPrompt")
	cp.ActionText = "Build crypt"
	cp.ObjectText = "Crypt"
	cp.MaxActivationDistance = 14
	cp.Parent = crypt

	local construction = Instance.new("Folder")
	construction.Name = "Construction"
	construction.Parent = parent
	for i, stageName in { "foundation", "frame", "neon", "grand_open" } do
		local part = makePart({
			Name = "hangout_" .. stageName,
			Size = Vector3.new(8, 2, 8),
			Position = Vector3.new(72 + i * 10, 1, 80),
			Color = Color3.fromRGB(60 + i * 20, 70, 90),
			Parent = construction,
		})
		part:SetAttribute("HangoutStage", stageName)
		local hp = Instance.new("ProximityPrompt")
		hp.ActionText = "Build: " .. stageName
		hp.MaxActivationDistance = 12
		hp.Parent = part
	end
	makePart({
		Name = "obj_hangout_site",
		Size = Vector3.new(20, 1, 20),
		Position = Vector3.new(80, 0, 80),
		Color = Color3.fromRGB(40, 40, 50),
		Parent = construction,
	})
	Ch1SceneEnvironments.buildHangoutCh2(construction)

	local duel = Instance.new("Folder")
	duel.Name = "DuelPit"
	duel.Parent = parent
	local arena = makePart({
		Name = "zone_duel",
		Size = Vector3.new(24, 1, 24),
		Position = Vector3.new(120, 0, 120),
		Color = Color3.fromRGB(80, 30, 30),
		Parent = duel,
	})
	arena:SetAttribute("ZoneId", "zone_duel")

	local castle = Instance.new("Folder")
	castle.Name = "Castle"
	castle.Parent = parent
	addZone(castle, "zone_castle_hall", Vector3.new(30, 10, 30), Vector3.new(-80, 5, 80), Color3.fromRGB(80, 50, 100))
	local tower = makePart({
		Name = "zone_castle_tower",
		Size = Vector3.new(12, 22, 12),
		Position = Vector3.new(-95, 11, 95),
		Color = Color3.fromRGB(50, 35, 70),
		Parent = castle,
	})
	tower:SetAttribute("ZoneId", "zone_castle_tower")
	for i = 1, 4 do
		local candle = makePart({
			Name = "candle_" .. i,
			Size = Vector3.new(1, 2, 1),
			Position = Vector3.new(-92 + i * 2, 3, 92),
			Color = Color3.fromRGB(255, 200, 80),
			Parent = castle,
		})
		candle:SetAttribute("CandleIndex", i)
	end
	local organ = makePart({
		Name = "organ_console",
		Size = Vector3.new(6, 3, 2),
		Position = Vector3.new(-88, 2, 98),
		Color = Color3.fromRGB(40, 30, 50),
		Parent = castle,
	})
	local noteOffset = { C = 0, D = 1, E = 2, G = 3 }
	for _, note in { "C", "D", "E", "G" } do
		local key = makePart({
			Name = "organ_" .. note,
			Size = Vector3.new(1.2, 0.4, 1.2),
			Position = Vector3.new(-90 + noteOffset[note], 3.5, 98),
			Color = Color3.fromRGB(120, 80, 160),
			Parent = organ,
		})
		key:SetAttribute("OrganNote", note)
	end
	RigFactory.spawnNpc(castle, "npc_count", Vector3.new(-80, 0, 80), "Talk")
	RigFactory.spawnNpc(castle, "npc_zoya", Vector3.new(-65, 0, 70), "Talk")
	makePart({
		Name = "zone_zombie_house",
		Size = Vector3.new(10, 8, 10),
		Position = Vector3.new(-55, 4, 90),
		Color = Color3.fromRGB(70, 90, 60),
		Parent = castle,
	}):SetAttribute("ZoneId", "zone_zombie_house")

	for _, desc in house:GetDescendants() do
		if desc:IsA("BasePart") and desc.Position then
			desc.Position = desc.Position + houseDelta
		end
	end

	WorldBuilder.afterStaticLoad(parent)
	WorldDiagnostics.publish(parent)
end

local function attachLight(part: BasePart, brightness: number, range: number, color: Color3)
	if part:FindFirstChildOfClass("PointLight") then
		return
	end
	local light = Instance.new("PointLight")
	light.Brightness = brightness
	light.Range = range
	light.Color = color
	light.Parent = part
end

function WorldBuilder.afterStaticLoad(parent: Folder)
	local vista = parent:FindFirstChild("Ch1SpawnVista")
	if vista then
		for _, inst in vista:GetDescendants() do
			if inst:IsA("BasePart") then
				if inst:GetAttribute("PunkMeWindowLight") == true then
					attachLight(inst, 0.4, 8, Color3.fromRGB(255, 210, 140))
				end
				if inst:GetAttribute("PunkMeStreetLamp") == true then
					attachLight(inst, 1, 16, Color3.fromRGB(255, 190, 100))
				end
				if inst.Name == "house13_beacon" then
					attachLight(inst, 1.1, 20, Color3.fromRGB(180, 80, 255))
				end
				if inst.Name:match("^neon_") then
					attachLight(inst, 0.6, 12, WorldTheme.NeonPink)
				end
			end
		end
	end
	local house = parent:FindFirstChild("House13")
	if house then
		local lamp = house:FindFirstChild("ms_lamp", true)
		if lamp and lamp:IsA("BasePart") then
			attachLight(lamp, 3, 20, Color3.fromRGB(255, 200, 255))
		end
		local domSign = house:FindFirstChild("sign_dom13", true)
		if domSign and domSign:IsA("BasePart") then
			attachLight(domSign, 2.5, 18, WorldTheme.NeonPink)
		end
		local floor = house:FindFirstChild("Floor", true)
		if floor and floor:IsA("BasePart") then
			attachLight(floor, 0.6, 40, Color3.fromRGB(120, 80, 140))
		end
		if not house:FindFirstChild("npc_vienna") then
			RigFactory.spawnNpc(house, "npc_vienna", Vector3.new(-14, 0, -14), "Ангелина")
		end
	end
	for _, inst in parent:GetDescendants() do
		if inst:IsA("BasePart") and (inst.Name == "lamp_bulb" or inst.Name == "street_lamp") then
			attachLight(inst, 2.5, 24, Color3.fromRGB(255, 230, 160))
		end
	end
	local street = parent:FindFirstChild("Street")
	if street and street:IsA("Folder") then
		local sf = street:FindFirstChild("StreetFloor")
		if sf and sf:IsA("BasePart") then
			sf.Material = Enum.Material.Asphalt
			attachLight(sf, 0.65, 56, Color3.fromRGB(110, 95, 130))
		end
	end
	local Ch1InteractivesSetup = require(script.Parent.Ch1InteractivesSetup)
	Ch1InteractivesSetup.apply(parent)
end

return WorldBuilder
