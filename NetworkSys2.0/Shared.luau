local Types = require(script.Parent.Types)
local shared = {}

function shared.GetRemote(
	self: Types.SharedInternal & { _remotes: { [string]: Types.RemoteInternal } },
	Name: string
): Types.RemoteInternal
	return self._remotes[Name]
end

return shared
