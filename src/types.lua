--!strict

export type HookName =
	| "setSteer"
	| "onPop"
	| "hitList"
	| "onShot"
	| "onKill"
	| "onIdle"
	| "onLifecycle"
	| "onStatModify"

export type CleanupFn = () -> ()

export type ModifierPatch = { [string]: any }

export type ModifiersAdapter = {
	modify: (key: string, patch: ModifierPatch?) -> (),
}

export type TriggerState = {
	since: number?,
	delay: number,
	off: number?,
	wallbang: boolean,
	wallPierce: number,
	active: boolean,
}

export type EntityQueryAdapter = {
	contains: (self: EntityQueryAdapter, entity: unknown) -> boolean,
	findPlayer: (userId: number) -> unknown,
}

export type FrameSnapshot = {
	dt: number,
	now: number,
	camera: Camera?,
	viewportSize: Vector2,
	steerDelta: Vector2?,
}

export type PortContext = {
	localUserId: number?,
	modifiers: ModifiersAdapter?,
	entities: EntityQueryAdapter?,
	emitHook: (name: HookName, ...any) -> (),
}

export type DefsNode = {
	id: string,
	name: string,
	branch: string,
	family: string?,
	tier: number?,
	at: { number },
	prices: { number },
	levels: { unknown },
	mods: { { [string]: unknown } },
	requires: { string },
	either: { string }?,
	keys: { number }?,
	robux: boolean?,
	anchor: string?,
	minRank: number?,
	minPrestige: number?,
	build: string?,
	x: number?,
	y: number?,
}

return nil
