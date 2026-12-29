--!strict

local Types = require("./types")

export type ModePredicate = () -> boolean
export type TaggedQuery = (tag: string) -> { any }

export type TargetsAdapter = {
	context: Types.PortContext,
	isPvpCombat: ModePredicate,
	getTagged: TaggedQuery,
	tracked: { [any]: boolean },
	syncTagged: (self: TargetsAdapter, tag: string) -> { any },
	isTracked: (self: TargetsAdapter, entity: any) -> boolean,
	clear: (self: TargetsAdapter) -> (),
}

local Targets = {}
Targets.__index = Targets

function Targets.new(
	context: Types.PortContext,
	isPvpCombat: ModePredicate?,
	getTagged: TaggedQuery?
): TargetsAdapter
	return setmetatable({
		context = context,
		isPvpCombat = isPvpCombat or function()
			return true
		end,
		getTagged = getTagged or function(_tag: string)
			return {}
		end,
		tracked = {},
	}, Targets) :: any
end

function Targets:syncTagged(tag: string): { any }
	table.clear(self.tracked)
	local items = self.getTagged(tag)
	for _, item in ipairs(items) do
		self.tracked[item] = true
	end
	return items
end

function Targets:isTracked(entity: any): boolean
	return self.tracked[entity] == true
end

function Targets:clear()
	table.clear(self.tracked)
end

return Targets
