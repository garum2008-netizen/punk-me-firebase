--!strict
print("[PunkMeServer] Bootstrap.server.lua running")
local RunService = game:GetService("RunService")
local GameServer = require(script.Parent.GameServer)
GameServer.start()
if RunService:IsStudio() then
	if workspace:GetAttribute("PunkMeAcceptanceRun") == true then
		local hold = tonumber(workspace:GetAttribute("PunkMeStreetStillSec")) or 38
		task.delay(hold, function()
			task.spawn(require(script.Parent.DevPlaytest).run)
		end)
	elseif workspace:GetAttribute("PunkMeAutoPlaytest") == true then
		task.spawn(require(script.Parent.DevPlaytest).run)
	end
end
