local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Middleware = require(script.Middleware)
local CTX = require(ReplicatedStorage.Shared["NetworkSys2.0"].Remotes.CTX)
local Remotes = require(script.Parent.Remotes)
local Types = require(script.Parent.Types)
local Client = {}

function Client.init(self: Types.ClientInternal)
	local remoteFolder = ReplicatedStorage:WaitForChild("Remotes")
	self._remotefolder = remoteFolder
	self._remotes = {}
	Remotes:init(script:WaitForChild("Addons"))
end

function Client.GetMiddleware(): Types.MiddlewareService
	return Middleware :: Types.MiddlewareService
end

function Fire(self: Types.RemoteClient, ...: any): Types.RemoteClient
	local internalSelf = (self) :: Types.RemoteClientInternal
	local Ctx = CTX.New(Players.LocalPlayer, internalSelf, ...)
	internalSelf:_MiddlewareFire(Ctx)
	if Ctx:IsCancelled() == true then
		return self
	end

	internalSelf:_PreCodeFire(Ctx)
	if Ctx:IsCancelled() == true then
		return self
	end

	internalSelf:GetBoundRemote():FireServer(table.unpack(Ctx.Args))
	internalSelf:_PostCodeFire(Ctx)
	return self
end

function Client.CreateRemote(self: Types.ClientInternal, Name: string)
	local RemoteEvent = self._remotefolder:WaitForChild(Name) :: RemoteEvent
	local Remote: Types.RemoteClientInternal = Remotes.New(RemoteEvent) :: any
	Remote._Link = Client :: any --to shut the intellisense up lol
	Remote.Fire = Fire

	--note: add middleware firing on :Fire()

	Remote._MainConnection = RemoteEvent.OnClientEvent:Connect(function(...: any)
		--NOTE: REPLACE THIS WITH AN EVENT WRAPPER LATER
		--Before Fire
		local Ctx = CTX.New(nil, Remote, ...)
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
	return (Remote :: any) :: Types.RemoteClient
end

return (Client :: any) :: Types.Client
