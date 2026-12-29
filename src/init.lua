--!strict

local Types = require("./types")
local Hooks = require("./hooks")
local Adapters = require("./adapters")

export type SuiteConfig = {
	localUserId: number?,
	modifiers: Types.ModifiersAdapter?,
	entities: Types.EntityQueryAdapter?,
}

export type SuiteRuntime = {
	context: Types.PortContext,
	hooks: Hooks.HookBus,
	steerFn: ((origin: unknown, target: unknown) -> (unknown, boolean))?,
	autoFlags: { [unknown]: boolean },
	autoShoot: boolean,
	setSteer: (self: SuiteRuntime, fn: ((origin: unknown, target: unknown) -> (unknown, boolean))?) -> (),
	steer: (self: SuiteRuntime, origin: unknown, target: unknown) -> (unknown, boolean),
	setAuto: (self: SuiteRuntime, key: unknown, enabled: boolean) -> (),
	auto: (self: SuiteRuntime) -> boolean,
	destroy: (self: SuiteRuntime) -> (),
}

local Suite = {}
Suite.__index = Suite

function Suite.new(config: SuiteConfig?): SuiteRuntime
	local cfg = config or {}
	local hookBus = Hooks.new()
	local modifiers = cfg.modifiers or Adapters.defaultModifiers()
	local entities = cfg.entities or Adapters.defaultEntities()

	local runtime: SuiteRuntime
	local context: Types.PortContext = {
		localUserId = cfg.localUserId,
		modifiers = modifiers,
		entities = entities,
		emitHook = function(name: Types.HookName, ...: any)
			hookBus:emit(name, ...)
		end,
	}

	runtime = setmetatable({
		context = context,
		hooks = hookBus,
		steerFn = nil,
		autoFlags = {},
		autoShoot = false,
	}, Suite) :: any

	return runtime
end

function Suite:setSteer(fn: ((origin: unknown, target: unknown) -> (unknown, boolean))?)
	self.steerFn = fn
	self.hooks:emit("setSteer", fn)
end

function Suite:steer(origin: unknown, target: unknown): (unknown, boolean)
	local fn = self.steerFn
	if fn == nil then
		return target, false
	end
	local out, ok = fn(origin, target)
	return out, ok == true
end

function Suite:setAuto(key: unknown, enabled: boolean)
	self.autoFlags[key] = enabled and true or nil
end

function Suite:auto(): boolean
	return self.autoShoot == true
end

function Suite:destroy()
	self.steerFn = nil
	self.autoShoot = false
	table.clear(self.autoFlags)
	self.hooks:emit("onLifecycle", "destroy")
	self.hooks:clear()
end

return Suite
