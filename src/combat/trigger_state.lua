--!strict

export type TriggerState = {
	since: number?,
	delay: number,
	off: number?,
	wallbang: boolean,
	wallPierce: number,
	active: boolean,
}

export type SlackTable = {
	[number]: number,
}

local DEFAULT_SLACK: SlackTable = table.freeze({
	1.5, 3, 0.65, 5, 0.06, 1.15, 3, 0.02, 60, 0.6, 6, 0.35, 70, 0.5,
})

local TriggerStateMod = {}

function TriggerStateMod.new(delay: number?, wallbang: boolean?, wallPierce: number?): TriggerState
	return {
		since = nil,
		delay = delay or 0,
		off = nil,
		wallbang = wallbang == true,
		wallPierce = wallPierce or 0,
		active = false,
	}
end

function TriggerStateMod.reset(state: TriggerState)
	state.since = nil
	state.off = nil
	state.active = false
end

function TriggerStateMod.walls(wallbang: boolean, wallPierce: number): number
	if wallbang then
		return math.huge
	end
	return wallPierce
end

function TriggerStateMod.holds(value: number, holdReach: number): number
	return math.min(value, holdReach)
end

function TriggerStateMod.turns(value: number, maxTurn: number): number
	return math.min(value, maxTurn)
end

function TriggerStateMod.slack(): SlackTable
	return DEFAULT_SLACK
end

return table.freeze(TriggerStateMod)
