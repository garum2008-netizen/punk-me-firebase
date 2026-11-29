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

local function clampSceneLights()
	for _, d in workspace:GetDescendants() do
		if d:IsA("PointLight") then
			d.Brightness = math.min(d.Brightness, 0.9)
			d.Range = math.min(d.Range, 14)
		elseif d:IsA("SurfaceLight") then
			d.Brightness = math.min(d.Brightness, 0.7)
			d.Range = math.min(d.Range, 12)
		end
	end
end

local function polishStreetMaterials()
	for _, inst in workspace:GetDescendants() do
		if not inst:IsA("BasePart") then
			continue
		end
		local n = inst.Name
		if n:match("^blk_") or n:match("^dense_.*_shell") or n == "house13_facade" then
			inst.Material = Enum.Material.Brick
			local c = inst.Color
			inst.Color = Color3.new(math.max(c.R, 0.18), math.max(c.G, 0.1), math.max(c.B, 0.14))
		elseif n == "ch1_road" then
			inst.Material = Enum.Material.Asphalt
			inst.Color = Color3.fromRGB(22, 24, 30)
			inst.Reflectance = 0.18
		elseif n:match("^sidewalk_") then
			inst.Material = Enum.Material.Concrete
			inst.Color = Color3.fromRGB(72, 70, 78)
		elseif inst:GetAttribute("PunkMeWindowLight") == true then
			inst.Material = Enum.Material.Neon
			inst.Color = Color3.fromRGB(255, 198, 120)
			inst.Transparency = 0.08
		elseif n == "fog_mat" then
			inst.Transparency = 0.92
		elseif n:match("^neon_") or n:match("^graf_") then
			inst.Material = Enum.Material.Neon
		end
	end
end

local function applyReferenceLighting()
	Lighting.ClockTime = 0
	Lighting.Brightness = 1.35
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
	bloom.Intensity = 0.2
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

local function readStreetCam(world: Folder)
	if not shouldStreetCam(world) or not camera then
		return
	end
	local eye = world:GetAttribute("Ch1CamEye")
	local lookAt = world:GetAttribute("Ch1CamLookAt")
	if typeof(eye) ~= "Vector3" or typeof(lookAt) ~= "Vector3" then
		eye = Ch1SceneAnchors.STREET_CAM_EYE
		lookAt = Ch1SceneAnchors.STREET_LOOK
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.new(eye, lookAt)
	camera.FieldOfView = 70
	print("[PunkMeClient] Street camera", eye.X, eye.Y, eye.Z, "->", lookAt.X, lookAt.Y, lookAt.Z)
end

local function bindThirdPersonStreetCamera(character: Model)
	local hum = character:WaitForChild("Humanoid", 8) :: Humanoid?
	if not hum or not camera then
		return
	end
	player.CameraMode = Enum.CameraMode.Classic
	player.CameraMinZoomDistance = 16
	player.CameraMaxZoomDistance = 22
	camera.CameraSubject = hum
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70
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

local function bindWorldCameraSignals()
	local world = workspace:WaitForChild("World", 30)
	if not world or not world:IsA("Folder") then
		return
	end
	if world:GetAttribute("Ch1CamStep") == nil then
		world:GetAttributeChangedSignal("Ch1CamStep"):Wait()
	end
	readStreetCam(world)
	world:GetAttributeChangedSignal("Ch1CamStep"):Connect(function()
		readStreetCam(world)
		local char = player.Character
		if char and world:GetAttribute("Ch1StreetCam") ~= true then
			bindThirdPersonStreetCamera(char)
		end
	end)
	world:GetAttributeChangedSignal("Ch1StreetCam"):Connect(function()
		if world:GetAttribute("Ch1StreetCam") == true then
			readStreetCam(world)
		end
	end)
end

local streetCamConn: RBXScriptConnection?
local function keepStreetCamera(world: Folder)
	if streetCamConn then
		streetCamConn:Disconnect()
	end
	streetCamConn = game:GetService("RunService").RenderStepped:Connect(function()
		if shouldStreetCam(world) and camera then
			local eye = world:GetAttribute("Ch1CamEye")
			local lookAt = world:GetAttribute("Ch1CamLookAt")
			if typeof(eye) ~= "Vector3" or typeof(lookAt) ~= "Vector3" then
				eye = Ch1SceneAnchors.STREET_CAM_EYE
				lookAt = Ch1SceneAnchors.STREET_LOOK
			end
			camera.CFrame = CFrame.new(eye, lookAt)
		end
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
	if world and world:IsA("Folder") then
		if shouldStreetCam(world) or RunService:IsStudio() then
			readStreetCam(world)
			keepStreetCamera(world)
		else
			bindWorldCameraSignals()
		end
	end
	for _, d in workspace:GetDescendants() do
		if d:IsA("BillboardGui") then
			d.Enabled = false
		end
	end
end)

player.CharacterAdded:Connect(function(char)
	task.wait(0.35)
	applyReferenceLighting()
	clampSceneLights()
	hideSpawnFlare()
	local world = workspace:FindFirstChild("World")
	if world and world:GetAttribute("Ch1StreetCam") == true then
		readStreetCam(world)
	else
		bindThirdPersonStreetCamera(char)
	end
end)