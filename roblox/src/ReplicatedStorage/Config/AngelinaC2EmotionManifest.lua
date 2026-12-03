--!strict
-- C-v2 emotion portraits — Image IDs for ImageLabel (Decal IDs in comments; private upload InnaKragh).
export type EmotionSlot = {
	emotion: string,
	sourceFile: string,
	robloxImageId: string,
}

return {
	slots = {
		-- Decal rbxassetid://94589723175495
		{
			emotion = "neutral",
			sourceFile = "assets/angelina_c2/emotions/neutral.png",
			robloxImageId = "140416887702503",
		},
		-- Decal rbxassetid://76499180347945
		{
			emotion = "interest",
			sourceFile = "assets/angelina_c2/emotions/interest.png",
			robloxImageId = "92384145299727",
		},
		-- Decal rbxassetid://94391354712556
		{
			emotion = "surprise",
			sourceFile = "assets/angelina_c2/emotions/surprise.png",
			robloxImageId = "86211330377710",
		},
		-- Decal rbxassetid://78603202572056
		{ emotion = "fear", sourceFile = "assets/angelina_c2/emotions/fear.png", robloxImageId = "103558739169920" },
		-- Decal rbxassetid://105046943829243
		{ emotion = "joy", sourceFile = "assets/angelina_c2/emotions/joy.png", robloxImageId = "78871730451573" },
		-- Decal rbxassetid://105533046921704
		{ emotion = "laugh", sourceFile = "assets/angelina_c2/emotions/laugh.png", robloxImageId = "102819979271984" },
	} :: { EmotionSlot },
}
