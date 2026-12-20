--!strict
--[[ Part-based look-alikes — adapted visual, pending original asset import ]]

local WorldTheme = require(script.Parent.WorldTheme)

local CharacterDresser = {}

local function weld(part: BasePart, parent: BasePart, offset: CFrame)
	part.Anchored = false
	part.CanCollide = false
	part.Massless = true
	part.CFrame = parent.CFrame * offset
	local w = Instance.new("WeldConstraint")
	w.Part0 = parent
	w.Part1 = part
	w.Parent = part
	part.Parent = parent
end

local function headPart(model: Model): BasePart?
	local head = model:FindFirstChild("Head", true)
	return if head and head:IsA("BasePart") then head else nil
end

local function torsoPart(model: Model): BasePart?
	local torso = model:FindFirstChild("UpperTorso", true) or model:FindFirstChild("Torso", true)
	return if torso and torso:IsA("BasePart") then torso else nil
end

function CharacterDresser.apply(npcId: string, model: Model)
	local head = headPart(model)
	local torso = torsoPart(model)
	if not head or not torso then
		return
	end
	if npcId == "npc_razor" then
		local hood = Instance.new("Part")
		hood.Name = "hood"
		hood.Size = Vector3.new(1.6, 0.8, 1.4)
		hood.Color = WorldTheme.RazorHoodie
		hood.Material = Enum.Material.Fabric
		weld(hood, head, CFrame.new(0, 0.35, 0))
		local chain = Instance.new("Part")
		chain.Size = Vector3.new(0.9, 0.15, 0.15)
		chain.Color = Color3.fromRGB(180, 180, 200)
		chain.Material = Enum.Material.Metal
		weld(chain, torso, CFrame.new(0, 0.2, -0.55))
		local chainGlow = Instance.new("PointLight")
		chainGlow.Brightness = 1.1
		chainGlow.Range = 10
		chainGlow.Color = Color3.fromRGB(200, 210, 255)
		chainGlow.Parent = chain
		local sign = Instance.new("Part")
		sign.Size = Vector3.new(3.5, 0.8, 0.2)
		sign.Color = WorldTheme.VioletDark
		sign.Material = Enum.Material.Neon
		sign.CFrame = head.CFrame * CFrame.new(0, 2.4, 0)
		sign.Anchored = false
		sign.CanCollide = false
		sign.Massless = true
		weld(sign, head, CFrame.new(0, 2.4, 0))
		WorldTheme.addNeonLabel(sign, "РЕЙЗОР", Vector3.new(0, 0, 0))
	elseif npcId == "npc_spark" then
		local pigtailL = Instance.new("Part")
		pigtailL.Size = Vector3.new(0.35, 0.9, 0.35)
		pigtailL.Color = WorldTheme.SparkHair
		pigtailL.Material = Enum.Material.Neon
		weld(pigtailL, head, CFrame.new(-0.55, 0.1, 0.1))
		local pigtailR = pigtailL:Clone()
		weld(pigtailR, head, CFrame.new(0.55, 0.1, 0.1))
		local spike = Instance.new("Part")
		spike.Size = Vector3.new(0.5, 0.25, 0.5)
		spike.Color = WorldTheme.SparkAccent
		spike.Material = Enum.Material.Neon
		weld(spike, torso, CFrame.new(-0.5, 0.35, 0.45))
	elseif npcId == "npc_mom" then
		local hair = Instance.new("Part")
		hair.Size = Vector3.new(1.1, 0.45, 1.1)
		hair.Color = Color3.fromRGB(120, 70, 90)
		hair.Material = Enum.Material.SmoothPlastic
		weld(hair, head, CFrame.new(0, 0.45, 0))
	else
		local mohawk = Instance.new("Part")
		mohawk.Size = Vector3.new(0.25, 0.55, 0.9)
		mohawk.Color = WorldTheme.AngelinaHair
		mohawk.Material = Enum.Material.Neon
		weld(mohawk, head, CFrame.new(0, 0.55, -0.05))
		local jacket = Instance.new("Part")
		jacket.Size = Vector3.new(1.3, 1.1, 0.35)
		jacket.Color = WorldTheme.AngelinaJacket
		jacket.Material = Enum.Material.Leather
		weld(jacket, torso, CFrame.new(0, 0, -0.55))
	end
end

return CharacterDresser