--!strict

export type ChamsTarget = {
	entity: any,
	body: any,
	distance: number,
}

export type HighlightLike = {
	Name: string,
	FillColor: Color3,
	OutlineColor: Color3,
	FillTransparency: number,
	OutlineTransparency: number,
	DepthMode: Enum.HighlightDepthMode,
	Adornee: any,
	Enabled: boolean,
}

export type ChamsPoolAdapter = {
	acquire: (kind: "chams", key: any, parent: any?) -> HighlightLike?,
	clearKind: (kind: "chams") -> (),
}

export type ChamsController = {
	color: Color3,
	active: { [any]: boolean },
	lastSortAt: number,
	setColor: (self: ChamsController, color: Color3) -> (),
	nearer: (a: ChamsTarget, b: ChamsTarget) -> boolean,
	glow: (self: ChamsController, target: ChamsTarget, parent: any?) -> boolean,
	clear: (self: ChamsController) -> (),
}

local Chams = {}
Chams.__index = Chams

function Chams.new(pool: ChamsPoolAdapter, initialColor: Color3): ChamsController
	return setmetatable({
		_pool = pool,
		color = initialColor,
		active = {},
		lastSortAt = -math.huge,
	}, Chams) :: any
end

function Chams:setColor(color: Color3)
	self.color = color
end

function Chams.nearer(a: ChamsTarget, b: ChamsTarget): boolean
	return a.distance < b.distance
end

function Chams:glow(target: ChamsTarget, parent: any?): boolean
	local pool = (self :: any)._pool :: ChamsPoolAdapter
	local h = pool.acquire("chams", target.entity, parent)
	if h == nil then
		return false
	end

	self.active[target.entity] = true
	if h.Name ~= "Chams" then
		h.Name = "Chams"
	end
	if h.FillColor ~= self.color then
		h.FillColor = self.color
	end
	if h.OutlineColor ~= self.color then
		h.OutlineColor = self.color
	end
	if h.FillTransparency ~= 0.72 then
		h.FillTransparency = 0.72
	end
	if h.OutlineTransparency ~= 0 then
		h.OutlineTransparency = 0
	end
	if h.DepthMode ~= Enum.HighlightDepthMode.AlwaysOnTop then
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	end
	if h.Adornee ~= target.body then
		h.Adornee = target.body
	end
	if not h.Enabled then
		h.Enabled = true
	end

	return true
end

function Chams:clear()
	local pool = (self :: any)._pool :: ChamsPoolAdapter
	pool.clearKind("chams")
	table.clear(self.active)
	self.lastSortAt = -math.huge
end

return Chams
