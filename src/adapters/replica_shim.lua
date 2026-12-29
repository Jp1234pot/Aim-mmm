--!strict

export type EntityLookup = (id: any) -> any

export type ReplicaShim = {
	world: any,
	scheduler: any,
	isLoaded: (self: ReplicaShim) -> boolean,
	setLoaded: (self: ReplicaShim, loaded: boolean) -> (),
	serverId: (self: ReplicaShim, serverEntityId: any) -> any,
	entity: (self: ReplicaShim, clientEntityId: any) -> any,
	bindIds: (self: ReplicaShim, serverLookup: EntityLookup?, clientLookup: EntityLookup?) -> (),
}

local ReplicaShim = {}
ReplicaShim.__index = ReplicaShim

function ReplicaShim.new(world: any, scheduler: any): ReplicaShim
	return setmetatable({
		world = world,
		scheduler = scheduler,
		_loaded = false,
		_serverIdFn = nil :: EntityLookup?,
		_entityFn = nil :: EntityLookup?,
	}, ReplicaShim) :: any
end

function ReplicaShim:isLoaded(): boolean
	return self._loaded
end

function ReplicaShim:setLoaded(loaded: boolean)
	self._loaded = loaded == true
end

function ReplicaShim:bindIds(serverLookup: EntityLookup?, clientLookup: EntityLookup?)
	self._serverIdFn = serverLookup
	self._entityFn = clientLookup
end

function ReplicaShim:serverId(serverEntityId: any): any
	if self._serverIdFn then
		return self._serverIdFn(serverEntityId)
	end
	return nil
end

function ReplicaShim:entity(clientEntityId: any): any
	if self._entityFn then
		return self._entityFn(clientEntityId)
	end
	return nil
end

return ReplicaShim
