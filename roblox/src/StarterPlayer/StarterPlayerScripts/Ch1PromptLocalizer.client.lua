--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MsCh1PromptCatalog = require(ReplicatedStorage.Config.MsCh1PromptCatalog)
local QuestTable = require(ReplicatedStorage.Config.QuestTable)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local profileUpdated = remotes:WaitForChild("ProfileUpdated") :: RemoteEvent

local guideLang: "ru" | "en" = "ru"

local function profileLang(profile: any): "ru" | "en"
	if profile and profile.language == "en" then
		return "en"
	end
	return "ru"
end

local function refreshPrompt(prompt: ProximityPrompt)
	local key = prompt:GetAttribute("PromptKey") :: string?
	local npcId = prompt:GetAttribute("NpcId") :: string?
	local action, object
	if npcId then
		action, object = MsCh1PromptCatalog.applyNpc(npcId, guideLang)
	elseif key then
		action, object = MsCh1PromptCatalog.apply(key, guideLang)
	else
		return
	end
	prompt.ActionText = action
	prompt.ObjectText = object
end

local function refreshAll()
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("ProximityPrompt") then
			refreshPrompt(inst)
		end
	end
end

profileUpdated.OnClientEvent:Connect(function(profile: any)
	if profile and profile.story and profile.story.activeQuestId == QuestTable.MS_CH1 then
		guideLang = profileLang(profile)
		refreshAll()
	end
end)

workspace.DescendantAdded:Connect(function(inst)
	if inst:IsA("ProximityPrompt") then
		task.defer(function()
			refreshPrompt(inst)
		end)
	end
end)

refreshAll()