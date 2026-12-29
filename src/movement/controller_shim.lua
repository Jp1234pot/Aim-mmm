--!strict

export type MovementStepper = {
	step: (self: MovementStepper) -> (),
}

export type ControllerShim = {
	started: boolean,
	lastEncoded: any,
	stepper: MovementStepper?,
	isCharacterAlive: () -> boolean,
	encodeState: (state: any) -> any,
	emitMoveState: (encoded: any) -> (),
	startOnce: (self: ControllerShim, onCharacter: (() -> ())?) -> boolean,
	onRenderStep: (self: ControllerShim, state: any, onPostStep: ((state: any) -> ())?) -> (),
	onHeartbeat: (self: ControllerShim) -> (),
	reset: (self: ControllerShim) -> (),
}

local ControllerShimMod = {}
ControllerShimMod.__index = ControllerShimMod

function ControllerShimMod.new(
	encodeState: (state: any) -> any,
	emitMoveState: (encoded: any) -> (),
	isCharacterAlive: (() -> boolean)?
): ControllerShim
	return setmetatable({
		started = false,
		lastEncoded = nil,
		stepper = nil,
		isCharacterAlive = isCharacterAlive or function()
			return true
		end,
		encodeState = encodeState,
		emitMoveState = emitMoveState,
	}, ControllerShimMod) :: any
end

function ControllerShimMod:startOnce(onCharacter: (() -> ())?): boolean
	if self.started then
		return false
	end
	self.started = true
	if onCharacter then
		onCharacter()
	end
	return true
end

function ControllerShimMod:onRenderStep(state: any, onPostStep: ((state: any) -> ())?)
	if onPostStep then
		onPostStep(state)
	end
	local encoded = self.encodeState(state)
	if encoded ~= self.lastEncoded then
		self.lastEncoded = encoded
		self.emitMoveState(encoded)
	end
end

function ControllerShimMod:onHeartbeat()
	local stepper = self.stepper
	if stepper and self.isCharacterAlive() then
		stepper:step()
	end
end

function ControllerShimMod:reset()
	self.started = false
	self.lastEncoded = nil
	self.stepper = nil
end

return ControllerShimMod
