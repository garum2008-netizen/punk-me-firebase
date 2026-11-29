--!strict
local Lighting = game:GetService("Lighting")

local LightingSetup = {}

function LightingSetup.apply()
	Lighting.ClockTime = 21
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(45, 25, 55)
	Lighting.OutdoorAmbient = Color3.fromRGB(30, 20, 40)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.4
	-- Keep Studio default sky; empty skybox strings read as starfield void in Play.
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		sky.StarCount = 0
	end
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Parent = Lighting
	end
	atmosphere.Density = 0.35
	atmosphere.Offset = 0.15
	atmosphere.Color = Color3.fromRGB(120, 60, 140)
	atmosphere.Decay = Color3.fromRGB(80, 40, 100)
	atmosphere.Glare = 0.15
	atmosphere.Haze = 1.2
end

return LightingSetup