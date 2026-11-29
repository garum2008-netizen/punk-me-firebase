--!strict
print("[PunkMeServer] Bootstrap.server.lua running")
local RunService = game:GetService("RunService")
local GameServer = require(script.Parent.GameServer)
GameServer.start()
if RunService:IsStudio() and workspace:GetAttribute("PunkMeAutoPlaytest") == true then
	task.spawn(require(script.Parent.DevPlaytest).run)
end
