--!strict

export type ViewportLayer = {
	frame: Frame,
	pruneStale: (entries: { [Instance]: any }) -> (),
	destroy: (self: ViewportLayer) -> (),
}

local ViewportLayerMod = {}
ViewportLayerMod.__index = ViewportLayerMod

function ViewportLayerMod.new(parent: Instance): ViewportLayer
	local frame = Instance.new("Frame")
	frame.Name = "Viewport"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = false
	frame.Parent = parent

	return setmetatable({
		frame = frame,
	}, ViewportLayerMod) :: any
end

function ViewportLayerMod.pruneStale(entries: { [Instance]: any })
	for inst in pairs(entries) do
		if inst.Parent == nil then
			entries[inst] = nil
		end
	end
end

function ViewportLayerMod:destroy()
	self.frame:Destroy()
end

return ViewportLayerMod
