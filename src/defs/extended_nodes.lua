--!strict

export type ExtendedNodeSpec = {
	id: string,
	name: string,
	branch: string,
	family: string?,
	tier: number?,
	requires: { string }?,
	anchor: string?,
	keys: { number }?,
	robux: number?,
	product: string?,
	keep: { robux: number, product: string }?,
	levels: { string }?,
	mods: { { [string]: any } }?,
	hack: { [string]: any }?,
	move: { [string]: any }?,
}

local EXTENDED_NODES: { [string]: ExtendedNodeSpec } = table.freeze({
	greenbots = table.freeze({
		id = "greenbots",
		name = "Green Bounties",
		branch = "WALLHACK & BOUNTY",
		family = "valuebots",
		tier = 1,
		requires = table.freeze({ "wallhack" }),
		levels = table.freeze({ "Green bounties, ×2" }),
		mods = table.freeze({ table.freeze({}) }),
	}),
	wallhack2 = table.freeze({
		id = "wallhack2",
		name = "Wallhack II",
		branch = "WALLHACK & BOUNTY",
		family = "wallhack",
		tier = 2,
		requires = table.freeze({ "wallhack" }),
		levels = table.freeze({ "Full-map ESP, names and health" }),
		mods = table.freeze({ table.freeze({ wallhack = 2 }) }),
	}),
	thirdperson = table.freeze({
		id = "thirdperson",
		name = "Third-Person View",
		branch = "WALLHACK & BOUNTY",
		requires = table.freeze({ "wallhack" }),
		levels = table.freeze({ "Over-the-shoulder third-person camera" }),
		mods = table.freeze({ table.freeze({ thirdPerson = true }) }),
	}),
	bountylock = table.freeze({
		id = "bountylock",
		name = "Bounty Lock",
		branch = "WALLHACK & BOUNTY",
		requires = table.freeze({ "hitlist", "aimbot2" }),
		levels = table.freeze({ "Aimbot prefers value targets" }),
		mods = table.freeze({ table.freeze({ bountyLock = true }) }),
	}),
	redbots = table.freeze({
		id = "redbots",
		name = "Red Bounties",
		branch = "WALLHACK & BOUNTY",
		family = "valuebots",
		tier = 2,
		requires = table.freeze({ "greenbots" }),
		levels = table.freeze({ "Red bounties, ×4" }),
		mods = table.freeze({ table.freeze({}) }),
	}),
	chams = table.freeze({
		id = "chams",
		name = "Chams",
		branch = "WALLHACK & BOUNTY",
		requires = table.freeze({ "wallhack2" }),
		levels = table.freeze({ "Enemies glow through walls" }),
		mods = table.freeze({ table.freeze({ chams = true }) }),
	}),
	noclipblink = table.freeze({
		id = "noclipblink",
		name = "Noclip Blink",
		branch = "MOVEMENT & SURVIVAL",
		anchor = "teleport",
		keys = table.freeze({ 12 }),
		levels = table.freeze({ "Teleport through walls" }),
		mods = table.freeze({ table.freeze({ noclip = true }) }),
	}),
	ctrlz = table.freeze({
		id = "ctrlz",
		name = "Ctrl+Z",
		branch = "MOVEMENT & SURVIVAL",
		anchor = "laststand",
		keys = table.freeze({ 45 }),
		levels = table.freeze({ "Rewind 3 s on a lethal hit, once a life" }),
		mods = table.freeze({ table.freeze({ rewind = 3 }) }),
	}),
	desync = table.freeze({
		id = "desync",
		name = "Desync",
		branch = "MOVEMENT & SURVIVAL",
		requires = table.freeze({ "killrush" }),
		levels = table.freeze({
			"Your hitbox lags 0.25 s behind while moving",
			"Your hitbox lags 0.4 s behind while moving",
			"Your hitbox lags 0.55 s behind while moving",
		}),
		mods = table.freeze({
			table.freeze({ desync = 0.25 }),
			table.freeze({ desync = 0.4 }),
			table.freeze({ desync = 0.55 }),
		}),
	}),
	injector = table.freeze({
		id = "injector",
		name = "Hack Injector",
		branch = "HACKS",
		requires = table.freeze({ "aimbot" }),
		levels = table.freeze({ "The HACK button" }),
		mods = table.freeze({ table.freeze({}) }),
	}),
	spinbot = table.freeze({
		id = "spinbot",
		name = "Spinbot",
		branch = "HACKS",
		family = "spinbot",
		tier = 1,
		requires = table.freeze({ "injector" }),
		levels = table.freeze({ "5 kills to charge, 4 s" }),
		mods = table.freeze({ table.freeze({}) }),
		hack = table.freeze({ kills = 5, seconds = 4 }),
	}),
	lagswitch = table.freeze({
		id = "lagswitch",
		name = "Lag Switch",
		branch = "HACKS",
		family = "lagswitch",
		tier = 1,
		requires = table.freeze({ "injector" }),
		mods = table.freeze({ table.freeze({}) }),
	}),
	fly = table.freeze({
		id = "fly",
		name = "Fly Mode",
		branch = "PAID CLIENT",
		family = "move",
		tier = 3,
		anchor = "godclient",
		robux = 99,
		product = "CheatFly",
		levels = table.freeze({ "4 s of flight, 12 s cooldown" }),
		mods = table.freeze({ table.freeze({}) }),
		move = table.freeze({ cooldown = 12, distance = 40, style = "fly", seconds = 4 }),
	}),
	magicbullet = table.freeze({
		id = "magicbullet",
		name = "Magic Bullet",
		branch = "PAID CLIENT",
		anchor = "silentaim",
		robux = 129,
		product = "CheatMagicBullet",
		levels = table.freeze({ "First shot per magazine pierces every enemy" }),
		mods = table.freeze({ table.freeze({ magicBullet = 1 }) }),
	}),
	botmagnet = table.freeze({
		id = "botmagnet",
		name = "Bot Magnet",
		branch = "PAID CLIENT",
		anchor = "killaura",
		robux = 79,
		product = "CheatBotMagnet",
		keep = table.freeze({ robux = 49, product = "KeepBotMagnet" }),
		levels = table.freeze({ "Bounty enemies pulled toward you" }),
		mods = table.freeze({ table.freeze({ botMagnet = 6 }) }),
	}),
	godclient = table.freeze({
		id = "godclient",
		name = "GOD CLIENT",
		branch = "PAID CLIENT",
		robux = 349,
		product = "CheatGodClient",
		keep = table.freeze({ robux = 229, product = "KeepGodClient" }),
		levels = table.freeze({ "+50% fire rate, infinite magazine, +25% to every paid cheat" }),
		mods = table.freeze({
			table.freeze({ paidBoost = 1.25, fireRate = 1.5, infiniteAmmo = true }),
		}),
	}),
})

local ExtendedNodes = {}

function ExtendedNodes.get(id: string): ExtendedNodeSpec?
	return EXTENDED_NODES[id]
end

function ExtendedNodes.validatePlacement(
	id: string,
	ring: number,
	lane: number,
	maxRings: number,
	maxLanes: number
): (boolean, string?)
	if ring < 1 or ring > maxRings then
		return false, ("%s : ring 1 to %d"):format(id, maxRings)
	end
	if math.abs(lane) > maxLanes then
		return false, ("%s : lane -%d to %d"):format(id, maxLanes, maxLanes)
	end
	return true, nil
end

return table.freeze({
	nodes = EXTENDED_NODES,
	get = ExtendedNodes.get,
	validatePlacement = ExtendedNodes.validatePlacement,
})
