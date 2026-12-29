--!strict

local ScreenBox = {}

ScreenBox.BODY = 0.55

function ScreenBox.upright(x1: number, y1: number, x2: number, y2: number, ratio: number?): (number, number, number, number)
	local centerX = math.floor((x1 + x2) / 2 + 0.5)
	local halfW = math.max(math.floor((y2 - y1) * (ratio or ScreenBox.BODY) / 2 + 0.5), 1)
	return centerX - halfW, y1, centerX + halfW, y2
end

return table.freeze(ScreenBox)
