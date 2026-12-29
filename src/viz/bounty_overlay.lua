--!strict

export type BountyTarget = {
	entity: any,
	body: any,
	value: any?,
	hit: boolean?,
	cframe: CFrame?,
	size: Vector3?,
}

export type BountyStyle = {
	text: string,
	paint: Color3,
	localize: boolean?,
}

export type BountyPaletteAdapter = {
	target: Color3,
	cranberry: Color3,
	valueColor: (value: any) -> Color3,
}

export type BountyPoolAdapter = {
	acquire: (kind: "bounty", key: any, parent: any?) -> any?,
	sweep: (kind: "bounty", activeKeys: { [any]: boolean }) -> (),
	clearKind: (kind: "bounty") -> (),
}

export type BountyAudioAdapter = {
	play: (cue: string, volume: number, pitch: number) -> (),
	schedule: (delaySec: number, fn: () -> ()) -> (),
}

export type BountyLabelAdapter = {
	rect: (cam: any, cframe: CFrame?, size: Vector3?) -> (number?, number?, number?),
	scale: () -> number,
	translate: (text: string) -> string,
	drawText: (
		text: string,
		pos: Vector2,
		anchor: Vector2,
		color: Color3,
		size: number,
		strokeAlpha: number,
		outline: number
	) -> (),
}

export type BountyAdapters = {
	pool: BountyPoolAdapter,
	palette: BountyPaletteAdapter,
	styles: { [any]: BountyStyle },
	targetLabel: string,
	specialValues: { [any]: boolean },
	alwaysOnTopValues: { [any]: boolean },
	elfValue: any?,
	dailyBountyValue: any?,
	audio: BountyAudioAdapter?,
	labels: BountyLabelAdapter?,
}

export type BountyOverlay = {
	lastSpecialEntity: any,
	clear: (self: BountyOverlay) -> (),
	draw: (self: BountyOverlay, cam: any, targets: { BountyTarget }, forceAlwaysOnTop: boolean, parent: any?) -> (),
}

local BountyOverlayMod = {}
BountyOverlayMod.__index = BountyOverlayMod

function BountyOverlayMod.new(adapters: BountyAdapters): BountyOverlay
	return setmetatable({
		_adapters = adapters,
		_active = {} :: { [any]: boolean },
		lastSpecialEntity = nil,
	}, BountyOverlayMod) :: any
end

function BountyOverlayMod:clear()
	local adapters = (self :: any)._adapters :: BountyAdapters
	adapters.pool.clearKind("bounty")
	table.clear(self._active)
	self.lastSpecialEntity = nil
end

function BountyOverlayMod:draw(
	cam: any,
	targets: { BountyTarget },
	forceAlwaysOnTop: boolean,
	parent: any?
)
	local adapters = (self :: any)._adapters :: BountyAdapters
	local active = self._active :: { [any]: boolean }
	table.clear(active)

	local currentSpecial: any = nil

	for _, entry in ipairs(targets) do
		local value = entry.value
		if not (value or entry.hit) then
			continue
		end

		local h = adapters.pool.acquire("bounty", entry.entity, parent)
		if h ~= nil then
			active[entry.entity] = true
			if h.Name ~= "Bounty" then
				h.Name = "Bounty"
			end
			if h.FillTransparency ~= 0.55 then
				h.FillTransparency = 0.55
			end
			if h.OutlineTransparency ~= 0 then
				h.OutlineTransparency = 0
			end
			if h.Adornee ~= entry.body then
				h.Adornee = entry.body
			end

			local isElf = adapters.elfValue ~= nil and value == adapters.elfValue
			local fillColor = (entry.hit and not isElf)
				and adapters.palette.target
				or adapters.palette.valueColor(value)
			local outlineColor = isElf and adapters.palette.cranberry or fillColor

			if h.FillColor ~= fillColor then
				h.FillColor = fillColor
			end
			if h.OutlineColor ~= outlineColor then
				h.OutlineColor = outlineColor
			end

			local isSpecial = value ~= nil and adapters.specialValues[value] == true
			local isElevated = forceAlwaysOnTop
				or entry.hit == true
				or isSpecial
				or (value ~= nil and adapters.alwaysOnTopValues[value] == true)
			local depthMode = isElevated
				and Enum.HighlightDepthMode.AlwaysOnTop
				or Enum.HighlightDepthMode.Occluded

			if h.DepthMode ~= depthMode then
				h.DepthMode = depthMode
			end
			if not h.Enabled then
				h.Enabled = true
			end
		end

		if value ~= nil and adapters.specialValues[value] == true then
			currentSpecial = entry.entity
		end

		local style = value ~= nil and adapters.styles[value] or nil
		local labels = adapters.labels
		if labels and (entry.hit or style ~= nil) then
			local left, top, right = labels.rect(cam, entry.cframe, entry.size)
			if left ~= nil and top ~= nil and right ~= nil then
				local pos = Vector2.new((left + right) / 2, top - 24)
				if entry.hit then
					labels.drawText(
						adapters.targetLabel,
						pos,
						Vector2.new(0.5, 1),
						adapters.palette.target,
						16,
						0,
						3
					)
					pos -= Vector2.new(0, 18 * labels.scale())
				end
				if style ~= nil then
					local text = style.localize and labels.translate(style.text) or style.text
					labels.drawText(text, pos, Vector2.new(0.5, 1), style.paint, 16, 0, 3)
				end
			end
		end
	end

	local audio = adapters.audio
	if audio and currentSpecial ~= nil and currentSpecial ~= self.lastSpecialEntity then
		audio.play("HeadshotDing", 0.8, 1.4983070768766815)
		audio.schedule(0.12, function()
			audio.play("HeadshotDing", 0.8, 2)
		end)
	end
	self.lastSpecialEntity = currentSpecial

	adapters.pool.sweep("bounty", active)
end

return BountyOverlayMod
