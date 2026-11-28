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
end

return LightingSetup