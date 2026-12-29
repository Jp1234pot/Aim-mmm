--!strict

export type ReachAdapters = {
	sequence: (origin: any, target: any) -> number?,
	origin: (context: any) -> any?,
	finite: (value: number) -> boolean,
}

export type ReachGuard = {
	check: (self: ReachGuard, context: any, target: any, maxReach: number) -> (boolean, number?),
}

local ReachGuard = {}
ReachGuard.__index = ReachGuard

local function defaultFinite(v: number): boolean
	return v == v and v > -math.huge and v < math.huge
end

function ReachGuard.new(adapters: ReachAdapters?): ReachGuard
	local a = adapters or {
		sequence = function()
			return nil
		end,
		origin = function()
			return nil
		end,
		finite = defaultFinite,
	}
	return setmetatable({
		_adapters = a,
	}, ReachGuard) :: any
end

function ReachGuard:check(context: any, target: any, maxReach: number): (boolean, number?)
	local adapters = (self :: any)._adapters :: ReachAdapters
	local orig = adapters.origin(context)
	if orig == nil then
		return false, nil
	end
	local dist = adapters.sequence(orig, target)
	if dist == nil or not adapters.finite(dist) then
		return false, nil
	end
	return dist <= maxReach, dist
end

return ReachGuard
