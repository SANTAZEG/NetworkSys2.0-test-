local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared["NetworkSys2.0"].Types)
return function(Ctx: Types.CTX)
	warn("---------------")
	print("Shared Middleware Invoked with argument: " .. tostring(Ctx.Args[1]))
	warn("---------------")
end
