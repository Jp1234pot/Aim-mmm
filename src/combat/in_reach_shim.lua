--!strict

local ReachGuard = require("./reach_guard")

export type InReachShim = {
	guard: ReachGuard.ReachGuard,
	check: (self: InReachShim, context: any, target: any, maxReach: number) -> (boolean, number?),
}

local InReachShim = {}
InReachShim.__index = InReachShim

function InReachShim.new(adapters: ReachGuard.ReachAdapters?): InReachShim
	return setmetatable({
		guard = ReachGuard.new(adapters),
	}, InReachShim) :: any
end

function InReachShim:check(context: any, target: any, maxReach: number): (boolean, number?)
	return self.guard:check(context, target, maxReach)
end

return InReachShim
