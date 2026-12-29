--!strict

export type Candidate = {
	id: any,
	visible: boolean,
	key: any,
	offset: number,
	priority: number,
	[string]: any,
}

export type PickSelector = (candidates: { Candidate }, now: number) -> Candidate?

export type PickScorer = {
	selector: PickSelector?,
	setSelector: (self: PickScorer, fn: PickSelector?) -> (),
	pick: (self: PickScorer, candidates: { Candidate }, now: number) -> Candidate?,
}

local PickScorer = {}
PickScorer.__index = PickScorer

function PickScorer.new(selector: PickSelector?): PickScorer
	return setmetatable({
		selector = selector,
	}, PickScorer) :: any
end

function PickScorer:setSelector(fn: PickSelector?)
	self.selector = fn
end

function PickScorer:pick(candidates: { Candidate }, now: number): Candidate?
	local fn = self.selector
	if not fn then
		return nil
	end
	local ok, chosen = pcall(fn, candidates, now)
	if not ok then
		warn(("[pick_scorer] selector error: %s"):format(tostring(chosen)))
		return nil
	end
	return chosen
end

return PickScorer
