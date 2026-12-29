--!strict

local Types = require("./types")

export type GroundedFn = () -> boolean
export type StepBoostFn = (state: unknown, now: number, grounded: boolean) -> number
export type ResetFn = (state: unknown) -> ()
export type FacingHook = (yawDeg: number) -> ()

export type MovementRuntime = {
	context: Types.PortContext,
	state: unknown,
	boost: number,
	facingYaw: number?,
	autoJumpFn: (() -> ())?,
	groundedFn: GroundedFn?,
	stepBoostFn: StepBoostFn?,
	resetFn: ResetFn?,
	setFacing: (self: MovementRuntime, yawDeg: number?) -> (),
	setAutoJump: (self: MovementRuntime, fn: (() -> ())?) -> (),
	onEvent: (self: MovementRuntime, kind: string, ...any) -> (),
	step: (self: MovementRuntime, dt: number, now: number) -> number,
	destroy: (self: MovementRuntime) -> (),
}

local Movement = {}
Movement.__index = Movement

function Movement.new(context: Types.PortContext, initialState: unknown?): MovementRuntime
	local self = setmetatable({
		context = context,
		state = initialState,
		boost = 0,
		facingYaw = nil,
		autoJumpFn = nil,
		groundedFn = nil,
		stepBoostFn = nil,
		resetFn = nil,
	}, Movement) :: any

	return self
end

function Movement:setFacing(yawDeg: number?)
	self.facingYaw = yawDeg
	self.context.emitHook("setSteer", yawDeg)
end

function Movement:setAutoJump(fn: (() -> ())?)
	self.autoJumpFn = fn
end

function Movement:onEvent(kind: string, ...: any)
	if kind == "Spawn" then
		if self.resetFn then
			local ok, err = pcall(self.resetFn, self.state)
			if not ok then
				warn(("[movement] reset error: %s"):format(tostring(err)))
			end
		end
		if self.boost ~= 0 then
			self.boost = 0
			if self.context.modifiers then
				self.context.modifiers.modify("Bhop", nil)
			end
		end
	elseif kind == "Jump" then
		local fn = self.autoJumpFn
		if fn then
			local ok, err = pcall(fn, ...)
			if not ok then
				warn(("[movement] autoJump error: %s"):format(tostring(err)))
			end
		end
	end
end

function Movement:step(_dt: number, now: number): number
	local grounded = self.groundedFn and self.groundedFn() or false
	local nextBoost = 0

	if self.stepBoostFn then
		local ok, result = pcall(self.stepBoostFn, self.state, now, grounded)
		if ok and type(result) == "number" then
			nextBoost = result
		elseif not ok then
			warn(("[movement] stepBoost error: %s"):format(tostring(result)))
		end
	end

	if nextBoost ~= self.boost then
		self.boost = nextBoost
		if self.context.modifiers then
			self.context.modifiers.modify("Bhop", nextBoost > 0 and { speedBoost = nextBoost } or nil)
		end
	end

	return self.boost
end

function Movement:destroy()
	self.autoJumpFn = nil
	self.facingYaw = nil
	if self.boost ~= 0 then
		self.boost = 0
		if self.context.modifiers then
			self.context.modifiers.modify("Bhop", nil)
		end
	end
	self.context.emitHook("onLifecycle", "movement:destroy")
end

return Movementq
