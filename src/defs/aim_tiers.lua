--!strict

export type AimTierSpec = {
	tier: number,
	zone: "BODY" | "HEAD" | "SNAP",
	mode: string,
	headPriority: boolean,
	visibleOnly: boolean,
	interval: number,
	turnRate: number,
	fovDegrees: number,
}

local AIM_TIERS: { [number]: AimTierSpec } = table.freeze({
	[1] = table.freeze({
		tier = 1,
		zone = "BODY",
		mode = "flick",
		headPriority = false,
		visibleOnly = true,
		interval = 0.05,
		turnRate = 60,
		fovDegrees = 12,
	}),
	[2] = table.freeze({
		tier = 2,
		zone = "HEAD",
		mode = "flick",
		headPriority = true,
		visibleOnly = true,
		interval = 0.035,
		turnRate = 85,
		fovDegrees = 16,
	}),
	[3] = table.freeze({
		tier = 3,
		zone = "SNAP",
		mode = "snap",
		headPriority = true,
		visibleOnly = true,
		interval = 0.035,
		turnRate = 85,
		fovDegrees = 30,
	}),
})

local KNOWN_MOD_KEYS = table.freeze({
	"aimbot",
	"triggerbot",
	"aimFov",
	"ragebot",
	"backtrack",
	"backtrackEcho",
	"wallhack",
	"thirdPerson",
	"bountyLock",
	"chams",
	"killChain",
	"reloadBlast",
	"splash",
	"hanging",
	"ricochet",
	"bhop",
	"airJumps",
})

local AimTiers = table.freeze({
	tiers = AIM_TIERS,
	modKeys = KNOWN_MOD_KEYS,
	get = function(tier: number): AimTierSpec?
		return AIM_TIERS[tier]
	end,
})

return AimTiersw
