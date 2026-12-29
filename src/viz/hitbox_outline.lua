--!strict

export type BoxBounds = {
	x: number,
	y: number,
	w: number,
	h: number,
}

export type BoxAdapter = {
	ensureBox: (index: number, color: Color3, thickness: number) -> any,
	setBox: (box: any, bounds: BoxBounds, visible: boolean) -> (),
	destroyLayer: () -> (),
}

export type HitboxOutlineRuntime = {
	scales: { [string]: number },
	adapter: BoxAdapter,
	accumulator: number,
	color: Color3?,
	thickness: number?,
	setScale: (self: HitboxOutlineRuntime, zone: string, scale: number) -> (),
	step: (self: HitboxOutlineRuntime, dt: number, overlayHz: number, color: Color3, thickness: number, activeBounds: { BoxBounds }) -> (),
	reset: (self: HitboxOutlineRuntime) -> (),
}

local HitboxOutline = {}
HitboxOutline.__index = HitboxOutline

function HitboxOutline.new(adapter: BoxAdapter): HitboxOutlineRuntime
	return setmetatable({
		scales = {},
		adapter = adapter,
		accumulator = math.huge,
		color = nil,
		thickness = nil,
		_count = 0,
	}, HitboxOutline) :: any
end

function HitboxOutline:setScale(zone: string, scale: number)
	self.scales[zone] = scale
end

function HitboxOutline:step(
	dt: number,
	overlayHz: number,
	color: Color3,
	thickness: number,
	activeBounds: { BoxBounds }
)
	self.accumulator += dt
	if overlayHz > 0 and self.accumulator < (1 / overlayHz) then
		return
	end
	self.accumulator = 0

	local styleChanged = self.color ~= color or self.thickness ~= thickness
	self.color = color
	self.thickness = thickness

	local total = #activeBounds
	for i = 1, total do
		local box = self.adapter.ensureBox(i, color, thickness * 1.5)
		if styleChanged then
			self.adapter.ensureBox(i, color, thickness * 1.5)
		end
		self.adapter.setBox(box, activeBounds[i], true)
	end

	for i = total + 1, (self :: any)._count do
		local box = self.adapter.ensureBox(i, color, thickness * 1.5)
		self.adapter.setBox(box, { x = 0, y = 0, w = 0, h = 0 }, false)
	end

	(self :: any)._count = total
end

function HitboxOutline:reset()
	self.accumulator = math.huge
	self.color = nil
	self.thickness = nil
	;(self :: any)._count = 0
	self.adapter.destroyLayer()
end

return HitboxOutline
