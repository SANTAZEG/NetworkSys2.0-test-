local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared["NetworkSys2.0"].Types)
local A = {} :: Types.RemoteAddon

function A.BeforeFire(Ctx: Types.CTX)
	warn("TestAddon BeforeFire called")
	-- Example modification to Ctx
	Ctx.Args[1] = Ctx.Args[1] .. " - modified by TestAddon BeforeFire SERVER"
end

function A.PostCodeFire(Ctx: Types.CTX)
	warn("TestAddon PostCodeFire called")
	-- Example modification to Ctx
	Ctx.Args[1] = Ctx.Args[1] .. " - modified by TestAddon PostCodeFire SERVER"
end

function A.AfterFire(Ctx: Types.CTX)
	warn("TestAddon AfterFire called")
	-- Example modification to Ctx
	Ctx.Args[1] = Ctx.Args[1] .. " - modified by TestAddon AfterFire SERVER"
end

function A.PreCodeFire(Ctx: Types.CTX)
	warn("TestAddon PreCodeFire called")
	-- Example modification to Ctx
	Ctx.Args[1] = Ctx.Args[1] .. " - modified by TestAddon PreCodeFire SERVER"
end

return A :: Types.RemoteAddon
