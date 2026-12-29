--!strict

export type AimTarget = {
	visible: boolean?,
	[string]: any,
}

export type AimTierRule = {
	steer: boolean?,
	head: boolean?,
}

export type SteerAdapters = {
	getTier: () -> number,
	getTarget: () -> AimTarget?,
	getTierRule: (tier: number) -> AimTierRule?,
	isWallLockActive: () -> boolean,
	pointAt: (target: AimTarget, head: boolean, wallLock: boolean) -> Vector3?,
}

local SteerSolver = {}

function SteerSolver.solve(origin: Vector3, adapters: SteerAdapters): Vector3?
	local tier = adapters.getTier()
	local target = adapters.getTarget()
	if tier <= 0 or target == nil then
		return nil
	end

	local wallLock = adapters.isWallLockActive()
	local rule = adapters.getTierRule(tier)
	if not rule or not rule.steer then
		return nil
	end
	if not (target.visible == true or wallLock) then
		return nil
	end

	local point = adapters.pointAt(target, rule.head == true, wallLock)
	if point == nil then
		return nil
	end

	local delta = point - origin
	if delta.Magnitude < 1e-6 then
		return nil
	end
	return delta.Unit
end

return table.freeze(SteerSolver)
