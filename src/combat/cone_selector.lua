--!strict

export type ConeSelectorConfig = {
	most: number,
	maxHits: number,
	minDistance: number?,
}

export type ConeSelector = {
	most: number,
	maxHits: number,
	minDistance: number,
	pickBest: (self: ConeSelector, origin: Vector3, candidates: { Vector3 }, fovDeg: number) -> (number?, Vector3?),
}

local ConeSelectorMod = {}
ConeSelectorMod.__index = ConeSelectorMod

function ConeSelectorMod.new(cfg: ConeSelectorConfig?): ConeSelector
	local c = cfg or { most = 16, maxHits = 32 }
	return setmetatable({
		most = c.most,
		maxHits = c.maxHits,
		minDistance = c.minDistance or 0.001,
	}, ConeSelectorMod) :: any
end

function ConeSelectorMod:pickBest(
	origin: Vector3,
	candidates: { Vector3 },
	fovDeg: number
): (number?, Vector3?)
	if fovDeg <= 0 then
		return nil, nil
	end

	local threshold = math.cos(math.rad(fovDeg))
	local bestKey: number? = nil
	local bestPoint: Vector3? = nil
	local bestScore = -math.huge

	for idx, point in ipairs(candidates) do
		local delta = point - origin
		local dist = delta.Magnitude
		if dist < self.minDistance then
			continue
		end
		local dir = delta / dist
		if dir.Z >= threshold and dir.Z > bestScore then
			bestScore = dir.Z
			bestKey = idx
			bestPoint = point
		end
	end

	return bestKey, bestPoint
end

return ConeSelectorMod
