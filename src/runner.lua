--!strict

export type Entry = {
	node: string,
	[string]: any,
}

export type RunnerContext = {
	world: any,
	entity: any,
	player: any,
}

export type LevelFn = (state: any, node: string) -> number

export type RunnerHandle = {
	update: (self: RunnerHandle, state: any) -> (),
	stop: (self: RunnerHandle) -> (),
}

type ActiveRecord = {
	level: number,
	cleanup: (() -> ())?,
}

local Runner = {}

function Runner.new(
	kind: string,
	entries: { Entry },
	ctx: RunnerContext,
	getLevel: LevelFn
): RunnerHandle
	local active: { [Entry]: ActiveRecord } = {}

	return {
		update = function(_self: RunnerHandle, state: any)
			for _, entry in ipairs(entries) do
				local fn = entry[kind]
				local nextLevel = getLevel(state, entry.node)
				local current = active[entry]
				local currentLevel = current and current.level or 0

				if fn == nil or currentLevel == nextLevel then
					continue
				end

				local prev = active[entry]
				active[entry] = nil
				if prev and prev.cleanup then
					local ok, err = pcall(prev.cleanup)
					if not ok then
						warn(("[Cheats] %s %s cleanup: %s"):format(entry.node, kind, tostring(err)))
					end
				end

				if nextLevel <= 0 then
					continue
				end

				local payload = {
					world = ctx.world,
					entity = ctx.entity,
					player = ctx.player,
					level = nextLevel,
				}
				local ok, result = pcall(fn, payload)
				if not ok then
					warn(("[Cheats] %s %s: %s"):format(entry.node, kind, tostring(result)))
				end

				active[entry] = {
					level = nextLevel,
					cleanup = (ok and type(result) == "function") and result or nil,
				}
			end
		end,

		stop = function(_self: RunnerHandle)
			for _, entry in ipairs(entries) do
				local prev = active[entry]
				active[entry] = nil
				if prev and prev.cleanup then
					local ok, err = pcall(prev.cleanup)
					if not ok then
						warn(("[Cheats] %s %s cleanup: %s"):format(entry.node, kind, tostring(err)))
					end
				end
			end
		end,
	}
end

return table.freeze(Runner)
