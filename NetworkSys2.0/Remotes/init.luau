local Types = require(script.Parent.Types)
local RemoteModule = {}
RemoteModule.__index = RemoteModule

local Addons: { [string]: Types.RemoteAddon } = {}

function RemoteModule.init(self: Types.RemoteModule, AddonFolder: Folder)
	for _, addon in pairs(AddonFolder:GetChildren()) do
		local AddonModule = require(addon) :: Types.RemoteAddon
		Addons[addon.Name] = AddonModule
	end
end

function RemoteModule.New(
	RemoteEvent: RemoteEvent
): Types.RemoteInternal | Types.RemoteServerInternal | Types.RemoteClientInternal
	local Remote: Types.RemoteInternal = setmetatable({}, RemoteModule) :: any
	Remote._BoundRemote = RemoteEvent
	Remote._Functions = {}
	Remote._Order = {}
	Remote._Middleware = {}
	Remote._Addons = {}
	Remote._PreFireOrder = nil
	Remote._BeforefireOrder = nil
	Remote._AfterfireOrder = nil

	return Remote
end

function RemoteModule.GetBoundRemote(self: Types.RemoteInternal): RemoteEvent
	return self._BoundRemote
end

function RemoteModule.EstablishFunction(
	self: Types.RemoteInternal,
	Name: string,
	func: (...any) -> ...any
): Types.RemoteInternal
	self._Functions[Name] = func
	table.insert(self._Order, Name)
	return self
end
function RemoteModule.EstablishOrder(
	self: Types.RemoteInternal,
	...: string
): Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
	self._Order = { ... }
	return self
end

function RemoteModule.EstablishBeforeOrder(
	self: Types.RemoteInternal,
	...: string
): Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
	self._BeforefireOrder = { ... }
	return self
end

function RemoteModule.EstablishPreFireOrder(
	self: Types.RemoteInternal,
	...: string
): Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
	self._PreFireOrder = { ... }
	return self
end

function RemoteModule.EstablishPostFireOrder(
	self: Types.RemoteInternal,
	...: string
): Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
	self._PostCodeOrder = { ... }
	return self
end

function RemoteModule.EstablishAfterOrder(
	self: Types.RemoteInternal,
	...: string
): Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
	self._AfterfireOrder = { ... }
	return self
end

function RemoteModule.Destroy(self: Types.RemoteInternal, shouldDestroyInstance: boolean)
	self._MainConnection:Disconnect()
	if not shouldDestroyInstance then
		return
	end
	self._BoundRemote:Destroy()
end

function RemoteModule.ApplyMiddleware(
	self: Types.RemoteInternal,
	...: string | Types.Middleware
): Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
	local wares = { ... }
	for _, name in ipairs(wares) do
		if typeof(name) ~= "string" then
			table.insert(self._Middleware, name)
			continue
		end
		local FF = self._FullFledgedLink :: Types.ServerInternal -- - shut the intellisense up lol
		local middleware = FF:GetMiddleware():GetWare(name)
		if middleware then
			table.insert(self._Middleware, middleware)
		end
	end
	return (self :: any) :: Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
end

function RemoteModule.ApplyWarepack(self: Types.RemoteInternal, Name: string): Types.RemoteServer
	local FF = self._FullFledgedLink :: Types.ServerInternal -- - shut the intellisense up lol
	local warepack = FF:GetMiddleware():GetWarepack(Name)
	if not warepack then
		return (self :: any) :: Types.RemoteServer
	end
	for _, middleware in ipairs(warepack) do
		table.insert(self._Middleware, middleware)
	end
	return (self :: any) :: Types.RemoteServer
end

function RemoteModule.ApplyAddon(
	self: Types.RemoteServerInternal,
	Addon: string
): Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
	if Addons[Addon] then
		table.insert(self._Addons, Addon)
	end
	return (self :: any) :: Types.RemoteInternal | Types.RemoteServer | Types.RemoteClient
end

function RemoteModule._MiddlewareFire(self: Types.RemoteInternal, Ctx: Types.CTX)
	for _, middleware: Types.Middleware in ipairs(self._Middleware) do
		local result = { middleware.Function(Ctx) }
		if #result > 0 then
			Ctx.Args = result
		end
		if Ctx:IsCancelled() then
			return
		end
	end
end

function RemoteModule._BeforeFire(self: Types.RemoteInternal, Ctx: Types.CTX)
	local Order

	if self._BeforefireOrder then
		Order = self._BeforefireOrder
	else
		Order = self._Addons
	end

	for _, AddonName in ipairs(Order) do
		local func = Addons[AddonName].BeforeFire
		if func then
			local result = { func(Ctx) }
			if #result > 0 then
				Ctx.Args = result
			end
			if Ctx:IsCancelled() then
				return
			end
		end
	end
end

function RemoteModule._PreCodeFire(self: Types.RemoteInternal, Ctx: Types.CTX)
	local Order

	if self._PreFireOrder then
		Order = self._PreFireOrder
	else
		Order = self._Addons
	end

	for _, AddonName in ipairs(Order) do
		local func = Addons[AddonName].PreCodeFire
		if func then
			local result = { func(Ctx) }
			if #result > 0 then
				Ctx.Args = result
			end
			if Ctx:IsCancelled() then
				return
			end
		end
	end
end

function RemoteModule._PostCodeFire(self: Types.RemoteInternal, Ctx: Types.CTX)
	local Order

	if self._PostCodeOrder then
		Order = self._PostCodeOrder
	else
		Order = self._Addons
	end

	for _, AddonName in ipairs(Order) do
		local func = Addons[AddonName].PostCodeFire
		if func then
			local result = { func(Ctx) }
			if #result > 0 then
				Ctx.Args = result
			end
			if Ctx:IsCancelled() then
				return
			end
		end
	end
end

function RemoteModule._Fired(self: Types.RemoteInternal, Ctx: Types.CTX)
	for _, funcName in ipairs(self._Order) do
		local func = self._Functions[funcName]
		if func then
			local result = { func(Ctx) }
			if #result > 0 then
				Ctx.Args = result
			end
			if Ctx:IsCancelled() then
				return
			end
		end
	end
end

function RemoteModule._AfterFire(self: Types.RemoteInternal, Ctx: Types.CTX)
	local Order

	if self._AfterfireOrder then
		Order = self._AfterfireOrder
	else
		Order = self._Addons
	end

	for _, AddonName in ipairs(Order) do
		local func = Addons[AddonName].AfterFire
		if func then
			local result = { func(Ctx) }
			if #result > 0 then
				Ctx.Args = result
			end
			if Ctx:IsCancelled() then
				return
			end
		end
	end
end

return RemoteModule :: Types.RemoteModule
