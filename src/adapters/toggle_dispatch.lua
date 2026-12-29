--!strict

export type TriggerTierSpec = {
	chain: boolean,
}

export type ToggleTargets = {
	setTriggerChain: (enabled: boolean) -> (),
	setRagebot: (enabled: boolean, wallLock: boolean?) -> (),
	setWallhack: (level: number) -> (),
	setThirdPerson: (enabled: boolean) -> (),
	setChams: (enabled: boolean) -> (),
	setBhop: (enabled: boolean) -> (),
	setBacktrack: (seconds: number) -> (),
	setDesync: (seconds: number) -> (),
}

export type ToggleConfig = {
	triggerTiers: { TriggerTierSpec },
	desyncMovingSeconds: number,
	isMoving: () -> boolean,
}

local ToggleDispatch = {}

function ToggleDispatch.applyTrigger(level: number, cfg: ToggleConfig, targets: ToggleTargets)
	local tiers = cfg.triggerTiers
	local count = #tiers
	local chain = false
	if level > 0 and count > 0 then
		chain = tiers[math.clamp(level, 1, count)].chain == true
	end
	targets.setTriggerChain(chain)
end

function ToggleDispatch.applyDesync(seconds: number, cfg: ToggleConfig, targets: ToggleTargets)
	if cfg.isMoving() then
		targets.setDesync(cfg.desyncMovingSeconds)
	else
		targets.setDesync(seconds)
	end
end

function ToggleDispatch.bindMap(cfg: ToggleConfig, targets: ToggleTargets): { [string]: (value: any) -> () }
	return {
		trigger = function(level: number)
			ToggleDispatch.applyTrigger(level, cfg, targets)
		end,
		ragebot = function(enabled: boolean)
			targets.setRagebot(enabled)
		end,
		wallhack = function(level: number)
			targets.setWallhack(level)
		end,
		thirdPerson = function(enabled: boolean)
			targets.setThirdPerson(enabled)
		end,
		chams = function(enabled: boolean)
			targets.setChams(enabled)
		end,
		bhop = function(enabled: boolean)
			targets.setBhop(enabled)
		end,
		backtrack = function(seconds: number)
			targets.setBacktrack(seconds)
		end,
		desync = function(seconds: number)
			ToggleDispatch.applyDesync(seconds, cfg, targets)
		end,
	}
end

return table.freeze(ToggleDispatch)
