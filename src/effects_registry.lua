--!strict

export type ModuleEntry = {
	name: string,
	node: string,
	module: any,
}

export type EffectsRegistry = {
	entries: { ModuleEntry },
	byNode: { [string]: ModuleEntry },
	loadFrom: (self: EffectsRegistry, container: Instance, hasNode: (node: string) -> boolean) -> { ModuleEntry },
	getByNode: (self: EffectsRegistry, node: string) -> ModuleEntry?,
	clear: (self: EffectsRegistry) -> (),
}

local EffectsRegistry = {}
EffectsRegistry.__index = EffectsRegistry

function EffectsRegistry.new(): EffectsRegistry
	return setmetatable({
		entries = {},
		byNode = {},
	}, EffectsRegistry) :: any
end

function EffectsRegistry:loadFrom(container: Instance, hasNode: (node: string) -> boolean): { ModuleEntry }
	table.clear(self.entries)
	table.clear(self.byNode)

	local children = container:GetChildren()
	table.sort(children, function(a: Instance, b: Instance): boolean
		return a.Name < b.Name
	end)

	for _, child in ipairs(children) do
		if not child:IsA("ModuleScript") then
			continue
		end

		local ok, mod = pcall(require, child :: ModuleScript)
		if not ok or type(mod) ~= "table" then
			continue
		end

		local nodeName = (mod :: any).node
		if type(nodeName) == "string" and hasNode(nodeName) then
			local entry: ModuleEntry = {
				name = child.Name,
				node = nodeName,
				module = mod,
			}
			table.insert(self.entries, entry)
			self.byNode[nodeName] = entry
		end
	end

	return self.entries
end

function EffectsRegistry:getByNode(node: string): ModuleEntry?
	return self.byNode[node]
end

function EffectsRegistry:clear()
	table.clear(self.entries)
	table.clear(self.byNode)
end

return EffectsRegistry
