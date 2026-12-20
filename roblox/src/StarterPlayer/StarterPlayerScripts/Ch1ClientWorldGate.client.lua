--!strict
--[[
	Acceptance-only street vista polish. Normal Studio/live play uses player camera + server lighting.
	Fixes Inna playtest: no forced Scriptable fly-in, no crushing PointLights, no BillboardGui kill.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local streetCamConn: RBXScriptConnection?

local function acceptanceRun(): boolean
	return workspace:GetAttribute("PunkMeAcceptanceRun") == true
end

local function releasePlayerCamera()
	if not camera then
		return
	end
	if streetCamConn then
		streetCamConn:Disconnect()
		streetCamConn = nil
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	camera.CameraType = Enum.CameraType.Custom
	if hum then
		camera.CameraSubject = hum
	end
	player.CameraMode = Enum.CameraMode.Classic
end

local function shouldLockStreetCamera(world: Folder): boolean
	if not acceptanceRun() then
		return false
	end
	return world:GetAttribute("Ch1StreetCam") == true
end

local function roadSurfaceY(world: Folder?): number
	if world then
		local y = world:GetAttribute("Ch1RoadSurfaceY")
		if typeof(y) == "number" then
			return y
		end
	end
	return (require(ReplicatedStorage.Config.Ch1SceneAnchors) :: any).ROAD_SURFACE_Y
end

local function streetCameraPair(world: Folder): (Vector3, Vector3)
	local Ch1SceneAnchors = require(ReplicatedStorage.Config.Ch1SceneAnchors)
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

local function applyAcceptanceStreetCamera(world: Folder)
	if not camera or not shouldLockStreetCamera(world) then
		releasePlayerCamera()
		return
	end
	local eye, lookAt = streetCameraPair(world)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.new(eye, lookAt)
	camera.FieldOfView = 62
	camera.CameraSubject = nil
end

local function watchWorldCamera(world: Folder)
	world:GetAttributeChangedSignal("Ch1StreetCam"):Connect(function()
		if shouldLockStreetCamera(world) then
			applyAcceptanceStreetCamera(world)
		else
			releasePlayerCamera()
		end
	end)
	world:GetAttributeChangedSignal("Ch1CamStep"):Connect(function()
		if shouldLockStreetCamera(world) then
			applyAcceptanceStreetCamera(world)
		else
			releasePlayerCamera()
		end
	end)
end

player.CharacterAdded:Connect(function(char)
	task.defer(function()
		local world = workspace:FindFirstChild("World") :: Folder?
		if world and shouldLockStreetCamera(world) then
			applyAcceptanceStreetCamera(world)
		else
			local hum = char:WaitForChild("Humanoid", 5)
			if hum and hum:IsA("Humanoid") then
				releasePlayerCamera()
			end
		end
	end)
end)

task.defer(function()
	if not acceptanceRun() then
		releasePlayerCamera()
		return
	end
	local world = workspace:WaitForChild("World", 30)
	if world and world:IsA("Folder") then
		watchWorldCamera(world)
		applyAcceptanceStreetCamera(world)
		if shouldLockStreetCamera(world) then
			streetCamConn = RunService.RenderStepped:Connect(function()
				if shouldLockStreetCamera(world) and camera then
					local eye, lookAt = streetCameraPair(world)
					camera.CameraType = Enum.CameraType.Scriptable
					camera.CFrame = CFrame.new(eye, lookAt)
				end
			end)
		end
	end
end)
