local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MiddlewareBase = require(ReplicatedStorage.Shared["NetworkSys2.0"].Remotes.MiddlewareBase)
local Types = require(ReplicatedStorage.Shared["NetworkSys2.0"].Types)
local Serverware = {} :: Types.MiddlewareService

Serverware.__index = Serverware
Serverware._Wares = {}
Serverware._Warepacks = {}
setmetatable(Serverware, MiddlewareBase)
MiddlewareBase.init(Serverware, script)

function Serverware.New(self: Types.MiddlewareService, Name: string, Function: (Ctx: Types.CTX) -> ()): Types.Middleware
	local Ware: Types.Middleware = setmetatable(MiddlewareBase.New(self, Name, Function), Serverware) :: any
	return Ware
end

return Serverware :: Types.MiddlewareService
