local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MiddlewareBase = require(ReplicatedStorage.Shared["NetworkSys2.0"].Remotes.MiddlewareBase)
local Types = require(ReplicatedStorage.Shared["NetworkSys2.0"].Types)
local Clientware = {} :: Types.MiddlewareService

Clientware.__index = Clientware
Clientware._Wares = {}
Clientware._Warepacks = {}
setmetatable(Clientware, MiddlewareBase)
MiddlewareBase.init(Clientware, script)

function Clientware.New(self: Types.MiddlewareService, Name: string, Function: (Ctx: Types.CTX) -> ()): Types.Middleware
	local Ware: Types.Middleware = setmetatable(MiddlewareBase.New(self, Name, Function), Clientware) :: any
	return Ware
end

return Clientware :: Types.MiddlewareService
