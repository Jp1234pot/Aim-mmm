--!strict

export type SubsystemSlot =
	| "Controller"
	| "Ecs"
	| "EndlessCards"
	| "Intent"
	| "Effects"
	| "DailyKitRules"
	| "Hitbox"
	| "Look"
	| "KitRules"
	| "PlaceRole"
	| "Replica"
	| "SettingsComponents"
	| "Settings"
	| "SettingsApplied"
	| "Quality"
	| "Runner"
	| "Stats"
	| "MatchComponents"
	| "Modes"
	| "NetworkClient"
	| "ClientVizComponents"
	| "Aimbot"
	| "Backtrack"
	| "BigHeads"
	| "Desync"
	| "Fakes"
	| "KitShots"
	| "Bhop"
	| "Bounty"
	| "Chams"
	| "HitboxOutline"
	| "Overlay"
	| "Ragebot"
	| "SilentAim"
	| "Targets"
	| "ThirdPerson"

export type ModuleRegistry = {
	slots: { [SubsystemSlot]: any },
	set: (self: ModuleRegistry, slot: SubsystemSlot, value: any) -> (),
	get: (self: ModuleRegistry, slot: SubsystemSlot) -> any,
	clear: (self: ModuleRegistry) -> (),
}

local ModuleRegistryMod = {}
ModuleRegistryMod.__index = ModuleRegistryMod

function ModuleRegistryMod.new(): ModuleRegistry
	return setmetatable({
		slots = {},
	}, ModuleRegistryMod) :: any
end

function ModuleRegistryMod:set(slot: SubsystemSlot, value: any)
	self.slots[slot] = value
end

function ModuleRegistryMod:get(slot: SubsystemSlot): any
	return self.slots[slot]
end

function ModuleRegistryMod:clear()
	table.clear(self.slots)
end

return ModuleRegistryMod
