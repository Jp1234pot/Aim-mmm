--!strict

export type AimConfig = {
	HUNTED_RING: number,
	COARSE_RING: number,
	MAX_TURN: number,
}

export type PartName = "head" | "middle" | "chest"

local AimHelpers = {}

function AimHelpers.ring(baseRing: number, inputKind: string, hunted: boolean, cfg: AimConfig): number
	local r = baseRing
	if inputKind == "touch" or hunted then
		r = math.max(r, cfg.HUNTED_RING)
	elseif inputKind == "mouse" then
		r = math.max(r, cfg.COARSE_RING)
	end
	return math.min(r, cfg.MAX_TURN)
end

function AimHelpers.holds(value: number, minVal: number, maxVal: number): number
	return math.clamp(math.floor(value), minVal, maxVal)
end

function AimHelpers.part(preferHead: boolean, preferChest: boolean): PartName
	if preferHead then
		return "head"
	elseif preferChest then
		return "chest"
	end
	return "middle"
end

return table.freeze(AimHelpers)
