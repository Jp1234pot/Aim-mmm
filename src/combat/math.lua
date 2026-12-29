--!strict

export type FrameCtx = {
	dt: number,
	now: number,
	cam: Camera,
	viewportSize: Vector2,
	center: Vector2,
	fovDeg: number,
	halfTan: number,
}

local Math = {}

function Math.wrap(a: number): number
	local tau = math.pi * 2
	return ((a + math.pi) % tau) - math.pi
end

function Math.towards(a: Vector2, b: Vector2): Vector2
	return Vector2.new(Math.wrap(b.X - a.X), Math.wrap(b.Y - a.Y))
end

function Math.springStep(x: number, v: number, omega: number, dt: number, damping: number?): (number, number)
	if omega <= 0 or dt <= 0 then
		return x, 0
	end
	local zeta = damping or 0.9
	if zeta == 1 then
		local e = math.exp(-omega * dt)
		local c = v + omega * x
		return (x + c * dt) * e, (v - omega * c * dt) * e
	elseif zeta > 1 then
		local sq = math.sqrt(zeta * zeta - 1)
		local r1 = -omega * (zeta - sq)
		local r2 = -omega * (zeta + sq)
		local denom = r1 - r2
		local a = (v - r2 * x) / denom
		local b = (r1 * x - v) / denom
		local e1, e2 = math.exp(r1 * dt), math.exp(r2 * dt)
		return a * e1 + b * e2, a * r1 * e1 + b * r2 * e2
	else
		local s = math.sqrt(1 - zeta * zeta)
		local w = omega * dt
		local e = math.exp(-zeta * w) / s
		local c, sn = e * math.cos(s * w), e * math.sin(s * w)
		return x * (s * c + zeta * sn) + v * (sn / omega),
			x * (-omega * sn) + v * (s * c - zeta * sn)
	end
end

function Math.anglesTo(origin: Vector3, pos: Vector3): Vector2
	local delta = pos - origin
	local mag = delta.Magnitude
	if mag <= 1e-9 then
		return Vector2.zero
	end
	local d = delta / mag
	return Vector2.new(math.asin(math.clamp(d.Y, -1, 1)), math.atan2(-d.X, -d.Z))
end

function Math.ringRadiusPx(deg: number, halfTan: number, viewportHeight: number, chainBoost: boolean?): number
	if halfTan <= 1e-9 then
		return 0
	end
	local boost = chainBoost and 1.6 or 1
	return (math.tan(math.rad(deg)) / halfTan) * (viewportHeight * 0.5) * boost
end

return table.freeze(Math)
