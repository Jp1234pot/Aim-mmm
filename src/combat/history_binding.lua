--!strict

export type SignalLike = {
	Disconnect: (self: SignalLike) -> (),
}

export type ConnectionFactory = (instance: any, eventName: string, callback: () -> ()) -> SignalLike?

export type HistoryRecord = {
	stamp: number,
	measured: number,
	due: number,
	added: SignalLike?,
	removed: SignalLike?,
}

export type HistoryBinding = {
	stamp: number,
	records: { [any]: HistoryRecord },
	bind: (self: HistoryBinding, model: any, onHead: (model: any) -> ()) -> HistoryRecord,
	invalidateAll: (self: HistoryBinding) -> (),
	unbind: (self: HistoryBinding, model: any) -> (),
	clear: (self: HistoryBinding) -> (),
}

local HistoryBinding = {}
HistoryBinding.__index = HistoryBinding

function HistoryBinding.new(connect: ConnectionFactory?): HistoryBinding
	return setmetatable({
		_connect = connect,
		stamp = 0,
		records = {},
	}, HistoryBinding) :: any
end

function HistoryBinding:bind(model: any, onHead: (model: any) -> ()): HistoryRecord
	local existing = self.records[model]
	if existing then
		return existing
	end

	local record: HistoryRecord = {
		stamp = -1,
		measured = -1,
		due = -math.huge,
		added = nil,
		removed = nil,
	}

	local function refresh()
		record.measured = -1
		record.due = -math.huge
		local ok, err = pcall(onHead, model)
		if not ok then
			warn(("[history] head refresh error: %s"):format(tostring(err)))
		end
	end

	refresh()

	if self._connect then
		record.added = self._connect(model, "ChildAdded", refresh)
		record.removed = self._connect(model, "ChildRemoved", refresh)
	end

	self.records[model] = record
	self.stamp = -1
	return record
end

function HistoryBinding:invalidateAll()
	self.stamp += 1
end

function HistoryBinding:unbind(model: any)
	local record = self.records[model]
	if not record then
		return
	end
	if record.added then
		record.added:Disconnect()
	end
	if record.removed then
		record.removed:Disconnect()
	end
	self.records[model] = nil
end

function HistoryBinding:clear()
	for model in pairs(self.records) do
		self:unbind(model)
	end
end

return HistoryBinding
