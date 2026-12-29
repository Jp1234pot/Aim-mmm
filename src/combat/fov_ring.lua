--!strict

export type PreferredInputAdapter = {
	getPreferredInput: () -> string,
}

export type AimTierSpec = {
	degrees: number,
}

export type FovRingConfig = {
	baseRing: number,
	bonusRing: number,
	locked: boolean,
	tier: AimTierSpec,
	ringScale: (degrees: number, inputKind: string, hunted: boolean) -> number,
	preferredInput: PreferredInputAdapter?,
}

export type FovRingState = {
	degrees: number,
	lastHitAt: number,
	windowSeconds: number,
	computeDegrees: (cfg: FovRingConfig) -> number,
}

local FovRing = {}

function FovRing.computeDegrees(cfg: FovRingConfig): number
	local rawDegrees = cfg.tier.degrees + cfg.bonusRing
	if cfg.locked then
		return cfg.ringScale(rawDegrees, "mouse", false)
	end
	local inputKind = cfg.preferredInput and cfg.preferredInput.getPreferredInput() or "mouse"
	return cfg.ringScale(rawDegrees, inputKind, false)
end

function FovRing.new(windowSeconds: number?): FovRingState
	return {
		degrees = 0,
		lastHitAt = -math.huge,
		windowSeconds = windowSeconds or 0.3,
		computeDegrees = FovRing.computeDegrees,
	}
end

return FovRing
