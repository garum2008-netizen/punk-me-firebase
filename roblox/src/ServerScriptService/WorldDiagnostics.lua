--!strict
local WorldDiagnostics = {}

local function corners(part: BasePart): (Vector3, Vector3)
	local c = part.Position
	local h = part.Size * 0.5
	return c - h, c + h
end

function WorldDiagnostics.summarize(world: Folder): string
	local house = world:FindFirstChild("House13")
	local spawn = house and house:FindFirstChildWhichIsA("SpawnLocation")
	local houseChildCount = if house then #house:GetChildren() else 0
	local worldParts = 0
	local minV = Vector3.new(math.huge, math.huge, math.huge)
	local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, inst in world:GetDescendants() do
		if inst:IsA("BasePart") then
			worldParts += 1
			local a, b = corners(inst)
			minV = Vector3.new(math.min(minV.X, a.X), math.min(minV.Y, a.Y), math.min(minV.Z, a.Z))
			maxV = Vector3.new(math.max(maxV.X, b.X), math.max(maxV.Y, b.Y), math.max(maxV.Z, b.Z))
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
	local house = world:FindFirstChild("House13")
	local spawn = house and house:FindFirstChildWhichIsA("SpawnLocation")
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