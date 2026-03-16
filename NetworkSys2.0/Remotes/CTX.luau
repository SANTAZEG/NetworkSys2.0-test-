local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared["NetworkSys2.0"].Types)
local CTX = {}
CTX.__index = CTX

function CTX.New(Player: Player, Remote: Types.RemoteInternal, ...): Types.CTX
	local self: Types.CTXInternal = setmetatable({}, CTX) :: any
	self.Player = Player
	self.Remote = Remote
	self.Args = { ... }
	self._cancelled = false
	return self :: any
end

function CTX.Wrap(self: Types.CTXInternal, func: (...any) -> ...any): ...any
	return func(table.unpack(self.Args))
end

function CTX.Cancel(self: Types.CTXInternal)
	self._cancelled = true
end

function CTX.IsCancelled(self: Types.CTXInternal): boolean
	return self._cancelled
end

return (CTX :: any) :: Types.CTXF
