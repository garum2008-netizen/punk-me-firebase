--!strict
--[[
	Ch1 spawn vista — baked geometry matching owner reference (wet street → House 13).
	Neon graffiti = shapes only (no text). House interior lives in House13 folder at street end.
]]
local WorldTheme = require(script.Parent.WorldTheme)

local Ch1SpawnVista = {}

local STREET_Z0 = -78
local STREET_Z1 = 42
local HOUSE_CENTER = Vector3.new(0, 0, 52)

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	position: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Color = color
	p.Anchored = true
	p.Material = material or Enum.Material.Concrete
	p.Parent = parent
	return p
end

local function attachPointLight(parent: Instance, brightness: number, range: number, color: Color3)
	local ok, light = pcall(function()
		return Instance.new("PointLight")
	end)
	if not ok or not light then
		return
	end
	light.Brightness = brightness
	light.Range = range
	light.Color = color
	light.Parent = parent
end

local function lamp(parent: Instance, position: Vector3)
	local pole = part(parent, "street_lamp", Vector3.new(0.6, 11, 0.6), position + Vector3.new(0, 5.5, 0), Color3.fromRGB(35, 35, 42))
	local head = part(
		parent,
		"lamp_bulb",
		Vector3.new(1.4, 0.7, 1.4),
		position + Vector3.new(0, 11.2, 0),
		Color3.fromRGB(255, 200, 120),
		Enum.Material.Neon
	)
	head:SetAttribute("PunkMeStreetLamp", true)
	attachPointLight(head, 1.1, 16, Color3.fromRGB(255, 185, 95))
	return head
end

local function graffitiBurst(parent: Instance, name: string, position: Vector3, color: Color3, pieces: { Vector3 })
	for i, off in ipairs(pieces) do
		local g = part(parent, name .. "_" .. i, Vector3.new(1.2, 1.2, 0.35), position + off, color, Enum.Material.Neon)
		g.Transparency = 0.05
	end
end

local function denseBlockRow(
	parent: Instance,
	prefix: string,
	baseZ: number,
	side: number,
	height: number,
	depth: number,
	width: number
)
	local x = side * 23
	local brick = Color3.fromRGB(46 + (baseZ % 7) * 2, 32, 42)
	part(parent, prefix .. "_shell", Vector3.new(width, height, depth), Vector3.new(x, height / 2, baseZ), brick, Enum.Material.Brick)
	part(parent, prefix .. "_trim", Vector3.new(width + 0.4, 0.5, depth + 0.4), Vector3.new(x, height + 0.25, baseZ), Color3.fromRGB(30, 28, 35))
	local rows = math.floor(height / 3.2)
	local cols = math.floor(depth / 2.5)
	for row = 1, rows do
		for col = 1, cols do
			local wy = 2 + (row - 1) * 3
			local wz = baseZ - depth / 2 + 1.2 + (col - 1) * 2.4
			local win = part(
				parent,
				prefix .. "_w" .. row .. "_" .. col,
				Vector3.new(1.8, 2.2, 0.25),
				Vector3.new(x + side * (-width / 2 - 0.18), wy, wz),
				Color3.fromRGB(255, 205, 135),
				Enum.Material.Neon
			)
			win.Transparency = 0.12
			win:SetAttribute("PunkMeWindowLight", true)
			attachPointLight(win, 0.35, 8, Color3.fromRGB(255, 210, 150))
			local win2 = part(
				parent,
				prefix .. "_wr" .. row .. "_" .. col,
				Vector3.new(0.25, 2.2, 1.8),
				Vector3.new(x + side * (width / 2 + 0.18), wy, wz),
				Color3.fromRGB(255, 205, 135),
				Enum.Material.Neon
			)
			win2.Transparency = 0.12
			win2:SetAttribute("PunkMeWindowLight", true)
		end
	end
	local neonBand = part(
		parent,
		prefix .. "_neon_band",
		Vector3.new(width * 0.7, 0.4, 0.35),
		Vector3.new(x + side * (-width / 2 - 0.25), height * 0.55, baseZ + depth / 2 - 0.3),
		if side < 0 then WorldTheme.NeonPink else WorldTheme.NeonCyan,
		Enum.Material.Neon
	)
	neonBand.Transparency = 0.05
	attachPointLight(neonBand, 0.55, 12, neonBand.Color)
end

function Ch1SpawnVista.houseCenter(): Vector3
	return HOUSE_CENTER
end

function Ch1SpawnVista.build(vista: Folder, world: Folder)
	vista.Name = "Ch1SpawnVista"

	local road = part(
		vista,
		"ch1_road",
		Vector3.new(22, 0.35, STREET_Z1 - STREET_Z0 + 8),
		Vector3.new(0, 0.1, (STREET_Z0 + STREET_Z1) / 2),
		Color3.fromRGB(18, 20, 28),
		Enum.Material.Asphalt
	)
	road.Reflectance = 0.12
	road.Transparency = 0

	for _, side in { -1, 1 } do
		part(
			vista,
			"sidewalk_" .. (if side < 0 then "L" else "R"),
			Vector3.new(5, 0.5, STREET_Z1 - STREET_Z0 + 8),
			Vector3.new(side * 14, 0.25, (STREET_Z0 + STREET_Z1) / 2),
			Color3.fromRGB(75, 72, 82),
			Enum.Material.Concrete
		)
	end

	local buildingDefs = {
		{ name = "blk_L1", pos = Vector3.new(-22, 9, -45), size = Vector3.new(14, 18, 16), brick = Color3.fromRGB(55, 38, 48) },
		{ name = "blk_L2", pos = Vector3.new(-24, 11, -15), size = Vector3.new(16, 22, 18), brick = Color3.fromRGB(48, 32, 42) },
		{ name = "blk_L3", pos = Vector3.new(-22, 8, 18), size = Vector3.new(13, 16, 14), brick = Color3.fromRGB(52, 36, 46) },
		{ name = "blk_R1", pos = Vector3.new(22, 10, -50), size = Vector3.new(15, 20, 17), brick = Color3.fromRGB(50, 34, 44) },
		{ name = "blk_R2", pos = Vector3.new(24, 9, -18), size = Vector3.new(14, 18, 15), brick = Color3.fromRGB(46, 30, 40) },
		{ name = "blk_R3", pos = Vector3.new(22, 11, 12), size = Vector3.new(16, 22, 16), brick = Color3.fromRGB(54, 38, 48) },
		{ name = "blk_L4", pos = Vector3.new(-23, 7, 32), size = Vector3.new(12, 14, 12), brick = Color3.fromRGB(44, 28, 38) },
		{ name = "blk_R4", pos = Vector3.new(23, 7, 28), size = Vector3.new(12, 14, 12), brick = Color3.fromRGB(44, 28, 38) },
	}
	for _, b in buildingDefs do
		local shell = part(vista, b.name, b.size, b.pos, b.brick, Enum.Material.Brick)
		for w = 1, 4 do
			local wx = (w % 2 == 0 and 1 or -1) * (b.size.X / 2 - 1.2)
			local wz = (math.floor((w - 1) / 2) % 2 == 0 and 1 or -1) * (b.size.Z / 2 - 0.5)
			local win = part(
				vista,
				b.name .. "_win" .. w,
				Vector3.new(2.2, 2.4, 0.25),
				b.pos + Vector3.new(wx, 2, wz),
				Color3.fromRGB(255, 210, 140),
				Enum.Material.Neon
			)
			win.Transparency = 0.2
			win:SetAttribute("PunkMeWindowLight", true)
		end
	end

	graffitiBurst(vista, "graf_magenta_crown", Vector3.new(-20, 12, -35), WorldTheme.NeonPink, {
		Vector3.new(0, 2, 0.5),
		Vector3.new(-1, 0, 0.5),
		Vector3.new(1, 0, 0.5),
		Vector3.new(-0.5, -1, 0.5),
		Vector3.new(0.5, -1, 0.5),
	})
	graffitiBurst(vista, "graf_cyan_face", Vector3.new(21, 14, -28), WorldTheme.NeonCyan, {
		Vector3.new(-0.8, 0.5, 0.5),
		Vector3.new(0.8, 0.5, 0.5),
		Vector3.new(0, -0.3, 0.5),
		Vector3.new(-1.2, -1, 0.5),
		Vector3.new(1.2, -1, 0.5),
	})
	graffitiBurst(vista, "graf_purple_tag", Vector3.new(20, 10, 8), Color3.fromRGB(180, 80, 255), {
		Vector3.new(0, 0, 0.5),
		Vector3.new(0.8, 1, 0.5),
		Vector3.new(-0.6, 0.4, 0.5),
	})

	for z = -74, 44, 6 do
		lamp(vista, Vector3.new(-12, 0, z))
		lamp(vista, Vector3.new(12, 0, z))
	end
	for z = -72, 40, 8 do
		denseBlockRow(vista, "dense_L_" .. z, z, -1, 12 + (z % 9), 11, 13)
		denseBlockRow(vista, "dense_R_" .. z, z + 2, 1, 11 + (z % 7), 10, 12)
	end

	for i = 0, 3 do
		local z = -55 + i * 32
		local cable = part(vista, "cable_" .. i, Vector3.new(24, 0.12, 0.12), Vector3.new(0, 13, z), Color3.fromRGB(8, 8, 10))
	end

	part(vista, "prop_dumpster", Vector3.new(4, 3.5, 4), Vector3.new(-15, 1.8, -55), Color3.fromRGB(40, 70, 45))
	part(vista, "prop_bench", Vector3.new(4, 1.2, 1.6), Vector3.new(15, 0.7, -48), Color3.fromRGB(90, 60, 40), Enum.Material.Wood)
	local hydrant = part(
		vista,
		"prop_hydrant",
		Vector3.new(1.2, 2.2, 1.2),
		Vector3.new(14, 1.1, -62),
		Color3.fromRGB(220, 50, 50),
		Enum.Material.Metal
	)
	hydrant.Shape = Enum.PartType.Cylinder

	local fog = part(
		vista,
		"fog_mat",
		Vector3.new(36, 0.4, 18),
		Vector3.new(0, 0.8, 38),
		Color3.fromRGB(140, 80, 180)
	)
	fog.Transparency = 0.88
	fog.CanCollide = false
	fog.Material = Enum.Material.SmoothPlastic

	local facade = part(
		vista,
		"house13_facade",
		Vector3.new(28, 22, 12),
		HOUSE_CENTER + Vector3.new(0, 11, 0),
		Color3.fromRGB(58, 36, 48),
		Enum.Material.Brick
	)
	for _, digit in { { "neon_one", -4, Vector3.new(2, 6, 0.6) }, { "neon_three", 4, Vector3.new(3, 6, 0.8) } } do
		local d = part(
			vista,
			digit[1],
			digit[3],
			HOUSE_CENTER + Vector3.new(digit[2], 11, -5.2),
			WorldTheme.NeonPink,
			Enum.Material.Neon
		)
		d.Transparency = 0.05
	end
	local beacon = part(
		vista,
		"house13_beacon",
		Vector3.new(2.5, 28, 2.5),
		HOUSE_CENTER + Vector3.new(0, 24, 0),
		Color3.fromRGB(160, 60, 255),
		Enum.Material.Neon
	)
	beacon.Transparency = 0.35
	beacon.Material = Enum.Material.Neon
	attachPointLight(beacon, 1.2, 22, Color3.fromRGB(160, 70, 255))

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnLocation"
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = Vector3.new(0, 3.2, -68)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Enabled = true
	spawn.Material = Enum.Material.Slate
	spawn.Transparency = 1
	spawn.Color = Color3.fromRGB(30, 28, 38)
	spawn.Parent = vista
	spawn:SetAttribute("Ch1VistaSpawn", true)

	world:SetAttribute("Ch1SpawnLookAt", HOUSE_CENTER + Vector3.new(0, 10, -8))
end

return Ch1SpawnVista