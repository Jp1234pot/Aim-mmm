--!strict

local Types = require("./types")

export type Listener = (...any) -> ()

export type HookBus = {
	on: (self: HookBus, name: Types.HookName, fn: Listener) -> Types.CleanupFn,
	emit: (self: HookBus, name: Types.HookName, ...any) -> (),
	clear: (self: HookBus, name: Types.HookName?) -> (),
}

local Hooks = {}
Hooks.__index = Hooks

function Hooks.new(): HookBus
	local self = {
		_listeners = {} :: { [Types.HookName]: { [number]: Listener? } },
	}
	return setmetatable(self, Hooks) :: any
end

function Hooks:on(name: Types.HookName, fn: Listener): Types.CleanupFn
	local bucket = self._listeners[name]
	if not bucket then
		bucket = {}
		self._listeners[name] = bucket
	end

	local index = #bucket + 1
	bucket[index] = fn

	local disconnected = false
	return function()
		if disconnected then
			return
		end
		disconnected = true
		bucket[index] = nil
	end
end

function Hooks:emit(name: Types.HookName, ...: any)
	local bucket = self._listeners[name]
	if not bucket then
		return
	end

	for _, fn in ipairs(bucket) do
		if fn then
			local ok, err = pcall(fn, ...)
			if not ok then
				warn(("[hooks:%s] listener error: %s"):format(name, tostring(err)))
			end
		end
	end
end

function Hooks:clear(name: Types.HookName?)
	if name then
		self._listeners[name] = nil
	else
		table.clear(self._listeners)
	end
end

return Hooks
