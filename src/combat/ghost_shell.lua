--!strict

export type GhostDeps = {
	bodies: any,
	hitbox: any,
	history: any,
	hideCFrame: CFrame?,
}

export type GhostShell = {
	hideCFrame: CFrame,
	bodies: any,
	hitbox: any,
	history: any,
}

local DEFAULT_HIDE_CFRAME = CFrame.new(0, -10000, 0)

local GhostShellMod = {}

function GhostShellMod.new(deps: GhostDeps): GhostShell
	return {
		hideCFrame = deps.hideCFrame or DEFAULT_HIDE_CFRAME,
		bodies = deps.bodies,
		hitbox = deps.hitbox,
		history = deps.history,
	}
end

return table.freeze(GhostShellMod)
