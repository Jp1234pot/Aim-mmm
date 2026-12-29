--!strict

export type DesyncEntry = {
	active: boolean,
	cframe: CFrame?,
	[string]: any,
}

export type DesyncState = {
	fallbackCFrame: CFrame,
	seconds: number,
	entries: { [any]: DesyncEntry },
	set: (self: DesyncState, key: any, entry: DesyncEntry?) -> (),
	get: (self: DesyncState, key: any) -> DesyncEntry?,
	clear: (self: DesyncState, onRemove: ((key: any, entry: DesyncEntry) -> ())?) -> (),
}

local DesyncStateMod = {}
DesyncStateMod.__index = DesyncStateMod

function DesyncStateMod.new(seconds: number?, fallbackCFrame: CFrame?): DesyncState
	return setmetatable({
		fallbackCFrame = fallbackCFrame or CFrame.new(0, -10000, 0),
		seconds = seconds or 0,
		entries = {},
	}, DesyncStateMod) :: any
end

function DesyncStateMod:set(key: any, entry: DesyncEntry?)
	self.entries[key] = entry
end

function DesyncStateMod:get(key: any): DesyncEntry?
	return self.entries[key]
end

function DesyncStateMod:clear(onRemove: ((key: any, entry: DesyncEntry) -> ())?)
	for key, entry in pairs(self.entries) do
		self.entries[key] = nil
		if onRemove then
			local ok, err = pcall(onRemove, key, entry)
			if not ok then
				warn(("[desync] clear error: %s"):format(tostring(err)))
			end
		end
	end
end

return DesyncStateMod
