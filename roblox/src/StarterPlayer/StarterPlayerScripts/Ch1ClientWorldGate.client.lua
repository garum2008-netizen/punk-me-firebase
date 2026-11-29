--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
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

local function softenAtmosphere()
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then
		atmo.Density = math.min(atmo.Density, 0.22)
		atmo.Haze = math.min(atmo.Haze, 0.6)
	end
	Lighting.Brightness = math.clamp(Lighting.Brightness, 2.8, 4.5)
	Lighting.Ambient = Color3.fromRGB(110, 100, 130)
	Lighting.OutdoorAmbient = Color3.fromRGB(95, 88, 115)
	pcall(function()
		(Lighting :: any).ExposureCompensation = 0.35
	end)
end

local function readStreetCam(world: Folder)
	if world:GetAttribute("Ch1StreetCam") ~= true or not camera then
		return
	end
	local eye = world:GetAttribute("Ch1CamEye")
	local lookAt = world:GetAttribute("Ch1CamLookAt")
	if typeof(eye) ~= "Vector3" or typeof(lookAt) ~= "Vector3" then
		return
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
	-- Let Roblox drive Custom camera (no Scriptable / per-frame CFrame — avoids black Client view).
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

task.defer(function()
	softenAtmosphere()
	waitWorldReady()
	bindWorldCameraSignals()
end)

player.CharacterAdded:Connect(function(char)
	task.wait(0.35)
	softenAtmosphere()
	local world = workspace:FindFirstChild("World")
	if world and world:GetAttribute("Ch1StreetCam") == true then
		readStreetCam(world)
	else
		bindThirdPersonStreetCamera(char)
	end
end)

if player.Character then
	task.defer(function()
		local world = workspace:FindFirstChild("World")
		if world and world:GetAttribute("Ch1StreetCam") == true then
			readStreetCam(world)
		else
			bindThirdPersonStreetCamera(player.Character)
		end
	end)
end