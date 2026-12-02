--!strict
-- C-v2 emotion portraits — upload PNGs, fill robloxImageId, or use rbxassetid from manifest.
export type EmotionSlot = {
	emotion: string,
	sourceFile: string,
	robloxImageId: string,
}

return {
	slots = {
		{ emotion = "neutral", sourceFile = "assets/angelina_c2/emotions/neutral.png", robloxImageId = "" },
		{ emotion = "interest", sourceFile = "assets/angelina_c2/emotions/interest.png", robloxImageId = "" },
		{ emotion = "surprise", sourceFile = "assets/angelina_c2/emotions/surprise.png", robloxImageId = "" },
		{ emotion = "fear", sourceFile = "assets/angelina_c2/emotions/fear.png", robloxImageId = "" },
		{ emotion = "joy", sourceFile = "assets/angelina_c2/emotions/joy.png", robloxImageId = "" },
		{ emotion = "laugh", sourceFile = "assets/angelina_c2/emotions/laugh.png", robloxImageId = "" },
	} :: { EmotionSlot },
}
