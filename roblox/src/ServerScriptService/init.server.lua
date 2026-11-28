--!strict
local RunService = game:GetService("RunService")
local GameServer = require(script.GameServer)
GameServer.start()
if RunService:IsStudio() and workspace:GetAttribute("PunkMeAutoPlaytest") == true then
	task.spawn(require(script.DevPlaytest).run)
end
