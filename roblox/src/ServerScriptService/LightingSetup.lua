--!strict
local Lighting = game:GetService("Lighting")

local LightingSetup = {}

function LightingSetup.apply()
	Lighting.ClockTime = 0
	Lighting.Brightness = 1.25
	Lighting.Ambient = Color3.fromRGB(40, 30, 70)
	Lighting.OutdoorAmbient = Color3.fromRGB(38, 28, 65)
	Lighting.EnvironmentDiffuseScale = 0.35
	Lighting.EnvironmentSpecularScale = 0.25
	pcall(function()
		(Lighting :: any).ExposureCompensation = -0.65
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
	atmosphere.Density = 0.35
	atmosphere.Offset = 0.2
	atmosphere.Color = Color3.fromRGB(110, 50, 130)
	atmosphere.Decay = Color3.fromRGB(70, 35, 95)
	atmosphere.Glare = 0.08
	atmosphere.Haze = 0.85

	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if not cc then
		cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "PunkMeColorGrade"
		cc.Parent = Lighting
	end
	cc.Saturation = 0.2
	cc.Contrast = 0.05
	cc.Brightness = 0

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if not bloom then
		bloom = Instance.new("BloomEffect")
		bloom.Name = "PunkMeBloom"
		bloom.Parent = Lighting
	end
	bloom.Intensity = 0.22
	bloom.Size = 18
	bloom.Threshold = 1.15
end

return LightingSetup