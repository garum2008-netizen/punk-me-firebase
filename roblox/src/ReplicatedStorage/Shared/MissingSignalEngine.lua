--!strict
local MissingSignalEngine = {}

export type SymbolId = "house" | "chain" | "spark"
export type RazorPath = "beat" | "outwit" | "negotiate"

local SYMBOL_ORDER: { SymbolId } = { "house", "chain", "spark" }

function MissingSignalEngine.submitSymbol(progress: number, mark: string): (boolean, number)
	if progress < 0 or progress > 3 then
		return false, progress
	end
	local expected = SYMBOL_ORDER[progress + 1]
	if mark ~= expected then
		return false, 0
	end
	local n = progress + 1
	return true, n
end

function MissingSignalEngine.symbolsComplete(progress: number): boolean
	return progress >= 3
end

function MissingSignalEngine.isRazorPath(path: string): boolean
	return path == "beat" or path == "outwit" or path == "negotiate"
end

function MissingSignalEngine.validateRazorResolve(path: RazorPath, duelWon: boolean, hasWriting: boolean): boolean
	if path == "beat" then
		return duelWon
	elseif path == "outwit" then
		return true
	elseif path == "negotiate" then
		return hasWriting
	end
	return false
end

return MissingSignalEngine