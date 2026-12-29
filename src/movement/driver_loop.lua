--!strict

export type TickPhase = "preRender" | "heartbeat" | "renderStep"
export type TickHandler = (dt: number, now: number) -> ()

export type DriverLoop = {
	handlers: { [TickPhase]: { [number]: TickHandler? } },
	lastClock: number,
	bind: (self: DriverLoop, phase: TickPhase, fn: TickHandler) -> () -> (),
	step: (self: DriverLoop, phase: TickPhase, dt: number, now: number?) -> (),
	clear: (self: DriverLoop) -> (),
}

local DriverLoop = {}
DriverLoop.__index = DriverLoop

function DriverLoop.new(initialClock: number?): DriverLoop
	return setmetatable({
		handlers = {
			preRender = {},
			heartbeat = {},
			renderStep = {},
		},
		lastClock = initialClock or 0,
	}, DriverLoop) :: any
end

function DriverLoop:bind(phase: TickPhase, fn: TickHandler): () -> ()
	local bucket = self.handlers[phase]
	local idx = #bucket + 1
	bucket[idx] = fn
	local active = true

	return function()
		if not active then
			return
		end
		active = false
		bucket[idx] = nil
	end
end

function DriverLoop:step(phase: TickPhase, dt: number, now: number?)
	local ts = now or (self.lastClock + dt)
	self.lastClock = ts
	local bucket = self.handlers[phase]
	for _, fn in ipairs(bucket) do
		if fn then
			local ok, err = pcall(fn, dt, ts)
			if not ok then
				warn(("[driver:%s] error: %s"):format(phase, tostring(err)))
			end
		end
	end
end

function DriverLoop:clear()
	for _, bucket in pairs(self.handlers) do
		table.clear(bucket)
	end
end

return DriverLoop
