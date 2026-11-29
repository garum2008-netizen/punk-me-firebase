--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Ch1SceneAnchors = require(ReplicatedStorage.Config.Ch1SceneAnchors)

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera

local function partCount(): number
	local n = 0
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("SpawnLocation") then
			n += 1
		end
	end
	return n
end

local function waitWorldReady(): number
	local world = workspace:WaitForChild("World", 45)
	local deadline = os.clock() + 40
	repeat
		local n = partCount()
		if n >= 400 then
			return n
		end
		task.wait(0.25)
	until os.clock() > deadline
	return partCount()
end

local function streetCamera()
	if not cam then
		return
	end
	local eye = Ch1SceneAnchors.STREET_SPAWN + Vector3.new(0, 1.65, 0)
	cam.CameraType = Enum.CameraType.Custom
	cam.CFrame = CFrame.new(eye, Ch1SceneAnchors.STREET_LOOK)
end

task.defer(function()
	local n = waitWorldReady()
	workspace:SetAttribute("PunkMeClientPartCount", n)
	print("[PunkMeClient] World parts visible:", n)
	Lighting.Brightness = math.max(Lighting.Brightness, 2.8)
	Lighting.Ambient = Color3.fromRGB(90, 85, 110)
	Lighting.OutdoorAmbient = Color3.fromRGB(75, 70, 95)
	streetCamera()
end)

player.CharacterAdded:Connect(function()
	task.wait(0.3)
	streetCamera()
end)