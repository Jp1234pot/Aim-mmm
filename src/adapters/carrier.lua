--!strict

export type CarrierAdapter = {
	isPvpCombat: () -> boolean,
	getCarrier: (entity: any) -> any?,
	shouldScanPve: (self: CarrierAdapter) -> boolean,
}

local Carrier = {}
Carrier.__index = Carrier

function Carrier.new(isPvpCombat: (() -> boolean)?, getCarrier: ((entity: any) -> any?)?): CarrierAdapter
	return setmetatable({
		isPvpCombat = isPvpCombat or function()
			return false
		end,
		getCarrier = getCarrier or function(_entity: any)
			return nil
		end,
	}, Carrier) :: any
end

function Carrier:shouldScanPve(): boolean
	return not self.isPvpCombat()
end

return Carrier
