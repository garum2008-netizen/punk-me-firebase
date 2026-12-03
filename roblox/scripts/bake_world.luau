--!strict
--[[
	Offline bake: run WorldBuilder against a Roblox API mock, emit Rojo instance tree
	under src/Workspace/ for Edit-mode visibility. Run: lune run scripts/bake_world.luau
]]
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local ROBLOX_ROOT = process.cwd
if not fs.isFile(ROBLOX_ROOT .. "/default.project.json") then
	ROBLOX_ROOT = ROBLOX_ROOT .. "/roblox"
end
local WORKSPACE_OUT = ROBLOX_ROOT .. "/src/Workspace"

local HttpService = {
	JSONEncode = function(t)
		-- minimal json for rojo meta files
		local function enc(v): string
			if type(v) == "string" then
				return string.format("%q", v)
			elseif type(v) == "number" then
				return tostring(v)
			elseif type(v) == "boolean" then
				return v and "true" or "false"
			elseif type(v) == "table" then
				local isArr = #v > 0
				local parts = {}
				if isArr then
					for _, x in v do
						table.insert(parts, enc(x))
					end
					return "[" .. table.concat(parts, ", ") .. "]"
				end
				for k, x in pairs(v) do
					table.insert(parts, string.format("%q: %s", tostring(k), enc(x)))
				end
				return "{" .. table.concat(parts, ", ") .. "}"
			end
			return "null"
		end
		return enc(t)
	end,
}

type MockInst = {
	ClassName: string,
	Name: string,
	Parent: MockInst?,
	Children: { MockInst },
	Properties: { [string]: any },
	Attributes: { [string]: any },
}

local nextId = 0
local function newId(): string
	nextId += 1
	return "RBX_BAKE_" .. tostring(nextId)
end

local Color3 = {}
function Color3.new(r: number, g: number, b: number)
	return { R = r / 255, G = g / 255, B = b / 255, _ctype = "Color3" }
end
function Color3.fromRGB(r: number, g: number, b: number)
	return Color3.new(r, g, b)
end

local Vector3 = {}
function Vector3.new(x: number, y: number, z: number)
	local v = { X = x, Y = y, Z = z, _ctype = "Vector3" }
	return setmetatable(v, Vector3)
end
Vector3.__add = function(a: any, b: any)
	return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
Vector3.__mul = function(a: any, b: number)
	return Vector3.new(a.X * b, a.Y * b, a.Z * b)
end
Vector3.zero = Vector3.new(0, 0, 0)

local UDim2 = {}
function UDim2.new(xs: number, xo: number, ys: number, yo: number)
	return { _ctype = "UDim2", XScale = xs, XOffset = xo, YScale = ys, YOffset = yo }
end
function UDim2.fromScale(x: number, y: number)
	return UDim2.new(x, 0, y, 0)
end

local CFrame = {}
function CFrame.new(a: any, b: any?)
	if typeof(a) == "Vector3" and typeof(b) == "Vector3" then
		return { _ctype = "CFrame", Position = a }
	end
	if typeof(a) == "Vector3" then
		return { _ctype = "CFrame", Position = a }
	end
	return { _ctype = "CFrame", Position = Vector3.new(0, 0, 0) }
end
CFrame.__mul = function(cf: any, off: any)
	if typeof(off) == "Vector3" then
		return CFrame.new(Vector3.new(cf.Position.X + off.X, cf.Position.Y + off.Y, cf.Position.Z + off.Z))
	end
	return cf
end
CFrame.Angles = function()
	return CFrame.new(Vector3.zero)
end

local typeof = function(v)
	if type(v) == "table" and v._ctype then
		return v._ctype
	end
	return type(v)
end

local Enum = {
	Material = {
		Concrete = "Concrete",
		Neon = "Neon",
		SmoothPlastic = "SmoothPlastic",
		Asphalt = "Asphalt",
		Brick = "Brick",
		Glass = "Glass",
		Wood = "Wood",
		Metal = "Metal",
	},
	NormalId = { Front = "Front" },
	Font = { GothamBold = "GothamBold", Gotham = "Gotham" },
	HumanoidRigType = { R15 = "R15" },
	HumanoidDisplayDistanceType = { None = "None" },
	PartType = { Ball = "Ball" },
}

local BrickColor = {}
function BrickColor.new(name: string)
	return { Name = name, _ctype = "BrickColor" }
end

local function makeInstance(className: string): MockInst
	return {
		ClassName = className,
		Name = className,
		Parent = nil,
		Children = {},
		Properties = {},
		Attributes = {},
	}
end

local function indexRemoveChild(parent: MockInst, child: MockInst)
	for i, c in parent.Children do
		if c == child then
			table.remove(parent.Children, i)
			break
		end
	end
end

local function setParent(child: MockInst, parent: MockInst?)
	local old = rawget(child, "Parent")
	if old then
		indexRemoveChild(old, child)
	end
	rawset(child, "Parent", parent)
	if parent then
		table.insert(parent.Children, child)
	end
end

local Instance = {}

local function findFirstChildOfClass(inst: MockInst, className: string): MockInst?
	for _, c in inst.Children do
		if c.ClassName == className then
			return c
		end
	end
	return nil
end

local function applyMockMetatable(inst: MockInst)
	local mt = {
		__index = function(self, key)
			if key == "Name" then
				return self.Properties.Name or rawget(self, "Name")
			elseif key == "Parent" then
				return rawget(self, "Parent")
			elseif key == "ClassName" then
				return rawget(self, "ClassName")
			elseif key == "Children" then
				return rawget(self, "Children")
			elseif key == "Properties" then
				return rawget(self, "Properties")
			elseif key == "Attributes" then
				return rawget(self, "Attributes")
			elseif key == "Size" or key == "Position" or key == "Color" or key == "Material" or key == "Transparency" then
				return self.Properties[key]
			elseif key == "Anchored" or key == "CanCollide" or key == "Shape" or key == "Neutral" or key == "Enabled" then
				return self.Properties[key]
			elseif key == "CFrame" then
				return CFrame.new(self.Properties.Position or Vector3.zero)
			end
			return rawget(self, key)
		end,
		__newindex = function(self, key, value)
			if key == "Parent" then
				setParent(self, value)
				return
			end
			if
				key == "Name"
				or key == "Size"
				or key == "Position"
				or key == "Color"
				or key == "Material"
				or key == "Transparency"
				or key == "Anchored"
				or key == "CanCollide"
				or key == "Shape"
				or key == "Neutral"
				or key == "Enabled"
				or key == "Text"
				or key == "Face"
				or key == "ActionText"
				or key == "ObjectText"
				or key == "MaxActivationDistance"
				or key == "TextColor3"
				or key == "BackgroundTransparency"
				or key == "BackgroundColor3"
				or key == "Font"
				or key == "TextScaled"
				or key == "TextWrapped"
				or key == "TextXAlignment"
				or key == "TextSize"
				or key == "Brightness"
				or key == "Range"
				or key == "AnimationId"
				or key == "BrickColor"
				or key == "DisplayDistanceType"
				or key == "HeightScale"
				or key == "HeadColor"
				or key == "TorsoColor"
				or key == "LeftArmColor"
				or key == "RightArmColor"
				or key == "LeftLegColor"
				or key == "RightLegColor"
			then
				self.Properties[key] = value
			else
				rawset(self, key, value)
			end
		end,
	}
	setmetatable(inst, mt)
	inst.FindFirstChild = function(self, name: string)
		for _, c in self.Children do
			if c.Name == name or (c.Properties and c.Properties.Name == name) then
				return c
			end
		end
		return nil
	end
	inst.FindFirstChildOfClass = function(self, cn: string)
		return findFirstChildOfClass(self, cn)
	end
	inst.FindFirstChildWhichIsA = function(self, cn: string)
		return findFirstChildOfClass(self, cn)
	end
	inst.GetChildren = function(self)
		return self.Children
	end
	inst.GetDescendants = function(self)
		local out = {}
		local function walk(i: MockInst)
			for _, c in i.Children do
				table.insert(out, c)
				walk(c)
			end
		end
		walk(self)
		return out
	end
	inst.Destroy = function(self)
		if self.Parent then
			indexRemoveChild(self.Parent, self)
		end
	end
	inst.ClearAllChildren = function(self)
		for _, c in table.clone(self.Children) do
			c:Destroy()
		end
	end
	inst.SetAttribute = function(self, k: string, v: any)
		self.Attributes[k] = v
	end
	inst.GetAttribute = function(self, k: string)
		return self.Attributes[k]
	end
	inst.GetFullName = function(self)
		if self.Parent and self.Parent.Name then
			return self.Parent:GetFullName() .. "." .. (self.Properties.Name or self.Name)
		end
		return self.Properties.Name or self.Name
	end
	inst.PivotTo = function(self, cf)
		local hrp = self:FindFirstChild("HumanoidRootPart")
		if hrp and cf and cf.Position then
			hrp.Properties.Position = cf.Position
		end
	end
	inst.IsA = function(self, cn: string)
		return rawget(self, "ClassName") == cn
	end
	for _, ch in inst.Children do
		applyMockMetatable(ch)
	end
end

local function instanceNew(className: string, parent: any?): MockInst
	local inst = makeInstance(className)
	if className == "Part" or className == "SpawnLocation" then
		inst.Properties.Anchored = true
		inst.Properties.Size = Vector3.new(4, 1, 2)
		inst.Properties.Position = Vector3.new(0, 0, 0)
		inst.Properties.Color = Color3.fromRGB(163, 162, 165)
		inst.Properties.Material = Enum.Material.Concrete
	elseif className == "Humanoid" then
		inst.Properties.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	elseif className == "HumanoidDescription" then
		inst.Properties.HeightScale = 1
	end
	applyMockMetatable(inst)
	if parent then
		setParent(inst, parent)
	end
	return inst
end
Instance.new = instanceNew

local workspaceMock = makeInstance("Workspace")
workspaceMock.Name = "Workspace"
workspaceMock.Attributes = {}
function workspaceMock:SetAttribute(k: string, v: any)
	self.Attributes[k] = v
end
function workspaceMock:GetAttribute(k: string)
	return self.Attributes[k]
end
applyMockMetatable(workspaceMock)

local Players = {
	CreateHumanoidModelFromDescription = function(_desc: any, _rig: any): MockInst
		local model = makeInstance("Model")
		model.Name = "NPC"
		applyMockMetatable(model)
		local hrp = Instance.new("Part", model)
		hrp.Name = "HumanoidRootPart"
		hrp.Properties.Size = Vector3.new(2, 2, 1)
		local head = Instance.new("Part", model)
		head.Name = "Head"
		head.Properties.Size = Vector3.new(1.2, 1.2, 1.2)
		head.Properties.Position = Vector3.new(0, 1.5, 0)
		local torso = Instance.new("Part", model)
		torso.Name = "UpperTorso"
		torso.Properties.Size = Vector3.new(2, 2, 1)
		local hum = Instance.new("Humanoid", model)
		Instance.new("Animator", hum)
		return model
	end,
}

local function wrapParent(inst: MockInst)
	applyMockMetatable(inst)
	for _, c in inst.Children do
		applyMockMetatable(c)
	end
	local oldNewIndex = getmetatable(inst) and getmetatable(inst).__newindex
	local mt = getmetatable(inst)
	if mt then
		mt.__newindex = function(self, key, value)
			if key == "Parent" then
				setParent(self, value)
				return
			end
			if oldNewIndex then
				oldNewIndex(self, key, value)
			end
		end
	end
end

local game = {
	GetService = function(name: string)
		if name == "Players" then
			return Players
		end
		if name == "HttpService" then
			return HttpService
		end
		if name == "ReplicatedStorage" then
			return ReplicatedStorage
		end
		return workspaceMock
	end,
}

local ReplicatedStorage = makeInstance("Folder")
ReplicatedStorage.Name = "ReplicatedStorage"
applyMockMetatable(ReplicatedStorage)

local mockSSS = {}
local mockSSSFolder = makeInstance("Folder")
mockSSSFolder.Name = "ServerScriptService"
applyMockMetatable(mockSSSFolder)

local function loadModule(path: string, moduleName: string)
	local source = fs.readFile(path)
	local env = {
		game = game,
		Instance = Instance,
		workspace = workspaceMock,
		Color3 = Color3,
		Vector3 = Vector3,
		UDim2 = UDim2,
		CFrame = CFrame,
		Enum = Enum,
		BrickColor = BrickColor,
		typeof = typeof,
		script = { Parent = mockSSS },
		warn = print,
		print = print,
		task = { defer = function(f) f() end, delay = function(_t, f) f() end, spawn = function(f) f() end },
		pairs = pairs,
		ipairs = ipairs,
		table = table,
		string = string,
		math = math,
		type = type,
		tostring = tostring,
		pcall = pcall,
		error = error,
		require = function(mod)
			if type(mod) == "table" and mod._path then
				return loadModule(mod._path, mod._name)
			end
			return mod
		end,
	}
	local fn, err = luau.load(source, {
		debugName = moduleName,
		environment = env,
	})
	if not fn then
		error("load " .. moduleName .. ": " .. tostring(err))
	end
	return fn()
end

local function reqShared(name: string)
	return loadModule(ROBLOX_ROOT .. "/src/ReplicatedStorage/Shared/" .. name, "Shared." .. name)
end

local function reqConfig(name: string)
	return loadModule(ROBLOX_ROOT .. "/src/ReplicatedStorage/Config/" .. name, "Config." .. name)
end

local SharedMods = {
	FlyerEngine = loadModule(ROBLOX_ROOT .. "/src/ReplicatedStorage/Shared/FlyerEngine.lua", "FlyerEngine"),
	NpcAnim = {
		playIdle = function(_m: any) end,
		playTrack = function(_m: any, _id: string) end,
		playTalk = function(_m: any) end,
	},
}
local ConfigMods = {
	AvatarPresets = loadModule(ROBLOX_ROOT .. "/src/ReplicatedStorage/Config/AvatarPresets.lua", "AvatarPresets"),
	NpcVisuals = loadModule(ROBLOX_ROOT .. "/src/ReplicatedStorage/Config/NpcVisuals.lua", "NpcVisuals"),
}

local function patchReplicatedRequire(src: string): string
	return src
		:gsub(
			'require%(game%.ReplicatedStorage%.Config%.([^%)]+)%)',
			'require(ConfigMods["%1"]:gsub("%.lua$", ""))'
		)
		:gsub(
			'require%(game%.ReplicatedStorage%.Shared%.([^%)]+)%)',
			'require(SharedMods["%1"]:gsub("%.lua$", ""))'
		)
end

local function loadSSS(name: string)
	local path = ROBLOX_ROOT .. "/src/ServerScriptService/" .. name
	local source = patchReplicatedRequire(fs.readFile(path))
	local env = {
		game = game,
		Instance = Instance,
		workspace = workspaceMock,
		Color3 = Color3,
		Vector3 = Vector3,
		UDim2 = UDim2,
		CFrame = CFrame,
		Enum = Enum,
		BrickColor = BrickColor,
		typeof = typeof,
		script = { Parent = mockSSS },
		ConfigMods = ConfigMods,
		SharedMods = SharedMods,
		warn = print,
		print = print,
		task = { defer = function(f) f() end, delay = function(_t, f) f() end, spawn = function(f) f() end },
		require = function(mod)
			if type(mod) == "string" then
				error("unexpected string require " .. mod)
			end
			return mod
		end,
		pairs = pairs,
		ipairs = ipairs,
		table = table,
		string = string,
		math = math,
		type = type,
	}
	for k, v in mockSSS do
		env.require = function(m)
			if m == mod then
				return v
			end
			-- fallback
			for _, child in mockSSS do
				if child == m then
					return child
				end
			end
			return m
		end
	end
	local fixedRequire = function(m)
		if type(m) == "table" and mockSSS[m._key] then
			return mockSSS[m._key]
		end
		return m
	end
	env.require = fixedRequire

	local fn, err = luau.load(source, { debugName = name, environment = env })
	if not fn then
		error("load SSS " .. name .. ": " .. tostring(err))
	end
	local result = fn()
	mockSSS[name:gsub("%.lua$", "")] = result
	return result
end

-- Load order
mockSSS.NpcAnimator = {
	playIdle = function(_m: any) end,
	playTrack = function(_m: any, _id: string) end,
	playTalk = function(_m: any) end,
}

local SSS_ORDER = {
	"WorldTheme.lua",
	"WorldDiagnostics.lua",
	"CharacterDresser.lua",
	"RigFactory.lua",
	"Ch1SpawnVista.lua",
	"Ch1SceneEnvironments.lua",
	"WorldBuilder.lua",
}

for _, file in SSS_ORDER do
	local key = file:gsub("%.lua$", "")
	local path = ROBLOX_ROOT .. "/src/ServerScriptService/" .. file
	local source = fs.readFile(path)
	if file == "NpcAnimator.lua" then
		source = patchReplicatedRequire(source)
	elseif file == "RigFactory.lua" then
		source = source
			:gsub('local Players = game:GetService%("Players"%)', "local Players = PlayersService")
			:gsub(
				'require%(game%.ReplicatedStorage%.Config%.([^%)]+)%)',
				"require(ConfigMods.%1)"
			)
			:gsub("require%(script%.Parent%.([^%)]+)%)", "require(mockSSS.%1)")
	elseif file == "CharacterDresser.lua" or file == "WorldBuilder.lua" then
		source = source:gsub("require%(script%.Parent%.([^%)]+)%)", "require(mockSSS.%1)")
	end
	local replicatedStorageMock = {
		Config = {
			AvatarPresets = ConfigMods.AvatarPresets,
			NpcVisuals = ConfigMods.NpcVisuals,
		},
		Shared = {
			NpcAnim = SharedMods.NpcAnim,
			FlyerEngine = SharedMods.FlyerEngine,
		},
	}
	local env = {
		game = game,
		Instance = Instance,
		workspace = workspaceMock,
		Color3 = Color3,
		Vector3 = Vector3,
		UDim2 = UDim2,
		CFrame = CFrame,
		Enum = Enum,
		BrickColor = BrickColor,
		typeof = typeof,
		script = { Parent = mockSSS },
		mockSSS = mockSSS,
		ConfigMods = ConfigMods,
		SharedMods = SharedMods,
		warn = function() end,
		print = function() end,
		task = { defer = function(f) f() end, delay = function(_t, f) f() end, spawn = function(f) f() end },
		SharedMods = SharedMods,
		PlayersService = Players,
		ConfigMods = ConfigMods,
		require = function(m)
			if m == SharedMods.FlyerEngine then
				return SharedMods.FlyerEngine
			end
			return m
		end,
		pairs = pairs,
		ipairs = ipairs,
		table = table,
		string = string,
		math = math,
		type = type,
		game = {
			GetService = function(s)
				if s == "Players" then
					return Players
				end
				if s == "ReplicatedStorage" then
					return replicatedStorageMock
				end
				return workspaceMock
			end,
			ReplicatedStorage = replicatedStorageMock,
		},
		ReplicatedStorage = replicatedStorageMock,
	}
	if file == "WorldBuilder.lua" then
		source = source
			:gsub("require%(script%.Parent%.([^%)]+)%)", "require(mockSSS.%1)")
			:gsub(
				"require%(ReplicatedStorage%.Shared%.FlyerEngine%)",
				"require(SharedMods.FlyerEngine)"
			)
		source = source:gsub("local ReplicatedStorage = game:GetService%(\"ReplicatedStorage\"%)\n", "")
	end
	env.require = function(m)
		return m
	end
	local fn, err = luau.load(source, { debugName = key, environment = env })
	if not fn then
		error(err)
	end
	mockSSS[key] = fn()
end

local WorldBuilder = mockSSS.WorldBuilder
local world = makeInstance("Folder")
world.Name = "World"
applyMockMetatable(world)
wrapParent(world)

print("[bake] Running WorldBuilder.build…")
WorldBuilder.build(world)
print("[bake] mock world children after build:", #world:GetChildren(), "descendants:", #world:GetDescendants())

local SKIP_DUMP = { BillboardGui = true, SurfaceGui = true, TextLabel = true, TextButton = true, ScreenGui = true }
local nodes: { any } = {}

local function walkDump(inst: MockInst, parentPath: string)
	if SKIP_DUMP[inst.ClassName] then
		return
	end
	local name = inst.Properties.Name or inst.Name or inst.ClassName
	local pathStr = if parentPath == "" then name else parentPath .. "/" .. name
	if inst.ClassName == "Folder" or inst.ClassName == "Model" then
		table.insert(nodes, {
			className = inst.ClassName,
			name = name,
			parentPath = parentPath,
			attributes = inst.Attributes,
		})
		for _, ch in inst.Children do
			walkDump(ch, if inst.ClassName == "Folder" or inst.ClassName == "Model" then pathStr else parentPath)
		end
	elseif inst.ClassName == "Part" or inst.ClassName == "SpawnLocation" then
		local props: { [string]: any } = {}
		for _, key in {
			"Size",
			"Position",
			"Color",
			"Material",
			"Anchored",
			"Transparency",
			"CanCollide",
			"Enabled",
			"Neutral",
			"Reflectance",
			"Shape",
		} do
			local v = inst.Properties[key]
			if v ~= nil then
				if typeof(v) == "Color3" then
					props[key] = { v.R, v.G, v.B }
				elseif typeof(v) == "Vector3" then
					props[key] = { v.X, v.Y, v.Z }
				else
					props[key] = v
				end
			end
		end
		table.insert(nodes, {
			className = inst.ClassName,
			name = name,
			parentPath = parentPath,
			properties = props,
			attributes = inst.Attributes,
		})
	elseif inst.ClassName == "ProximityPrompt" then
		local props: { [string]: any } = {}
		for _, key in { "ActionText", "ObjectText", "MaxActivationDistance" } do
			if inst.Properties[key] ~= nil then
				props[key] = inst.Properties[key]
			end
		end
		table.insert(nodes, {
			className = inst.ClassName,
			name = name,
			parentPath = parentPath,
			properties = props,
			attributes = inst.Attributes,
		})
	else
		for _, ch in inst.Children do
			walkDump(ch, parentPath)
		end
	end
end

for _, ch in world.Children do
	walkDump(ch, "")
end

if not fs.isDir(WORKSPACE_OUT) then
	fs.writeDir(WORKSPACE_OUT)
end
fs.writeFile(
	WORKSPACE_OUT .. "/.bake_dump.json",
	HttpService.JSONEncode({
		nodes = nodes,
		studioCamera = {
			className = "Camera",
			properties = {
				CFrame = {
					-8,
					12,
					10,
					0.866,
					-0.223,
					0.447,
					0,
					0.894,
					0.447,
					-0.5,
					-0.387,
					0.774,
				},
			},
		},
	})
)
print("[bake] wrote", #nodes, "nodes →", WORKSPACE_OUT .. "/.bake_dump.json")
print("[bake] Done (materialize via materialize_bake_json.py)")