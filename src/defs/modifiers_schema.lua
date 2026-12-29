--!strict

export type ModOp = "mul" | "max" | "any" | "add"

export type ModSpec = {
	base: number | boolean,
	op: ModOp,
}

export type ModValue = number | boolean

local MODIFIERS: { [string]: ModSpec } = table.freeze({
	damage = table.freeze({ base = 1, op = "mul" }),
	fireRate = table.freeze({ base = 1, op = "mul" }),
	recoil = table.freeze({ base = 1, op = "mul" }),
	spread = table.freeze({ base = 1, op = "mul" }),
	reloadSpeed = table.freeze({ base = 1, op = "mul" }),
	magazine = table.freeze({ base = 1, op = "mul" }),
	headScale = table.freeze({ base = 1, op = "max" }),
	bodyScale = table.freeze({ base = 1, op = "max" }),
	infiniteAmmo = table.freeze({ base = false, op = "any" }),
	wallbang = table.freeze({ base = false, op = "any" }),
	moveSpeed = table.freeze({ base = 1, op = "mul" }),
	fov = table.freeze({ base = 0, op = "add" }),
	aimbot = table.freeze({ base = 0, op = "max" }),
	wallhack = table.freeze({ base = 0, op = "max" }),
	triggerbot = table.freeze({ base = 0, op = "max" }),
	ragebot = table.freeze({ base = false, op = "any" }),
	chams = table.freeze({ base = false, op = "any" }),
	aimFov = table.freeze({ base = 0, op = "add" }),
	bhop = table.freeze({ base = false, op = "any" }),
	lifesteal = table.freeze({ base = 0, op = "add" }),
	aimTime = table.freeze({ base = 1, op = "mul" }),
	aimFree = table.freeze({ base = false, op = "any" }),
	autoReload = table.freeze({ base = false, op = "any" }),
	pierce = table.freeze({ base = 0, op = "max" }),
	killChain = table.freeze({ base = 0, op = "max" }),
	split = table.freeze({ base = 0, op = "max" }),
	splitShare = table.freeze({ base = 0, op = "max" }),
	arcs = table.freeze({ base = 0, op = "max" }),
	arcDamage = table.freeze({ base = 0, op = "max" }),
	arcReach = table.freeze({ base = 0, op = "max" }),
	heatSiphon = table.freeze({ base = 0, op = "max" }),
	detonate = table.freeze({ base = 0, op = "max" }),
	vortex = table.freeze({ base = 0, op = "max" }),
	livewire = table.freeze({ base = 0, op = "max" }),
	sparks = table.freeze({ base = 0, op = "max" }),
	warhead = table.freeze({ base = 0, op = "max" }),
	critical = table.freeze({ base = 0, op = "max" }),
	airJumps = table.freeze({ base = 0, op = "max" }),
	gravity = table.freeze({ base = 1, op = "mul" }),
	killRush = table.freeze({ base = 0, op = "max" }),
	overheal = table.freeze({ base = 0, op = "max" }),
	lastStand = table.freeze({ base = false, op = "any" }),
	ultExtend = table.freeze({ base = 0, op = "add" }),
	bountyLock = table.freeze({ base = false, op = "any" }),
	silentAim = table.freeze({ base = 0, op = "max" }),
	killAura = table.freeze({ base = 0, op = "max" }),
	magicBullet = table.freeze({ base = 0, op = "max" }),
	botMagnet = table.freeze({ base = 0, op = "max" }),
	paidBoost = table.freeze({ base = 1, op = "max" }),
	wallPierce = table.freeze({ base = 0, op = "max" }),
	wallLock = table.freeze({ base = false, op = "any" }),
	cloak = table.freeze({ base = 0, op = "max" }),
	reloadBlast = table.freeze({ base = 0, op = "max" }),
	splash = table.freeze({ base = 0, op = "max" }),
	nuke = table.freeze({ base = 0, op = "max" }),
	noclip = table.freeze({ base = false, op = "any" }),
	blinkReach = table.freeze({ base = 0, op = "max" }),
	swapReach = table.freeze({ base = 0, op = "max" }),
	blinkBonus = table.freeze({ base = 0, op = "max" }),
	knives = table.freeze({ base = 0, op = "max" }),
	echoes = table.freeze({ base = 0, op = "max" }),
	warp = table.freeze({ base = 0, op = "max" }),
	anchor = table.freeze({ base = 0, op = "max" }),
	saveState = table.freeze({ base = 0, op = "max" }),
	hopSkip = table.freeze({ base = 0, op = "max" }),
	phantom = table.freeze({ base = 0, op = "max" }),
	moveCooldown = table.freeze({ base = 1, op = "mul" }),
	configLeak = table.freeze({ base = 0, op = "max" }),
	hanging = table.freeze({ base = 0, op = "max" }),
	rewind = table.freeze({ base = 0, op = "max" }),
	configSteal = table.freeze({ base = 0, op = "max" }),
	backtrack = table.freeze({ base = 0, op = "max" }),
	sniffer = table.freeze({ base = 0, op = "max" }),
	ricochet = table.freeze({ base = 0, op = "max" }),
	desync = table.freeze({ base = 0, op = "max" }),
	ransom = table.freeze({ base = 0, op = "max" }),
	backtrackEcho = table.freeze({ base = 0, op = "max" }),
	snifferRate = table.freeze({ base = 0, op = "max" }),
	snifferEscape = table.freeze({ base = 0, op = "max" }),
})

local ModifiersSchema = {}

function ModifiersSchema.get(key: string): ModSpec?
	return MODIFIERS[key]
end

function ModifiersSchema.combine(key: string, current: ModValue, patch: ModValue): ModValue
	local spec = MODIFIERS[key]
	if not spec then
		return patch
	end

	if spec.op == "any" then
		return (current == true) or (patch == true)
	end

	local a = (type(current) == "number") and (current :: number) or 0
	local b = (type(patch) == "number") and (patch :: number) or 0

	if spec.op == "mul" then
		return a * b
	elseif spec.op == "add" then
		return a + b
	else
		return math.max(a, b)
	end
end

return table.freeze({
	specs = MODIFIERS,
	get = ModifiersSchema.get,
	combine = ModifiersSchema.combine,
})
