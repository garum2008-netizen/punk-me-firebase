--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Ch1SceneAnchors = require(ReplicatedStorage.Config.Ch1SceneAnchors)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local function partCount(): number
	local n = 0
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("SpawnLocation") then
			n += 1
		end
	end
	return n
end

local function roadSurfaceY(world: Folder?): number
	if world then
		local y = world:GetAttribute("Ch1RoadSurfaceY")
		if typeof(y) == "number" then
			return y
		end
	end
	local road = workspace:FindFirstChild("ch1_road", true)
	if road and road:IsA("BasePart") then
		return road.Position.Y + road.Size.Y * 0.5
	end
	return Ch1SceneAnchors.ROAD_SURFACE_Y
end

local function streetCameraPair(world: Folder): (Vector3, Vector3)
	local roadY = roadSurfaceY(world)
	local eye = Vector3.new(0, roadY + 5, -76)
	local lookAt = Vector3.new(0, roadY + 11, 50)
	local attrEye = world:GetAttribute("Ch1CamEye")
	local attrLook = world:GetAttribute("Ch1CamLookAt")
	if typeof(attrEye) == "Vector3" and typeof(attrLook) == "Vector3" then
		eye = Vector3.new(attrEye.X, roadY + 5, attrEye.Z)
		lookAt = Vector3.new(attrLook.X, roadY + 11, attrLook.Z)
	end
	return eye, lookAt
end

local function clampSceneLights()
	for _, d in workspace:GetDescendants() do
		if d:IsA("PointLight") then
			d.Brightness = math.min(d.Brightness, 0.75)
			d.Range = math.min(d.Range, 12)
		elseif d:IsA("SurfaceLight") then
			d.Brightness = math.min(d.Brightness, 0.65)
			d.Range = math.min(d.Range, 10)
		end
	end
end

local function polishStreetMaterials()
	for _, inst in workspace:GetDescendants() do
		if not inst:IsA("BasePart") then
			continue
		end
		local n = inst.Name
		if n:match("^blk_") or n:match("^dense_.*_shell") or n:match("^house13_") then
			inst.Material = Enum.Material.Brick
			local c = inst.Color
			inst.Color = Color3.new(math.max(c.R, 0.18), math.max(c.G, 0.1), math.max(c.B, 0.14))
		elseif n == "ch1_road" then
			inst.Material = Enum.Material.Asphalt
			inst.Color = Color3.fromRGB(22, 24, 30)
			inst.Reflectance = 0.22
		elseif n:match("^sidewalk_") then
			inst.Material = Enum.Material.Concrete
			inst.Color = Color3.fromRGB(72, 70, 78)
		elseif inst:GetAttribute("PunkMeWindowLight") == true then
			inst.Material = Enum.Material.Neon
			inst.Color = Color3.fromRGB(255, 178, 95)
			inst.Transparency = 0.12
			local fz = inst:GetAttribute("PunkMeFaceZ")
			local fx = inst:GetAttribute("PunkMeFaceX")
			if type(fz) == "number" and math.abs(fz) > 0.5 then
				inst.Size = Vector3.new(2, 3, 0.2)
				inst.CFrame = CFrame.lookAt(inst.Position, inst.Position + Vector3.new(0, 0, fz))
			elseif type(fx) == "number" and math.abs(fx) > 0.5 then
				inst.Size = Vector3.new(0.2, 3, 2)
				inst.CFrame = CFrame.lookAt(inst.Position, inst.Position + Vector3.new(fx, 0, 0))
			end
		elseif n == "fog_mat" then
			inst.Transparency = 0.92
		elseif n:match("^neon_") or n:match("^graf_") then
			inst.Material = Enum.Material.Neon
		elseif n:match("^lamp_pool_") then
			inst.Transparency = 0.75
		end
	end
end

local function applyReferenceLighting()
	Lighting.ClockTime = 0
	Lighting.Brightness = 1.25
	Lighting.Ambient = Color3.fromRGB(40, 30, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(38, 28, 65)
	pcall(function()
		(Lighting :: any).ExposureCompensation = -0.65
	end)
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then
		atmo.Density = 0.35
		atmo.Color = Color3.fromRGB(110, 50, 130)
		atmo.Decay = Color3.fromRGB(70, 35, 95)
		atmo.Haze = 0.85
		atmo.Glare = 0.08
	end
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if not cc then
		cc = Instance.new("ColorCorrectionEffect")
		cc.Parent = Lighting
	end
	cc.Saturation = 0.2
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Parent = Lighting
	end
	bloom.Intensity = 0.18
	bloom.Threshold = 1.15
	clampSceneLights()
end

local function hideSpawnFlare()
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("SpawnLocation") and inst:GetAttribute("Ch1VistaSpawn") == true then
			inst.Transparency = 1
			inst.Material = Enum.Material.Slate
			local light = inst:FindFirstChildOfClass("PointLight")
			if light then
				light:Destroy()
			end
		end
	end
end

local function shouldStreetCam(world: Folder): boolean
	if world:GetAttribute("Ch1StreetCam") == true then
		return true
	end
	return workspace:GetAttribute("PunkMeAcceptanceRun") == true
end

local function applyStreetCamera(world: Folder)
	if not camera then
		return
	end
	local eye, lookAt = streetCameraPair(world)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.new(eye, lookAt)
	camera.FieldOfView = 70
	camera.CameraSubject = nil
	player.CameraMode = Enum.CameraMode.Classic
	print("[PunkMeClient] Street camera", eye.X, eye.Y, eye.Z, "->", lookAt.X, lookAt.Y, lookAt.Z)
end

local function waitWorldReady(): number
	local deadline = os.clock() + 45
	repeat
		local n = partCount()
		if n >= 400 then
			workspace:SetAttribute("PunkMeClientPartCount", n)
			print("[PunkMeClient] World parts visible:", n)
			return n
		end
		task.wait(0.2)
	until os.clock() > deadline
	local n = partCount()
	workspace:SetAttribute("PunkMeClientPartCount", n)
	print("[PunkMeClient] World parts visible:", n, "(timeout)")
	return n
end

local streetCamConn: RBXScriptConnection?
local function lockStreetCamera(world: Folder)
	if streetCamConn then
		streetCamConn:Disconnect()
	end
	streetCamConn = RunService.RenderStepped:Connect(function()
		if not shouldStreetCam(world) or not camera then
			return
		end
		local eye, lookAt = streetCameraPair(world)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.new(eye, lookAt)
	end)
end

task.defer(function()
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
	end)
	applyReferenceLighting()
	hideSpawnFlare()
	waitWorldReady()
	polishStreetMaterials()
	clampSceneLights()
	local world = workspace:WaitForChild("World", 30)
	if world and world:IsA("Folder") and (shouldStreetCam(world) or RunService:IsStudio()) then
		if world:GetAttribute("Ch1RoadSurfaceY") == nil then
			world:GetAttributeChangedSignal("Ch1RoadSurfaceY"):Wait()
		end
		task.wait(0.15)
		applyStreetCamera(world)
		lockStreetCamera(world)
	elseif world and world:IsA("Folder") then
		world:GetAttributeChangedSignal("Ch1CamStep"):Wait()
		if shouldStreetCam(world) then
			applyStreetCamera(world)
			lockStreetCamera(world)
		end
	end
	for _, d in workspace:GetDescendants() do
		if d:IsA("BillboardGui") then
			d.Enabled = false
		end
	end
end)

player.CharacterAdded:Connect(function()
	task.wait(0.1)
	applyReferenceLighting()
	clampSceneLights()
	hideSpawnFlare()
	local world = workspace:FindFirstChild("World") :: Folder?
	if world and (shouldStreetCam(world) or RunService:IsStudio()) then
		applyStreetCamera(world)
	end
end)