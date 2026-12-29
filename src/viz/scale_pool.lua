--!strict

export type CopyEntry = {
	copies: { any },
}

export type DestroyFn = (inst: any) -> ()

export type ScalePool = {
	entries: { [any]: CopyEntry },
	scaleValue: number,
	set: (self: ScalePool, nextScale: number) -> (),
	scale: (self: ScalePool) -> number,
	clear: (self: ScalePool) -> (),
}

local ScalePoolMod = {}
ScalePoolMod.__index = ScalePoolMod

local function defaultDestroy(inst: any)
	if typeof(inst) == "Instance" then
		inst:Destroy()
	end
end

function ScalePoolMod.new(initialScale: number?, destroyFn: DestroyFn?): ScalePool
	return setmetatable({
		_destroy = destroyFn or defaultDestroy,
		entries = {},
		scaleValue = initialScale or 1,
	}, ScalePoolMod) :: any
end

function ScalePoolMod:clear()
	local destroy = (self :: any)._destroy :: DestroyFn
	for key, entry in pairs(self.entries) do
		self.entries[key] = nil
		for _, copy in ipairs(entry.copies) do
			destroy(copy)
		end
	end
end

function ScalePoolMod:set(nextScale: number)
	if nextScale ~= self.scaleValue then
		self.scaleValue = nextScale
		self:clear()
	end
end

function ScalePoolMod:scale(): number
	return self.scaleValue
end

return ScalePoolMod
