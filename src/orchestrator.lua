--!strict

local Types = require("./types")

export type ToggleHandler = (enabled: any) -> ()

export type Orchestrator = {
	context: Types.PortContext,
	handlers: { [string]: ToggleHandler },
	state: { [string]: any },
	register: (self: Orchestrator, name: string, handler: ToggleHandler) -> (),
	set: (self: Orchestrator, name: string, value: any) -> (),
	get: (self: Orchestrator, name: string) -> any,
	clear: (self: Orchestrator) -> (),
}

local Orchestrator = {}
Orchestrator.__index = Orchestrator

function Orchestrator.new(context: Types.PortContext): Orchestrator
	return setmetatable({
		context = context,
		handlers = {},
		state = {},
	}, Orchestrator) :: any
end

function Orchestrator:register(name: string, handler: ToggleHandler)
	self.handlers[name] = handler
end

function Orchestrator:set(name: string, value: any)
	self.state[name] = value
	local fn = self.handlers[name]
	if fn then
		local ok, err = pcall(fn, value)
		if not ok then
			warn(("[orchestrator:%s] error: %s"):format(name, tostring(err)))
		end
	end
	self.context.emitHook("onLifecycle", ("toggle:%s"):format(name))
end

function Orchestrator:get(name: string): any
	return self.state[name]
end

function Orchestrator:clear()
	table.clear(self.state)
	self.context.emitHook("onLifecycle", "orchestrator:clear")
end

return Orchestrator
