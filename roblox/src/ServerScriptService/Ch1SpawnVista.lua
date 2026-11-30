--!strict
--[[
	Ch1 spawn vista — baked geometry matching owner reference (wet street → House 13).
	Neon graffiti = shapes only (no text). House interior lives in House13 folder at street end.
]]
local WorldTheme = require(script.Parent.WorldTheme)

local Ch1SpawnVista = {}

local function cfLookAt(pos: Vector3, lookAt: Vector3): CFrame
	local ok, cf = pcall(function()
		return CFrame.lookAt(pos, lookAt)
	end)
	if ok and cf then
		return cf
	end
	return CFrame.new(pos)
end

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
		Vector3.new(1.2, 0.5, 1.2),
		position + Vector3.new(0, 11.2, 0),
		Color3.fromRGB(255, 200, 120),
		Enum.Material.Neon
	)
	head:SetAttribute("PunkMeStreetLamp", true)
	attachPointLight(head, 0.85, 14, Color3.fromRGB(255, 175, 90))
	local pool = part(
		parent,
		"lamp_pool_" .. tostring(math.floor(position.Z)),
		Vector3.new(3.2, 0.06, 3.2),
		Vector3.new(position.X * 0.35, 0.14, position.Z),
		Color3.fromRGB(255, 140, 70),
		Enum.Material.Neon
	)
	pool.Transparency = 0.72
	pool.CanCollide = false
	attachPointLight(pool, 0.35, 9, Color3.fromRGB(255, 150, 80))
	return head
end

local function addFacadeWindow(parent: Instance, name: string, pos: Vector3, faceNormal: Vector3)
	local win = Instance.new("Part")
	win.Name = name
	local size = Vector3.new(0.2, 3, 2)
	if math.abs(faceNormal.Z) > math.abs(faceNormal.X) then
		size = Vector3.new(2, 3, 0.2)
	end
	win.Size = size
	win.Position = pos
	win:SetAttribute("PunkMeFaceX", faceNormal.X)
	win:SetAttribute("PunkMeFaceZ", faceNormal.Z)
	win.Color = Color3.fromRGB(255, 172, 92)
	win.Material = Enum.Material.Neon
	win.Transparency = 0.16
	win.Anchored = true
	win:SetAttribute("PunkMeWindowLight", true)
	win.Parent = parent
	attachPointLight(win, 0.22, 7, Color3.fromRGB(255, 190, 120))
	return win
end

local function windowGridFaceZ(parent: Instance, prefix: string, faceZ: number, xMin: number, xMax: number, rowBaseY: number)
	local cols = math.max(3, math.floor((xMax - xMin) / 2.6))
	for row = 0, 2 do
		for col = 0, cols - 1 do
			local y = rowBaseY + row * 3.4
			local x = xMin + 1.2 + col * 2.5
			local pos = Vector3.new(x, y, faceZ)
			addFacadeWindow(parent, prefix .. "_fw" .. row .. "_" .. col, pos, Vector3.new(0, 0, -1))
		end
	end
end

local function windowGridStreet(
	parent: Instance,
	prefix: string,
	faceX: number,
	faceNormal: Vector3,
	zMin: number,
	zMax: number,
	rowBaseY: number
)
	local cols = math.max(2, math.floor((zMax - zMin) / 2.6))
	local rows = 3
	for row = 0, rows - 1 do
		for col = 0, cols - 1 do
			local y = rowBaseY + row * 3.4
			local z = zMin + 1.2 + col * 2.5
			local pos = Vector3.new(faceX, y, z)
			addFacadeWindow(parent, prefix .. "_w" .. row .. "_" .. col, pos, faceNormal)
		end
	end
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
	local faceNormal = if side < 0 then Vector3.new(1, 0, 0) else Vector3.new(-1, 0, 0)
	local faceX = if side < 0 then x + width / 2 + 0.12 else x - width / 2 - 0.12
	windowGridStreet(parent, prefix, faceX, faceNormal, baseZ - depth / 2, baseZ + depth / 2, 2.2)
	local bandPos = Vector3.new(faceX, height * 0.62, baseZ)
	local bandCf = cfLookAt(bandPos, bandPos + faceNormal)
	local neonBand = Instance.new("Part")
	neonBand.Name = prefix .. "_neon_band"
	neonBand.Size = Vector3.new(0.2, 0.5, depth * 0.55)
	neonBand.CFrame = bandCf
	neonBand.Color = if side < 0 then WorldTheme.NeonPink else WorldTheme.NeonCyan
	neonBand.Material = Enum.Material.Neon
	neonBand.Transparency = 0.05
	neonBand.Anchored = true
	neonBand.Parent = parent
	attachPointLight(neonBand, 0.45, 10, neonBand.Color)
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
	road.Reflectance = 0.32
	road:SetAttribute("PunkMeCh1Road", true)
	road.Transparency = 0
	local wet = part(
		vista,
		"ch1_road_wet",
		Vector3.new(22, 0.04, STREET_Z1 - STREET_Z0 + 8),
		Vector3.new(0, 0.28, (STREET_Z0 + STREET_Z1) / 2),
		Color3.fromRGB(40, 48, 58),
		Enum.Material.Glass
	)
	wet.Transparency = 0.55
	wet.CanCollide = false
	wet.Reflectance = 0.45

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
		part(vista, b.name, b.size, b.pos, b.brick, Enum.Material.Brick)
		local onLeft = b.pos.X < 0
		local faceNormal = if onLeft then Vector3.new(1, 0, 0) else Vector3.new(-1, 0, 0)
		local faceX = if onLeft then b.pos.X + b.size.X / 2 + 0.12 else b.pos.X - b.size.X / 2 - 0.12
		windowGridStreet(
			vista,
			b.name,
			faceX,
			faceNormal,
			b.pos.Z - b.size.Z / 2,
			b.pos.Z + b.size.Z / 2,
			b.pos.Y - b.size.Y / 2 + 3
		)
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
	graffitiBurst(vista, "graf_magenta_star", Vector3.new(-21, 9, 5), WorldTheme.NeonPink, {
		Vector3.new(0, 1.2, 0.5),
		Vector3.new(-0.8, 0, 0.5),
		Vector3.new(0.8, 0, 0.5),
		Vector3.new(0, -0.9, 0.5),
	})
	graffitiBurst(vista, "graf_cyan_bolt", Vector3.new(22, 8, -8), WorldTheme.NeonCyan, {
		Vector3.new(0, 0.8, 0.5),
		Vector3.new(0.4, -0.5, 0.5),
		Vector3.new(-0.4, -1, 0.5),
	})

	for z = -74, 44, 6 do
		lamp(vista, Vector3.new(-12, 0, z))
		lamp(vista, Vector3.new(12, 0, z))
	end
	for z = -72, 40, 6 do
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

	local facadeZ = HOUSE_CENTER.Z - 6
	local facade = part(
		vista,
		"house13_facade",
		Vector3.new(32, 20, 11),
		Vector3.new(0, 10, facadeZ),
		Color3.fromRGB(58, 36, 48),
		Enum.Material.Brick
	)
	part(vista, "house13_wing_L", Vector3.new(8, 16, 9), Vector3.new(-14, 8, facadeZ), Color3.fromRGB(50, 32, 44), Enum.Material.Brick)
	part(vista, "house13_wing_R", Vector3.new(8, 16, 9), Vector3.new(14, 8, facadeZ), Color3.fromRGB(50, 32, 44), Enum.Material.Brick)
	local face = Vector3.new(0, 0, -1)
	local signY = 14
	for _, digit in {
		{ "neon_one", -3.5, Vector3.new(2.5, 7, 0.25) },
		{ "neon_three", 4.2, Vector3.new(3.5, 7, 0.25) },
	} do
		local pos = Vector3.new(digit[2], signY, facadeZ - 5.6)
		local cf = cfLookAt(pos, pos + face)
		local d = Instance.new("Part")
		d.Name = digit[1]
		d.Size = digit[3]
		d.CFrame = cf
		d.Color = WorldTheme.NeonPink
		d.Material = Enum.Material.Neon
		d.Transparency = 0.04
		d.Anchored = true
		d.Parent = vista
		attachPointLight(d, 0.55, 12, WorldTheme.NeonPink)
	end
	windowGridFaceZ(vista, "house13", facadeZ - 5.55, -12, 12, 4)
	local beacon = part(
		vista,
		"house13_beacon",
		Vector3.new(2.2, 22, 2.2),
		Vector3.new(0, 22, facadeZ),
		Color3.fromRGB(160, 60, 255),
		Enum.Material.Neon
	)
	beacon.Transparency = 0.18
	attachPointLight(beacon, 1.15, 22, Color3.fromRGB(160, 70, 255))
	part(vista, "house13_violet_glow", Vector3.new(20, 0.25, 14), Vector3.new(0, 0.35, facadeZ + 6), Color3.fromRGB(120, 50, 200), Enum.Material.Neon).Transparency =
		0.82
	pcall(function()
		local a0 = Instance.new("Attachment")
		a0.Name = "BeaconBase"
		a0.Parent = beacon
		local skyTip = part(vista, "house13_beam_tip", Vector3.new(0.5, 0.5, 0.5), Vector3.new(0, 55, facadeZ), Color3.new(1, 1, 1))
		skyTip.Transparency = 1
		skyTip.CanCollide = false
		local a1 = Instance.new("Attachment")
		a1.Name = "BeaconTop"
		a1.Parent = skyTip
		local beam = Instance.new("Beam")
		beam.Name = "house13_violet_beam"
		beam.Attachment0 = a0
		beam.Attachment1 = a1
		if ColorSequence and ColorSequence.new then
			beam.Color = ColorSequence.new(Color3.fromRGB(180, 70, 255))
		end
		beam.LightEmission = 0.85
		beam.Brightness = 0.6
		beam.Width0 = 1.2
		beam.Width1 = 4
		if NumberSequence and NumberSequence.new then
			beam.Transparency = NumberSequence.new(0.15)
		end
		beam.Parent = beacon
	end)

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

	local roadSurfaceY = road.Position.Y + road.Size.Y * 0.5
	world:SetAttribute("Ch1RoadSurfaceY", roadSurfaceY)
	world:SetAttribute("Ch1SpawnLookAt", Vector3.new(0, roadSurfaceY + 11, facadeZ))
end

return Ch1SpawnVista