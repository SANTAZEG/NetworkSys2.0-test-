local RunService = game:GetService("RunService")
local Shared = require(script.Shared)
local Types = require(script.Types)
local Network = {}
local ReturnCode = {}
function Network.init(self: Types.NetworkClassInternal)
	if RunService:IsServer() then
		local Server = require(script.Server)
		local Serverstate = setmetatable({ _network = self }, {
			__index = function(_, k)
				return Shared[k] or Server[k]
			end,
		})
		self._Side = "Server"
		self.Server = Serverstate
		self.Server:init()
		-- ERROR HANDLING
		local ClientFallback = setmetatable({}, {
			__index = function()
				error("Attempted to access Client on the server!")
			end,
		})
		self.Client = ClientFallback
	else
		local Client = require(script.Client)
		local Clientstate = setmetatable({ _network = self }, {
			__index = function(_, k)
				return Shared[k] or Client[k]
			end,
		})
		self._Side = "Client"
		self.Client = Clientstate
		self.Client:init()

		-- ERROR HANDLING
		local ServerFallback = setmetatable({}, {
			__index = function()
				error("Attempted to access Server on the client!")
			end,
		})
		self.Server = ServerFallback
	end
end

function Network.GetReturnCode(): {}
	return ReturnCode
end

return Network :: Types.NetworkClassInternal
