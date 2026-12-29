--!strict

local Types = require("./types")

export type TreeConstants = {
	ROOT: string,
	STARTERS: { string },
	MOVE: string,
	MOVES: { string },
	PAID: string,
	GOD: string,
	PAID_FRAME: { x: number, y: number, w: number, h: number, hubX: number, hubY: number },
}

export type DefsStore = {
	constants: TreeConstants,
	nodes: { [string]: Types.DefsNode },
	families: { [string]: { Types.DefsNode } },
	capstones: { string },
	hacks: { string },
	register: (self: DefsStore, node: Types.DefsNode) -> (),
	get: (self: DefsStore, id: string) -> Types.DefsNode?,
	topLevel: (self: DefsStore, node: Types.DefsNode) -> number,
	hasPips: (self: DefsStore, node: Types.DefsNode) -> boolean,
}

local Defs = {}
Defs.__index = Defs

local DEFAULT_CONSTANTS: TreeConstants = table.freeze({
	ROOT = "aimbot",
	STARTERS = table.freeze({ "trigger", "credithack" }),
	MOVE = "move",
	MOVES = table.freeze({ "dash", "teleport", "fly", "blinkstrike" }),
	PAID = "PAID CLIENT",
	GOD = "godclient",
	PAID_FRAME = table.freeze({
		x = 3790,
		y = 2996,
		w = 1260,
		h = 650,
		hubX = 630,
		hubY = 70,
	}),
})

function Defs.new(constants: TreeConstants?): DefsStore
	local self = setmetatable({
		constants = constants or DEFAULT_CONSTANTS,
		nodes = {},
		families = {},
		capstones = { "spinbot", "lagswitch", "teleport", "ragebot", "killchain", "rainbowbot", "walllock", "explosive", "nuke" },
		hacks = { "spinbot", "lagswitch", "altaccounts" },
	}, Defs) :: any

	return self
end

function Defs:register(node: Types.DefsNode)
	self.nodes[node.id] = node
	local familyKey = node.family or node.id
	local bucket = self.families[familyKey]
	if not bucket then
		bucket = {}
		self.families[familyKey] = bucket
	end
	table.insert(bucket, node)
	table.sort(bucket, function(a: Types.DefsNode, b: Types.DefsNode): boolean
		return (a.tier or 1) < (b.tier or 1)
	end)
end

function Defs:get(id: string): Types.DefsNode?
	return self.nodes[id]
end

function Defs:topLevel(node: Types.DefsNode): number
	if node.robux then
		return 1
	end
	if node.keys and #node.keys > 0 then
		return #node.keys
	end
	return #node.prices
end

function Defs:hasPips(node: Types.DefsNode): boolean
	return self:topLevel(node) > 1
end

return Defs
