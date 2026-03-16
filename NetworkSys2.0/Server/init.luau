local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Middleware = require(script.Middleware)
local CTX = require(ReplicatedStorage.Shared["NetworkSys2.0"].Remotes.CTX)
local Remotes = require(script.Parent.Remotes)
local Types = require(script.Parent.Types)
local Server = {}

function Server.init(self: Types.ServerInternal)
	local remoteFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if not remoteFolder then
		remoteFolder = Instance.new("Folder")
		remoteFolder.Name = "Remotes"
		remoteFolder.Parent = ReplicatedStorage
	end
	self._remotefolder = remoteFolder
	self._remotes = {}
	Remotes:init(script.Addons)
end

function Server._CreateRemoteInstance(self: Types.ServerInternal, Name: string): RemoteEvent
	local rmt = self._remotes[Name]
	if rmt and rmt._BoundRemote then
		rmt:Destroy(false)
		return rmt._BoundRemote
	end
	local remoteEvent = Instance.new("RemoteEvent")
	remoteEvent.Name = Name
	remoteEvent.Parent = self._remotefolder

	return remoteEvent
end

function Fire(self: Types.RemoteServer, Players: Player | { Player } | "all", ...: any): Types.RemoteServer
	local internalSelf = (self) :: Types.RemoteServerInternal
	local Ctx = CTX.New(nil, internalSelf, ...)
	internalSelf:_PreCodeFire(Ctx)
	if Ctx:IsCancelled() == true then
		return self
	end

	if typeof(Players) == "Instance" then
		self:GetBoundRemote():FireClient(Players, table.unpack(Ctx.Args))
	elseif Players == "all" then
		self:GetBoundRemote():FireAllClients(table.unpack(Ctx.Args))
	else
		for _, player in pairs(Players) do
			self:GetBoundRemote():FireClient(player, table.unpack(Ctx.Args))
		end
	end
	internalSelf:_PostCodeFire(Ctx)
	return self
end

function Server.GetMiddleware(): Types.MiddlewareService
	return Middleware :: Types.MiddlewareService
end

function Server.CreateRemote(self: Types.ServerInternal, Name: string): Types.RemoteServer
	local RemoteEvent = self:_CreateRemoteInstance(Name)
	local Remote: Types.RemoteServerInternal = Remotes.New(RemoteEvent) :: any
	Remote._Link = Server :: any --to shut the intellisense up lol
	Remote.Fire = Fire

	Remote._MainConnection = RemoteEvent.OnServerEvent:Connect(function(Player: Player, ...: any)
		--NOTE: REPLACE THIS WITH AN EVENT WRAPPER LATER
		--Before Fire
		local Ctx = CTX.New(Player, Remote, ...)

		Remote:_MiddlewareFire(Ctx)
		if Ctx:IsCancelled() == true then
			return
		end

		Remote:_BeforeFire(Ctx)
		if Ctx:IsCancelled() == true then
			return
		end
		--Fired
		Remote:_Fired(Ctx)
		if Ctx:IsCancelled() == true then
			return
		end
		--After Fire
		Remote:_AfterFire(Ctx)
		if Ctx:IsCancelled() == true then
			return
		end

		return Ctx
	end)

	Remote._FullFledgedLink = self
	self._remotes[Name] = Remote
	return (Remote :: any) :: Types.RemoteServer
end

return (Server :: any) :: Types.Server
