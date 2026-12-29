--!strict

export type SteerResult = (origin: any, fallback: any) -> (any, boolean)
export type ThinkFn = (targets: any) -> ()
export type EnableFn = (enabled: boolean) -> ()
export type LockedFn = () -> boolean

export type SilentAimBridge = {
	steerFn: SteerResult?,
	thinkFn: ThinkFn?,
	enableFn: EnableFn?,
	lockedFn: LockedFn?,
	resolveSteer: (self: SilentAimBridge, origin: any, fallback: any, baseSteer: ((any, any) -> any?)?) -> (any, boolean),
	step: (self: SilentAimBridge, targets: any, allowed: boolean) -> (),
	clear: (self: SilentAimBridge) -> (),
}

local SilentAimBridge = {}
SilentAimBridge.__index = SilentAimBridge

function SilentAimBridge.new(): SilentAimBridge
	return setmetatable({
		steerFn = nil,
		thinkFn = nil,
		enableFn = nil,
		lockedFn = nil,
	}, SilentAimBridge) :: any
end

function SilentAimBridge:resolveSteer(
	origin: any,
	fallback: any,
	baseSteer: ((any, any) -> any?)?
): (any, boolean)
	if self.steerFn then
		local ok, out, active = pcall(self.steerFn, origin, fallback)
		if ok and out ~= nil then
			return out, active == true
		end
	end

	if baseSteer then
		local ok, out = pcall(baseSteer, origin, fallback)
		if ok and out ~= nil then
			return out, false
		end
	end

	return fallback, false
end

function SilentAimBridge:step(targets: any, allowed: boolean)
	local locked = self.lockedFn and self.lockedFn() or false
	if not locked then
		return
	end

	if self.thinkFn then
		local ok, err = pcall(self.thinkFn, targets)
		if not ok then
			warn(("[silent_aim] think error: %s"):format(tostring(err)))
		end
	end

	if self.enableFn then
		local ok, err = pcall(self.enableFn, allowed)
		if not ok then
			warn(("[silent_aim] enable error: %s"):format(tostring(err)))
		end
	end
end

function SilentAimBridge:clear()
	self.steerFn = nil
	self.thinkFn = nil
	self.enableFn = nil
	self.lockedFn = nil
end

return SilentAimBridge
