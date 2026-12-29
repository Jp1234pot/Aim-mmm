--!strict

export type TargetSnapshot = {
	entity: any,
	aim: Vector3,
	distance: number,
	health: number,
	maxHealth: number,
	gun: string?,
}

export type WallhackOverlayAdapter = {
	arrow: (pos: Vector2, dir: Vector2, color: Color3, sides: number, size: number, alpha: number, z: number) -> (),
	text: (label: string, pos: Vector2, anchor: Vector2, color: Color3, size: number, alpha: number, z: number) -> (),
	infoColor: () -> Color3,
	quietColor: Color3,
}

type TrailEntry = {
	ghost: number,
	ghostAt: number,
	health: number,
}

type TextEntry = {
	held: boolean,
	tier: number,
	meters: number,
	health: number,
	gun: string?,
	text: string,
}

local TIERS = {
	"BOXES · 20M",
	"FULL MAP · NAMES · HEALTH",
}

local CENTER_ANCHOR = Vector2.new(0.5, 0.5)

local Wallhack = {}
Wallhack.__index = Wallhack

function Wallhack.new(overlay: WallhackOverlayAdapter)
	return setmetatable({
		_overlay = overlay,
		_tier = 0,
		_trails = {} :: { [any]: TrailEntry },
		_textCache = {} :: { [any]: TextEntry },
		_meterCache = {} :: { [number]: string },
	}, Wallhack)
end

function Wallhack:set(tier: number)
	self._tier = tier
	if tier <= 0 then
		table.clear(self._trails)
		table.clear(self._textCache)
	end
end

function Wallhack:on(): boolean
	return self._tier > 0
end

function Wallhack:status(): string?
	if self._tier <= 0 then
		return nil
	end
	return TIERS[math.clamp(self._tier, 1, #TIERS)]
end

function Wallhack:under(target: TargetSnapshot, held: boolean): string
	local meters = math.floor(target.distance * 0.28)
	local health = held and math.ceil(target.health) or 0
	local gun = target.gun
	local cached = self._textCache[target.entity]

	if
		cached
		and cached.held == held
		and cached.tier == self._tier
		and cached.meters == meters
		and cached.health == health
		and cached.gun == gun
	then
		return cached.text
	end

	local label: string
	if held then
		label = ("%d HP"):format(health)
			.. (self._tier < 2 and "" or (" · %dm"):format(meters))
			.. ((self._tier < 2 or not gun) and "" or (" · %s"):format(string.upper(gun)))
	else
		label = ("%dm"):format(meters)
			.. (not gun and "" or (" · %s"):format(string.upper(gun)))
	end

	if not cached then
		self._textCache[target.entity] = {
			held = held,
			tier = self._tier,
			meters = meters,
			health = health,
			gun = gun,
			text = label,
		}
	else
		cached.held = held
		cached.tier = self._tier
		cached.meters = meters
		cached.health = health
		cached.gun = gun
		cached.text = label
	end

	return label
end

function Wallhack:trail(target: TargetSnapshot, now: number, dt: number): number
	local entry = self._trails[target.entity]
	if entry == nil then
		entry = {
			ghost = target.health,
			ghostAt = now,
			health = target.health,
		}
		self._trails[target.entity] = entry
	end

	if target.health < entry.health then
		entry.ghostAt = now
	end
	entry.health = target.health

	if target.health > entry.ghost then
		entry.ghost = target.health
	elseif now - entry.ghostAt > 0.25 then
		entry.ghost = math.max(target.health, entry.ghost - 1.4 * target.maxHealth * dt)
	end

	return entry.ghost
end

function Wallhack:drawArrow(camera: Camera, target: TargetSnapshot, scale: number, viewportSize: Vector2)
	local half = viewportSize / 2
	local projected = camera:WorldToViewportPoint(target.aim)
	local delta = Vector2.new(projected.X, projected.Y) - half
	if projected.Z < 0 then
		delta = -delta
	end
	if delta.Magnitude < 0.001 then
		delta = Vector2.new(0, 1)
	end

	local unit = delta.Unit
	local pos = half + unit * math.min(viewportSize.X, viewportSize.Y) * 0.4
	self._overlay.arrow(pos, unit, self._overlay.infoColor(), 3, scale * 22, 0.4, 2)

	if self._tier >= 2 then
		local meters = math.floor(target.distance * 0.28)
		local text = self._meterCache[meters]
		if text == nil then
			text = ("%dm"):format(meters)
			if meters == meters then
				self._meterCache[meters] = text
			end
		end
		self._overlay.text(text, pos - unit * 20 * scale, CENTER_ANCHOR, self._overlay.quietColor, 12, 0.4, 2)
	end
end

return Wallhack
