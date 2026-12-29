--!strict

local Types = require("../types")

export type SteerCallback = (origin: any, target: any) -> (any, boolean?)
export type PopCallback = (payload: any) -> ()
export type HitCallback = (hitId: any) -> ()

export type IntentBridge = {
	context: Types.PortContext,
	steerFn: SteerCallback?,
	onPopFn: PopCallback?,
	onHitFn: HitCallback?,
	setSteer: (self: IntentBridge, fn: SteerCallback?) -> (),
	steer: (self: IntentBridge, origin: any, target: any) -> (any, boolean),
	onPop: (self: IntentBridge, fn: PopCallback?) -> (),
	pop: (self: IntentBridge, payload: any) -> (),
	onHit: (self: IntentBridge, fn: HitCallback?) -> (),
	hit: (self: IntentBridge, hitId: any) -> (),
	clear: (self: IntentBridge) -> (),
}

local IntentBridge = {}
IntentBridge.__index = IntentBridge

function IntentBridge.new(context: Types.PortContext): IntentBridge
	return setmetatable({
		context = context,
		steerFn = nil,
		onPopFn = nil,
		onHitFn = nil,
	}, IntentBridge) :: any
end

function IntentBridge:setSteer(fn: SteerCallback?)
	self.steerFn = fn
	self.context.emitHook("setSteer", fn)
end

function IntentBridge:steer(origin: any, target: any): (any, boolean)
	local fn = self.steerFn
	if not fn then
		return target, false
	end
	local ok, out, active = pcall(fn, origin, target)
	if not ok then
		warn(("[intent] steer error: %s"):format(tostring(out)))
		return target, false
	end
	return out, active == true
end

function IntentBridge:onPop(fn: PopCallback?)
	self.onPopFn = fn
end

function IntentBridge:pop(payload: any)
	self.context.emitHook("onPop", payload)
	local fn = self.onPopFn
	if fn then
		local ok, err = pcall(fn, payload)
		if not ok then
			warn(("[intent] pop error: %s"):format(tostring(err)))
		end
	end
end

function IntentBridge:onHit(fn: HitCallback?)
	self.onHitFn = fn
end

function IntentBridge:hit(hitId: any)
	self.context.emitHook("hitList", hitId)
	local fn = self.onHitFn
	if fn then
		local ok, err = pcall(fn, hitId)
		if not ok then
			warn(("[intent] hit error: %s"):format(tostring(err)))
		end
	end
end

function IntentBridge:clear()
	self.steerFn = nil
	self.onPopFn = nil
	self.onHitFn = nil
end

return IntentBridge
