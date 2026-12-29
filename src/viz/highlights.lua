--!strict

export type PoolKind = "bounty" | "chams"

export type HighlightAdapter = {
	create: () -> any,
	destroy: (inst: any) -> (),
	setParent: (inst: any, parent: any) -> (),
	getParent: (inst: any) -> any,
}

export type HighlightsPool = {
	cap: number,
	counts: { bounty: number, chams: number },
	buckets: { bounty: { [any]: any }, chams: { [any]: any } },
	acquire: (self: HighlightsPool, kind: PoolKind, key: any, parent: any) -> any?,
	release: (self: HighlightsPool, kind: PoolKind, key: any) -> (),
	sweep: (self: HighlightsPool, isValid: (key: any) -> boolean) -> (),
	budgetForChams: (self: HighlightsPool, qualityCap: number) -> number,
	clear: (self: HighlightsPool) -> (),
}

local Highlights = {}
Highlights.__index = Highlights

local DEFAULT_ADAPTER: HighlightAdapter = {
	create = function()
		return Instance.new("Highlight")
	end,
	destroy = function(inst)
		if typeof(inst) == "Instance" then
			inst:Destroy()
		end
	end,
	setParent = function(inst, parent)
		if typeof(inst) == "Instance" then
			inst.Parent = parent
		end
	end,
	getParent = function(inst)
		if typeof(inst) == "Instance" then
			return inst.Parent
		end
		return nil
	end,
}

function Highlights.new(cap: number?, adapter: HighlightAdapter?): HighlightsPool
	local poolCap = cap or 24
	local impl = adapter or DEFAULT_ADAPTER

	local self = setmetatable({
		_impl = impl,
		_spares = {} :: { any },
		cap = poolCap,
		counts = { bounty = 0, chams = 0 },
		buckets = { bounty = {}, chams = {} },
	}, Highlights) :: any

	return self
end

function Highlights:_total(): number
	return self.counts.bounty + self.counts.chams
end

function Highlights:_popSpare(): any
	local spares = self._spares :: { any }
	while #spares > 0 do
		local inst = table.remove(spares)
		if inst ~= nil and self._impl.getParent(inst) ~= nil then
			return inst
		end
	end
	return self._impl.create()
end

function Highlights:acquire(kind: PoolKind, key: any, parent: any): any?
	local bucket = self.buckets[kind]
	local existing = bucket[key]
	if existing ~= nil then
		self._impl.setParent(existing, parent)
		return existing
	end

	if self:_total() >= self.cap then
		if kind == "bounty" then
			for chamKey, chamInst in pairs(self.buckets.chams) do
				self:release("chams", chamKey)
				self._impl.setParent(chamInst, nil)
				break
			end
		end
		if self:_total() >= self.cap then
			return nil
		end
	end

	local inst = self:_popSpare()
	bucket[key] = inst
	self.counts[kind] += 1
	self._impl.setParent(inst, parent)
	return inst
end

function Highlights:release(kind: PoolKind, key: any)
	local bucket = self.buckets[kind]
	local inst = bucket[key]
	if inst == nil then
		return
	end
	bucket[key] = nil
	self.counts[kind] = math.max(0, self.counts[kind] - 1)
	self._impl.setParent(inst, nil)
	table.insert(self._spares, inst)
end

function Highlights:sweep(isValid: (key: any) -> boolean)
	for _, kind in ipairs({ "bounty", "chams" } :: { PoolKind }) do
		local bucket = self.buckets[kind]
		for key in pairs(bucket) do
			if not isValid(key) then
				self:release(kind, key)
			end
		end
	end
end

function Highlights:budgetForChams(qualityCap: number): number
	local remaining = math.max(0, self.cap - self.counts.bounty)
	return math.min(qualityCap, remaining)
end

function Highlights:clear()
	for _, kind in ipairs({ "bounty", "chams" } :: { PoolKind }) do
		for key in pairs(self.buckets[kind]) do
			self:release(kind, key)
		end
	end
	for _, inst in ipairs(self._spares) do
		self._impl.destroy(inst)
	end
	table.clear(self._spares)
end

return Highlights
