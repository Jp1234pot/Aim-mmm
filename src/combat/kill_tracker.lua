--!strict

export type ClockFn = () -> number

export type KillTracker = {
	timestamps: { [any]: number },
	record: (self: KillTracker, id: any, now: number?) -> number,
	pruneOlderThan: (self: KillTracker, maxAge: number, now: number?) -> (),
	clear: (self: KillTracker) -> (),
}

local KillTracker = {}
KillTracker.__index = KillTracker

function KillTracker.new(clockFn: ClockFn?): KillTracker
	return setmetatable({
		_clock = clockFn or os.clock,
		timestamps = {},
	}, KillTracker) :: any
end

function KillTracker:record(id: any, now: number?): number
	local ts = now or self._clock()
	self.timestamps[id] = ts
	return ts
end

function KillTracker:pruneOlderThan(maxAge: number, now: number?)
	local ts = now or self._clock()
	for id, recorded in pairs(self.timestamps) do
		if (ts - recorded) > maxAge then
			self.timestamps[id] = nil
		end
	end
end

function KillTracker:clear()
	table.clear(self.timestamps)
end

return KillTracker
