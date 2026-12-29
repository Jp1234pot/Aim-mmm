--!strict

export type RagebotConfig = {
	enabled: boolean?,
	wallLock: boolean?,
}

export type RagebotRuntime = {
	enabled: boolean,
	wallLock: boolean,
	set: (self: RagebotRuntime, enabled: boolean, wallLock: boolean?) -> (),
	on: (self: RagebotRuntime) -> boolean,
	status: (self: RagebotRuntime) -> string?,
	think: (self: RagebotRuntime, dt: number, now: number, context: any?) -> (),
	idle: (self: RagebotRuntime) -> (),
}

local Ragebot = {}
Ragebot.__index = Ragebot

function Ragebot.new(cfg: RagebotConfig?): RagebotRuntime
	local c = cfg or {}
	return setmetatable({
		enabled = c.enabled == true,
		wallLock = c.wallLock == true,
	}, Ragebot) :: any
end

function Ragebot:set(enabled: boolean, wallLock: boolean?)
	self.enabled = enabled == true
	if wallLock ~= nil then
		self.wallLock = wallLock == true
	end
end

function Ragebot:on(): boolean
	return self.enabled
end

function Ragebot:status(): string?
	if not self.enabled then
		return nil
	end
	return self.wallLock and "360° · WALL-LOCK" or "360° · VISIBLE"
end

function Ragebot:think(_dt: number, _now: number, _context: any?)
	if not self.enabled then
		return
	end
end

function Ragebot:idle()
end

return Ragebot
