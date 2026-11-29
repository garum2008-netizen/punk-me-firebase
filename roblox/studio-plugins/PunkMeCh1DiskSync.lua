-- PunkMe: apply release/plugin_bake_bundle.json into the open place (no File > Open).
local ROOT = "/Users/innakragh/Developer/worktrees/punk-me-roblox/roblox"
local BUNDLE = ROOT .. "/release/plugin_bake_bundle.json"

local HttpService = game:GetService("HttpService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local function readFile(path)
	local f, err = io.open(path, "r")
	if not f then
		warn("[PunkMeSync] read failed", path, err)
		return nil
	end
	local s = f:read("*a")
	f:close()
	return s
end

local function color3FromList(t)
	return Color3.new(t[1], t[2], t[3])
end

local function vec3FromList(t)
	return Vector3.new(t[1], t[2], t[3])
end

local function applyProps(inst, props)
	for key, val in pairs(props) do
		if key == "Position" and type(val) == "table" and inst:IsA("BasePart") then
			inst.Position = vec3FromList(val)
		elseif key == "Size" and type(val) == "table" and inst:IsA("BasePart") then
			inst.Size = vec3FromList(val)
		elseif key == "Color" and type(val) == "table" and inst:IsA("BasePart") then
			inst.Color = color3FromList(val)
		elseif key == "Material" and type(val) == "string" and inst:IsA("BasePart") then
			local ok, mat = pcall(function()
				return Enum.Material[val]
			end)
			if ok and mat then
				inst.Material = mat
			end
		elseif key == "Anchored" and type(val) == "boolean" and inst:IsA("BasePart") then
			inst.Anchored = val
		elseif key == "Transparency" and type(val) == "number" and inst:IsA("BasePart") then
			inst.Transparency = val
		elseif key == "Shape" and type(val) == "string" and inst:IsA("Part") then
			local ok, shape = pcall(function()
				return Enum.PartType[val]
			end)
			if ok and shape then
				inst.Shape = shape
			end
		elseif key == "CFrame" and type(val) == "table" and inst:IsA("BasePart") then
			if #val >= 12 then
				inst.CFrame = CFrame.new(
					val[1],
					val[2],
					val[3],
					val[4],
					val[5],
					val[6],
					val[7],
					val[8],
					val[9],
					val[10],
					val[11],
					val[12]
				)
			elseif #val >= 3 then
				inst.CFrame = CFrame.new(vec3FromList(val))
			end
		end
	end
end

local function ensureFolder(parent, name, className)
	local f = parent:FindFirstChild(name)
	if f and f:IsA("Folder") then
		return f
	end
	if f then
		f:Destroy()
	end
	local folder = Instance.new(className == "Model" and "Model" or "Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function worldRoot()
	local w = workspace:FindFirstChild("World")
	if not w or not w:IsA("Folder") then
		if w then
			w:Destroy()
		end
		w = Instance.new("Folder")
		w.Name = "World"
		w.Parent = workspace
	end
	return w
end

local function parseParent(pathStr)
	if pathStr == "World" or pathStr == "" then
		return worldRoot()
	end
	local segments = string.split(pathStr, "/")
	local cur = workspace
	for _, seg in ipairs(segments) do
		if seg ~= "" and seg ~= "World" then
			local nextInst = cur:FindFirstChild(seg)
			if not nextInst then
				nextInst = ensureFolder(cur, seg, "Folder")
			end
			cur = nextInst
		elseif seg == "World" and cur == workspace then
			cur = worldRoot()
		end
	end
	return cur
end

local function resolveServicePath(pathStr)
	local parts = string.split(pathStr, ".")
	if #parts == 0 then
		return nil
	end
	local svc = game:GetService(parts[1])
	local cur = svc
	for i = 2, #parts do
		local n = parts[i]
		local ch = cur:FindFirstChild(n)
		if not ch then
			ch = Instance.new("Folder")
			ch.Name = n
			ch.Parent = cur
		end
		cur = ch
	end
	return cur
end

local syncLock = false

local function runSync()
	if syncLock then
		return
	end
	syncLock = true
	local raw = readFile(BUNDLE)
	if not raw then
		syncLock = false
		return
	end
	local ok, bundle = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(bundle) ~= "table" then
		warn("[PunkMeSync] bad bundle json")
		syncLock = false
		return
	end
	print("[PunkMeSync] bundle instances=", bundle.instanceCount)
	ChangeHistoryService:SetWaypoint("PunkMe before disk sync")
	local world = workspace:FindFirstChild("World")
	if world then
		world:ClearAllChildren()
	else
		world = Instance.new("Folder")
		world.Name = "World"
		world.Parent = workspace
	end
	world:SetAttribute("PunkMePrebaked", true)
	for name, val in pairs(bundle.workspaceAttributes or {}) do
		workspace:SetAttribute(name, val)
	end
	local paths = { World = world }
	for _, node in ipairs(bundle.nodes) do
		if node.kind == "folder" then
			local parentPath = node.parentPath or "World"
			local parent = paths[parentPath]
			if not parent then
				parent = parseParent(parentPath)
				paths[parentPath] = parent
			end
			local folder = ensureFolder(parent, node.name, node.className)
			if node.attributes then
				for an, av in pairs(node.attributes) do
					folder:SetAttribute(an, av)
				end
			end
			paths[parentPath .. "/" .. node.name] = folder
		end
	end
	local created = 0
	for _, node in ipairs(bundle.nodes) do
		if node.kind == "instance" then
			local parentPath = node.parentPath or "World"
			local parent = paths[parentPath]
			if not parent then
				parent = parseParent(parentPath)
			end
			local inst = Instance.new(node.className)
			inst.Name = node.name
			applyProps(inst, node.properties or {})
			if node.attributes then
				for an, av in pairs(node.attributes) do
					inst:SetAttribute(an, av)
				end
			end
			inst.Parent = parent
			created = created + 1
		end
	end
	for _, spec in ipairs(bundle.scripts or {}) do
		local parent = resolveServicePath(spec.parentPath)
		local src = parent and readFile(spec.diskPath)
		if parent and src then
			local child = parent:FindFirstChild(spec.name)
			local className = spec.className
			if child and not child:IsA("LuaSourceContainer") then
				child:Destroy()
				child = nil
			end
			if not child then
				local cn = "ModuleScript"
				if className == "LocalScript" then
					cn = "LocalScript"
				elseif className == "Script" then
					cn = "Script"
				end
				child = Instance.new(cn)
				child.Name = spec.name
				child.Parent = parent
			end
			if child:IsA("LuaSourceContainer") then
				child.Source = src
			end
		end
	end
	ChangeHistoryService:SetWaypoint("PunkMe after disk sync")
	print("[PunkMeSync] created parts=", created, "World children=", #world:GetChildren())
	syncLock = false
end

local toolbar = plugin:CreateToolbar("PunkMe Dev")
local btn = toolbar:CreateButton("Sync903Bake", "Reload 903-part bake from disk", "")
btn.Clicked:Connect(runSync)

task.defer(function()
	task.wait(1)
	runSync()
end)