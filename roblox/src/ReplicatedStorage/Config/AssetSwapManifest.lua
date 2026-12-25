--!strict
--[[
	Post-upload swap-in: replace rbxassetid strings only; no quest/UI rework.
	Owner GO: private upload Meshy GLB + ogg VO.
]]
export type MeshSlot = {
	role: string,
	robloxAssetId: string,
	sourceFile: string,
	license: string,
}
export type AudioSlot = {
	voiceKey: string,
	lang: string,
	robloxAssetId: string,
	sourceFile: string,
}

local AssetSwapManifest = {}

AssetSwapManifest.meshes = {
	{ role = "player_cobalt", robloxAssetId = "", sourceFile = "assets/models/meshy/cobalt.glb", license = "Meshy CC BY 4.0" },
	{ role = "player_mohawk", robloxAssetId = "", sourceFile = "assets/models/meshy/mohawk.glb", license = "Meshy CC BY 4.0" },
	{ role = "hero_vienna", robloxAssetId = "", sourceFile = "assets/models/meshy/punk_pink.glb", license = "Meshy CC BY 4.0" },
	{ role = "npc_razor", robloxAssetId = "", sourceFile = "assets/models/meshy/razor.glb", license = "Meshy CC BY 4.0 (confirm LICENSE)" },
} :: { MeshSlot }

AssetSwapManifest.audio = {
	{ voiceKey = "ms_cold_open", lang = "ru", robloxAssetId = "", sourceFile = "assets/audio/voice/ru/intro_slide1.ogg" },
	{ voiceKey = "angelina_welcome", lang = "ru", robloxAssetId = "", sourceFile = "assets/audio/voice/ru/intro_slide1.ogg" },
} :: { AudioSlot }

function AssetSwapManifest.meshId(role: string): string
	for _, row in AssetSwapManifest.meshes do
		if row.role == role and row.robloxAssetId ~= "" then
			return row.robloxAssetId
		end
	end
	return ""
end

function AssetSwapManifest.audioId(voiceKey: string, lang: string): string
	for _, row in AssetSwapManifest.audio do
		if row.voiceKey == voiceKey and row.lang == lang and row.robloxAssetId ~= "" then
			return row.robloxAssetId
		end
	end
	return ""
end

return AssetSwapManifest