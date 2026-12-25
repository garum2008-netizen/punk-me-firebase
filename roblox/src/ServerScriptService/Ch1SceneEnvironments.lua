--!strict
--[[
	Chapter 1 baked zone dressing (night neon, readable silhouettes).
	Complements Ch1SpawnVista reference street at z≈0..52.
]]
local WorldTheme = require(script.Parent.WorldTheme)

local Ch1SceneEnvironments = {}

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	position: Vector3,
	color: Color3,
	material: Enum.Material?,
	opts: { Reflectance: number?, Transparency: number?, Light: boolean? }?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Color = color
	p.Anchored = true
	p.Material = material or Enum.Material.Concrete
	if opts then
		if opts.Reflectance then
			p.Reflectance = opts.Reflectance
		end
		if opts.Transparency then
			p.Transparency = opts.Transparency
		end
		if opts.Light then
			p:SetAttribute("PunkMeWindowLight", true)
		end
	end
	p.Parent = parent
	return p
end

local function graffiti(parent: Instance, prefix: string, origin: Vector3, color: Color3, offs: { Vector3 })
	for i, off in ipairs(offs) do
		part(parent, prefix .. "_" .. i, Vector3.new(1.1, 1.1, 0.35), origin + off, color, Enum.Material.Neon, {
			Transparency = 0.08,
		})
	end
end

local function streetLamp(parent: Instance, position: Vector3)
	part(parent, "street_lamp", Vector3.new(0.55, 11, 0.55), position + Vector3.new(0, 5.5, 0), Color3.fromRGB(38, 38, 45))
	local bulb = part(
		parent,
		"lamp_bulb",
		Vector3.new(1.5, 0.75, 1.5),
		position + Vector3.new(0, 11.2, 0),
		Color3.fromRGB(255, 195, 110),
		Enum.Material.Neon
	)
	bulb:SetAttribute("PunkMeStreetLamp", true)
end

function Ch1SceneEnvironments.buildStreet(street: Folder)
	local cx, cz = 80, 0
	part(street, "street_connector", Vector3.new(24, 1, 18), Vector3.new(40, 0, 0), Color3.fromRGB(42, 40, 50), Enum.Material.Asphalt)
	part(
		street,
		"neon_alley_sign",
		Vector3.new(10, 3, 0.4),
		Vector3.new(72, 8, 14),
		WorldTheme.NeonCyan,
		Enum.Material.Neon
	)
	part(
		street,
		"wet_lane",
		Vector3.new(52, 0.3, 26),
		Vector3.new(cx, 0.12, cz),
		Color3.fromRGB(20, 22, 30),
		Enum.Material.Glass,
		{ Reflectance = 0.4, Transparency = 0.12 }
	)
	for i = 1, 6 do
		local side = if i % 2 == 0 then 1 else -1
		local z = -10 + i * 5
		part(
			street,
			"brick_" .. i,
			Vector3.new(14, 12 + (i % 3) * 2, 12),
			Vector3.new(cx + side * 28, 6, cz + z),
			Color3.fromRGB(55, 48, 58),
			Enum.Material.Brick
		)
		for w = 1, 3 do
			part(
				street,
				"win_" .. i .. "_" .. w,
				Vector3.new(2.2, 2.2, 0.2),
				Vector3.new(cx + side * 28 + side * -5.8, 4 + w * 2.5, cz + z),
				Color3.fromRGB(255, 210, 140),
				Enum.Material.Neon,
				{ Light = true, Transparency = 0.05 }
			)
		end
		if side < 0 and i == 2 then
			graffiti(street, "graff_magenta", Vector3.new(cx - 34, 7, cz + z), WorldTheme.NeonPink, {
				Vector3.new(0, 0, -6),
				Vector3.new(2, 1, -6),
				Vector3.new(-1.5, 2, -6),
			})
		end
		if side > 0 and i == 3 then
			graffiti(street, "graff_cyan", Vector3.new(cx + 34, 9, cz + z), WorldTheme.NeonCyan, {
				Vector3.new(0, 0, -6),
				Vector3.new(1.8, -1.2, -6),
				Vector3.new(-2, 0.5, -6),
			})
		end
	end
	for _, x in { 58, 72, 88, 102 } do
		streetLamp(street, Vector3.new(x, 0, cz + 8))
		streetLamp(street, Vector3.new(x, 0, cz - 8))
	end
	part(street, "bench_punk", Vector3.new(4, 1.2, 1.8), Vector3.new(92, 0.6, 10), Color3.fromRGB(80, 55, 35), Enum.Material.Wood)
	part(street, "hydrant", Vector3.new(1.2, 2.2, 1.2), Vector3.new(64, 1.1, -6), Color3.fromRGB(220, 50, 55), Enum.Material.Metal)
	part(street, "dumpster", Vector3.new(5, 3.5, 3), Vector3.new(66, 1.75, 9), Color3.fromRGB(45, 90, 55), Enum.Material.Metal)
	for i = 0, 4 do
		part(
			street,
			"cable_" .. i,
			Vector3.new(44, 0.15, 0.15),
			Vector3.new(cx - 22 + i * 11, 9.5, cz),
			Color3.fromRGB(15, 15, 18),
			Enum.Material.Metal
		)
	end
	part(street, "razor_mark", Vector3.new(6, 0.15, 6), Vector3.new(70, 0.1, 5), WorldTheme.NeonPink, Enum.Material.Neon)
end

function Ch1SceneEnvironments.buildCity(city: Folder)
	local cx, cz = 82, -62
	part(city, "plaza_wet", Vector3.new(36, 0.35, 36), Vector3.new(cx, 0.1, cz), Color3.fromRGB(18, 20, 28), Enum.Material.Glass, {
		Reflectance = 0.35,
		Transparency = 0.15,
	})
	local tower = part(city, "tower_base", Vector3.new(10, 28, 10), Vector3.new(88, 14, -65), Color3.fromRGB(48, 40, 70), Enum.Material.Brick)
	tower:SetAttribute("MsTower", true)
	part(city, "tower_neon_band", Vector3.new(11, 1.2, 11), Vector3.new(88, 8, -65), WorldTheme.NeonPink, Enum.Material.Neon)
	local screen = part(
		city,
		"ms_tower_face",
		Vector3.new(9, 7, 0.4),
		Vector3.new(88, 18, -59.5),
		Color3.fromRGB(255, 120, 200),
		Enum.Material.Neon,
		{ Transparency = 0.1 }
	)
	screen:SetAttribute("PunkMeTowerScreen", true)
	part(city, "stall_awning", Vector3.new(6, 0.3, 5), Vector3.new(78, 4.5, -58), WorldTheme.NeonCyan, Enum.Material.Neon)
	part(city, "gen_housing", Vector3.new(4, 3, 3), Vector3.new(82, 1.5, -72), Color3.fromRGB(60, 60, 65), Enum.Material.Metal)
	for i = 1, 4 do
		part(
			city,
			"kiosk_" .. i,
			Vector3.new(5, 6, 5),
			Vector3.new(74 + i * 6, 3, -54 - i),
			Color3.fromRGB(70, 55, 85),
			Enum.Material.Brick
		)
	end
	graffiti(city, "sq_tag", Vector3.new(85, 6, -58), WorldTheme.NeonPink, {
		Vector3.new(0, 0, 4),
		Vector3.new(2, 1.5, 4),
		Vector3.new(-1.8, -1, 4),
	})
end

function Ch1SceneEnvironments.buildCemetery(cemetery: Folder)
	local gate = part(
		cemetery,
		"cem_gate",
		Vector3.new(14, 7, 1.2),
		Vector3.new(0, 3.5, 108),
		Color3.fromRGB(45, 40, 55),
		Enum.Material.Metal
	)
	gate:SetAttribute("Ch1Beacon", true)
	local gateLight = Instance.new("PointLight")
	gateLight.Brightness = 1.4
	gateLight.Range = 22
	gateLight.Color = Color3.fromRGB(180, 100, 255)
	gateLight.Parent = gate
	part(cemetery, "cem_path", Vector3.new(8, 0.2, 40), Vector3.new(0, 0.1, 125), Color3.fromRGB(50, 48, 55), Enum.Material.Concrete)
	for i = 0, 3 do
		local lantern = part(
			cemetery,
			"path_lantern_" .. i,
			Vector3.new(0.8, 2.2, 0.8),
			Vector3.new(-4 + i * 2.5, 1.1, 112 + i * 4),
			Color3.fromRGB(255, 200, 130),
			Enum.Material.Neon,
			{ Transparency = 0.1 }
		)
		local ll = Instance.new("PointLight")
		ll.Brightness = 1.2
		ll.Range = 14
		ll.Color = Color3.fromRGB(255, 190, 110)
		ll.Parent = lantern
	end
	local forkSign = part(cemetery, "fork_sign", Vector3.new(5, 2, 0.3), Vector3.new(0, 3, 122), WorldTheme.NeonPink, Enum.Material.Neon)
	forkSign:SetAttribute("Ch1Beacon", true)
	part(cemetery, "ms_fork_left", Vector3.new(5, 0.2, 5), Vector3.new(-8, 0.15, 124), WorldTheme.NeonCyan, Enum.Material.Neon, {
		Transparency = 0.15,
	})
	part(cemetery, "ms_fork_right", Vector3.new(5, 0.2, 5), Vector3.new(8, 0.15, 124), WorldTheme.NeonPink, Enum.Material.Neon, {
		Transparency = 0.15,
	})
	part(cemetery, "crypt_arch", Vector3.new(10, 8, 1.5), Vector3.new(5, 4, 118), Color3.fromRGB(70, 65, 80), Enum.Material.Brick)
	part(cemetery, "crypt_tunnel", Vector3.new(6, 5, 14), Vector3.new(5, 2.5, 126), Color3.fromRGB(25, 22, 30), Enum.Material.Concrete)
	part(cemetery, "crypt_glow", Vector3.new(2, 0.2, 2), Vector3.new(5, 0.15, 116), WorldTheme.NeonCyan, Enum.Material.Neon)
	for i = 1, 8 do
		local ang = i * 0.9
		part(
			cemetery,
			"head_" .. i,
			Vector3.new(2.5, 3.5, 0.8),
			Vector3.new(-12 + math.cos(ang) * 14, 1.75, 120 + math.sin(ang) * 10),
			Color3.fromRGB(85, 80, 95),
			Enum.Material.Marble
		)
	end
	part(cemetery, "cctv_booth", Vector3.new(3, 5, 3), Vector3.new(14, 2.5, 128), Color3.fromRGB(40, 40, 48), Enum.Material.Metal)
	part(cemetery, "mist_vol", Vector3.new(30, 4, 30), Vector3.new(0, 1, 130), Color3.fromRGB(120, 80, 160), Enum.Material.Glass, {
		Transparency = 0.88,
	})
end

function Ch1SceneEnvironments.buildHangoutCh2(construction: Folder)
	construction:SetAttribute("PunkMeCh2Hangout", true)
	local cx, cz = 80, 82
	part(construction, "hangout_stage", Vector3.new(28, 0.5, 28), Vector3.new(cx, 0.25, cz), Color3.fromRGB(35, 35, 45), Enum.Material.Metal)
	part(construction, "ch2_backdrop", Vector3.new(32, 16, 1.2), Vector3.new(cx, 8, cz - 18), Color3.fromRGB(32, 28, 42), Enum.Material.Brick)
	part(construction, "ch2_mural_center", Vector3.new(14, 8, 0.3), Vector3.new(cx, 9, cz - 17.4), WorldTheme.NeonPink, Enum.Material.Neon, {
		Transparency = 0.08,
	})
	graffiti(construction, "ch2_mural_left", Vector3.new(cx - 10, 8, cz - 17.5), WorldTheme.NeonCyan, {
		Vector3.new(0, 0, 0),
		Vector3.new(1.5, 1.2, 0),
		Vector3.new(-1, -1.2, 0),
	})
	graffiti(construction, "ch2_mural_right", Vector3.new(cx + 10, 7.5, cz - 17.5), WorldTheme.NeonPink, {
		Vector3.new(0, 0.5, 0),
		Vector3.new(1, -0.8, 0),
		Vector3.new(-1.2, 0.4, 0),
	})
	for i = 1, 4 do
		part(
			construction,
			"neon_truss_" .. i,
			Vector3.new(2, 14, 2),
			Vector3.new(72 + i * 8, 7, cz + 6),
			if i % 2 == 0 then WorldTheme.NeonPink else WorldTheme.NeonCyan,
			Enum.Material.Neon
		)
	end
	part(construction, "hangout_sign", Vector3.new(12, 3, 0.4), Vector3.new(cx, 10, cz + 10), WorldTheme.NeonYellow, Enum.Material.Neon)
	part(construction, "ch2_banner_antibully", Vector3.new(10, 1.5, 0.2), Vector3.new(cx, 12.5, cz - 17.2), Color3.fromRGB(255, 120, 180), Enum.Material.Neon, {
		Transparency = 0.05,
	})
	local crowdOffsets = {
		{ -10, 0, 8, WorldTheme.NeonCyan },
		{ -4, 0, 12, WorldTheme.NeonPink },
		{ 6, 0, 10, Color3.fromRGB(200, 180, 255) },
		{ 12, 0, 6, WorldTheme.NeonCyan },
	}
	for i, c in crowdOffsets do
		part(construction, "ch2_crowd_" .. i .. "_torso", Vector3.new(2, 3.2, 1.2), Vector3.new(cx + c[1], 1.6, cz + c[3]), c[4], Enum.Material.SmoothPlastic, {
			Transparency = 0.05,
		})
		part(construction, "ch2_crowd_" .. i .. "_head", Vector3.new(1.4, 1.4, 1.4), Vector3.new(cx + c[1], 3.6, cz + c[3]), Color3.fromRGB(48, 38, 52), Enum.Material.SmoothPlastic)
	end
	part(construction, "ch2_moderator_spot", Vector3.new(3, 0.2, 3), Vector3.new(cx, 0.1, cz + 4), Color3.fromRGB(255, 200, 80), Enum.Material.Neon, {
		Transparency = 0.4,
	})
end

return Ch1SceneEnvironments