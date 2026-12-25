--!strict
--[[ Ch2 hangout / antibully scene anchors (Construction zone). ]]
local HANGOUT = Vector3.new(80, 4, 82)

export type Anchor = {
	position: Vector3,
	lookAt: Vector3,
	streetCam: boolean?,
}

local byStep: { [string]: Anchor } = {
	ms_hangout_open = { position = HANGOUT + Vector3.new(0, 0, -12), lookAt = HANGOUT + Vector3.new(0, 8, 8), streetCam = true },
	ch2_antibully = { position = HANGOUT + Vector3.new(-6, 0, 4), lookAt = HANGOUT + Vector3.new(4, 6, 10), streetCam = true },
	ch2_crowd = { position = HANGOUT + Vector3.new(8, 0, -8), lookAt = HANGOUT + Vector3.new(0, 9, 0), streetCam = true },
}

return {
	HANGOUT_CENTER = HANGOUT,
	byStep = byStep,
	get = function(stepId: string): Anchor?
		return byStep[stepId]
	end,
}