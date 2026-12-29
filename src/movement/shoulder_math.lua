--!strict

local ShoulderMath = {}

function ShoulderMath.weight(t: number): number
	return t * t * (3 - t * 2)
end

function ShoulderMath.zoom(t: number, firstPerson: boolean?): number
	if firstPerson then
		return 1
	end
	return 1 - 0.56 * ShoulderMath.weight(t)
end

return table.freeze(ShoulderMath)
