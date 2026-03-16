export type NetworkClassInternal = {
	Server: Server,
	Client: Client,

	_Side: "Server" | "Client",

	init: (self: NetworkClassInternal) -> (),
	GetReturnCode: () -> {},
}

export type SharedInternal = {
	_network: NetworkClassInternal,
	_remotefolder: Folder,
	GetRemote: (self: SharedInternal, Name: string) -> RemoteInternal,
}

export type ServerInternal = {
	_remotes: { [string]: RemoteServerInternal },
	_CreateRemoteInstance: (self: ServerInternal, Name: string) -> RemoteEvent,
} & SharedInternal & Server

export type ClientInternal = {
	_remotes: { [string]: RemoteClientInternal },
} & SharedInternal & Client

---REMOTE RELATED TYPES---

type ServerLink = {
	Fire: (self: ServerLink, Player: Player?, ...any) -> (),
}

type ClientLink = {
	Fire: (self: ClientLink, ...any) -> (),
}

export type RemoteInternal = {
	_Functions: { [string]: (...any) -> ...any },
	_Order: { string },
	_BoundRemote: RemoteEvent,
	_MainConnection: RBXScriptConnection,
	_Addons: { string },
	_BeforefireOrder: { string }?,
	_PreFireOrder: { string }?,
	_PostCodeOrder: { string }?,
	_AfterfireOrder: { string }?,
	_Middleware: { Middleware },
	_FullFledgedLink: ServerInternal | ClientInternal,

	EstablishFunction: (self: RemoteInternal, Name: string, func: (...any) -> ...any) -> RemoteInternal,
	EstablishOrder: (self: RemoteInternal, ...string) -> RemoteInternal,
	Destroy: (self: RemoteInternal, shouldDestroyInstance: boolean) -> boolean,
	EstablishBeforeOrder: (self: RemoteInternal, ...string) -> RemoteInternal,
	EstablishAfterOrder: (self: RemoteInternal, ...string) -> RemoteInternal,
	ApplyMiddleware: (self: RemoteServer, ...string) -> RemoteServer,
	EstablishPreFireOrder: (self: RemoteInternal, ...string) -> RemoteInternal,
	EstablishPostFireOrder: (self: RemoteInternal, ...string) -> RemoteInternal,
}

export type RemoteServerInternal = RemoteServer & RemoteInternal & {
	_Link: ServerLink,
	_FullFledgedLink: ServerInternal,
	_Middleware: { Middleware },

	_BeforeFire: (self: RemoteServerInternal, Ctx: CTX) -> nil,
	_Fired: (self: RemoteServerInternal, Ctx: CTX) -> nil,
	_AfterFire: (self: RemoteServerInternal, Ctx: CTX) -> nil,
	_MiddlewareFire: (self: RemoteServerInternal, Ctx: CTX) -> nil,
	_PreCodeFire: (self: RemoteServerInternal, Ctx: CTX) -> nil,
	_PostCodeFire: (self: RemoteServerInternal, Ctx: CTX) -> nil,
}

export type RemoteClientInternal = RemoteClient & RemoteInternal & {
	_Link: ClientLink,
	_FullFledgedLink: ClientInternal,

	_BeforeFire: (self: RemoteClientInternal, Ctx: CTX) -> nil,
	_Fired: (self: RemoteClientInternal, Ctx: CTX) -> nil,
	_AfterFire: (self: RemoteClientInternal, Ctx: CTX) -> nil,
	_MiddlewareFire: (self: RemoteClientInternal, Ctx: CTX) -> nil,
	_PreCodeFire: (self: RemoteClientInternal, Ctx: CTX) -> nil,
	_PostCodeFire: (self: RemoteServerInternal, Ctx: CTX) -> nil,
}

export type RemoteModule = {
	New: (Remote: RemoteEvent) -> RemoteInternal,
	init: (self: RemoteModule, AddonFolder: Folder) -> (),
}
export type RemoteAddon = {
	BeforeFire: (self: RemoteInternal, Ctx: CTX) -> nil,
	AfterFire: (self: RemoteInternal, Ctx: CTX) -> nil,
	PreCodeFire: (self: RemoteInternal, Ctx: CTX) -> nil,
	PostCodeFire: (self: RemoteInternal, Ctx: CTX) -> nil,
}

--API types--

export type Shared = {
	GetRemote: (self: SharedInternal, Name: string) -> RemoteInternal,
	GetMiddleware: () -> MiddlewareService,
}
export type Server = {
	CreateRemote: (self: Server, Name: string) -> RemoteServer,
	init: (self: ServerInternal | Server) -> (),
} & Shared

export type Client = {
	CreateRemote: (self: Client, Name: string) -> RemoteClient,
	init: (self: ClientInternal | Client) -> (),
} & Shared

export type RemoteServer = {
	EstablishFunction: (self: RemoteServer, Name: string, func: (CTX) -> ...any) -> RemoteServer,
	EstablishOrder: (self: RemoteServer, ...string) -> RemoteServer,
	Destroy: (self: RemoteServer, shouldDestroyInstance: boolean) -> boolean,
	EstablishBeforeOrder: (self: RemoteServer, ...string) -> RemoteServer,
	EstablishAfterOrder: (self: RemoteServer, ...string) -> RemoteServer,
	ApplyMiddleware: (self: RemoteServer, ...(string | Middleware)) -> RemoteServer,
	ApplyAddon: (self: RemoteServer, Addon: RemoteAddon) -> RemoteServer,
	Fire: (self: RemoteServer | RemoteServerInternal, Players: Player | { Player }, ...any) -> RemoteServer,
	GetBoundRemote: (self: RemoteServer) -> RemoteEvent,
}

export type RemoteClient = {
	EstablishFunction: (self: RemoteClient, Name: string, func: (CTX) -> ...any) -> RemoteClient,
	EstablishOrder: (self: RemoteClient, ...string) -> RemoteClient,
	Destroy: (self: RemoteClient, shouldDestroyInstance: boolean) -> boolean,
	EstablishBeforeOrder: (self: RemoteClient, ...string) -> RemoteClient,
	EstablishAfterOrder: (self: RemoteClient, ...string) -> RemoteClient,
	ApplyMiddleware: (self: RemoteClient, ...(string | Middleware)) -> RemoteClient,
	ApplyAddon: (self: RemoteClient, Addon: RemoteAddon) -> RemoteClient,
	Fire: (self: RemoteClient | RemoteClientInternal, ...any) -> RemoteClient,
	GetBoundRemote: (self: RemoteClient) -> RemoteEvent,
}

export type CTXInternal = CTX & {
	_cancelled: boolean,
}

export type CTX = {
	Player: Player?,
	Remote: RemoteInternal,
	Args: { any },
	Wrap: (self: CTX, func: (...any) -> ...any) -> ...any,
	Cancel: (self: CTX) -> (),
	IsCancelled: (self: CTX) -> boolean,
}

export type CTXF = {
	New: (Player: Player?, Remote: RemoteInternal, ...any) -> CTX,
}

export type Middleware = {
	Name: string,
	Function: (Ctx: CTX) -> (),
}

export type MiddlewareService = {
	_Wares: { [string]: Middleware },
	_Warepacks: { [string]: { Middleware } },

	New: (self: MiddlewareService, Name: string, Function: (Ctx: CTX) -> ()) -> Middleware,
	GetWare: (self: MiddlewareService, Name: string) -> Middleware,
	CreateWarepack: (self: MiddlewareService, Name: string, ...any) -> (),
	GetWarepack: (self: MiddlewareService, Name: string) -> { Middleware },
	init: (self: MiddlewareService, script: Script) -> (),
}

return {}
