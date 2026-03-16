local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared["NetworkSys2.0"].Types)
local Middleware = {}
Middleware.__index = Middleware

Middleware._Wares = {}
Middleware._Warepacks = {}

function Middleware.New(self: Types.MiddlewareService, Name: string, Function: (Types.CTX) -> nil): Types.Middleware
	local Ware: Types.Middleware = setmetatable({}, Middleware) :: any
	Ware.Name = Name
	Ware.Function = Function

	self._Wares[Ware.Name] = Ware

	return Ware
end

function CreateN(self: Types.MiddlewareService, ...)
	local Subjects = { ... }
	for _, Subject in pairs(Subjects) do
		for _, module: Instance in pairs(Subject:GetChildren()) do
			if not module:IsA("ModuleScript") then
				continue
			end
			local loadedModule = require(module)
			self:New(module.Name, loadedModule)
			print(module.Name)
		end
		for _, module: Instance in pairs(Subject:GetChildren()) do
			if module:IsA("Folder") then
				self:CreateWarepack(module.Name, table.unpack(module:GetChildren()))
			end
			print(module.Name)
		end
	end
end

function Middleware.init(self: Types.MiddlewareService, MWloc: Instance)
	CreateN(self, MWloc, script)
end

function Middleware.CreateWarepack(self, Name, ...)
	local WarepackData = { ... }

	local expectedType = typeof(WarepackData[1])

	assert(
		expectedType == "string" or expectedType == "table",
		"Warepack arguments must be strings or Middleware tables!"
	)

	local enddata = {}

	if expectedType == "table" then
		enddata = WarepackData
	end

	for i, Ware in ipairs(WarepackData) do
		assert(typeof(Ware) == expectedType, "Warepack cannot mix strings and instances! Invalid item at index " .. i)

		if expectedType == "string" then
			local gottenware = self:GetWare(Ware)
			assert(gottenware, "Middleware with name '" .. Ware .. "' does not exist!")

			table.insert(enddata, gottenware)
		elseif expectedType == "table" then
			assert(Ware.Function, "Item at index " .. i .. " is a table, but not a valid Middleware object!")
		end
	end
	self._Warepacks[Name] = enddata
end

function Middleware.GetWare(self, Name: string): Types.Middleware
	return self._Wares[Name]
end

function Middleware.GetWarepack(self, Name: string)
	return self._Warepacks[Name]
end

--oop funcs

function Middleware.DestroyWarepack(Name: string)
	Middleware._Warepacks[Name] = nil
end

function Middleware.Destroy(self: Types.Middleware)
	setmetatable(self, nil)
end

return Middleware
