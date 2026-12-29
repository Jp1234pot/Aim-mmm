--!strict

local Types = require("../types")

export type LayoutMetrics = {
	root: number,
	landmark: number,
	god: number,
	pip: number,
	hex: number,
	priceUp: number,
	labelY: number,
	labelW: number,
	labelH: number,
}

export type HeaderMetrics = {
	char: number,
	h: number,
	gap: number,
	out: number,
	below: number,
	step: number,
}

export type Rect = { number } -- { x1, y1, x2, y2 }
export type ClusterDef = { name: string, angle: number, build: string? }
export type HeaderBox = { x: number, y: number, w: number, h: number }

local DEFAULT_LAYOUT: LayoutMetrics = table.freeze({
	root = 208,
	landmark = 180,
	god = 236,
	pip = 163,
	hex = 0.866,
	priceUp = 6,
	labelY = 16,
	labelW = 230,
	labelH = 58,
})

local DEFAULT_HEADER: HeaderMetrics = table.freeze({
	char = 28,
	h = 84,
	gap = 40,
	out = 110,
	below = 60,
	step = 10,
})

local CENTER_X = 2108
local CENTER_Y = 3132

local Layout = {}

function Layout.top(node: Types.DefsNode): number
	if node.robux then
		return 1
	end
	if node.keys then
		return #node.keys
	end
	return #node.prices
end

function Layout.pip(node: Types.DefsNode): boolean
	return Layout.top(node) > 1
end

function Layout.width(node: Types.DefsNode, rootId: string, godId: string, metrics: LayoutMetrics?): number
	local m = metrics or DEFAULT_LAYOUT
	if node.id == rootId then
		return m.root
	elseif node.id == godId then
		return m.god
	elseif Layout.pip(node) then
		return m.pip
	end
	return m.landmark
end

function Layout.validate(node: Types.DefsNode, seenIds: { [string]: boolean }): (boolean, string?)
	if seenIds[node.id] then
		return false, ("duplicate cheat id %s"):format(node.id)
	end

	if node.robux then
		if #node.at ~= 0 or #node.levels ~= 1 or #node.mods ~= 1 then
			return false, ("%s: a Robux node has one level"):format(node.id)
		end
	elseif node.keys then
		if #node.at ~= 0 or #node.keys == 0 then
			return false, ("%s: a Key node is off the credit path"):format(node.id)
		end
		if #node.keys ~= #node.levels or #node.keys ~= #node.mods then
			return false, ("%s: keys, levels and mods differ in length"):format(node.id)
		end
		for _, k in ipairs(node.keys) do
			if k <= 0 or k % 1 ~= 0 then
				return false, ("%s: a whole Key price above 0"):format(node.id)
			end
		end
	else
		if #node.at ~= #node.levels or #node.at ~= #node.mods then
			return false, ("%s: at, levels and mods differ in length"):format(node.id)
		end
	end

	seenIds[node.id] = true
	return true, nil
end

function Layout.placeHeaders(
	nodes: { Types.DefsNode },
	clusters: { ClusterDef },
	rootId: string,
	godId: string,
	metrics: LayoutMetrics?,
	headerMetrics: HeaderMetrics?
): { [string]: HeaderBox }
	local m = metrics or DEFAULT_LAYOUT
	local hm = headerMetrics or DEFAULT_HEADER
	local occupied: { Rect } = {}

	for _, node in ipairs(nodes) do
		local x = node.x or CENTER_X
		local y = node.y or CENTER_Y
		local w = Layout.width(node, rootId, godId, m)
		local top = y - w * m.hex / 2
		local bot = y + w * m.hex / 2
		local labelTop = bot + m.labelY

		table.insert(occupied, { x - w / 2, top, x + w / 2, bot })
		table.insert(occupied, { x - m.labelW / 2, labelTop, x + m.labelW / 2, labelTop + m.labelH })
	end

	local function isClear(rect: Rect): boolean
		local gap = hm.gap
		for _, other in ipairs(occupied) do
			if
				rect[1] < other[3] + gap
				and other[1] < rect[3] + gap
				and rect[2] < other[4] + gap
				and other[2] < rect[4] + gap
			then
				return false
			end
		end
		return true
	end

	local placed: { [string]: HeaderBox } = {}
	for _, cluster in ipairs(clusters) do
		local maxDist = 0
		for _, node in ipairs(nodes) do
			if node.branch ~= cluster.name then
				continue
			end
			local dx = (node.x or CENTER_X) - CENTER_X
			local dy = (node.y or CENTER_Y) - CENTER_Y
			maxDist = math.max(maxDist, math.sqrt(dx * dx + dy * dy))
		end

		local rad = math.rad(cluster.angle)
		local cs = math.cos(rad)
		local sn = math.sin(rad)
		local w = #cluster.name * hm.char
		local h = hm.h
		local dist = maxDist + hm.out + math.max(sn, 0) * hm.below

		local rx, ry, rect
		repeat
			rx = CENTER_X + cs * dist
			ry = CENTER_Y + sn * dist
			rect = { rx - w / 2, ry - h / 2, rx + w / 2, ry + h / 2 }
			dist += hm.step
		until isClear(rect)

		table.insert(occupied, rect)
		placed[cluster.name] = table.freeze({ x = rx, y = ry, w = w, h = h })
	end

	return placed
end

return table.freeze(Layout)
