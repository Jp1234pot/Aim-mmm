--!strict

local Types = require("./types")

local Adapters = {}

function Adapters.defaultModifiers(): Types.ModifiersAdapter
	local active: { [string]: Types.ModifierPatch? } = {}

	return {
		modify = function(key: string, patch: Types.ModifierPatch?)
			if patch == nil then
				active[key] = nil
			else
				active[key] = patch
			end
		end,
	}
end

function Adapters.defaultEntities(): Types.EntityQueryAdapter
	local tracked: { [unknown]: boolean } = {}
	local byUserId: { [number]: unknown } = {}

	local adapter: Types.EntityQueryAdapter = {
		contains = function(_self: Types.EntityQueryAdapter, entity: unknown): boolean
			return tracked[entity] == true
		end,
		findPlayer = function(userId: number): unknown
			return byUserId[userId]
		end,
	}

	return adapter
end

return Adapters
