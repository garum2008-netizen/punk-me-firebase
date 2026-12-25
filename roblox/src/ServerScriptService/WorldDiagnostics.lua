--!strict
local WorldDiagnostics = {}

local function corners(part: BasePart): (Vector3, Vector3)
	local c = part.Position
	local h = part.Size * 0.5
	return Vector3.new(c.X - h.X, c.Y - h.Y, c.Z - h.Z), Vector3.new(c.X + h.X, c.Y + h.Y, c.Z + h.Z)
end

function WorldDiagnostics.summarize(world: Folder): string
	local house = workspace:FindFirstChild("House13", true)
		or world:FindFirstChild("House13", true)
	local spawn: SpawnLocation? = nil
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("SpawnLocation") and inst:GetAttribute("Ch1VistaSpawn") == true then
			spawn = inst
			break
		end
	end
	if not spawn then
		local vista = workspace:FindFirstChild("Ch1SpawnVista", true)
			or world:FindFirstChild("Ch1SpawnVista", true)
		spawn = vista and vista:FindFirstChildWhichIsA("SpawnLocation", true) or nil
	end
	if not spawn and house then
		spawn = house:FindFirstChildWhichIsA("SpawnLocation", true)
	end
	local houseChildCount = if house then #house:GetChildren() else 0
	local worldParts = 0
	local minV = Vector3.new(math.huge, math.huge, math.huge)
	local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
	local function scan(root: Instance)
		for _, inst in root:GetDescendants() do
			if inst:IsA("BasePart") or inst:IsA("SpawnLocation") then
				worldParts += 1
				local a, b = corners(inst :: BasePart)
				minV = Vector3.new(math.min(minV.X, a.X), math.min(minV.Y, a.Y), math.min(minV.Z, a.Z))
				maxV = Vector3.new(math.max(maxV.X, b.X), math.max(maxV.Y, b.Y), math.max(maxV.Z, b.Z))
			end
		end
	end
	scan(world)
	for _, name in { "Ch1SpawnVista", "House13", "Street", "City", "Cemetery" } do
		local hoisted = workspace:FindFirstChild(name)
		if hoisted and hoisted:IsA("Folder") and not hoisted:IsDescendantOf(world) then
			scan(hoisted)
		end
	end
	local spawnPos = if spawn then spawn.Position else Vector3.zero
	local lines = {
		"[PunkMeDiag] World parent=" .. world:GetFullName(),
		"PunkMeDiag House13 children=" .. tostring(houseChildCount),
		"PunkMeDiag World BasePart count=" .. tostring(worldParts),
		"PunkMeDiag World AABB min="
			.. string.format("(%.1f, %.1f, %.1f)", minV.X, minV.Y, minV.Z),
		"PunkMeDiag World AABB max="
			.. string.format("(%.1f, %.1f, %.1f)", maxV.X, maxV.Y, maxV.Z),
		"PunkMeDiag SpawnLocation="
			.. string.format("(%.1f, %.1f, %.1f)", spawnPos.X, spawnPos.Y, spawnPos.Z),
	}
	return table.concat(lines, "\n")
end

function WorldDiagnostics.publish(world: Folder)
	local report = WorldDiagnostics.summarize(world)
	for line in string.gmatch(report, "[^\n]+") do
		print(line)
	end
	workspace:SetAttribute("PunkMeDiagReport", report)
	workspace:SetAttribute("PunkMeDiagAt", os.time())
	local vista = workspace:FindFirstChild("Ch1SpawnVista", true)
		or world:FindFirstChild("Ch1SpawnVista", true)
	local house = workspace:FindFirstChild("House13", true)
		or world:FindFirstChild("House13", true)
	local spawn = (vista and vista:FindFirstChildWhichIsA("SpawnLocation", true))
		or (house and house:FindFirstChildWhichIsA("SpawnLocation", true))
	if spawn then
		workspace:SetAttribute("PunkMeSpawnX", spawn.Position.X)
		workspace:SetAttribute("PunkMeSpawnY", spawn.Position.Y)
		workspace:SetAttribute("PunkMeSpawnZ", spawn.Position.Z)
	end
	if house then
		workspace:SetAttribute("PunkMeHouse13ChildCount", #house:GetChildren())
	end
end

return WorldDiagnostics