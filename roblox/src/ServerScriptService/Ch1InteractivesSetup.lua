--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WorldTheme = require(script.Parent.WorldTheme)
local MsCh1PromptCatalog = require(ReplicatedStorage.Config.MsCh1PromptCatalog)

local Ch1InteractivesSetup = {}

local function attachLight(part: BasePart, brightness: number, range: number, color: Color3)
	local light = part:FindFirstChildOfClass("PointLight")
	if not light then
		light = Instance.new("PointLight")
		light.Parent = part
	end
	light.Brightness = brightness
	light.Range = range
	light.Color = color
end

local function attachSpot(anchor: BasePart, brightness: number, range: number, color: Color3, angle: number)
	local spot = anchor:FindFirstChildOfClass("SpotLight")
	if not spot then
		spot = Instance.new("SpotLight")
		spot.Parent = anchor
	end
	spot.Brightness = brightness
	spot.Range = range
	spot.Color = color
	spot.Angle = angle
	spot.Face = Enum.NormalId.Front
end

local function ensurePrompt(part: BasePart, promptKey: string)
	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Parent = part
	end
	part:SetAttribute("PromptKey", promptKey)
	prompt:SetAttribute("PromptKey", promptKey)
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	local action, object = MsCh1PromptCatalog.apply(promptKey, "ru")
	prompt.ActionText = action
	prompt.ObjectText = object
	return prompt
end

local function makeExitDoor(house: Instance): BasePart
	local existing = house:FindFirstChild("house13_street_exit", true)
	if existing and existing:IsA("BasePart") then
		return existing
	end
	local door = Instance.new("Part")
	door.Name = "house13_street_exit"
	door.Size = Vector3.new(5, 9, 1.2)
	door.Position = Vector3.new(19, 4.5, 0)
	door.Anchored = true
	door.CanCollide = true
	door.Material = Enum.Material.Neon
	door.Color = Color3.fromRGB(80, 255, 220)
	door.Transparency = 0.12
	door:SetAttribute("Ch1Beacon", true)
	door.Parent = house
	local frame = Instance.new("Part")
	frame.Name = "exit_glow_frame"
	frame.Size = Vector3.new(6, 10, 0.4)
	frame.Position = door.Position + Vector3.new(0, 0, -0.8)
	frame.Anchored = true
	frame.CanCollide = false
	frame.Material = Enum.Material.Neon
	frame.Color = WorldTheme.NeonCyan
	frame.Transparency = 0.45
	frame.Parent = house
	attachLight(door, 3, 24, Color3.fromRGB(100, 255, 240))
	attachSpot(door, 2.2, 28, Color3.fromRGB(255, 200, 120), 70)
	ensurePrompt(door, "house_exit")
	return door
end

local function accentNpcRim(world: Instance, npcId: string)
	for _, inst in world:GetDescendants() do
		if inst:IsA("Model") and inst:GetAttribute("NpcId") == npcId then
			local hrp = inst:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrp then
				attachLight(hrp, 1.35, 16, Color3.fromRGB(255, 90, 180))
				attachSpot(hrp, 0.9, 18, Color3.fromRGB(0, 200, 255), 80)
			end
		end
	end
end

function Ch1InteractivesSetup.apply(world: Folder)
	local house = world:FindFirstChild("House13", true)
	if house then
		makeExitDoor(house)
		local phone = house:FindFirstChild("ms_phone", true)
		if phone and phone:IsA("BasePart") then
			phone.Material = Enum.Material.Neon
			phone.Color = Color3.fromRGB(40, 200, 255)
			phone:SetAttribute("Ch1Beacon", true)
			attachLight(phone, 3.2, 18, Color3.fromRGB(120, 220, 255))
			ensurePrompt(phone, "phone_watch")
		end
		for _, desc in house:GetDescendants() do
			if desc:IsA("BasePart") and desc.Name == "cat_eye" then
				desc.Material = Enum.Material.Neon
				attachLight(desc, 1.2, 8, Color3.fromRGB(80, 255, 120))
			end
		end
		local cat = house:FindFirstChild("window_cat", true)
		if cat and cat:IsA("BasePart") then
			cat:SetAttribute("Ch1Beacon", true)
			attachLight(cat, 2.2, 16, Color3.fromRGB(255, 190, 130))
		end
		local lamp = house:FindFirstChild("ms_lamp", true)
		if lamp and lamp:IsA("BasePart") then
			lamp.Material = Enum.Material.Neon
			attachLight(lamp, 3.5, 22, Color3.fromRGB(255, 200, 255))
			ensurePrompt(lamp, "lamp_use")
		end
		local blackout = house:FindFirstChild("ms_blackout_trigger", true)
		if blackout and blackout:IsA("BasePart") then
			ensurePrompt(blackout, "blackout")
		end
		local floor = house:FindFirstChild("Floor", true)
		if floor and floor:IsA("BasePart") then
			attachLight(floor, 1.1, 44, Color3.fromRGB(150, 110, 170))
		end
		local ceiling = house:FindFirstChild("Ceiling", true)
		if ceiling and ceiling:IsA("BasePart") then
			attachLight(ceiling, 0.5, 36, Color3.fromRGB(90, 70, 110))
		end
		local hall = house:FindFirstChild("zone_hall", true)
		if hall and hall:IsA("BasePart") then
			attachLight(hall, 1.2, 32, Color3.fromRGB(0, 220, 255))
		end
		for _, winName in { "neon_window", "win_tile" } do
			local win = house:FindFirstChild(winName, true)
			if win and win:IsA("BasePart") then
				attachLight(win, 1, 14, Color3.fromRGB(255, 120, 220))
			end
		end
	end

	local street = world:FindFirstChild("Street", true)
	if street then
		for _, desc in street:GetDescendants() do
			if desc:IsA("BasePart") and (desc.Name == "street_lamp" or desc.Name == "lamp_bulb") then
				attachLight(desc, 3, 28, Color3.fromRGB(255, 190, 110))
			end
		end
	end

	local cemetery = world:FindFirstChild("Cemetery", true)
	if cemetery then
		local ground = cemetery:FindFirstChild("CemeteryGround", true)
		if ground and ground:IsA("BasePart") then
			attachLight(ground, 0.7, 50, Color3.fromRGB(100, 80, 140))
		end
		local gate = cemetery:FindFirstChild("ms_crypt_gate", true)
		if gate and gate:IsA("BasePart") then
			attachLight(gate, 2, 20, Color3.fromRGB(180, 100, 255))
		end
	end

	for _, npcId in { "npc_razor", "npc_spark", "npc_gravedigger" } do
		accentNpcRim(world, npcId)
	end

	local partPromptKeys: { [string]: string } = {
		ms_crypt_gate = "crypt_enter",
		ms_finale = "finale",
		ms_tower_screen = "tower",
		ms_generator = "generator",
		ms_stall = "stall_radio",
		ms_symbols = "symbols",
		ms_cctv = "cctv",
		ms_earpiece = "comms",
	}
	for _, inst in world:GetDescendants() do
		if inst:IsA("BasePart") and inst:GetAttribute("MsEvent") and not inst:GetAttribute("PromptKey") then
			local key = partPromptKeys[inst.Name] or "ms_prop"
			ensurePrompt(inst, key)
		end
	end
	for _, inst in world:GetDescendants() do
		if inst:IsA("BasePart") then
			if inst.Name == "ms_writing_clue" then
				attachLight(inst, 0.9, 8, Color3.fromRGB(255, 230, 180))
			elseif inst.Name == "cem_gate" or inst.Name == "ms_fork_left" or inst.Name == "ms_fork_right" then
				attachLight(inst, 1.1, 16, Color3.fromRGB(160, 120, 255))
			elseif inst.Name == "neon_alley_sign" or inst.Name == "razor_mark" then
				attachLight(inst, 1.3, 18, WorldTheme.NeonCyan)
			elseif inst.Name:match("^punk_poster_") then
				attachLight(inst, 0.5, 10, inst.Color)
			end
		end
	end
	for _, model in world:GetDescendants() do
		if model:IsA("Model") then
			local npcId = model:GetAttribute("NpcId")
			if type(npcId) == "string" then
				local hrp = model:FindFirstChild("HumanoidRootPart") :: BasePart?
				if hrp then
					local prompt = hrp:FindFirstChildOfClass("ProximityPrompt")
					if prompt then
						prompt:SetAttribute("NpcId", npcId)
						local action, object = MsCh1PromptCatalog.applyNpc(npcId, "ru")
						prompt.ActionText = action
						prompt.ObjectText = object
						prompt:SetAttribute("PromptKey", "npc")
					end
				end
			end
		end
	end
end

return Ch1InteractivesSetup