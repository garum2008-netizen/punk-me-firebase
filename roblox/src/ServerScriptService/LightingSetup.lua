--!strict
local Lighting = game:GetService("Lighting")

local LightingSetup = {}

function LightingSetup.apply()
	Lighting.ClockTime = 21
	Lighting.Brightness = 1.5
	Lighting.Ambient = Color3.fromRGB(75, 65, 98)
	Lighting.OutdoorAmbient = Color3.fromRGB(88, 78, 112)
	Lighting.EnvironmentDiffuseScale = 0.55
	Lighting.EnvironmentSpecularScale = 0.35
	pcall(function()
		(Lighting :: any).ExposureCompensation = 0.3
	end)

	local sky = Lighting:FindFirstChildOfClass("Sky")
	if not sky then
		sky = Instance.new("Sky")
		sky.Name = "PunkMeSky"
		sky.Parent = Lighting
	end
	sky.StarCount = 4500
	sky.CelestialBodiesShown = true
	sky.SunAngularSize = 6
	sky.MoonAngularSize = 20

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Parent = Lighting
	end
	atmosphere.Density = 0.28
	atmosphere.Offset = 0.12
	atmosphere.Color = Color3.fromRGB(90, 55, 115)
	atmosphere.Decay = Color3.fromRGB(55, 40, 75)
	atmosphere.Glare = 0.12
	atmosphere.Haze = 0.55

	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if not cc then
		cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "PunkMeColorGrade"
		cc.Parent = Lighting
	end
	cc.Saturation = 0.18
	cc.Contrast = 0.04
	cc.Brightness = 0.02

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "PunkMeBloom"
		bloom.Parent = Lighting
	end
	bloom.Intensity = 0.28
	bloom.Size = 20
	bloom.Threshold = 1.05
end

return LightingSetup