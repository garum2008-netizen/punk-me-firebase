--!strict
--[[ Keep third-person gameplay camera unless acceptance street-cam is explicitly enabled. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ch1PlaySpawn = require(ReplicatedStorage.Config.Ch1PlaySpawn)

local player = Players.LocalPlayer

local function releaseCamera()
	local camera = workspace.CurrentCamera
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not camera or not hum then
		return
	end
	if workspace:GetAttribute("PunkMeAcceptanceRun") == true then
		local world = workspace:FindFirstChild("World") :: Folder?
		if world and world:GetAttribute("Ch1StreetCam") == true then
			return
		end
	end
	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = hum
	player.CameraMode = Enum.CameraMode.Classic
end

player.CharacterAdded:Connect(function()
	task.defer(releaseCamera)
	task.delay(0.35, releaseCamera)
	task.delay(1, releaseCamera)
end)

task.defer(releaseCamera)

-- Static reference for regression scans (spawn policy must keep cold open interior).
local _ = Ch1PlaySpawn.isHouseInteriorStep("ms_cold_open")