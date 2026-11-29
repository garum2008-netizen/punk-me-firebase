--!strict
local Lighting = game:GetService("Lighting")

local LightingSetup = {}

function LightingSetup.apply()
	Lighting.ClockTime = 21
	Lighting.Brightness = 4.25
	Lighting.Ambient = Color3.fromRGB(85, 60, 100)
	Lighting.OutdoorAmbient = Color3.fromRGB(70, 55, 90)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.4
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if not sky then
		sky = Instance.new("Sky")
		sky.Name = "PunkMeSky"
		sky.Parent = Lighting
	end
	sky.StarCount = 3000
	sky.CelestialBodiesShown = true
	sky.SunAngularSize = 8
	sky.MoonAngularSize = 18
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