--!strict

export type UnreliablePayload = {
	buf: any,
	variants: any,
}

export type SyncTarget = {
	apply_unreliable: (self: SyncTarget, buf: any, variants: any) -> (),
	step: (self: SyncTarget, dt: number) -> (),
}

export type UnreliableSync = {
	target: SyncTarget?,
	heartbeatFallbackSec: number,
	lastClock: number,
	setTarget: (self: UnreliableSync, target: SyncTarget?) -> (),
	onUnreliable: (self: UnreliableSync, payload: UnreliablePayload) -> (),
	onPreRender: (self: UnreliableSync, dt: number, now: number?) -> (),
	onHeartbeat: (self: UnreliableSync, dt: number, now: number?) -> (),
	reset: (self: UnreliableSync, now: number?) -> (),
}

local UnreliableSyncMod = {}
UnreliableSyncMod.__index = UnreliableSyncMod

function UnreliableSyncMod.new(heartbeatFallbackSec: number?, now: number?): UnreliableSync
	return setmetatable({
		target = nil,
		heartbeatFallbackSec = heartbeatFallbackSec or 0.25,
		lastClock = now or os.clock(),
	}, UnreliableSyncMod) :: any
end

function UnreliableSyncMod:setTarget(target: SyncTarget?)
	self.target = target
end

function UnreliableSyncMod:onUnreliable(payload: UnreliablePayload)
	local target = self.target
	if target == nil then
		return
	end
	target:apply_unreliable(payload.buf, payload.variants)
end

function UnreliableSyncMod:onPreRender(dt: number, now: number?)
	local ts = now or os.clock()
	self.lastClock = ts
	local target = self.target
	if target == nil then
		return
	end
	target:step(dt)
end

function UnreliableSyncMod:onHeartbeat(dt: number, now: number?)
	local ts = now or os.clock()
	if (ts - self.lastClock) < self.heartbeatFallbackSec then
		return
	end
	local target = self.target
	if target == nil then
		return
	end
	target:step(dt)
end

function UnreliableSyncMod:reset(now: number?)
	self.lastClock = now or os.clock()
end

return UnreliableSyncMod
