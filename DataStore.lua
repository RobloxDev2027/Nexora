--!strict
--!native
--!optimize 2

local PlayersData = require(script.PlayersData)

export type Data = PlayersData.Data

export type PathKey = string | number
export type Path = PathKey | {PathKey}
export type SavePriority = "normal" | "high" | "critical"
export type CompressionTransport = "auto" | "buffer" | "base64"
export type OrderedWriteMode = "set" | "max" | "min"
export type SchemaType = "any" | "boolean" | "number" | "integer" | "string" | "table" | "array"

export type SchemaRule = {
	Type: SchemaType?,
	Required: boolean?,
	Optional: boolean?,
	Integer: boolean?,
	Min: number?,
	Max: number?,
	MinLength: number?,
	MaxLength: number?,
	Enum: {any}?,
	Children: {[string]: SchemaRule}?,
	ArrayOf: SchemaRule?,
	AllowUnknown: boolean?,
	Validate: ((value: any, path: string) -> (boolean | string))?,
}

export type MigrationContext = {
	StoreName: string,
	Key: string,
	FromVersion: number,
	ToVersion: number,
}

export type OpenContext = {
	Player: Player?,
	UserId: number?,
	Metadata: {[string]: any}?,
}

export type CompressionOptions = {
	StringDictionary: boolean?,
	DictionaryMinLength: number?,
	DictionaryMinUses: number?,
	DictionaryMaxEntries: number?,
	DictionaryMaxCandidates: number?,
	MaxDepth: number?,
	MaxNodes: number?,
	DeterministicMaps: boolean?,
	PreallocateLimit: number?,
	AllowExpansion: boolean?,
	CompactEncoding: boolean?,
	BitPackedIntegers: boolean?,
	RunLengthArrays: boolean?,
}

export type OrderedDataStoreConfig<T> = {
	Name: string?,
	Scope: string?,
	Path: Path?,
	Mode: OrderedWriteMode?,
	AutoSync: boolean?,
	ToNumber: ((value: any, session: any) -> number?)?,
	KeyFromSession: ((session: any) -> string | number)?,
	ClampMin: number?,
	ClampMax: number?,
	Integer: boolean?,
	Round: ("nearest" | "floor" | "ceil")?,
	RemoveWhenNil: boolean?,
}

export type StoreConfig<T> = {
	Name: string,
	Scope: string?,
	Template: T,
	Schema: {[string]: SchemaRule}?,
	SchemaVersion: number?,
	Migrations: {[number]: ((data: T, context: MigrationContext) -> T?)}?,
	Strict: boolean?,
	Reconcile: boolean?,
	EnforceTemplateTypes: boolean?,
	ValidateOnWrite: boolean?,
	DetectDirectChanges: boolean?,
	SkipUnchangedMutations: boolean?,
	ProfileOperations: boolean?,
	ChangeJournalLimit: number?,
	Compression: boolean?,
	CompressionModule: ModuleScript?,
	ModernCompressionModule: ModuleScript?,
	EnableModernCompression: boolean?,
	ModernCompressionOptions: {[string]: any}?,
	CompressionOptions: CompressionOptions?,
	CompressionReports: boolean?,
	CompressionMinBytes: number?,
	ForceCompressedBuffer: boolean?,
	CompressionStrategy: ("balanced" | "smallest")?,
	CompressionPolicy: ("adaptive" | "always-smallest")?,
	CompactSessionLocks: boolean?,
	CompressionTransport: CompressionTransport?,
	AutoSave: boolean?,
	AutoSaveInterval: number?,
	AutoSaveJitter: number?,
	AutoSaveRetryInterval: number?,
	MaxBackgroundWorkers: number?,
	AdaptiveAutoSave: boolean?,
	AutoSaveBurstThreshold: number?,
	AutoSaveMinInterval: number?,
	CompressionCacheSaves: number?,
	MemoryStoreHints: boolean?,
	ShardingModule: ModuleScript?,
	ShardStoreName: string?,
	ShardThresholdBytes: number?,
	MaxShardedBytes: number?,
	MockMode: boolean?,
	DirectChangeScanInterval: number?,
	SearchAllCodecs: boolean?,
	LockTimeout: number?,
	HeartbeatInterval: number?,
	WaitForSessionLock: boolean?,
	SessionLockRetryInterval: number?,
	EnableSessionHandoff: boolean?,
	SessionHandoffCooldown: number?,
	RetryAttempts: number?,
	RetryBaseDelay: number?,
	RetryMaxDelay: number?,
	BudgetAware: boolean?,
	BudgetWaitTimeout: number?,
	MinimumSaveInterval: number?,
	LoadTimeout: number?,
	SaveTimeout: number?,
	MaxDataNodes: number?,
	MaxDataBytes: number?,
	MaxStoredBytes: number?,
	MaxDepth: number?,
	MaxSnapshots: number?,
	KeyPrefix: string?,
	PlayerKey: ((player: Player) -> string | number)?,
	AutoPlayerLifecycle: boolean?,
	EnableSoftShutdown: boolean?,
	AutoRestartOnPublish: boolean?,
	AutoPublishPollInterval: number?,
	AutoPublishCountdownSeconds: number?,
	SoftShutdownPreSaveSeconds: number?,
	SoftShutdownFreezeSeconds: number?,
	SoftShutdownCloseTimeout: number?,
	EnableCrossServerEvents: boolean?,
	CrossServerTopic: string?,
	OrderedDataStores: {[string]: OrderedDataStoreConfig<T>}?,
	Debug: boolean?,
}

export type Change = {
	Path: {PathKey},
	Before: any,
	After: any,
}

export type Snapshot<T> = {
	Id: string,
	Label: string?,
	CreatedAt: number,
	Data: T,
	Revision: number,
}

export type SessionStatus = {
	Key: string,
	SessionId: string,
	Active: boolean,
	Dirty: boolean,
	Revision: number,
	SchemaVersion: number,
	Age: number,
	LastSaveAge: number,
	LastHeartbeatAge: number,
	NextAutoSaveIn: number,
	CommitBusy: boolean,
	Releasing: boolean,
	SavePending: boolean,
	HeartbeatPending: boolean,
	Mutations: number,
	UncertainCommit: boolean,
	LastStorageBytes: number?,
}

export type Session<T> = {
	Store: any,
	Key: string,
	Player: Player?,
	UserId: number?,
	Context: OpenContext,
	Data: T,
	Revision: number,
	SchemaVersion: number,
	SessionId: string,
	Active: boolean,
	Dirty: boolean,
	MutationId: number,
	OpenedAt: number,
	LastSaveAt: number,
	IsActive: (self: Session<T>) -> boolean,
	IsDirty: (self: Session<T>) -> boolean,
	Get: (self: Session<T>, path: Path) -> any,
	TryGet: (self: Session<T>, path: Path) -> (boolean, any),
	GetOr: (self: Session<T>, path: Path, fallback: any) -> any,
	Has: (self: Session<T>, path: Path) -> boolean,
	SetDefault: (self: Session<T>, path: Path, value: any) -> (boolean, any, boolean?),
	GetDataSnapshot: (self: Session<T>) -> T,
	Set: (self: Session<T>, path: Path, value: any) -> (boolean, string?),
	Delete: (self: Session<T>, path: Path) -> (boolean, string?),
	Increment: (self: Session<T>, path: Path, amount: number?) -> (boolean, any),
	IncrementClamped: (self: Session<T>, path: Path, amount: number?, minimum: number?, maximum: number?) -> (boolean, any),
	Toggle: (self: Session<T>, path: Path) -> (boolean, any),
	Append: (self: Session<T>, path: Path, value: any) -> (boolean, any),
	RemoveAt: (self: Session<T>, path: Path, index: number) -> (boolean, any),
	Award: (self: Session<T>, path: Path, amount: number) -> (boolean, any),
	Spend: (self: Session<T>, path: Path, amount: number) -> (boolean, any),
	UpdatePath: (self: Session<T>, path: Path, callback: (value: any, session: Session<T>) -> any) -> (boolean, any),
	Mutate: (self: Session<T>, callback: (draft: T, session: Session<T>) -> any) -> (boolean, any, string?),
	Patch: (self: Session<T>, changes: {{Path: Path, Value: any}}) -> (boolean, string?),
	Watch: (self: Session<T>, path: Path?, callback: (newValue: any, oldValue: any, session: Session<T>, path: {PathKey}?) -> ()) -> any,
	Snapshot: (self: Session<T>, label: string?) -> Snapshot<T>,
	Restore: (self: Session<T>, snapshot: Snapshot<T>) -> (boolean, string?),
	DiffFromPersisted: (self: Session<T>) -> {Change},
	SaveAsync: (self: Session<T>, priority: SavePriority?) -> (boolean, string?),
	ReleaseAsync: (self: Session<T>) -> (boolean, string?),
	EndSessionAsync: (self: Session<T>) -> (boolean, string?),
	IsPersisted: (self: Session<T>, path: Path, expected: any) -> boolean,
	GetStatus: (self: Session<T>) -> SessionStatus,
	GetStats: (self: Session<T>) -> {[string]: any},
	GetChangeJournal: (self: Session<T>, limit: number?) -> {any},
	ClearChangeJournal: (self: Session<T>) -> number,
}

export type OrderedEntry = {
	Key: string,
	Value: number,
	Rank: number,
}

export type OrderedRank = {
	Rank: number,
	Key: string,
	Value: number,
}

export type OrderedStore<T> = {
	Alias: string,
	Name: string,
	Scope: string,
	Mode: OrderedWriteMode,
	AutoSync: boolean,
	Integer: boolean,
	GetAsync: (self: OrderedStore<T>, key: string | number) -> (boolean, number | string?),
	SetAsync: (self: OrderedStore<T>, key: string | number, value: any) -> (boolean, number | string?),
	UpdateAsync: (self: OrderedStore<T>, key: string | number, transform: (oldValue: number?) -> number?) -> (boolean, any, any?),
	MaxAsync: (self: OrderedStore<T>, key: string | number, value: any) -> (boolean, any),
	MinAsync: (self: OrderedStore<T>, key: string | number, value: any) -> (boolean, any),
	IncrementAsync: (self: OrderedStore<T>, key: string | number, delta: number?) -> (boolean, number | string?),
	RemoveAsync: (self: OrderedStore<T>, key: string | number) -> (boolean, any),
	WriteAsync: (self: OrderedStore<T>, key: string | number, value: any, mode: OrderedWriteMode?) -> (boolean, any),
	GetSortedAsync: (self: OrderedStore<T>, ascending: boolean?, pageSize: number?, minimum: number?, maximum: number?) -> (boolean, any),
	GetPageAsync: (self: OrderedStore<T>, ascending: boolean?, pageSize: number?, minimum: number?, maximum: number?) -> (boolean, {OrderedEntry} | string),
	GetTopAsync: (self: OrderedStore<T>, limit: number?, minimum: number?, maximum: number?) -> (boolean, {OrderedEntry} | string),
	GetBottomAsync: (self: OrderedStore<T>, limit: number?, minimum: number?, maximum: number?) -> (boolean, {OrderedEntry} | string),
	GetRankAsync: (self: OrderedStore<T>, key: string | number, ascending: boolean?, maxPages: number?) -> (boolean, OrderedRank | string),
	SyncSessionAsync: (self: OrderedStore<T>, session: Session<T>) -> (boolean, any),
}

export type StorageForecast = {
	StorageBytes: number,
	CapacityBytes: number,
	RemainingBytes: number,
	Utilization: number,
	WarningRatio: number,
	NearLimit: boolean,
	Transport: string,
	IncludesSessionLock: boolean,
	RawStorageEstimate: number,
	SelectedCodec: number?,
	Compressed: boolean,
	SelectionReason: string?,
	SavedStorageBytes: number?,
	ExpansionBytes: number?,
	CandidatesChecked: number?,
	CandidateFailures: number?,
	RunLengthRuns: number?,
	RunLengthValues: number?,
	PackedIntegerValues: number?,
	PackedIntegerValueBits: number?,
}

export type RecordDiagnostic = {
	State: "missing" | "valid" | "invalid",
	Error: string?,
	StorageBytes: number?,
	Revision: number?,
	SchemaVersion: number?,
	Locked: boolean?,
	Codec: number?,
}

export type Store<T> = {
	Config: StoreConfig<T>,
	OpenAsync: (self: Store<T>, key: string | number, context: OpenContext?) -> (Session<T>?, string?),
	OpenPlayerAsync: (self: Store<T>, player: Player) -> (Session<T>?, string?),
	StartSessionAsync: (self: Store<T>, key: string | number, context: OpenContext?) -> (Session<T>?, string?),
	StartPlayerSessionAsync: (self: Store<T>, player: Player) -> (Session<T>?, string?),
	GetProfile: (self: Store<T>, keyOrPlayer: string | number | Player) -> Session<T>?,
	PeekAsync: (self: Store<T>, key: string | number) -> (T?, {[string]: any} | string?),
	InspectRecordAsync: (self: Store<T>, key: string | number) -> (RecordDiagnostic?, string?),
	GetSession: (self: Store<T>, keyOrPlayer: string | number | Player) -> Session<T>?,
	WaitForSession: (self: Store<T>, keyOrPlayer: string | number | Player, timeout: number?) -> (Session<T>?, string?),
	SaveAsync: (self: Store<T>, session: Session<T>, priority: SavePriority?) -> (boolean, string?),
	ReleaseAsync: (self: Store<T>, session: Session<T>) -> (boolean, string?),
	FlushAsync: (self: Store<T>, timeout: number?) -> (boolean, string?),
	ReleaseAllAsync: (self: Store<T>) -> {[string]: {Success: boolean, Error: string?}},
	Validate: (self: Store<T>, data: T) -> (boolean, string?),
	GetTemplate: (self: Store<T>) -> T,
	GetSchema: (self: Store<T>) -> {[string]: SchemaRule}?,
	PreviewMigration: (self: Store<T>, data: T, fromVersion: number, key: string?) -> (any?, string?),
	GetStorageForecast: (self: Store<T>, dataOrSession: T | Session<T>, warningRatio: number?) -> (StorageForecast?, string?),
	ListVersionsAsync: (self: Store<T>, key: string | number, limit: number?) -> ({any}?, string?),
	GetVersionAsync: (self: Store<T>, key: string | number, version: string) -> (T?, any),
	PreviewRestoreAsync: (self: Store<T>, key: string | number, version: string) -> (any?, string?),
	GetVersion: (self: Store<T>) -> string,
	EncodeCompressed: (self: Store<T>, data: any) -> (buffer?, any),
	DecodeCompressed: (self: Store<T>, raw: buffer) -> (any?, string?),
	GetCompressionReport: (self: Store<T>, dataOrSession: any) -> (any?, string?),
	GetOrderedStore: (self: Store<T>, alias: string) -> (OrderedStore<T>?, string?),
	SyncOrderedAsync: (self: Store<T>, session: Session<T>, alias: string?) -> (boolean, string?),
	SyncAllOrderedAsync: (self: Store<T>, alias: string?) -> (boolean, string?),
	GetMetrics: (self: Store<T>) -> {[string]: any},
	GetPerformanceReport: (self: Store<T>) -> {[string]: any},
	GetHealth: (self: Store<T>) -> {[string]: any},
	AttachPlayerLifecycle: (self: Store<T>) -> (),
	GetSoftShutdownStatus: (self: Store<T>) -> {[string]: any},
	GetAutoPublishStatus: (self: Store<T>) -> {[string]: any},
	BindToClose: (self: Store<T>) -> (),
	CloseAsync: (self: Store<T>, timeout: number?) -> (boolean, string?),
	On: (self: Store<T>, eventName: string, callback: (...any) -> ()) -> any,
	Once: (self: Store<T>, eventName: string, callback: (...any) -> ()) -> any,
}

-- Concrete public aliases backed by PlayersData.Data.
-- Requiring NexusDataStore now gives callers one canonical player-data shape:
-- Store<Data> -> Session<Data> -> profile.Data.
export type Profile = Session<Data>
export type PlayerProfile = Session<Data>
export type PlayerStore = Store<Data>
export type PlayerStoreConfig = StoreConfig<Data>
export type PlayerSnapshot = Snapshot<Data>

export type NexusDataStoreModule = {
	new: <T>(config: StoreConfig<T>) -> Store<T>,
	Version: string,
	RecordFormat: number,
	RequiredCompressionVersion: string,
	ModernCompressionVersion: string,
	Errors: {[string]: string},
	OrderedDataStore: any,
	Compression: any,
}

export type NexoraModule = NexusDataStoreModule

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local MessagingService = game:GetService("MessagingService")
local EncodingService = game:GetService("EncodingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InsertService = game:GetService("InsertService")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local activeSoftShutdownStores = setmetatable({}, {__mode = "k"})

local NexusDataStore: any = {}
NexusDataStore.__index = NexusDataStore
NexusDataStore.Version = "1.3.0"
NexusDataStore.RecordFormat = 700
NexusDataStore.RequiredCompressionVersion = "2.3.0"
NexusDataStore.ModernCompressionVersion = "2.6.5"

local Session: any = {}
Session.__index = Session

local OrderedStore: any = {}
OrderedStore.__index = OrderedStore

local Signal: any = {}
Signal.__index = Signal

local RECORD_FORMAT = 700
local MODERN_CODEC = 250
local REQUIRED_COMPRESSION_VERSION = "2.3.0"
local MAX_SAFE_INTEGER = 9007199254740991

NexusDataStore.Errors = table.freeze({
	StoreClosed = "STORE_CLOSED",
	StoreClosing = "STORE_CLOSING",
	SessionNotFound = "SESSION_NOT_FOUND",
	SessionInactive = "SESSION_INACTIVE",
	SessionLocked = "SESSION_LOCKED",
	SessionLost = "SESSION_LOST",
	LoadTimeout = "LOAD_TIMEOUT",
	SaveTimeout = "SAVE_TIMEOUT",
	BudgetTimeout = "BUDGET_TIMEOUT",
	ValidationFailed = "VALIDATION_FAILED",
	UnsupportedRecord = "UNSUPPORTED_RECORD_FORMAT",
	CompressionUnavailable = "COMPRESSION_ENGINE_UNAVAILABLE",
})

local function now(): number
	return os.clock()
end

local function unix(): number
	return os.time()
end

local function finiteNumber(value: any): boolean
	return typeof(value) == "number" and math.isfinite(value)
end

local function safeInteger(value: any): boolean
	return finiteNumber(value)
		and value % 1 == 0
		and value >= -MAX_SAFE_INTEGER
		and value <= MAX_SAFE_INTEGER
end

local function configNumber(value: any, fallback: number, minimum: number, name: string, integer: boolean?, maximum: number?): number
	if value == nil then
		return fallback
	end
	assert(finiteNumber(value), name .. " must be a finite number")
	assert(value >= minimum, name .. " must be >= " .. tostring(minimum))
	if maximum ~= nil then
		assert(value <= maximum, name .. " must be <= " .. tostring(maximum))
	end
	if integer then
		assert(safeInteger(value), name .. " must be a safe integer")
	end
	return value
end

local function clone(value: any, seen: {[any]: any}?): any
	if typeof(value) ~= "table" then
		return value
	end
	seen = seen or {}
	if seen[value] then
		error("CIRCULAR_REFERENCE")
	end
	local output = {}
	seen[value] = output
	for key, child in pairs(value) do
		output[if typeof(key) == "table" then clone(key, seen) else key] = clone(child, seen)
	end
	seen[value] = nil
	return output
end

-- Isolated, in-memory backend for Studio. No live keys, budgets or history.
local function mockCopy(value: any): any
	if typeof(value) == "buffer" then
		local out = buffer.create(buffer.len(value))
		buffer.copy(out, 0, value)
		return out
	end
	if typeof(value) ~= "table" then return value end
	local out = {}
	for key, child in pairs(value) do out[key] = mockCopy(child) end
	return out
end

function NexusDataStore._CreateMockBackend(): any
	local entries: {[string]: any} = {}
	local backend = {}
	function backend:GetAsync(key: string, _options: any?): any
		local entry = entries[key]
		return if entry then mockCopy(entry.Value) else nil
	end
	function backend:UpdateAsync(key: string, transform: (any, any) -> (any, any?, any?)): any
		local entry = entries[key]
		local info = if entry then {
			GetUserIds = function() return mockCopy(entry.UserIds) end,
			GetMetadata = function() return mockCopy(entry.Metadata) end,
		} else nil
		local thread = coroutine.create(transform)
		local ok, value, userIds, metadata = coroutine.resume(thread, if entry then mockCopy(entry.Value) else nil, info)
		if not ok then error(tostring(value)) end
		if coroutine.status(thread) ~= "dead" then coroutine.close(thread); error("MOCK_TRANSFORM_YIELDED") end
		if value == nil then return nil end
		entries[key] = {Value = mockCopy(value), UserIds = mockCopy(userIds or {}), Metadata = mockCopy(metadata or {})}
		return mockCopy(value)
	end
	return backend
end

local function deepEqual(a: any, b: any, seen: {[any]: {[any]: boolean}}?): boolean
	if a == b then
		return true
	end
	if typeof(a) ~= typeof(b) then
		return false
	end
	if typeof(a) ~= "table" then
		return false
	end
	seen = seen or {}
	seen[a] = seen[a] or {}
	if seen[a][b] then
		return true
	end
	seen[a][b] = true
	for key, value in pairs(a) do
		if not deepEqual(value, b[key], seen) then
			return false
		end
	end
	for key in pairs(b) do
		if a[key] == nil then
			return false
		end
	end
	return true
end

local function normalizePath(path: Path): {PathKey}
	local function validateKey(key: any): PathKey
		if typeof(key) == "string" then
			assert(#key > 0, "Path string keys cannot be empty")
			return key
		end
		assert(safeInteger(key) and key >= 1, "Numeric path keys must be positive safe integers")
		return key
	end
	if typeof(path) == "string" or typeof(path) == "number" then
		return {validateKey(path)}
	end
	assert(typeof(path) == "table", "Path must be a string, number, or non-empty array")
	local count, maxIndex = 0, 0
	for key in pairs(path) do
		assert(typeof(key) == "number" and safeInteger(key) and key >= 1, "Path must be a dense array")
		count += 1
		if key > maxIndex then maxIndex = key end
	end
	assert(count > 0 and maxIndex == count, "Path must be a non-empty dense array")
	local output = table.create(count)
	for index = 1, count do
		output[index] = validateKey(path[index])
	end
	return output
end

local function pathKey(path: {PathKey}?): string
	if path == nil then
		return "*"
	end
	local pieces = table.create(#path)
	for index, key in ipairs(path) do
		if typeof(key) == "number" then
			pieces[index] = "n:" .. tostring(key)
		else
			pieces[index] = "s:" .. tostring(#key) .. ":" .. key
		end
	end
	return table.concat(pieces, "\31")
end

local function pathDisplay(path: {PathKey}): string
	local pieces = table.create(#path)
	for index, key in ipairs(path) do
		pieces[index] = tostring(key)
	end
	return table.concat(pieces, ".")
end

local function getAt(root: any, path: Path): any
	local keys = normalizePath(path)
	local cursor = root
	for _, key in ipairs(keys) do
		if typeof(cursor) ~= "table" then
			return nil
		end
		cursor = cursor[key]
		if cursor == nil then
			return nil
		end
	end
	return cursor
end

-- Copy only the tables along a mutated path. The live profile remains untouched
-- until _CommitDraft validates and swaps the candidate into the session.
-- This avoids deep-copying unrelated inventory and progression trees on each edit.
-- Check parent paths without allocating copy-on-write drafts.
local function validatePathParent(root: any, keys: {PathKey}): (boolean, string?)
	local cursor = root
	for index = 1, #keys - 1 do
		if typeof(cursor) ~= "table" then return false, "PATH_PARENT_NOT_TABLE:" .. pathDisplay(keys) end
		local nextValue = cursor[keys[index]]
		if nextValue == nil then return false, "PATH_PARENT_MISSING:" .. pathDisplay(keys) end
		if typeof(nextValue) ~= "table" then return false, "PATH_PARENT_NOT_TABLE:" .. pathDisplay(keys) end
		cursor = nextValue
	end
	if typeof(cursor) ~= "table" then return false, "PATH_PARENT_NOT_TABLE:" .. pathDisplay(keys) end
	return true
end

local function draftAt(root: any, keys: {PathKey}): (any?, any?, any?, string?)
	local draft = table.clone(root)
	local parent: any = draft
	local source: any = root
	for index = 1, #keys - 1 do
		local child = source[keys[index]]
		if child == nil then
			return nil, nil, nil, "PATH_PARENT_MISSING:" .. pathDisplay(keys)
		end
		if typeof(child) ~= "table" then
			return nil, nil, nil, "PATH_PARENT_NOT_TABLE:" .. pathDisplay(keys)
		end
		local copy = table.clone(child)
		parent[keys[index]] = copy
		parent = copy
		source = child
	end
	return draft, parent, source[keys[#keys]], nil
end

local function normalizeDataKey(key: string | number, prefix: string): string
	assert(typeof(key) == "string" or typeof(key) == "number", "DataStore key must be a string or number")
	if typeof(key) == "number" then
		assert(finiteNumber(key), "Numeric DataStore key must be finite")
	end
	local output = prefix .. tostring(key)
	assert(#output > 0 and #output <= 50, "DataStore key must be 1-50 bytes after KeyPrefix")
	return output
end

local function resolveRequestType(names: {string}): any
	for _, name in ipairs(names) do
		local ok, value = pcall(function()
			return (Enum.DataStoreRequestType :: any)[name]
		end)
		if ok and value ~= nil then
			return value
		end
	end
	return nil
end

local REQUEST_GET = resolveRequestType({"StandardRead", "GetAsync"})
local REQUEST_UPDATE = resolveRequestType({"StandardWrite", "UpdateAsync"})
local REQUEST_ORDERED_READ = resolveRequestType({"OrderedRead", "GetAsync"})
local REQUEST_ORDERED_WRITE = resolveRequestType({"OrderedWrite", "SetIncrementSortedAsync", "UpdateAsync"})
local REQUEST_ORDERED_LIST = resolveRequestType({"OrderedList", "GetSortedAsync"})
local REQUEST_ORDERED_REMOVE = resolveRequestType({"OrderedRemove"})
local REQUEST_STANDARD_LIST = resolveRequestType({"StandardList", "ListAsync"})
local REQUEST_STANDARD_UPDATE = {REQUEST_GET, REQUEST_UPDATE}
local REQUEST_ORDERED_UPDATE = {REQUEST_ORDERED_READ, REQUEST_ORDERED_WRITE}

function Signal.new()
	return setmetatable({
		NextId = 0,
		Listeners = {},
	}, Signal)
end

function Signal:Connect(callback)
	assert(typeof(callback) == "function", "Signal callback must be a function")
	self.NextId += 1
	local id = self.NextId
	self.Listeners[id] = callback
	local connection: any = {Connected = true}
	function connection:Disconnect()
		if not self.Connected then
			return
		end
		self.Connected = false
		if self._Signal then
			self._Signal.Listeners[self._Id] = nil
		end
	end
	connection._Signal = self
	connection._Id = id
	return connection
end

function Signal:Once(callback)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		callback(...)
	end)
	return connection
end

function Signal:Fire(...)
	local callbacks = {}
	for _, callback in pairs(self.Listeners) do
		table.insert(callbacks, callback)
	end
	for _, callback in ipairs(callbacks) do
		task.spawn(callback, ...)
	end
end

local function inspectTable(value: any): (boolean, number, boolean)
	local count = 0
	local maxIndex = 0
	local hasNumeric = false
	local hasString = false
	for key in pairs(value) do
		count += 1
		if typeof(key) == "number" and key >= 1 and key % 1 == 0 then
			hasNumeric = true
			if key > maxIndex then
				maxIndex = key
			end
		elseif typeof(key) == "string" then
			hasString = true
		else
			return false, count, true
		end
	end
	if count == 0 then
		return true, 0, false
	end
	if hasNumeric and not hasString then
		return maxIndex == count, count, maxIndex ~= count
	end
	if hasString and not hasNumeric then
		return false, count, false
	end
	return false, count, true
end

local function schemaTypeMatches(value: any, expected: SchemaType): boolean
	if expected == "any" then
		return true
	elseif expected == "integer" then
		return safeInteger(value)
	elseif expected == "array" then
		if typeof(value) ~= "table" then
			return false
		end
		local isArray = inspectTable(value)
		return isArray
	elseif expected == "table" then
		return typeof(value) == "table"
	end
	return typeof(value) == expected
end

local function valueInEnum(value: any, values: {any}): boolean
	for _, allowed in ipairs(values) do
		if deepEqual(value, allowed) then
			return true
		end
	end
	return false
end

local function validateSchemaRuleDefinition(rule: any, path: string, seen: {[any]: boolean}?): (boolean, string?)
	if typeof(rule) ~= "table" then
		return false, "SCHEMA_RULE_MUST_BE_TABLE:" .. path
	end
	seen = seen or {}
	if seen[rule] then
		return false, "SCHEMA_RULE_CIRCULAR:" .. path
	end
	seen[rule] = true
	local validTypes = {any = true, boolean = true, number = true, integer = true, string = true, table = true, array = true}
	if rule.Type ~= nil and (typeof(rule.Type) ~= "string" or not validTypes[rule.Type]) then
		seen[rule] = nil
		return false, "SCHEMA_INVALID_TYPE:" .. path
	end
	for _, field in ipairs({"Required", "Optional", "Integer", "AllowUnknown"}) do
		if rule[field] ~= nil and typeof(rule[field]) ~= "boolean" then
			seen[rule] = nil
			return false, "SCHEMA_BOOLEAN_REQUIRED:" .. path .. "." .. field
		end
	end
	if rule.Required == true and rule.Optional == true then
		seen[rule] = nil
		return false, "SCHEMA_REQUIRED_OPTIONAL_CONFLICT:" .. path
	end
	for _, field in ipairs({"Min", "Max"}) do
		if rule[field] ~= nil and not finiteNumber(rule[field]) then
			seen[rule] = nil
			return false, "SCHEMA_FINITE_NUMBER_REQUIRED:" .. path .. "." .. field
		end
	end
	if rule.Min ~= nil and rule.Max ~= nil and rule.Max < rule.Min then
		seen[rule] = nil
		return false, "SCHEMA_INVALID_RANGE:" .. path
	end
	for _, field in ipairs({"MinLength", "MaxLength"}) do
		if rule[field] ~= nil and (not safeInteger(rule[field]) or rule[field] < 0) then
			seen[rule] = nil
			return false, "SCHEMA_NONNEGATIVE_INTEGER_REQUIRED:" .. path .. "." .. field
		end
	end
	if rule.MinLength ~= nil and rule.MaxLength ~= nil and rule.MaxLength < rule.MinLength then
		seen[rule] = nil
		return false, "SCHEMA_INVALID_LENGTH_RANGE:" .. path
	end
	if rule.Enum ~= nil and typeof(rule.Enum) ~= "table" then
		seen[rule] = nil
		return false, "SCHEMA_ENUM_MUST_BE_TABLE:" .. path
	end
	if rule.Validate ~= nil and typeof(rule.Validate) ~= "function" then
		seen[rule] = nil
		return false, "SCHEMA_VALIDATE_MUST_BE_FUNCTION:" .. path
	end
	if rule.ArrayOf ~= nil then
		local ok, err = validateSchemaRuleDefinition(rule.ArrayOf, path .. "[]", seen)
		if not ok then
			seen[rule] = nil
			return false, err
		end
	end
	if rule.Children ~= nil then
		if typeof(rule.Children) ~= "table" then
			seen[rule] = nil
			return false, "SCHEMA_CHILDREN_MUST_BE_TABLE:" .. path
		end
		for childName, childRule in pairs(rule.Children) do
			if typeof(childName) ~= "string" or #childName == 0 then
				seen[rule] = nil
				return false, "SCHEMA_CHILD_NAME_INVALID:" .. path
			end
			local ok, err = validateSchemaRuleDefinition(childRule, path .. "." .. childName, seen)
			if not ok then
				seen[rule] = nil
				return false, err
			end
		end
	end
	seen[rule] = nil
	return true
end

local function validateSchemaDefinition(schema: any): (boolean, string?)
	if schema == nil then
		return true
	end
	if typeof(schema) ~= "table" then
		return false, "SCHEMA_MUST_BE_TABLE"
	end
	for key, rule in pairs(schema) do
		if typeof(key) ~= "string" or #key == 0 then
			return false, "SCHEMA_ROOT_KEY_INVALID"
		end
		local ok, err = validateSchemaRuleDefinition(rule, "$.'" .. key .. "'")
		if not ok then
			return false, err
		end
	end
	return true
end

-- Validators/migrations can run inside UpdateAsync transforms and must not yield.
local function runNonYielding(callback: (...any) -> ...any, ...: any): (boolean, any)
	local thread = coroutine.create(callback)
	local ok, result = coroutine.resume(thread, ...)
	if not ok then return false, result end
	if coroutine.status(thread) ~= "dead" then
		coroutine.close(thread)
		return false, "CALLBACK_YIELDED"
	end
	return true, result
end

local function validateRule(value: any, rule: SchemaRule, displayPath: string): (boolean, string?)
	if value == nil then
		if rule.Required == true and rule.Optional ~= true then
			return false, "REQUIRED_VALUE_MISSING:" .. displayPath
		end
		return true
	end

	if rule.Type and not schemaTypeMatches(value, rule.Type) then
		return false, ("SCHEMA_TYPE_MISMATCH:%s expected %s got %s"):format(displayPath, rule.Type, typeof(value))
	end
	if rule.Integer == true and not safeInteger(value) then
		return false, "SCHEMA_INTEGER_REQUIRED:" .. displayPath
	end
	if typeof(value) == "number" then
		if rule.Min ~= nil and value < rule.Min then
			return false, "SCHEMA_MIN:" .. displayPath
		end
		if rule.Max ~= nil and value > rule.Max then
			return false, "SCHEMA_MAX:" .. displayPath
		end
	elseif typeof(value) == "string" then
		local length = utf8.len(value)
		if length == nil then
			return false, "INVALID_UTF8:" .. displayPath
		end
		if rule.MinLength ~= nil and length < rule.MinLength then
			return false, "SCHEMA_MIN_LENGTH:" .. displayPath
		end
		if rule.MaxLength ~= nil and length > rule.MaxLength then
			return false, "SCHEMA_MAX_LENGTH:" .. displayPath
		end
	end
	if rule.Enum and not valueInEnum(value, rule.Enum) then
		return false, "SCHEMA_ENUM:" .. displayPath
	end
	if rule.Validate then
		local candidate = if typeof(value) == "table" then clone(value) else value
		local ok, result = runNonYielding(rule.Validate, candidate, displayPath)
		if not ok then
			return false, "SCHEMA_CUSTOM_ERROR:" .. tostring(result)
		end
		if result ~= true then
			return false, typeof(result) == "string" and result or ("SCHEMA_CUSTOM_FAILED:" .. displayPath)
		end
	end
	if typeof(value) == "table" then
		local isArray, count, mixed = inspectTable(value)
		if mixed then
			return false, "MIXED_OR_SPARSE_TABLE:" .. displayPath
		end
		if isArray and rule.ArrayOf then
			for index = 1, count do
				local ok, err = validateRule(value[index], rule.ArrayOf, displayPath .. "[" .. index .. "]")
				if not ok then
					return false, err
				end
			end
		elseif rule.Children then
			for childName, childRule in pairs(rule.Children) do
				local ok, err = validateRule(value[childName], childRule, displayPath .. "." .. childName)
				if not ok then
					return false, err
				end
			end
			if rule.AllowUnknown ~= true then
				for childName in pairs(value) do
					if typeof(childName) == "string" and rule.Children[childName] == nil then
						return false, "SCHEMA_UNKNOWN_KEY:" .. displayPath .. "." .. childName
					end
				end
			end
		end
	end
	return true
end

local function reconcileTemplate(data: any, template: any, enforceTypes: boolean, strict: boolean, validateOnly: boolean?, owned: boolean?): (any, string?)
	if typeof(template) ~= "table" then
		if data == nil then return template end
		if enforceTypes and typeof(data) ~= typeof(template) then
			return nil, ("TEMPLATE_TYPE_MISMATCH expected %s got %s"):format(typeof(template), typeof(data))
		end
		return data
	end
	if data == nil then return if validateOnly then template else clone(template) end
	if typeof(data) ~= "table" then return nil, "TEMPLATE_TABLE_REQUIRED" end
	local output = if validateOnly or owned then data else clone(data)
	local templateIsArray, templateCount = inspectTable(template)
	if templateIsArray and templateCount > 0 then
		if enforceTypes then
			local dataIsArray, dataCount, mixed = inspectTable(output)
			if not dataIsArray or mixed then return nil, "TEMPLATE_ARRAY_REQUIRED" end
			local exemplar = template[1]
			for index = 1, dataCount do
				if typeof(exemplar) == "table" then
					local reconciled, err = reconcileTemplate(rawget(output, index), exemplar, true, strict, validateOnly, true)
					if err then return nil, "TEMPLATE_ARRAY_ELEMENT_" .. index .. ":" .. err end
					if not validateOnly then output[index] = reconciled end
				elseif typeof(rawget(output, index)) ~= typeof(exemplar) then
					return nil, "TEMPLATE_ARRAY_ELEMENT_TYPE_MISMATCH"
				end
			end
		end
		return output
	end
	for key, defaultValue in pairs(template) do
		if rawget(output, key) == nil then
			if not validateOnly then output[key] = clone(defaultValue) end
		elseif enforceTypes then
			local reconciled, err = reconcileTemplate(rawget(output, key), defaultValue, true, strict, validateOnly, true)
			if err then return nil, tostring(key) .. ":" .. err end
			if not validateOnly then output[key] = reconciled end
		end
	end
	if strict then
		for key in pairs(output) do
			if rawget(template, key) == nil then return nil, "UNKNOWN_TEMPLATE_KEY:" .. tostring(key) end
		end
	end
	return output
end

local function validateSerializable(value: any, state: any, path: string, maxDepth: number, maxNodes: number, depth: number): (boolean, string?)
	if state.MaxBytes and state.Bytes > state.MaxBytes then return false, ("MAX_DATA_BYTES_EXCEEDED:%d>%d"):format(state.Bytes, state.MaxBytes) end
	if depth > maxDepth then
		return false, "MAX_DEPTH_EXCEEDED:" .. path
	end
	state.Nodes += 1
	if state.Nodes > maxNodes then
		return false, "MAX_NODES_EXCEEDED"
	end
	local kind = typeof(value)
	if kind == "nil" or kind == "boolean" then
		return true
	elseif kind == "number" then
		if not finiteNumber(value) then
			return false, "NON_FINITE_NUMBER:" .. path
		end
		state.Bytes += 8
		return true
	elseif kind == "string" then
		if utf8.len(value) == nil then
			return false, "INVALID_UTF8:" .. path
		end
		state.Bytes += #value + 4
		return true
	elseif kind ~= "table" then
		return false, "UNSUPPORTED_TYPE:" .. path .. ":" .. kind
	end
	if state.Seen[value] then
		return false, "CIRCULAR_REFERENCE:" .. path
	end
	state.Seen[value] = true
	local isArray, count, mixed = inspectTable(value)
	if mixed then
		state.Seen[value] = nil
		return false, "MIXED_OR_SPARSE_TABLE:" .. path
	end
	state.Bytes += 4
	if isArray then
		for index = 1, count do
			local ok, err = validateSerializable(value[index], state, path .. "[" .. index .. "]", maxDepth, maxNodes, depth + 1)
			if not ok then
				state.Seen[value] = nil
				return false, err
			end
		end
	else
		for key, child in pairs(value) do
			if typeof(key) ~= "string" then
				state.Seen[value] = nil
				return false, "DICTIONARY_KEY_MUST_BE_STRING:" .. path
			end
			if utf8.len(key) == nil then
				state.Seen[value] = nil
				return false, "INVALID_UTF8_KEY:" .. path
			end
			state.Bytes += #key + 4
			local ok, err = validateSerializable(child, state, path .. "." .. key, maxDepth, maxNodes, depth + 1)
			if not ok then
				state.Seen[value] = nil
				return false, err
			end
		end
	end
	state.Seen[value] = nil
	return true
end

local function diffValues(before: any, after: any, path: {PathKey}, output: {Change}, seen: any)
	if deepEqual(before, after) then
		return
	end
	if typeof(before) ~= "table" or typeof(after) ~= "table" then
		table.insert(output, {Path = clone(path), Before = clone(before), After = clone(after)})
		return
	end
	seen[before] = seen[before] or {}
	if seen[before][after] then
		return
	end
	seen[before][after] = true
	local keys = {}
	for key in pairs(before) do
		keys[key] = true
	end
	for key in pairs(after) do
		keys[key] = true
	end
	local orderedKeys = {}
	for key in pairs(keys) do
		table.insert(orderedKeys, key)
	end
	table.sort(orderedKeys, function(a, b)
		local ak = typeof(a)
		local bk = typeof(b)
		if ak == bk then
			return tostring(a) < tostring(b)
		end
		return ak < bk
	end)
	for _, key in ipairs(orderedKeys) do
		table.insert(path, key)
		diffValues(before[key], after[key], path, output, seen)
		table.remove(path)
	end
end

local function compressionVersionCompatible(version: string): boolean
	local majorText, minorText = string.match(version, "^(%d+)%.(%d+)%.%d+$")
	if majorText == nil or minorText == nil then
		return false
	end
	return tonumber(majorText) == 2 and (tonumber(minorText) == 3 or tonumber(minorText) == 4 or tonumber(minorText) == 5 or tonumber(minorText) == 6)
end

local function compressionResolve(configured: ModuleScript?): (any?, string?)
	local candidate: Instance? = configured
	if candidate == nil then
		candidate = script:FindFirstChild("Compression")
	end
	if candidate == nil and script.Parent then
		candidate = script.Parent:FindFirstChild("Compression")
	end
	if candidate == nil then
		return nil, "Compression module not found beside NexusDataStore"
	end
	if not candidate:IsA("ModuleScript") then
		return nil, "CompressionModule must be a ModuleScript"
	end
	local ok, engine = pcall(require, candidate)
	if not ok then
		return nil, "Compression require failed:" .. tostring(engine)
	end
	if typeof(engine) ~= "table"
		or typeof(engine.Version) ~= "function"
		or typeof(engine.CompressTablePacket) ~= "function"
		or typeof(engine.DecompressTable) ~= "function" then
		return nil, "Compression module does not expose a compatible codec API"
	end
	local versionOK, version = pcall(engine.Version)
	if not versionOK then
		return nil, "Compression Version() failed:" .. tostring(version)
	end
	version = tostring(version)
	if not compressionVersionCompatible(version) then
		return nil, ("Compression v2.3.x through v2.6.x required, got v%s"):format(version)
	end
	if tonumber(engine.CodecVersion) ~= 230 then
		return nil, "Compression codec 230 required"
	end
	return engine
end

-- Legacy table packets and modern v2.6.5 packets are incompatible on-wire.
-- Both engines stay installed so old persisted records continue to decode.
local function modernCompressionResolve(configured: ModuleScript?): (any?, string?)
	local candidate: Instance? = configured
	if candidate == nil then candidate = script:FindFirstChild("CompressionLatest") end
	if candidate == nil and script.Parent then candidate = script.Parent:FindFirstChild("CompressionLatest") end
	if candidate == nil then return nil, "CompressionLatest ModuleScript not installed" end
	if not candidate:IsA("ModuleScript") then return nil, "ModernCompressionModule must be a ModuleScript" end
	local ok, engine = pcall(require, candidate)
	if not ok then return nil, "Modern compression require failed:" .. tostring(engine) end
	if typeof(engine) ~= "table" or typeof(engine.Version) ~= "function"
		or typeof(engine.CompressTablePacket) ~= "function" or typeof(engine.DecompressTable) ~= "function" then
		return nil, "Modern engine does not expose packet-compatible table functions"
	end
	local versionOK, version = pcall(engine.Version)
	if not versionOK or tostring(version) ~= "2.6.5" then
		return nil, "Modern compression version 2.6.5 required; got " .. tostring(version)
	end
	return engine
end

function NexusDataStore:_Debug(...)
	if self.Config.Debug then
		print("[NexusDataStore v" .. NexusDataStore.Version .. "]", ...)
	end
end

function NexusDataStore:_GetSignal(name: string)
	local signal = self.Events[name]
	if not signal then
		signal = Signal.new()
		self.Events[name] = signal
	end
	return signal
end

function NexusDataStore:On(name: string, callback)
	assert(typeof(name) == "string" and #name > 0, "Event name must be a non-empty string")
	return self:_GetSignal(name):Connect(callback)
end

function NexusDataStore:Once(name: string, callback)
	assert(typeof(name) == "string" and #name > 0, "Event name must be a non-empty string")
	return self:_GetSignal(name):Once(callback)
end

function NexusDataStore:_Fire(name: string, ...)
	if typeof(name) ~= "string" or #name == 0 then
		return
	end
	local signal = self.Events[name]
	if signal then
		signal:Fire(...)
	end
end

function NexusDataStore:_WaitForBudget(requestType: any, absoluteDeadline: number?): boolean
	if not self.Config.BudgetAware or requestType == nil then
		return true
	end
	local deadline = now() + self.Config.BudgetWaitTimeout
	if absoluteDeadline ~= nil then
		deadline = math.min(deadline, absoluteDeadline)
	end
	repeat
		local ok, budget = pcall(DataStoreService.GetRequestBudgetForRequestType, DataStoreService, requestType)
		if ok and budget > 0 then
			return true
		end
		if now() >= deadline or self.Closed then
			break
		end
		task.wait(math.min(0.1, math.max(0, deadline - now())))
	until false
	return false
end

function NexusDataStore:_WaitForBudgets(requestTypes: any, absoluteDeadline: number?): boolean
	if requestTypes == nil then
		return true
	end
	if typeof(requestTypes) ~= "table" then
		return self:_WaitForBudget(requestTypes, absoluteDeadline)
	end
	local checked = {}
	for _, requestType in pairs(requestTypes) do
		if requestType ~= nil and not checked[requestType] then
			checked[requestType] = true
			if not self:_WaitForBudget(requestType, absoluteDeadline) then
				return false
			end
		end
	end
	return true
end

function NexusDataStore:_Retry(callback, requestTypes: any?, absoluteDeadline: number?, timeoutCode: string?): (boolean, any)
	local attempts = self.Config.RetryAttempts
	local delay = self.Config.RetryBaseDelay
	local lastError
	for attempt = 1, attempts do
		if self.Closed then
			return false, "STORE_CLOSED"
		end
		if absoluteDeadline ~= nil and now() >= absoluteDeadline then
			return false, timeoutCode or "OPERATION_TIMEOUT"
		end
		if requestTypes and not self:_WaitForBudgets(requestTypes, absoluteDeadline) then
			if absoluteDeadline ~= nil and now() >= absoluteDeadline then
				return false, timeoutCode or "OPERATION_TIMEOUT"
			end
			return false, "BUDGET_TIMEOUT"
		end
		local ok, result = pcall(callback)
		if ok then
			return true, result
		end
		lastError = result
		if attempt < attempts then
			self.Metrics.Retries += 1
			local jitter = 0.85 + math.random() * 0.3
			local waitTime = math.min(delay, self.Config.RetryMaxDelay) * jitter
			if absoluteDeadline ~= nil then
				local remaining = absoluteDeadline - now()
				if remaining <= 0 then
					return false, timeoutCode or "OPERATION_TIMEOUT"
				end
				waitTime = math.min(waitTime, remaining)
			end
			task.wait(waitTime)
			delay = math.min(delay * 2, self.Config.RetryMaxDelay)
		end
	end
	return false, tostring(lastError)
end

function NexusDataStore:_Attempt(callback, requestTypes: any?): (boolean, any)
	if self.Closed then
		return false, "STORE_CLOSED"
	end
	if requestTypes and not self:_WaitForBudgets(requestTypes) then
		return false, "BUDGET_TIMEOUT"
	end
	local ok, result = pcall(callback)
	if ok then
		return true, result
	end
	return false, tostring(result)
end

function NexusDataStore:_MeasureStoredValue(value: any): (number?, string?)
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, value)
	if not ok then
		return nil, "JSON_SIZE_MEASURE_FAILED:" .. tostring(encoded)
	end
	return #encoded
end

function NexusDataStore:_RecordEncoding(report: any?)
	if not report then
		return
	end
	if finiteNumber(report.StorageBytes) and report.StorageBytes >= 0 then
		self.Metrics.BytesEncoded += report.StorageBytes
	end
	if self.Config.CompressionReports then
		self:_Fire("CompressionReport", report)
	end
end

-- Encodes one v7 record without side effects so it is safe inside a retried UpdateAsync transform.
function NexusDataStore:_EncodeRecord(record: any, hint: any?): (any?, string?, any?)
	-- Lock compaction is a wire-only conversion: never mutate a decoded record
	-- that the UpdateAsync transform or caller still owns.
	local storageRecord = record
	local hasCompactLock = self.Config.CompactSessionLocks and typeof(record.Lock) == "table"
	if hasCompactLock then
		local lock = record.Lock
		if typeof(lock.JobId) ~= "string" or #lock.JobId == 0 or typeof(lock.SessionId) ~= "string" or #lock.SessionId == 0
			or not finiteNumber(lock.HeartbeatAt) or lock.HeartbeatAt < 0 or not finiteNumber(lock.ExpiresAt) or lock.ExpiresAt < lock.HeartbeatAt then
			return nil, "INVALID_RECORD_LOCK"
		end
		storageRecord = table.clone(record)
		storageRecord.Lock = {lock.JobId, lock.SessionId, lock.HeartbeatAt, lock.ExpiresAt}
	end
	local rawBytes, rawMeasureErr = self:_MeasureStoredValue(storageRecord)
	if rawBytes == nil then
		return nil, rawMeasureErr
	end
	local alwaysCompressed = self.Config.CompressionPolicy == "always-smallest"
	local enforceCompressed = alwaysCompressed or self.Config.ForceCompressedBuffer
	local rawReport = {StorageBytes = rawBytes, RawStorageEstimate = rawBytes, Transport = "raw-table", PersistedCompressed = false, CompactLock = hasCompactLock, SelectionReason = "compression-disabled"}
	if not self.Config.Compression then
		if rawBytes > self.Config.MaxStoredBytes then
			return nil, ("STORED_BYTES_EXCEEDED:%d>%d"):format(rawBytes, self.Config.MaxStoredBytes)
		end
		return storageRecord, nil, rawReport
	end
	if not enforceCompressed and rawBytes < self.Config.CompressionMinBytes then
		if rawBytes > self.Config.MaxStoredBytes then
			return nil, ("STORED_BYTES_EXCEEDED:%d>%d"):format(rawBytes, self.Config.MaxStoredBytes)
		end
		rawReport.SkippedCompression = true
		rawReport.SelectionReason = "below-minimum-bytes"
		return storageRecord, nil, rawReport
	end
	if not self.CompressionEngine then
		return nil, "COMPRESSION_ENGINE_UNAVAILABLE:" .. tostring(self.CompressionEngineError)
	end
	local transport = self.Config.CompressionTransport
	local codec = tonumber(self.CompressionEngine.CodecVersion) or 230
	local bestEnvelope, bestReport, bestBytes, bestTransport = nil, nil, math.huge, nil
	local variants = {self.Config.CompressionOptions.StringDictionary ~= false}
	if self.Config.CompressionStrategy == "smallest" or alwaysCompressed then
		variants[2] = not variants[1]
	end
	local rleEnabled = self.Config.CompressionOptions.RunLengthArrays == true
	local packedEnabled = self.Config.CompressionOptions.BitPackedIntegers == true or rleEnabled
	local codecModes = alwaysCompressed and (rleEnabled and {"legacy", "compact", "packed", "rle"} or (packedEnabled and {"legacy", "compact", "packed"} or {"legacy", "compact"})) or {rleEnabled and "rle" or (packedEnabled and "packed" or (self.Config.CompressionOptions.CompactEncoding == true and "compact" or "legacy"))}
	if self.Config.SearchAllCodecs then
		codecModes = {"legacy"}
		if tonumber(self.CompressionEngine.CompactCodecVersion) == 231 then table.insert(codecModes, "compact") end
		if tonumber(self.CompressionEngine.PackedCodecVersion) == 232 then table.insert(codecModes, "packed") end
		if tonumber(self.CompressionEngine.RunLengthCodecVersion) == 233 then table.insert(codecModes, "rle") end
	end
	local hintUsed = hint ~= nil and (hint.RawBytes == nil or math.abs(rawBytes - hint.RawBytes) <= hint.RawBytes * 0.5) and self.Config.SearchAllCodecs and not alwaysCompressed and not self.Config.EnableModernCompression and (self.Config.CompressionCacheSaves or 0) > 0
	if hintUsed then
		local supported = false
		for _, mode in ipairs(codecModes) do if mode == hint.Mode then supported = true; break end end
		if supported and typeof(hint.Dictionary) == "boolean" then
			codecModes = {hint.Mode}
			variants = {hint.Dictionary}
		else hintUsed = false end
	end
	-- A failed optional candidate must not invalidate other encodings of this record.
	-- Preserve strict refusal when all candidates fail; never silently discard data.
	local candidateFailures = 0
	local firstCandidateError: string? = nil
	local function evaluateCandidate(options: any): (any?, number, string?, any?, string?)
		local ok, encoded, report = pcall(self.CompressionEngine.CompressTablePacket, storageRecord, options)
		if not ok then return nil, math.huge, nil, nil, "COMPRESSED_ENCODE_FAILED:" .. tostring(encoded) end
		if typeof(encoded) ~= "buffer" then return nil, math.huge, nil, nil, "COMPRESSED_ENCODE_INVALID_BUFFER" end
		if typeof(report) ~= "table" then report = {EngineVersion = self.CompressionEngineVersion, EncodedBytes = buffer.len(encoded)} end
		local selectedCodec = tonumber(report.CodecVersion) or codec
		if selectedCodec ~= 230 and selectedCodec ~= 231 and selectedCodec ~= 232 and selectedCodec ~= 233 then return nil, math.huge, nil, nil, "UNSUPPORTED_COMPRESSION_CODEC:" .. tostring(selectedCodec) end
		if selectedCodec == 231 and tonumber(self.CompressionEngine.CompactCodecVersion) ~= 231 then return nil, math.huge, nil, nil, "COMPACT_COMPRESSION_UNAVAILABLE" end
		if selectedCodec == 232 and tonumber(self.CompressionEngine.PackedCodecVersion) ~= 232 then return nil, math.huge, nil, nil, "PACKED_COMPRESSION_UNAVAILABLE" end
		if selectedCodec == 233 and tonumber(self.CompressionEngine.RunLengthCodecVersion) ~= 233 then return nil, math.huge, nil, nil, "RLE_COMPRESSION_UNAVAILABLE" end
		local candidate, candidateBytes, candidateTransport = nil, math.huge, nil
		local transportError: string? = nil
		if transport == "auto" or transport == "buffer" then
			local envelope = {Format = RECORD_FORMAT, Codec = selectedCodec, Compressed = true, Encoding = "buffer", Payload = encoded}
			local bytes, sizeError = self:_MeasureStoredValue(envelope)
			if bytes ~= nil then candidate, candidateBytes, candidateTransport = envelope, bytes, "buffer"
			else transportError = "BUFFER_TRANSPORT_SIZE_MEASURE_FAILED:" .. tostring(sizeError) end
		end
		if (transport == "auto" or transport == "base64") and 4 * math.ceil(buffer.len(encoded) / 3) < candidateBytes then
			local success, base64Buffer = pcall(EncodingService.Base64Encode, EncodingService, encoded)
			if success then
				local payload = buffer.tostring(base64Buffer)
				local envelope = {Format = RECORD_FORMAT, Codec = selectedCodec, Compressed = true, Encoding = "base64", Payload = payload}
				local measured, measureErr = self:_MeasureStoredValue(envelope)
				local size = measured or math.huge
				if measured == nil then transportError = transportError or "BASE64_TRANSPORT_SIZE_MEASURE_FAILED:" .. tostring(measureErr) end
				if size < candidateBytes then candidate, candidateBytes, candidateTransport = envelope, size, "base64" end
			else
				transportError = transportError or "BASE64_ENCODE_FAILED:" .. tostring(base64Buffer)
			end
		end
		if candidate == nil then return nil, math.huge, nil, nil, transportError or "NO_COMPRESSION_TRANSPORT_AVAILABLE" end
		return candidate, candidateBytes, candidateTransport, report, nil
	end
	for _, codecMode in ipairs(codecModes) do
		for _, dictionaryEnabled in ipairs(variants) do
			local options = self.Config.CompressionOptions
			if self.Config.CompressionStrategy == "smallest" or alwaysCompressed then
				options = table.clone(options)
				options.StringDictionary = dictionaryEnabled
				if alwaysCompressed or self.Config.SearchAllCodecs then
					options.CompactEncoding = codecMode ~= "legacy"
					options.BitPackedIntegers = codecMode == "packed" or codecMode == "rle"
					options.RunLengthArrays = codecMode == "rle"
				end
			end
			local candidate, candidateBytes, candidateTransport, report, failure = evaluateCandidate(options)
			if candidate == nil then
				candidateFailures += 1
				firstCandidateError = firstCandidateError or failure
			elseif candidateBytes < bestBytes then
				bestEnvelope, bestBytes, bestTransport, bestReport = candidate, candidateBytes, candidateTransport, report
				bestReport.DictionaryEnabled = dictionaryEnabled
				bestReport.CompactEncoding = codecMode ~= "legacy"
				bestReport.BitPackedIntegers = codecMode == "packed" or codecMode == "rle"
				bestReport.RunLengthEncoding = codecMode == "rle"
				bestReport.CandidateMode = codecMode
				bestReport.CandidateHintUsed = hintUsed
			end
		end
	end
	-- The v2.6.5 packet format is assigned envelope codec 250; old codecs stay intact.
	-- Writing remains opt-in until every live server can decode the modern packet.
	if self.Config.EnableModernCompression and self.ModernCompressionEngine then
		local modernOK, modernPacket = pcall(self.ModernCompressionEngine.CompressTablePacket, storageRecord, self.Config.ModernCompressionOptions)
		if modernOK and typeof(modernPacket) == "table" and typeof(modernPacket.Data) == "buffer" then
			local payloadBuffer = modernPacket.Data
			local modernEnvelope, modernBytes, modernTransport = nil, math.huge, nil
			if transport == "auto" or transport == "buffer" then
				local envelope = {Format = RECORD_FORMAT, Codec = MODERN_CODEC, Compressed = true, Encoding = "buffer", Payload = payloadBuffer}
				local bytes = self:_MeasureStoredValue(envelope)
				if bytes ~= nil then modernEnvelope, modernBytes, modernTransport = envelope, bytes, "buffer" end
			end
			if (transport == "auto" or transport == "base64") and 4 * math.ceil(buffer.len(payloadBuffer) / 3) < modernBytes then
				local baseOK, encoded = pcall(EncodingService.Base64Encode, EncodingService, payloadBuffer)
				if baseOK then
					local envelope = {Format = RECORD_FORMAT, Codec = MODERN_CODEC, Compressed = true, Encoding = "base64", Payload = buffer.tostring(encoded)}
					local bytes = self:_MeasureStoredValue(envelope)
					if bytes ~= nil and bytes < modernBytes then modernEnvelope, modernBytes, modernTransport = envelope, bytes, "base64" end
				end
			end
			if modernEnvelope and modernBytes < bestBytes then
				bestEnvelope, bestBytes, bestTransport = modernEnvelope, modernBytes, modernTransport
				bestReport = {
					Engine = "CompressionLatest", EngineVersion = self.ModernCompressionEngineVersion, SelectedCodec = MODERN_CODEC,
					CodecVersion = MODERN_CODEC, Codec = modernPacket.Codec or "modern", EncodedBytes = buffer.len(payloadBuffer),
					DictionaryEnabled = self.Config.ModernCompressionOptions.UseStringDictionary == true,
				}
			end
		else
			candidateFailures += 1
			firstCandidateError = firstCandidateError or ("MODERN_COMPRESSION_FAILED:" .. tostring(modernPacket))
		end
	end
	if hintUsed and (bestEnvelope == nil or bestBytes > self.Config.MaxStoredBytes or bestBytes >= rawBytes) then return self:_EncodeRecord(record, nil) end
	if bestEnvelope == nil then
		if not enforceCompressed and rawBytes <= self.Config.MaxStoredBytes then
			rawReport.SelectionReason = "compression-failed-raw-fallback"
			rawReport.CandidateFailures = candidateFailures
			rawReport.CompressionError = firstCandidateError
			return storageRecord, nil, rawReport
		end
		return nil, firstCandidateError or "NO_COMPRESSION_TRANSPORT_AVAILABLE"
	end
	bestReport.CandidateFailures = candidateFailures
	bestReport.RawStorageEstimate = rawBytes
	bestReport.CompactLock = hasCompactLock
	bestReport.AlternativeCodecCandidates = #variants * #codecModes
	-- The size-first strategy always selects the smallest JSON representation.
	-- Balanced maintains the legacy AllowExpansion behaviour.
	local forceEncode = self.Config.CompressionStrategy == "balanced" and self.Config.CompressionOptions.AllowExpansion == true
	if not enforceCompressed and rawBytes <= self.Config.MaxStoredBytes and not forceEncode and bestBytes >= rawBytes then
		rawReport.DictionaryEnabled = bestReport.DictionaryEnabled
		rawReport.AlternativeCodecCandidates = #variants * #codecModes
		rawReport.CandidateFailures = candidateFailures
		rawReport.SelectionReason = "raw-smaller-or-equal"
		return storageRecord, nil, rawReport
	end
	if bestBytes > self.Config.MaxStoredBytes then
		if not enforceCompressed and rawBytes <= self.Config.MaxStoredBytes then
			rawReport.CandidateFailures = candidateFailures
			rawReport.SelectionReason = "compressed-exceeds-limit"
			return storageRecord, nil, rawReport
		end
		return nil, ("STORED_BYTES_EXCEEDED:%d>%d"):format(enforceCompressed and bestBytes or math.min(rawBytes, bestBytes), self.Config.MaxStoredBytes)
	end
	bestReport.StorageBytes = bestBytes
	bestReport.Transport = bestTransport
	bestReport.PersistedCompressed = true
	bestReport.ForcedBuffer = self.Config.ForceCompressedBuffer
	bestReport.CompressionPolicy = self.Config.CompressionPolicy
	bestReport.CompressionExpanded = bestBytes > rawBytes
	bestReport.ExpansionBytes = math.max(0, bestBytes - rawBytes)
	bestReport.SavedStorageBytes = rawBytes - bestBytes
	bestReport.SelectedCodec = bestEnvelope.Codec
	bestReport.SelectionReason = alwaysCompressed and "always-compressed-smallest" or (self.Config.ForceCompressedBuffer and "forced-buffer" or "compressed-smaller")
	return bestEnvelope, nil, bestReport
end

-- Decodes one v7 record and rejects malformed envelopes before they reach session acquisition.
function NexusDataStore:_DecodeRecord(raw: any): (any?, string?)
	if raw == nil then
		return nil
	end
	local record = raw
	if typeof(raw) ~= "table" then
		return nil, "UNSUPPORTED_RECORD_TYPE:" .. typeof(raw)
	end
	if raw.Compressed == true then
		if raw.Format ~= RECORD_FORMAT then
			return nil, "INVALID_COMPRESSED_ENVELOPE"
		end
		local declaredCodec = tonumber(raw.Codec)
		local isModern = declaredCodec == MODERN_CODEC
		if not isModern and not self.CompressionEngine then
			return nil, "COMPRESSION_ENGINE_UNAVAILABLE:" .. tostring(self.CompressionEngineError)
		end
		if isModern and not self.ModernCompressionEngine then
			return nil, "MODERN_COMPRESSION_UNAVAILABLE:" .. tostring(self.ModernCompressionError)
		end
		local codec = self.CompressionEngine and tonumber(self.CompressionEngine.CodecVersion)
		if not isModern and raw.Codec ~= nil and declaredCodec ~= codec and declaredCodec ~= tonumber(self.CompressionEngine.CompactCodecVersion) and declaredCodec ~= tonumber(self.CompressionEngine.PackedCodecVersion) and declaredCodec ~= tonumber(self.CompressionEngine.RunLengthCodecVersion) then
			return nil, "UNSUPPORTED_COMPRESSION_CODEC:" .. tostring(raw.Codec)
		end

		local decodedBuffer
		if raw.Encoding == "buffer" and typeof(raw.Payload) == "buffer" then
			decodedBuffer = raw.Payload
		elseif raw.Encoding == "base64" and typeof(raw.Payload) == "string" then
			local decodeOK, base64Decoded = pcall(EncodingService.Base64Decode, EncodingService, buffer.fromstring(raw.Payload))
			if not decodeOK then
				return nil, "BASE64_DECODE_FAILED:" .. tostring(base64Decoded)
			end
			decodedBuffer = base64Decoded
		else
			return nil, "INVALID_COMPRESSED_ENVELOPE"
		end

		if not isModern and declaredCodec ~= nil and buffer.len(decodedBuffer) >= 6 and buffer.readu16(decodedBuffer, 4) ~= declaredCodec then
			return nil, "COMPRESSED_ENVELOPE_CODEC_MISMATCH"
		end
		local decoder = isModern and self.ModernCompressionEngine or self.CompressionEngine
		local decoderOptions = isModern and self.Config.ModernCompressionOptions or self.Config.CompressionOptions
		local ok, decoded = pcall(decoder.DecompressTable, decodedBuffer, decoderOptions)
		if not ok then
			return nil, "COMPRESSED_DECODE_FAILED:" .. tostring(decoded)
		end
		record = decoded
	end
	if typeof(record) ~= "table" or record.Format ~= RECORD_FORMAT then
		return nil, "UNSUPPORTED_RECORD_FORMAT"
	end
	if typeof(record.Data) ~= "table" then
		return nil, "INVALID_RECORD_DATA"
	end
	if not safeInteger(record.SchemaVersion) or record.SchemaVersion < 1 then
		return nil, "INVALID_RECORD_SCHEMA_VERSION"
	end
	if not safeInteger(record.Revision) or record.Revision < 0 then
		return nil, "INVALID_RECORD_REVISION"
	end
	if not finiteNumber(record.CreatedAt) or record.CreatedAt < 0 then
		return nil, "INVALID_RECORD_CREATED_AT"
	end
	if not finiteNumber(record.UpdatedAt) or record.UpdatedAt < 0 then
		return nil, "INVALID_RECORD_UPDATED_AT"
	end
	if record.LastCommitId ~= nil and (typeof(record.LastCommitId) ~= "string" or #record.LastCommitId == 0 or #record.LastCommitId > 128) then
		return nil, "INVALID_RECORD_COMMIT_ID"
	end
	if record.Lock ~= nil then
		local lock = record.Lock
		-- Both historical named locks and opt-in compact tuples decode to
		-- exactly the same in-memory lock fields for the session state machine.
		if typeof(lock) == "table" and lock.JobId == nil and lock.SessionId == nil then
			local compact = true
			local count = 0
			for key in pairs(lock) do
				count += 1
				if typeof(key) ~= "number" or key % 1 ~= 0 or key < 1 or key > 4 then
					compact = false
					break
				end
			end
			if not compact or count ~= 4 then
				return nil, "INVALID_COMPACT_RECORD_LOCK"
			end
			lock = {JobId = lock[1], SessionId = lock[2], HeartbeatAt = lock[3], ExpiresAt = lock[4]}
			record = table.clone(record)
			record.Lock = lock
		end
		if typeof(lock) ~= "table"
			or typeof(lock.JobId) ~= "string"
			or #lock.JobId == 0
			or typeof(lock.SessionId) ~= "string"
			or #lock.SessionId == 0
			or not finiteNumber(lock.HeartbeatAt)
			or lock.HeartbeatAt < 0
			or not finiteNumber(lock.ExpiresAt)
			or lock.ExpiresAt < lock.HeartbeatAt then
			return nil, "INVALID_RECORD_LOCK"
		end
	end
	return record
end

-- A failed UpdateAsync can still have committed remotely. Bypass the four-second
-- GetAsync cache when verifying an ambiguous acknowledgement before retrying.
function NexusDataStore:_ReadUncachedRecord(key: string): (any?, string?)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local ok, raw = pcall(self.DataStore.GetAsync, self.DataStore, key, options)
	if not ok then
		return nil, tostring(raw)
	end
	return self:_DecodeRecord(raw)
end

function NexusDataStore:Validate(data: Data): (boolean, string?)
	if typeof(data) ~= "table" then
		return false, "ROOT_DATA_MUST_BE_TABLE"
	end
	local state = {Nodes = 0, Bytes = 0, Seen = {}, MaxBytes = self.Config.MaxDataBytes}
	local ok, err = validateSerializable(data, state, "$", self.Config.MaxDepth, self.Config.MaxDataNodes, 0)
	if not ok then
		self.Metrics.TypeErrors += 1
		return false, err
	end
	if state.Bytes > self.Config.MaxDataBytes then
		return false, ("MAX_DATA_BYTES_EXCEEDED:%d>%d"):format(state.Bytes, self.Config.MaxDataBytes)
	end
	if self.Schema then
		for key, rule in pairs(self.Schema) do
			local ruleOK, ruleErr = validateRule(data[key], rule, "$.'" .. key .. "'")
			if not ruleOK then
				self.Metrics.TypeErrors += 1
				return false, ruleErr
			end
		end
		if self.Config.Strict then
			for key in pairs(data) do
				if typeof(key) == "string" and self.Schema[key] == nil and self.Template[key] == nil then
					return false, "SCHEMA_UNKNOWN_ROOT_KEY:" .. key
				end
			end
		end
	end
	if self.Config.EnforceTemplateTypes then
		local _, templateErr = reconcileTemplate(data, self.Template, true, self.Config.Strict, true)
		if templateErr then
			self.Metrics.TypeErrors += 1
			return false, templateErr
		end
	end
	return true
end

function NexusDataStore:_Reconcile(data: Data): (Data?, string?)
	if not self.Config.Reconcile then
		return data
	end
	return reconcileTemplate(data, self.Template, self.Config.EnforceTemplateTypes, self.Config.Strict)
end

function NexusDataStore:_ApplyMigrations(data: Data, fromVersion: number, key: string): (Data?, string?)
	if fromVersion > self.SchemaVersion then
		return nil, ("SCHEMA_NEWER_THAN_SERVER:%d>%d"):format(fromVersion, self.SchemaVersion)
	end
	-- Reconciliation already copies the data when enabled; avoid a full clone
	-- for the common case in which no migration is required.
	local working = fromVersion == self.SchemaVersion and data or clone(data)
	local version = fromVersion
	while version < self.SchemaVersion do
		local targetVersion = version + 1
		local migration = self.Config.Migrations[targetVersion]
		if not migration then
			return nil, "MIGRATION_MISSING:" .. targetVersion
		end
		local context: MigrationContext = {
			StoreName = self.Config.Name,
			Key = key,
			FromVersion = version,
			ToVersion = targetVersion,
		}
		local ok, migrated = runNonYielding(migration, working, context)
		if not ok then
			return nil, "MIGRATION_FAILED:" .. targetVersion .. ":" .. tostring(migrated)
		end
		if migrated ~= nil then
			if typeof(migrated) ~= "table" then
				return nil, "MIGRATION_MUST_RETURN_TABLE_OR_NIL:" .. targetVersion
			end
			working = migrated
		end
		version = targetVersion
	end
	return working
end

-- UpdateAsync otherwise drops key-associated user IDs and custom metadata.
-- Preserve them when renewing locks, saving, or releasing existing records.
local function persistWithKeyInfo(value: any, keyInfo: any)
	if keyInfo == nil then return value end
	return value, keyInfo:GetUserIds(), keyInfo:GetMetadata()
end

function NexusDataStore:_BuildNewRecord(data: Data): any
	local stamp = unix()
	return {
		Format = RECORD_FORMAT,
		SchemaVersion = self.SchemaVersion,
		Revision = 0,
		CreatedAt = stamp,
		UpdatedAt = stamp,
		Data = data,
		Lock = nil,
	}
end

function NexusDataStore:_LockRecord(record: any, sessionId: string)
	local stamp = unix()
	record.Lock = {
		JobId = self.JobId,
		SessionId = sessionId,
		HeartbeatAt = stamp,
		ExpiresAt = stamp + self.Config.LockTimeout,
	}
end

function NexusDataStore:_OwnsRecord(record: any, session: any): boolean
	local lock = record and record.Lock
	return typeof(lock) == "table"
		and lock.JobId == self.JobId
		and lock.SessionId == session.SessionId
end

function NexusDataStore:_LockIsActive(lock: any): boolean
	return typeof(lock) == "table"
		and typeof(lock.ExpiresAt) == "number"
		and lock.ExpiresAt > unix()
end

function NexusDataStore:_Publish(eventName: string, payload: any)
	if not self.Config.EnableCrossServerEvents and not (self.Config.EnableSessionHandoff and eventName == "Released") then
		return
	end
	task.spawn(function()
		local packet = {
			Version = NexusDataStore.Version,
			Event = eventName,
			Store = self.Config.Name,
			Scope = self.Config.Scope,
			KeyPrefix = self.Config.KeyPrefix,
			JobId = self.JobId,
			Payload = payload,
			At = unix(),
		}
		local ok, err = pcall(MessagingService.PublishAsync, MessagingService, self.Config.CrossServerTopic, packet)
		if not ok then
			self.Metrics.CrossServerPublishFailed += 1
			self:_Fire("CrossServerError", tostring(err))
		end
	end)
end

-- MessagingService is advisory: an owner must still pass the normal release commit.
-- Advisory wakeups only. Persistent UpdateAsync always decides ownership.
function NexusDataStore:_ReadReleaseHint(key: string, ownerSessionId: string): boolean
	if not self.ReleaseHints then return false end
	local ok, hint = pcall(self.ReleaseHints.GetAsync, self.ReleaseHints, key)
	return ok and typeof(hint) == "table" and hint.SessionId == ownerSessionId
end

function NexusDataStore:_PublishReleaseHint(session: any)
	if not self.ReleaseHints then return end
	local map, key, id = self.ReleaseHints, session.Key, session.SessionId
	task.spawn(function()
		pcall(map.SetAsync, map, key, {SessionId = id}, 30)
	end)
end

function NexusDataStore:_PublishHandoffRequest(key: string, ownerJobId: string, ownerSessionId: string)
	if not self.Config.EnableSessionHandoff or not self.CrossServerSubscription or self.Closing or self.Closed then return end
	task.spawn(function()
		if self.Closing or self.Closed then return end
		local packet = {
			Version = NexusDataStore.Version,
			Event = "HandoffRequest",
			Store = self.Config.Name,
			Scope = self.Config.Scope,
			KeyPrefix = self.Config.KeyPrefix,
			JobId = self.JobId,
			Payload = {Key = key, OwnerJobId = ownerJobId, OwnerSessionId = ownerSessionId},
			At = unix(),
		}
		local ok, err = pcall(MessagingService.PublishAsync, MessagingService, self.Config.CrossServerTopic, packet)
		if ok then
			self.Metrics.HandoffRequestsSent += 1
		else
			self.Metrics.HandoffMessagesFailed += 1
			self:_Fire("SessionHandoffError", tostring(err))
		end
	end)
end

-- Ignore stale, mistargeted and cross-store messages; never release a connected player's profile.
function NexusDataStore:_HandleHandoffPacket(packet: any)
	if not self.Config.EnableSessionHandoff or self.Closed or typeof(packet) ~= "table" then return end
	if packet.Store ~= self.Config.Name or packet.Scope ~= self.Config.Scope or packet.KeyPrefix ~= self.Config.KeyPrefix then return end
	if typeof(packet.JobId) ~= "string" or packet.JobId == self.JobId then return end
	if typeof(packet.At) ~= "number" or math.abs(unix() - packet.At) > 30 then return end
	local payload = packet.Payload
	if typeof(payload) ~= "table" or typeof(payload.Key) ~= "string" then return end
	if packet.Event == "Released" then
		if self.HandoffWakeGeneration[payload.Key] == nil then return end
		self.HandoffWakeGeneration[payload.Key] += 1
		self.Metrics.HandoffWakeups += 1
		self:_Fire("SessionHandoffWake", payload.Key)
		return
	end
	if packet.Event ~= "HandoffRequest" or payload.OwnerJobId ~= self.JobId then return end
	local session = self.Sessions[payload.Key]
	if not session or session.SessionId ~= payload.OwnerSessionId or not session:IsActive() or session.Releasing or session.HandoffPending then return end
	if not session.Player or session.Player.Parent == Players then
		self.Metrics.HandoffRequestsDeclined += 1
		return
	end
	session.HandoffPending = true
	self.Metrics.HandoffReleaseAttempts += 1
	task.spawn(function()
		if session:IsActive() and session.Player and session.Player.Parent ~= Players and not self.Closing then
			local protected, ok, err = pcall(self.ReleaseAsync, self, session)
			if not protected or not ok then
				self.Metrics.HandoffReleaseFailed += 1
				self:_Fire("SessionHandoffError", tostring(protected and err or ok))
			end
		end
		session.HandoffPending = false
	end)
end

function NexusDataStore:_WithLocalMutex(map: any, key: string, timeout: number, callback)
	local deadline = now() + timeout
	while map[key] do
		if self.Closed then
			return nil, "STORE_CLOSED"
		end
		if now() >= deadline then
			return nil, "LOCAL_KEY_LOCK_TIMEOUT"
		end
		task.wait(0.02)
	end
	map[key] = true
	local ok, a, b, c = pcall(callback)
	map[key] = nil
	if not ok then
		return nil, "LOCAL_KEY_LOCK_CALLBACK_FAILED:" .. tostring(a)
	end
	return a, b, c
end

function NexusDataStore:_NextSaveAt(timestamp: number): number
	local jitter = self.Config.AutoSaveJitter or 0
	return timestamp + self.Config.AutoSaveInterval * (1 - (if jitter > 0 then jitter * math.random() else 0))
end

function NexusDataStore:_CreateSession(key: string, record: any, sessionId: string, context: OpenContext): Session<Data>
	-- These snapshots are both read-only references until one is replaced.
	-- Sharing them removes a redundant full-data clone on every load.
	local persistedSnapshot = clone(record.Data)
	local session: Session<Data> = setmetatable({
		Store = self,
		Key = key,
		Player = context.Player,
		UserId = context.UserId or (context.Player and context.Player.UserId or nil),
		Context = context,
		Data = clone(record.Data) :: Data,
		Revision = record.Revision or 0,
		SchemaVersion = record.SchemaVersion or self.SchemaVersion,
		SessionId = sessionId,
		Active = true,
		Dirty = false,
		MutationId = 0,
		LastSavedMutationId = 0,
		OpenedAt = now(),
		LastSaveAt = now(),
		LastHeartbeatAt = now(),
		NextAutoSaveAt = self:_NextSaveAt(now()),
		NextDirectScanAt = 0,
		LastPersistedSnapshot = persistedSnapshot :: Data,
		ObservedSnapshot = self.Config.DetectDirectChanges and persistedSnapshot or nil,
		Snapshots = {},
		ChangeJournal = {},
		Watchers = {},
		CommitBusy = false,
		Releasing = false,
		DirectChangeInvalid = false,
		SavePending = false,
		HeartbeatPending = false,
	}, Session) :: any
	self.Sessions[key] = session
	self.SessionById[sessionId] = session
	if session.Player then
		self.SessionByPlayer[session.Player] = session
	end
	return session
end

-- Opens and exclusively locks a v7 record, then migrates, reconciles, and validates it before creating a session.
function NexusDataStore:OpenAsync(key: string | number, context: OpenContext?): (Session<Data>?, string?)
	if self.Closed then
		return nil, "STORE_CLOSED"
	end
	if self.Closing then
		return nil, "STORE_CLOSING"
	end
	local keyOK, normalizedKey = pcall(normalizeDataKey, key, self.Config.KeyPrefix)
	if not keyOK then
		return nil, "INVALID_DATA_KEY:" .. tostring(normalizedKey)
	end
	if context ~= nil and typeof(context) ~= "table" then
		return nil, "INVALID_OPEN_CONTEXT"
	end
	local openContext: OpenContext = context or {}
	if openContext.Player ~= nil and (typeof(openContext.Player) ~= "Instance" or not openContext.Player:IsA("Player")) then
		return nil, "INVALID_CONTEXT_PLAYER"
	end
	if openContext.UserId ~= nil and (not safeInteger(openContext.UserId) or openContext.UserId < 0) then
		return nil, "INVALID_CONTEXT_USER_ID"
	end
	if openContext.Metadata ~= nil and typeof(openContext.Metadata) ~= "table" then
		return nil, "INVALID_CONTEXT_METADATA"
	end
	local openStartedAt = now()
	local openDeadline = openStartedAt + self.Config.LoadTimeout
	-- Count every in-progress open before its first yield, so CloseAsync cannot
	-- finish before an acquiring profile is registered and released.
	self.OpenInFlight += 1
	local openedSession, openError = self:_WithLocalMutex(self.OpenLocks, normalizedKey, self.Config.LoadTimeout, function()
		if self.Closing or self.Closed then
			return nil, "STORE_CLOSING"
		end
		local existing = self.Sessions[normalizedKey]
		if existing and existing:IsActive() then
			if (openContext.Player ~= nil and existing.Player ~= openContext.Player)
				or (openContext.UserId ~= nil and existing.UserId ~= openContext.UserId) then
				return nil, "SESSION_CONTEXT_CONFLICT"
			end
			return existing
		end
		local sessionId = HttpService:GenerateGUID(false)
		local acquireError
		local lockedOwner
		local lastHandoffRequestAt = -math.huge
		self.HandoffWakeGeneration[normalizedKey] = 0
		local recordForSession
		local encodeReport
		local startTime = openStartedAt

		local success, result
		repeat
			local wakeGeneration = self.HandoffWakeGeneration[normalizedKey] or 0
			if self.Closing or self.Closed then return nil, "STORE_CLOSING" end
			if openContext.Player and openContext.Player.Parent ~= Players then return nil, "PLAYER_LEFT" end
			success, result = self:_Retry(function()
				acquireError = nil
				lockedOwner = nil
				recordForSession = nil
				encodeReport = nil
				return self.DataStore:UpdateAsync(normalizedKey, function(raw, keyInfo)
					acquireError = nil
					lockedOwner = nil
					recordForSession = nil
					encodeReport = nil
					local record, decodeErr = self:_DecodeRecord(raw)
					if raw ~= nil and not record then
						acquireError = decodeErr or "DECODE_FAILED"
						return nil
					end
					if record == nil then
						record = self:_BuildNewRecord(clone(self.Template))
					end
					if record.Lock and self:_LockIsActive(record.Lock) then
						local sameOwner = record.Lock.JobId == self.JobId and record.Lock.SessionId == sessionId
						if not sameOwner then
							acquireError = "SESSION_LOCKED"
							lockedOwner = {JobId = record.Lock.JobId, SessionId = record.Lock.SessionId}
							return nil
						end
					end
	
					local schemaVersion = tonumber(record.SchemaVersion) or 1
					local migrated, migrationErr = self:_ApplyMigrations(record.Data :: Data, schemaVersion, normalizedKey)
					if not migrated then
						acquireError = migrationErr
						return nil
					end
					local reconciled, reconcileErr = self:_Reconcile(migrated)
					if not reconciled then
						acquireError = "RECONCILE_FAILED:" .. tostring(reconcileErr)
						return nil
					end
					local valid, validationErr = self:Validate(reconciled)
					if not valid then
						acquireError = "LOAD_VALIDATION_FAILED:" .. tostring(validationErr)
						return nil
					end
					local changedOnLoad = schemaVersion ~= self.SchemaVersion or not deepEqual(record.Data, reconciled)
					record.Data = reconciled :: Data
					record.SchemaVersion = self.SchemaVersion
					if changedOnLoad then
						if record.Revision >= MAX_SAFE_INTEGER then acquireError = "REVISION_EXHAUSTED"; return nil end
						record.Revision += 1
					end
					record.UpdatedAt = unix()
					self:_LockRecord(record, sessionId)
					-- The decoder/record builder already owns this table; session creation
					-- clones the player data, so copying the entire record here is redundant.
					recordForSession = record
					local encoded, encodeErr, currentReport = self:_EncodeRecord(record)
					if encoded == nil then
						acquireError = encodeErr
						return nil
					end
					encodeReport = currentReport
					return persistWithKeyInfo(encoded, keyInfo)
				end)
			end, REQUEST_STANDARD_UPDATE, openDeadline, "LOAD_TIMEOUT")
			if not (self.Config.WaitForSessionLock and success and acquireError == "SESSION_LOCKED") then break end
			local remaining = openDeadline - now()
			if remaining <= 0 then
				acquireError = "SESSION_LOCK_WAIT_TIMEOUT"
				break
			end
			self.Metrics.SessionLockRetries += 1
			self:_Fire("SessionLockWait", normalizedKey, remaining)
			if self.Config.EnableSessionHandoff and lockedOwner and typeof(lockedOwner.JobId) == "string"
				and typeof(lockedOwner.SessionId) == "string" and now() - lastHandoffRequestAt >= self.Config.SessionHandoffCooldown then
				lastHandoffRequestAt = now()
				self:_PublishHandoffRequest(normalizedKey, lockedOwner.JobId, lockedOwner.SessionId)
			end
			local retryDeadline = now() + math.min(self.Config.SessionLockRetryInterval, remaining)
			if self.ReleaseHints and lockedOwner and self:_ReadReleaseHint(normalizedKey, lockedOwner.SessionId) then
				task.wait(math.min(0.25, math.max(0, retryDeadline - now())))
			elseif self.Config.EnableSessionHandoff and self.CrossServerSubscription then
				while not self.Closing and not self.Closed and (self.HandoffWakeGeneration[normalizedKey] or 0) == wakeGeneration do
					local waitLeft = retryDeadline - now()
					if waitLeft <= 0 or (openContext.Player and openContext.Player.Parent ~= Players) then break end
					task.wait(math.min(0.1, waitLeft))
				end
			else
				task.wait(math.max(0, retryDeadline - now()))
			end
		until false

		if not success or (result == nil and acquireError == nil) then
			-- The lock acquisition may have committed even if its acknowledgement was lost.
			local confirmed = self:_ReadUncachedRecord(normalizedKey)
			if confirmed and self:_OwnsRecord(confirmed, {SessionId = sessionId}) then
				success = true
				recordForSession = confirmed
				acquireError = nil
				encodeReport = nil
			else
				self.Metrics.LoadsFailed += 1
				return nil, tostring(result)
			end
		end
		if acquireError then
			self.Metrics.LoadsFailed += 1
			return nil, acquireError
		end
		self:_RecordEncoding(encodeReport)
		local finalRecord = recordForSession
		if finalRecord == nil then
			local decoded, decodeErr = self:_DecodeRecord(result)
			if not decoded then
				self.Metrics.LoadsFailed += 1
				return nil, decodeErr
			end
			finalRecord = decoded
		end
		if not self:_OwnsRecord(finalRecord, {SessionId = sessionId}) or not self:_LockIsActive(finalRecord.Lock) then
			self.Metrics.LoadsFailed += 1
			return nil, "SESSION_ACQUIRE_OWNERSHIP_FAILED"
		end
		local session = self:_CreateSession(normalizedKey, finalRecord, sessionId, openContext)
		self.Metrics.Opened += 1
		self.Metrics.LoadTime += now() - startTime
		self:_Fire("Opened", session)
		self:_Publish("Opened", {Key = normalizedKey, Revision = session.Revision})
		return session
	end)
	self.OpenInFlight -= 1
	self.HandoffWakeGeneration[normalizedKey] = nil
	return openedSession, openError
end

-- Opens a player record while protecting custom PlayerKey handlers from propagating callback errors.
function NexusDataStore:OpenPlayerAsync(player: Player): (Session<Data>?, string?)
	assert(typeof(player) == "Instance" and player:IsA("Player"), "OpenPlayerAsync expects a Player")
	local key
	if self.Config.PlayerKey then
		local ok, result = pcall(self.Config.PlayerKey, player)
		if not ok then
			return nil, "PLAYER_KEY_FAILED:" .. tostring(result)
		end
		key = result
	else
		key = player.UserId
	end
	if typeof(key) ~= "string" and typeof(key) ~= "number" then
		return nil, "PLAYER_KEY_INVALID"
	end
	return self:OpenAsync(key, {
		Player = player,
		UserId = player.UserId,
	})
end

-- Read-only historical browsing. Never acquires ownership or writes player keys.
function NexusDataStore:ListVersionsAsync(key: string | number, limit: number?): ({any}?, string?)
	if self.Closed then return nil, "STORE_CLOSED" end
	if self.Config.MockMode then return nil, "MOCK_HISTORY_UNSUPPORTED" end
	if limit ~= nil and (not safeInteger(limit) or limit < 1 or limit > 100) then return nil, "INVALID_VERSION_LIMIT" end
	local keyOK, normalizedKey = pcall(normalizeDataKey, key, self.Config.KeyPrefix)
	if not keyOK then return nil, "INVALID_DATA_KEY:" .. tostring(normalizedKey) end
	local success, pages = self:_Retry(function()
		return self.DataStore:ListVersionsAsync(normalizedKey, Enum.SortDirection.Descending, nil, nil, limit or 30)
	end, REQUEST_STANDARD_LIST, now() + self.Config.LoadTimeout, "VERSION_LIST_TIMEOUT")
	if not success then return nil, tostring(pages) end
	local pageOK, currentPage = pcall(pages.GetCurrentPage, pages)
	if not pageOK or typeof(currentPage) ~= "table" then return nil, "VERSION_PAGE_FAILED:" .. tostring(currentPage) end
	local output = {}
	for i, item in ipairs(currentPage) do
		if i > (limit or 30) then break end
		output[i] = {Version = item.Version, CreatedTime = item.CreatedTime, IsDeleted = item.IsDeleted == true}
	end
	return output
end

-- Return a historical record as a detached view; it is NOT a live session.
function NexusDataStore:GetVersionAsync(key: string | number, version: string): (Data?, any)
	if self.Closed then return nil, "STORE_CLOSED" end
	if self.Config.MockMode then return nil, "MOCK_HISTORY_UNSUPPORTED" end
	if typeof(version) ~= "string" or #version < 1 or #version > 128 then return nil, "INVALID_VERSION_ID" end
	local keyOK, normalizedKey = pcall(normalizeDataKey, key, self.Config.KeyPrefix)
	if not keyOK then return nil, "INVALID_DATA_KEY:" .. tostring(normalizedKey) end
	local success, raw = self:_Retry(function()
		return self.DataStore:GetVersionAsync(normalizedKey, version)
	end, REQUEST_GET, now() + self.Config.LoadTimeout, "VERSION_READ_TIMEOUT")
	if not success then return nil, tostring(raw) end
	if raw == nil then return nil, "VERSION_NOT_FOUND" end
	local record, err = self:_DecodeRecord(raw)
	if not record then return nil, err end
	return clone(record.Data) :: Data, {
		Version = version, SchemaVersion = record.SchemaVersion, Revision = record.Revision,
		CreatedAt = record.CreatedAt, UpdatedAt = record.UpdatedAt,
	}
end

-- Validate a historical candidate against current schema; no restoration is attempted.
function NexusDataStore:PreviewRestoreAsync(key: string | number, version: string): (any?, string?)
	local historical, details = self:GetVersionAsync(key, version)
	if historical == nil then return nil, tostring(details) end
	local preview, migrationError = self:PreviewMigration(historical, details.SchemaVersion, tostring(key))
	if preview == nil then return nil, "RESTORE_MIGRATION_FAILED:" .. tostring(migrationError) end
	local current, currentDetails = self:PeekAsync(key)
	if current == nil and currentDetails ~= "NOT_FOUND" then return nil, tostring(currentDetails) end
	local changes: {Change} = {}
	diffValues(current or self.Template, preview.Data, {}, changes, {})
	local forecast, forecastError = self:GetStorageForecast(preview.Data)
	if forecast == nil then return nil, "RESTORE_STORAGE_FAILED:" .. tostring(forecastError) end
	return {
		Version = version, CurrentFound = current ~= nil, Historical = details,
		FromSchemaVersion = details.SchemaVersion, ToSchemaVersion = self.SchemaVersion,
		Changes = changes, Data = preview.Data, StorageForecast = forecast,
		ReadOnly = true,
	}
end

-- Read-only record diagnostics. No migration, reconciliation, repair or writes.
function NexusDataStore:_InspectRawRecord(raw: any): RecordDiagnostic
	if raw == nil then return {State = "missing"} end
	local ok, decoded, reason = pcall(self._DecodeRecord, self, raw)
	local sizeOK, size = pcall(function() return #HttpService:JSONEncode(raw) end)
	local bytes = if sizeOK then size else nil
	local codec = if typeof(raw) == "table" and raw.Compressed == true then tonumber(raw.Codec) else nil
	if not ok or not decoded then
		return {State = "invalid", Error = if ok then reason or "DECODE_FAILED" else "DECODE_EXCEPTION", StorageBytes = bytes, Codec = codec}
	end
	local state = {Nodes = 0, Bytes = 0, Seen = {}}
	local valid, err = validateSerializable(decoded.Data, state, "$", self.Config.MaxDepth, self.Config.MaxDataNodes, 0)
	if not valid then return {State = "invalid", Error = err, StorageBytes = bytes, Codec = codec} end
	return {State = "valid", StorageBytes = bytes, Codec = codec, Revision = decoded.Revision, SchemaVersion = decoded.SchemaVersion, Locked = self:_LockIsActive(decoded.Lock)}
end

function NexusDataStore:InspectRecordAsync(key: string | number): (RecordDiagnostic?, string?)
	if self.Closed then return nil, "STORE_CLOSED" end
	local keyOK, normalizedKey = pcall(normalizeDataKey, key, self.Config.KeyPrefix)
	if not keyOK then return nil, "INVALID_DATA_KEY" end
	local ok, raw = self:_Retry(function()
		local options = Instance.new("DataStoreGetOptions")
		options.UseCache = false
		return self.DataStore:GetAsync(normalizedKey, options)
	end, REQUEST_GET, now() + self.Config.LoadTimeout, "INSPECT_TIMEOUT")
	if not ok then return nil, tostring(raw) end
	return self:_InspectRawRecord(raw)
end

function NexusDataStore:PeekAsync(key: string | number): (Data?, {[string]: any} | string?)
	if self.Closed then
		return nil, "STORE_CLOSED"
	end
	local keyOK, normalizedKey = pcall(normalizeDataKey, key, self.Config.KeyPrefix)
	if not keyOK then
		return nil, "INVALID_DATA_KEY:" .. tostring(normalizedKey)
	end
	local loadDeadline = now() + self.Config.LoadTimeout
	local success, raw = self:_Retry(function()
		return self.DataStore:GetAsync(normalizedKey)
	end, REQUEST_GET, loadDeadline, "LOAD_TIMEOUT")
	if not success then
		return nil, tostring(raw)
	end
	if raw == nil then
		return nil, "NOT_FOUND"
	end
	local record, err = self:_DecodeRecord(raw)
	if not record then
		return nil, err
	end
	return clone(record.Data) :: Data, {
		SchemaVersion = record.SchemaVersion,
		Revision = record.Revision,
		CreatedAt = record.CreatedAt,
		UpdatedAt = record.UpdatedAt,
		Locked = self:_LockIsActive(record.Lock),
		LockExpiresAt = record.Lock and record.Lock.ExpiresAt or nil,
	}
end

function NexusDataStore:_ResolveKey(keyOrPlayer: any): string?
	if typeof(keyOrPlayer) == "Instance" and keyOrPlayer:IsA("Player") then
		local session = self.SessionByPlayer[keyOrPlayer]
		if session then
			return session.Key
		end
		local rawKey = keyOrPlayer.UserId
		if self.Config.PlayerKey then
			local ok, result = pcall(self.Config.PlayerKey, keyOrPlayer)
			if not ok then
				self:_Fire("PlayerKeyFailed", keyOrPlayer, tostring(result))
				return nil
			end
			rawKey = result
		end
		local ok, normalized = pcall(normalizeDataKey, rawKey, self.Config.KeyPrefix)
		return ok and normalized or nil
	elseif typeof(keyOrPlayer) == "string" or typeof(keyOrPlayer) == "number" then
		local ok, normalized = pcall(normalizeDataKey, keyOrPlayer, self.Config.KeyPrefix)
		return ok and normalized or nil
	end
	return nil
end

function NexusDataStore:GetSession(keyOrPlayer: string | number | Player): Session<Data>?
	if typeof(keyOrPlayer) == "Instance" and keyOrPlayer:IsA("Player") then
		return self.SessionByPlayer[keyOrPlayer]
	end
	local key = self:_ResolveKey(keyOrPlayer)
	return key and self.Sessions[key] or nil
end

function NexusDataStore:WaitForSession(keyOrPlayer: string | number | Player, timeout: number?): (Session<Data>?, string?)
	if timeout ~= nil and (not finiteNumber(timeout) or timeout < 0) then
		return nil, "INVALID_WAIT_TIMEOUT"
	end
	local isPlayer = typeof(keyOrPlayer) == "Instance" and keyOrPlayer:IsA("Player")
	if not isPlayer and self:_ResolveKey(keyOrPlayer) == nil then return nil, "INVALID_SESSION_KEY" end
	local deadline = now() + (timeout or self.Config.LoadTimeout)
	while not self.Closed and not self.Closing do
		if isPlayer and keyOrPlayer.Parent ~= Players then return nil, "PLAYER_LEFT" end
		local session = self:GetSession(keyOrPlayer)
		if session and session:IsActive() then return session end
		local remaining = deadline - now()
		if remaining <= 0 then break end
		task.wait(math.min(0.05, remaining))
	end
	if self.Closed then return nil, "STORE_CLOSED" end
	if self.Closing then return nil, "STORE_CLOSING" end
	return nil, "SESSION_WAIT_TIMEOUT"
end

function NexusDataStore:_AcquireCommitLock(session: any, absoluteDeadline: number?): (boolean, string?)
	local deadline = absoluteDeadline or (now() + self.Config.SaveTimeout)
	while session.CommitBusy do
		if not session:IsActive() then
			return false, "SESSION_INACTIVE"
		end
		if now() >= deadline then
			return false, "COMMIT_LOCK_TIMEOUT"
		end
		task.wait(0.02)
	end
	if not session:IsActive() then
		return false, "SESSION_INACTIVE"
	end
	session.CommitBusy = true
	return true
end

function NexusDataStore:_ReleaseCommitLock(session: any)
	session.CommitBusy = false
end

function NexusDataStore:_DetectDirectChanges(session: any)
	if not self.Config.DetectDirectChanges or not session:IsActive() then
		return
	end
	if not deepEqual(session.Data, session.ObservedSnapshot) then
		session.Dirty = true
		local cloned, observed = pcall(clone, session.Data)
		if not cloned then
			if not session.DirectChangeInvalid then
				session.MutationId += 1
				self.Metrics.DirectChanges += 1
				self:_Fire("DirectChangeInvalid", session, tostring(observed))
			end
			session.DirectChangeInvalid = true
			return
		end
		session.DirectChangeInvalid = false
		session.MutationId += 1
		session.ObservedSnapshot = observed
		self.Metrics.DirectChanges += 1
		session:_EmitChange(nil, nil, nil)
	end
end

-- Recover an earlier ambiguous acknowledgement before issuing a new commit ID.
-- Never overwrite an unknown owner or revision. Caller holds the commit mutex.
function NexusDataStore:_RecoverPendingCommit(session: any): (boolean, string?)
	local pending = session.PendingCommit
	if not pending then return true end
	local record, readError = self:_ReadUncachedRecord(session.Key)
	if not record then return false, "COMMIT_UNCERTAIN:" .. tostring(readError or "RECORD_MISSING") end
	if record.LastCommitId == pending.Id then
		if pending.Release then
			if record.Lock ~= nil then
				self:_LoseSession(session, "SESSION_LOST")
				return false, "SESSION_LOST"
			end
		elseif not self:_OwnsRecord(record, session) then
			self:_LoseSession(session, "SESSION_LOST")
			return false, "SESSION_LOST"
		end
		session.Revision = record.Revision
		session.LastStorageBytes = nil
		session.CompressionHint = nil
		if record.Lock then
			session.LastHeartbeatAt = now() - math.max(0, unix() - record.Lock.HeartbeatAt)
		end
		if pending.PersistData then
			-- Use the confirmed backend record, not mutable live state.
			local snapshot = clone(record.Data)
			session.LastPersistedSnapshot = snapshot
			session.LastSavedMutationId = pending.MutationId or session.LastSavedMutationId or 0
			session.Dirty = not deepEqual(session.Data, snapshot)
			session.ObservedSnapshot = self.Config.DetectDirectChanges and snapshot or nil
			session.LastSaveAt = now()
			session.NextAutoSaveAt = self:_NextSaveAt(session.LastSaveAt)
		end
		session.PendingCommit = nil
		self.Metrics.RecoveredCommits = (self.Metrics.RecoveredCommits or 0) + 1
		if pending.Release then
			if session.Dirty then
				self:_LoseSession(session, "CONCURRENT_MUTATION_DURING_RELEASE")
				return false, "CONCURRENT_MUTATION_DURING_RELEASE"
			end
			return true, "RELEASE_CONFIRMED"
		end
		return true
	end
	if self:_OwnsRecord(record, session) and record.Revision == pending.BaseRevision then
		-- The uncached record still reflects the pre-attempt revision.
		session.PendingCommit = nil
		return true
	end
	self:_LoseSession(session, "UNRESOLVED_COMMIT_CONFLICT")
	return false, "UNRESOLVED_COMMIT_CONFLICT"
end

function NexusDataStore:_Commit(session: any, release: boolean, reason: string): (boolean, string?)
	if not session or not session:IsActive() then
		return false, "SESSION_INACTIVE"
	end
	local commitStartedAt = now()
	local commitDeadline = commitStartedAt + self.Config.SaveTimeout
	local locked, lockErr = self:_AcquireCommitLock(session, commitDeadline)
	if not locked then
		if self.Config.ProfileOperations then self:_RecordPerformance("DataStoreCommit", commitStartedAt, false) end
		return false, lockErr
	end
	local protectedOK, commitOK, commitErr = pcall(function()
		if session.Releasing and not release then return false, "SESSION_RELEASING" end
		if session.PendingCommit then
			if session.PendingCommit.Release and not release then return false, "RELEASE_UNCERTAIN" end
			local recovered, recoveryStatus = self:_RecoverPendingCommit(session)
			if not recovered then return false, recoveryStatus end
			if recoveryStatus == "RELEASE_CONFIRMED" then return true end
		end
		-- A queued save may have been fully persisted by the earlier writer.
		-- Recheck after acquiring the per-session lock to avoid a duplicate UpdateAsync.
		if not release and reason ~= "heartbeat" and not session.Dirty then
			self:_DetectDirectChanges(session)
			if not session.Dirty then
				self.Metrics.SavesCoalesced += 1
				return true
			end
		end
		local persistData = reason ~= "heartbeat"
		local snapshot: any = nil
		-- Heartbeats only renew ownership; they must not pay for a full direct-change
		-- scan, validation pass, and deep clone of the live player state.
		if persistData then
			-- A clean session needs a direct-write scan before snapshotting. A dirty
			-- session is already going to persist the current live table.
			if not session.Dirty then
				self:_DetectDirectChanges(session)
			end
			if release and not session.Dirty and not deepEqual(session.Data, session.LastPersistedSnapshot) then session.Dirty = true end
			local valid, validationErr = self:Validate(session.Data)
			if not valid then
				return false, "SAVE_VALIDATION_FAILED:" .. tostring(validationErr)
			end
			snapshot = clone(session.Data)
		end
		local hadDirty = session.Dirty
		local mutationIdAtStart = session.MutationId
		local saveError
		local nextRevision = session.Revision
		local startTime = commitStartedAt
		local commitId = HttpService:GenerateGUID(false)
		session.PendingCommit = {Id = commitId, BaseRevision = session.Revision, Release = release, PersistData = persistData, MutationId = mutationIdAtStart}
		local encodeReport

		local success, result = self:_Retry(function()
			saveError = nil
			encodeReport = nil
			return self.DataStore:UpdateAsync(session.Key, function(raw, keyInfo)
				saveError = nil
				encodeReport = nil
				local record, decodeErr = self:_DecodeRecord(raw)
				if not record then
					saveError = decodeErr or "RECORD_MISSING"
					return nil
				end
				if record.LastCommitId == commitId then
					if (release and record.Lock ~= nil) or (not release and not self:_OwnsRecord(record, session)) then
						saveError = "SESSION_LOST"
						return nil
					end
					nextRevision = tonumber(record.Revision) or session.Revision
					-- A previously committed packet is already validated by decoding it.
					-- Reuse its exact wire representation instead of recompressing it.
					return persistWithKeyInfo(raw, keyInfo)
				end
				if not self:_OwnsRecord(record, session) then
					saveError = "SESSION_LOST"
					return nil
				end
				local remoteRevision = tonumber(record.Revision)
				if remoteRevision == nil or remoteRevision ~= session.Revision then
					saveError = "REVISION_CONFLICT"
					return nil
				end
				-- UpdateAsync can invoke this transform more than once. Use the immutable
				-- commit-start dirty state, never live session.Dirty, so every retry writes
				-- the exact same snapshot and revision decision.
				if (hadDirty and persistData) or release then
					local dataChanged = hadDirty and persistData
					if dataChanged and remoteRevision >= MAX_SAFE_INTEGER then saveError = "REVISION_EXHAUSTED"; return nil end
					nextRevision = remoteRevision + (dataChanged and 1 or 0)
					if dataChanged or release then
						record.Data = snapshot
					end
					record.Revision = nextRevision
					record.SchemaVersion = self.SchemaVersion
					record.UpdatedAt = unix()
				end
				if release then
					record.Lock = nil
				else
					self:_LockRecord(record, session.SessionId)
				end
				record.LastCommitId = commitId
				local hint = session.CompressionHint
				if hint and hint.Remaining <= 0 then hint = nil end
				local encoded, encodeErr, currentReport = self:_EncodeRecord(record, hint)
				if encoded == nil then
					saveError = encodeErr
					return nil
				end
				encodeReport = currentReport
				return persistWithKeyInfo(encoded, keyInfo)
			end)
		end, REQUEST_STANDARD_UPDATE, commitDeadline, "SAVE_TIMEOUT")

		if not success or (result == nil and saveError == nil) then
			-- An UpdateAsync error or missing result is not proof that the backend rejected the write.
			-- Verify the unique commit id against an uncached read before failing.
			local confirmed = self:_ReadUncachedRecord(session.Key)
			if confirmed and confirmed.LastCommitId == commitId
				and ((release and confirmed.Lock == nil) or (not release and self:_OwnsRecord(confirmed, session))) then
				success = true
				saveError = nil
				nextRevision = confirmed.Revision
				encodeReport = nil
			else
				self.Metrics.SaveFailed += 1
				self.Metrics.UncertainCommits = (self.Metrics.UncertainCommits or 0) + 1
				return false, "COMMIT_UNCERTAIN:" .. tostring(result)
			end
		end
		if saveError then
			session.PendingCommit = nil
			self.Metrics.SaveFailed += 1
			if saveError == "SESSION_LOST" or saveError == "REVISION_CONFLICT" then
				self:_LoseSession(session, saveError)
			end
			return false, saveError
		end
		session.PendingCommit = nil
		if encodeReport and finiteNumber(encodeReport.StorageBytes) then
			session.LastStorageBytes = encodeReport.StorageBytes
			if (self.Config.CompressionCacheSaves or 0) > 0 and encodeReport.CandidateMode and encodeReport.PersistedCompressed then
				local remaining = if encodeReport.CandidateHintUsed and session.CompressionHint then session.CompressionHint.Remaining - 1 else self.Config.CompressionCacheSaves
				session.CompressionHint = {Mode = encodeReport.CandidateMode, Dictionary = encodeReport.DictionaryEnabled, Remaining = remaining, RawBytes = encodeReport.RawStorageEstimate}
			else session.CompressionHint = nil end
		else session.CompressionHint = nil end
		self:_RecordEncoding(encodeReport)
		session.Revision = nextRevision
		session.LastHeartbeatAt = now()
		local changedDuringCommit = false
		if persistData then
			session.LastSaveAt = now()
			session.NextAutoSaveAt = self:_NextSaveAt(session.LastSaveAt)
			session.LastPersistedSnapshot = snapshot
			session.LastSavedMutationId = mutationIdAtStart
			-- Controlled mutations increment MutationId, which is much cheaper to test
			-- than a deep comparison. Only fall back to deepEqual when direct table edits
			-- are enabled and no tracked mutation occurred during the request.
			changedDuringCommit = session.MutationId ~= mutationIdAtStart
			if not changedDuringCommit and (release or self.Config.DetectDirectChanges) then
				changedDuringCommit = not deepEqual(session.Data, snapshot)
			end
			if changedDuringCommit then
				session.Dirty = true
				session:_ScheduleDirtySave()
				if self.Config.DetectDirectChanges then
					local observedOK, observed = pcall(clone, session.Data)
					session.ObservedSnapshot = if observedOK then observed else snapshot
					session.DirectChangeInvalid = not observedOK
				else session.ObservedSnapshot = nil end
			else
				session.Dirty = false
				session.ObservedSnapshot = self.Config.DetectDirectChanges and snapshot or nil
			end
			self.Metrics.Saved += 1
			self.Metrics.SaveTime += now() - startTime
			self:_Fire("Saved", session, reason, release)
			self:_Publish("Saved", {Key = session.Key, Revision = session.Revision, Release = release})
		end

		if persistData and not changedDuringCommit and (hadDirty or release) then
			local orderedOK, orderedErr = self:_SyncAutoOrdered(session)
			if not orderedOK then
				self:_Fire("OrderedSyncFailed", session, orderedErr)
			end
		end
		if release and changedDuringCommit then
			self:_LoseSession(session, "CONCURRENT_MUTATION_DURING_RELEASE")
			return false, "CONCURRENT_MUTATION_DURING_RELEASE"
		end
		return true
	end)
	self:_ReleaseCommitLock(session)
	if self.Config.ProfileOperations then self:_RecordPerformance("DataStoreCommit", commitStartedAt, protectedOK and commitOK == true) end
	if not protectedOK then
		self.Metrics.SaveFailed += 1
		return false, tostring(commitOK)
	end
	return commitOK, commitErr
end

-- Saves a dirty active session while preserving changes that occur during an in-flight commit.
function NexusDataStore:SaveAsync(session: any, priority: SavePriority?): (boolean, string?)
	if not session or session.Store ~= self or not session:IsActive() then
		return false, "SESSION_INACTIVE"
	end
	if session.Releasing then return false, "SESSION_RELEASING" end
	priority = priority or "high"
	if priority ~= "normal" and priority ~= "high" and priority ~= "critical" then
		return false, "INVALID_SAVE_PRIORITY"
	end
	if session.PendingCommit and session.PendingCommit.Release then return false, "RELEASE_UNCERTAIN" end
	if not session.Dirty and not session.PendingCommit then
		self:_DetectDirectChanges(session)
		if not session.Dirty then return true end
	end
	if priority == "normal" and now() - session.LastSaveAt < self.Config.MinimumSaveInterval then
		return true, "DEFERRED"
	end
	return self:_Commit(session, false, priority)
end

function NexusDataStore:_UnregisterSession(session: any)
	if self.Sessions[session.Key] == session then
		self.Sessions[session.Key] = nil
	end
	if self.SessionById[session.SessionId] == session then
		self.SessionById[session.SessionId] = nil
	end
	if session.Player and self.SessionByPlayer[session.Player] == session then
		self.SessionByPlayer[session.Player] = nil
	end
end

function NexusDataStore:_LoseSession(session: any, reason: string)
	if not session.Active then
		return
	end
	session.Active = false
	session.Releasing = false
	session.PendingCommit = nil
	self:_UnregisterSession(session)
	self.Metrics.SessionLost += 1
	self:_Fire("SessionLost", session, reason)
end

-- Releases ownership safely and rejects normal API mutations while the lock-clearing commit is in flight.
function NexusDataStore:ReleaseAsync(session: any): (boolean, string?)
	if not session or session.Store ~= self then
		return true
	end
	if not session:IsActive() then
		return true
	end
	if session.Releasing then
		local deadline = now() + self.Config.SaveTimeout
		while session.Releasing and session:IsActive() and now() < deadline do
			task.wait(0.02)
		end
		if not session:IsActive() then
			return true
		end
		if session.Releasing then
			return false, "SESSION_RELEASING_TIMEOUT"
		end
	end
	session.Releasing = true
	local ok, err = self:_Commit(session, true, "release")
	if not ok then
		if session.Active then
			session.Releasing = false
		end
		return false, err
	end
	session.Active = false
	session.Releasing = false
	self:_UnregisterSession(session)
	self.Metrics.Released += 1
	self:_PublishReleaseHint(session)
	self:_Fire("Released", session)
	self:_Publish("Released", {Key = session.Key, Revision = session.Revision})
	return true
end

function NexusDataStore:_Heartbeat(session: any): (boolean, string?)
	if not session:IsActive() then return false, "SESSION_INACTIVE" end
	if now() - session.LastHeartbeatAt < self.Config.HeartbeatInterval then return true end
	local ok, err = self:_Commit(session, false, "heartbeat")
	if ok then self.Metrics.Heartbeats += 1; session.NextHeartbeatAttemptAt = nil end
	return ok, err
end

-- Budget-aware background work is bounded per store. Oldest due lock gets priority.
function NexusDataStore:_BackgroundStep(currentTime: number)
	local due = {}
	for _, session in pairs(self.Sessions) do
		if session:IsActive() and not session.Releasing then
			if self.Config.DetectDirectChanges and not session.Dirty and (currentTime >= (session.NextDirectScanAt or 0) or (self.Config.AutoSave and currentTime >= session.NextAutoSaveAt and session.DirectScanCoveredDue ~= session.NextAutoSaveAt)) then
				session.NextDirectScanAt = currentTime + (self.Config.DirectChangeScanInterval or 1)
				self:_DetectDirectChanges(session)
				if not session.Dirty and self.Config.AutoSave and currentTime >= session.NextAutoSaveAt then session.DirectScanCoveredDue = session.NextAutoSaveAt end
			end
			if session:IsActive() and not session.Releasing and not session.CommitBusy and not session.SavePending and not session.HeartbeatPending then
				local heartbeatDue = session.LastHeartbeatAt + self.Config.HeartbeatInterval
				local saveDue = self.Config.AutoSave and session.Dirty and currentTime >= session.NextAutoSaveAt
				local uncertainRelease = session.PendingCommit and session.PendingCommit.Release
				if uncertainRelease then
					if currentTime >= (session.NextRecoveryAt or 0) then
						due[#due + 1] = {Session = session, Kind = "release", Deadline = heartbeatDue, Urgent = currentTime >= heartbeatDue}
					end
				elseif saveDue or (currentTime >= heartbeatDue and currentTime >= (session.NextHeartbeatAttemptAt or 0)) then
					due[#due + 1] = {Session = session, Kind = if saveDue then "save" else "heartbeat", Deadline = if currentTime >= heartbeatDue then heartbeatDue else session.NextAutoSaveAt, Urgent = currentTime >= heartbeatDue}
				end
			end
		end
	end
	table.sort(due, function(a, b)
		if a.Urgent ~= b.Urgent then return a.Urgent end
		return a.Deadline < b.Deadline
	end)
	local available = (self.Config.MaxBackgroundWorkers or 8) - (self.BackgroundInFlight or 0)
	for index = 1, math.min(available, #due) do
		local job = due[index]
		local session = job.Session
		if session:IsActive() and not session.Releasing and not session.CommitBusy and not session.SavePending and not session.HeartbeatPending then
			self.BackgroundInFlight = (self.BackgroundInFlight or 0) + 1
			if job.Kind == "save" then
				session.SavePending = true
				session.NextAutoSaveAt = self:_NextSaveAt(currentTime)
			elseif job.Kind == "release" then
				session.SavePending = true
				session.NextRecoveryAt = currentTime + (self.Config.AutoSaveRetryInterval or 5)
			else session.HeartbeatPending = true end
			task.spawn(function()
				local callOK, ok, err = pcall(function()
					if job.Kind == "save" then return self:SaveAsync(session, "normal") end
					if job.Kind == "release" then return self:ReleaseAsync(session) end
					return self:_Heartbeat(session)
				end)
				session.SavePending = false
				session.HeartbeatPending = false
				self.BackgroundInFlight -= 1
				if job.Kind == "save" and (not callOK or not ok or err == "DEFERRED") then
					if session:IsActive() and session.Dirty then
						local retryDelay = self.Config.AutoSaveRetryInterval or 5
						if err == "DEFERRED" then retryDelay = math.max(1, self.Config.MinimumSaveInterval - (now() - session.LastSaveAt)) end
						session.NextAutoSaveAt = math.min(session.NextAutoSaveAt, now() + retryDelay)
					end
					if not callOK then self:_Fire("AutoSaveFailed", session, tostring(ok))
					elseif not ok then self:_Fire("AutoSaveFailed", session, err) end
				elseif not callOK or not ok then
					if job.Kind == "heartbeat" then session.NextHeartbeatAttemptAt = now() + (self.Config.AutoSaveRetryInterval or 5) end
					self:_Fire(if job.Kind == "release" then "ReleaseRecoveryFailed" else "HeartbeatFailed", session, if callOK then err else tostring(ok))
				end
			end)
		end
	end
end

function NexusDataStore:_BackgroundLoop()
	task.spawn(function()
		while not self.Closed do
			if not self.Closing then
				if self.Config.EnableSoftShutdown then
					self:_SoftShutdownTick(os.time())
					if self.Config.AutoRestartOnPublish then self:_AutoPublishTeleportTick(os.time()) end
				end
				self:_BackgroundStep(now())
			end
			task.wait(1)
		end
	end)
end

-- Concurrent flush is limited to six workers so large servers don't serialize
-- every critical profile save, while respecting Roblox request budgets.
function NexusDataStore:_FlushShutdownConcurrent(deadline: number): (boolean, string?)
	local sessions = {}
	for _, session in pairs(self.Sessions) do
		if session:IsActive() then sessions[#sessions + 1] = session end
	end
	if #sessions == 0 then return true end
	local index = 1
	local pending = math.min(6, #sessions)
	local firstError: string? = nil
	for _ = 1, pending do
		task.spawn(function()
			while true do
				if now() >= deadline then firstError = firstError or "FLUSH_TIMEOUT"; break end
				local slot = index
				index += 1
				if slot > #sessions then break end
				local session = sessions[slot]
				if session:IsActive() then
					local ran, valid, err = pcall(function()
						self:_DetectDirectChanges(session)
						if session.PendingCommit and session.PendingCommit.Release then return self:ReleaseAsync(session) end
						if session.Dirty or session.PendingCommit then return self:SaveAsync(session, "critical") end
						return true
					end)
					if not ran then firstError = firstError or "FLUSH_EXCEPTION:" .. tostring(valid)
					elseif not valid then firstError = firstError or tostring(err) end
				end
			end
			pending -= 1
		end)
	end
	while pending > 0 and now() < deadline do task.wait(0.02) end
	if pending > 0 then return false, "FLUSH_TIMEOUT" end
	if firstError then return false, firstError end
	return true
end

function NexusDataStore:FlushAsync(timeout: number?): (boolean, string?)
	if timeout ~= nil and (not finiteNumber(timeout) or timeout <= 0) then return false, "INVALID_FLUSH_TIMEOUT" end
	local deadline = now() + (timeout or self.Config.SaveTimeout)
	if self.Config.EnableSoftShutdown and self.SoftShutdownState then return self:_FlushShutdownConcurrent(deadline) end
	local sessions = {}
	for _, session in pairs(self.Sessions) do
		table.insert(sessions, session)
	end
	for _, session in ipairs(sessions) do
		if session:IsActive() then
			self:_DetectDirectChanges(session)
			if session.Dirty or session.PendingCommit then
				local remaining = deadline - now()
				if remaining <= 0 then
					return false, "FLUSH_TIMEOUT"
				end
				local ok, err
				if session.PendingCommit and session.PendingCommit.Release then ok, err = self:ReleaseAsync(session)
				else ok, err = self:SaveAsync(session, "critical") end
				if not ok then
					return false, err
				end
			end
		end
	end
	return true
end

function NexusDataStore:ReleaseAllAsync(): {[string]: any}
	local sessions = {}
	for _, session in pairs(self.Sessions) do
		table.insert(sessions, session)
	end
	local results = {}
	for _, session in ipairs(sessions) do
		local ok, err = self:ReleaseAsync(session)
		results[session.Key] = {Success = ok, Error = err}
	end
	return results
end

function NexusDataStore:_HandleLifecycleJoin(player: Player)
	if self.Config.EnableSoftShutdown then player:SetAttribute("NexusDataStoreProfileReady_" .. self.Config.Name, false) end
	local session, err = self:OpenPlayerAsync(player)
	if not session then
		if self.Config.EnableSoftShutdown and player.Parent == Players then player:SetAttribute("NexusDataStoreProfileError_" .. self.Config.Name, tostring(err)) end
		self:_Fire("PlayerLoadFailed", player, err)
		return
	end
	if self.Config.EnableSoftShutdown and player.Parent == Players then
		player:SetAttribute("NexusDataStoreProfileError_" .. self.Config.Name, nil)
		player:SetAttribute("NexusDataStoreProfileReady_" .. self.Config.Name, true)
	end
	if player.Parent ~= Players then
		local released, releaseErr = self:ReleaseAsync(session)
		if not released then
			self:_Fire("PlayerReleaseFailed", player, releaseErr)
		end
	end
end

-- Attaches player join/leave handlers and closes the load-versus-leave race that can otherwise strand a session lock.
function NexusDataStore:AttachPlayerLifecycle()
	if self.LifecycleAttached then
		return
	end
	self.LifecycleAttached = true
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(function()
			self:_HandleLifecycleJoin(player)
		end)
	end
	self.PlayerAddedConnection = Players.PlayerAdded:Connect(function(player)
		task.spawn(function()
			self:_HandleLifecycleJoin(player)
		end)
	end)
	self.PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
		local session = self.SessionByPlayer[player]
		if session then
			task.spawn(function()
				local ok, err = self:ReleaseAsync(session)
				if not ok then
					self:_Fire("PlayerReleaseFailed", player, err)
				end
			end)
		end
	end)
end

-- The platform performs the actual update teleport. NexusDataStore provides
-- restart UI state, pre-flush, freeze-on-final-save and lock-safe departure.
function NexusDataStore:_SetSoftShutdownStatus(status: string)
	local state = self.SoftShutdownState
	if not state then return end
	state.Status = status
	local remote = self.SoftShutdownRemote
	if remote then
		remote:SetAttribute("Status", status)
		remote:SetAttribute("RestartAt", state.RestartAt)
		remote:SetAttribute("Message", state.Message)
		remote:SetAttribute("Source", state.Source)
		remote:FireAllClients(status, state.RestartAt, state.Message, state.Source)
	end
	self:_Fire("SoftShutdownStatus", status, state.RestartAt, state.Message)
end

function NexusDataStore:_OnServerRestartScheduled(restartTime: any, source: any, attributes: any)
	if not self.Config.EnableSoftShutdown or self.Closed or self.Closing then return end
	local timestamp = restartTime and restartTime.UnixTimestamp
	if not finiteNumber(timestamp) or timestamp < 0 then return end
	local message = typeof(attributes) == "table" and attributes.message or nil
	if typeof(message) ~= "string" or #message == 0 then message = "Game servers are updating. Your progress is being saved." end
	message = string.sub(message, 1, 180)
	local sourceName = source and source.Name or "DeveloperUpdate"
	self.SoftShutdownState = {Status = "scheduled", RestartAt = timestamp, Source = tostring(sourceName), Message = message,
		PreSaved = false, FinalSaved = false, SavePending = false, NextAttempt = 0, SaveFailures = 0}
	self.SoftShutdownFrozen = false
	self.Metrics.RestartsScheduled += 1
	self:_SetSoftShutdownStatus("scheduled")
end

function NexusDataStore:_SoftShutdownTick(timestamp: number)
	local state = self.SoftShutdownState
	if not state or self.Closing or self.Closed then return end
	local remaining = state.RestartAt - timestamp
	if remaining > self.Config.SoftShutdownPreSaveSeconds then return end
	local final = remaining <= self.Config.SoftShutdownFreezeSeconds
	if final and not self.SoftShutdownFrozen then
		self.SoftShutdownFrozen = true
		self:_SetSoftShutdownStatus("saving")
	end
	if state.SavePending or timestamp < state.NextAttempt then return end
	if final and state.FinalSaved then
		if state.Source ~= "AutoPublish" and state.Status ~= "ready" then self:_SetSoftShutdownStatus("ready") end
		return
	end
	if not final and state.PreSaved then return end
	state.SavePending = true
	local isFinal = final
	if state.Status ~= "saving" then self:_SetSoftShutdownStatus("saving") end
	task.spawn(function()
		local ok, result, err = pcall(self.FlushAsync, self, math.min(self.Config.SaveTimeout, self.Config.SoftShutdownCloseTimeout))
		state.SavePending = false
		if self.SoftShutdownState ~= state or self.Closed then return end
		if ok and result == true then
			if isFinal then state.FinalSaved = true else state.PreSaved = true end
			self.Metrics.SoftShutdownFlushes += 1
			if self.SoftShutdownFrozen and not isFinal then
				-- An early flush finished after the final-save window began.
				-- Don't claim the update is ready; the final flush is still required.
				state.NextAttempt = 0
				self:_SetSoftShutdownStatus("saving")
			else
				self:_SetSoftShutdownStatus(isFinal and "ready" or "scheduled")
			end
		else
			state.SaveFailures += 1
			state.NextAttempt = os.time() + 2
			self.Metrics.SoftShutdownFlushFailed += 1
			self:_SetSoftShutdownStatus("retrying")
			self:_Fire("SoftShutdownSaveFailed", tostring(ok and err or result))
		end
	end)
end

-- Best-effort Studio publish detection. InsertService returns asset VERSION IDs,
-- not PlaceVersion numbers or an authoritative publish notification.
-- Two consecutive identical changed readings avoid single-sample glitches.
function NexusDataStore:_CheckAutoPublishVersion(): (boolean, string?)
	if not self.Config.AutoRestartOnPublish or self.Closing or self.Closed or self.SoftShutdownState then return false, "NOT_MONITORING" end
	local ran, version = pcall(InsertService.GetLatestAssetVersionAsync, InsertService, game.PlaceId)
	self.Metrics.AutoPublishChecks += 1
	if not ran or not safeInteger(version) or version <= 0 then
		self.Metrics.AutoPublishCheckFailed += 1
		self.AutoPublishLastError = tostring(version)
		self:_Fire("AutoPublishCheckFailed", self.AutoPublishLastError)
		return false, "VERSION_QUERY_FAILED"
	end
	self.AutoPublishLastError = nil
	if self.AutoPublishBaseline == nil then
		self.AutoPublishBaseline = version
		return false, "BASELINE_READY"
	end
	if version == self.AutoPublishBaseline then
		self.AutoPublishCandidate = nil
		self.AutoPublishCandidatesSeen = 0
		return false, "CURRENT_VERSION"
	end
	if self.AutoPublishCandidate ~= version then
		self.AutoPublishCandidate = version
		self.AutoPublishCandidatesSeen = 1
		return false, "CANDIDATE_CHANGED"
	end
	self.AutoPublishCandidatesSeen += 1
	if self.AutoPublishCandidatesSeen < 2 then return false, "CANDIDATE_PENDING" end
	if self.SoftShutdownState then return false, "RESTART_ALREADY_SCHEDULED" end
	local scheduleAt = os.time() + self.Config.AutoPublishCountdownSeconds
	self:_OnServerRestartScheduled(DateTime.fromUnixTimestamp(scheduleAt), {Name = "AutoPublish"}, {
		message = "A new game update was detected. Securing progress before joining an updated server.",
	})
	local scheduledStores = 1
	for store in pairs(activeSoftShutdownStores) do
		if store ~= self and store.Config.EnableSoftShutdown and not store.Closed and not store.Closing and store.SoftShutdownState == nil then
			store:_OnServerRestartScheduled(DateTime.fromUnixTimestamp(scheduleAt), {Name = "AutoPublish"}, {
				message = "A new game update was detected. Securing progress before joining an updated server.",
			})
			scheduledStores += 1
		end
	end
	if scheduledStores == 0 then return false, "NO_ACTIVE_STORES" end
	self.Metrics.AutoPublishDetected += 1
	self:_Fire("AutoPublishDetected", self.AutoPublishBaseline, version, scheduledStores)
	return true
end

function NexusDataStore:_StartAutoPublishWatch()
	if self.AutoPublishWatchStarted then return end
	self.AutoPublishWatchStarted = true
	task.spawn(function()
		while not self.Closed and not self.Closing and self.SoftShutdownState == nil do
			self:_CheckAutoPublishVersion()
			if self.SoftShutdownState then break end
			task.wait(self.Config.AutoPublishPollInterval)
		end
	end)
	self.AutoPublishTeleportFailureConnection = TeleportService.TeleportInitFailed:Connect(function(player, _, err, placeId)
		local state = self.SoftShutdownState
		if not state or state.Source ~= "AutoPublish" or not state.TeleportAttempted then return end
		if placeId ~= game.PlaceId or player.Parent ~= Players then return end
		state.TeleportStarted = false
		state.NextTeleportAttempt = os.time() + 5
		self.Metrics.AutoPublishTeleportFailed += 1
		self:_SetSoftShutdownStatus("teleport-retrying")
		self:_Fire("AutoPublishTeleportFailed", tostring(err))
	end)
end

function NexusDataStore:_AutoPublishTeleportTick(timestamp: number)
	local state = self.SoftShutdownState
	if not state or state.Source ~= "AutoPublish" or self.Closing or self.Closed then return end
	if timestamp < state.RestartAt or not state.FinalSaved then return end
	if state.TeleportStarted and timestamp >= (state.TeleportStartedAt or timestamp) + 30 then
		-- In case teleport initiation succeeded but a player remained with no failure callback.
		state.TeleportStarted = false
		state.NextTeleportAttempt = timestamp + 5
		self:_SetSoftShutdownStatus("teleport-retrying")
	end
	if self.AutoPublishTeleportBusy or state.TeleportStarted or timestamp < (state.NextTeleportAttempt or 0) then return end
	for store in pairs(activeSoftShutdownStores) do
		local peer = store.SoftShutdownState
		if store.Config.EnableSoftShutdown and not store.Closed and not store.Closing
			and (not peer or peer.Source ~= "AutoPublish" or not peer.FinalSaved) then return end
	end
	local players = Players:GetPlayers()
	if #players == 0 then return end
	self.AutoPublishTeleportBusy = true
	state.TeleportStarted = true
	state.TeleportStartedAt = timestamp
	state.TeleportAttempted = true
	self:_SetSoftShutdownStatus("moving")
	self.Metrics.AutoPublishTeleportAttempts += 1
	task.spawn(function()
		local ok, err = pcall(function()
			if not self.AutoPublishTeleportOptions then
				local options = Instance.new("TeleportOptions")
				-- New GUID -> fresh destination, avoids routing players back into outdated public servers.
				options.ReservedServerId = HttpService:GenerateGUID(false)
				self.AutoPublishTeleportOptions = options
			end
			-- Roblox supports at most 50 players in one TeleportAsync request.
			for index = 1, #players, 50 do
				local batch = {}
				for position = index, math.min(index + 49, #players) do
					if players[position].Parent == Players then table.insert(batch, players[position]) end
				end
				if #batch > 0 then TeleportService:TeleportAsync(game.PlaceId, batch, self.AutoPublishTeleportOptions) end
			end
		end)
		self.AutoPublishTeleportBusy = false
		if not ok and self.SoftShutdownState == state and not self.Closed then
			state.TeleportStarted = false
			state.NextTeleportAttempt = os.time() + 5
			self.Metrics.AutoPublishTeleportFailed += 1
			self:_SetSoftShutdownStatus("teleport-retrying")
			self:_Fire("AutoPublishTeleportFailed", tostring(err))
		end
	end)
end

function NexusDataStore:GetAutoPublishStatus(): {[string]: any}
	local state = self.SoftShutdownState
	return {
		Enabled = self.Config.AutoRestartOnPublish == true, BaselineAssetVersion = self.AutoPublishBaseline,
		CandidateAssetVersion = self.AutoPublishCandidate, CandidateChecks = self.AutoPublishCandidatesSeen,
		LastError = self.AutoPublishLastError, RestartScheduled = state ~= nil and state.Source == "AutoPublish",
		TeleportStarted = state ~= nil and state.TeleportStarted == true,
		PollInterval = self.Config.AutoPublishPollInterval,
	}
end

function NexusDataStore:GetSoftShutdownStatus(): {[string]: any}
	local state = self.SoftShutdownState
	if not state then return {Enabled = self.Config.EnableSoftShutdown == true, Status = "idle", Frozen = false} end
	return {Enabled = true, Status = state.Status, RestartAt = state.RestartAt, Source = state.Source,
		Message = state.Message, Frozen = self.SoftShutdownFrozen == true, PreSaved = state.PreSaved,
		FinalSaved = state.FinalSaved, SaveFailures = state.SaveFailures}
end

function NexusDataStore:BindToClose()
	if self.BoundToClose then
		return
	end
	self.BoundToClose = true
	game:BindToClose(function()
		local ok, err = self:CloseAsync(self.Config.EnableSoftShutdown and self.Config.SoftShutdownCloseTimeout or self.Config.SaveTimeout)
		if not ok then warn("[NexusDataStore] BindToClose could not release every session:", err) end
	end)
end

function NexusDataStore:CloseAsync(timeout: number?): (boolean, string?)
	if self.Closed then
		return true
	end
	if self.Closing then
		return false, "CLOSE_IN_PROGRESS"
	end
	if timeout ~= nil and (not finiteNumber(timeout) or timeout <= 0) then
		return false, "INVALID_CLOSE_TIMEOUT"
	end
	self.Closing = true
	local deadline = now() + (timeout or self.Config.SaveTimeout)
	local wasFrozen = self.SoftShutdownFrozen
	if self.Config.EnableSoftShutdown then self.SoftShutdownFrozen = true end
	while self.OpenInFlight > 0 and now() < deadline do
		task.wait(0.02)
	end
	if self.OpenInFlight > 0 then
		self.Closing = false
		self.SoftShutdownFrozen = wasFrozen
		self:_Fire("CloseFailed", "OPEN_IN_FLIGHT_TIMEOUT")
		return false, "OPEN_IN_FLIGHT_TIMEOUT"
	end
	local sessions = {}
	for _, session in pairs(self.Sessions) do
		table.insert(sessions, session)
	end
	local firstError: string? = nil
	local index = 1
	local pending = math.min(self.Config.MaxBackgroundWorkers or 8, #sessions)
	for _ = 1, pending do
		task.spawn(function()
			while now() < deadline do
				local slot = index
				index += 1
				if slot > #sessions then break end
				local session = sessions[slot]
				if session:IsActive() then
					local ran, ok, err = pcall(self.ReleaseAsync, self, session)
					if not ran then firstError = firstError or "RELEASE_EXCEPTION:" .. tostring(ok)
					elseif not ok then firstError = firstError or err or "RELEASE_FAILED" end
				end
			end
			pending -= 1
		end)
	end
	while pending > 0 and now() < deadline do task.wait(0.03) end
	if pending > 0 or index <= #sessions then firstError = firstError or "CLOSE_TIMEOUT" end
	-- Do not permanently stop heartbeats/saves while any active session
	-- remains unreleased. Leave the store open so callers can retry CloseAsync.
	for _, session in pairs(self.Sessions) do
		if session:IsActive() then
			firstError = firstError or "ACTIVE_SESSIONS_REMAIN"
			break
		end
	end
	if firstError ~= nil then
		self.Closing = false
		self.SoftShutdownFrozen = wasFrozen
		self:_Fire("CloseFailed", firstError)
		return false, firstError
	end
	activeSoftShutdownStores[self] = nil
	if self.AutoPublishTeleportFailureConnection then self.AutoPublishTeleportFailureConnection:Disconnect() end
	if self.ServerRestartConnection then self.ServerRestartConnection:Disconnect() end
	if self.CrossServerSubscription then
		pcall(function()
			self.CrossServerSubscription:Disconnect()
		end)
	end
	if self.PlayerAddedConnection then
		self.PlayerAddedConnection:Disconnect()
	end
	if self.PlayerRemovingConnection then
		self.PlayerRemovingConnection:Disconnect()
	end
	self.Closed = true
	self.Closing = false
	self:_Fire("Closed", firstError)
	return firstError == nil, firstError
end

-- Optional timings are disabled by default to avoid clock reads on hot paths.
function NexusDataStore:_RecordPerformance(operation: string, startedAt: number?, success: boolean)
	if startedAt == nil then return end
	local elapsedMs = math.max(0, (now() - startedAt) * 1000)
	local entry = self.Performance[operation]
	if not entry then
		entry = {Count = 0, Failures = 0, TotalMs = 0, MaxMs = 0}
		self.Performance[operation] = entry
	end
	entry.Count += 1
	entry.TotalMs += elapsedMs
	entry.MaxMs = math.max(entry.MaxMs, elapsedMs)
	if not success then entry.Failures += 1 end
end

function NexusDataStore:GetPerformanceReport(): {[string]: any}
	local operations = clone(self.Performance)
	for _, entry in pairs(operations) do
		entry.AverageMs = entry.Count > 0 and entry.TotalMs / entry.Count or 0
	end
	return {Enabled = self.Config.ProfileOperations, Operations = operations,
		NoopMutations = self.Metrics.NoopMutations, SavesCoalesced = self.Metrics.SavesCoalesced}
end

function NexusDataStore:GetMetrics()
	local output = clone(self.Metrics)
	local active = 0
	local dirty = 0
	for _, session in pairs(self.Sessions) do
		if session:IsActive() then
			active += 1
			if session.Dirty then
				dirty += 1
			end
		end
	end
	output.BackgroundInFlight = self.BackgroundInFlight or 0
	output.ActiveSessions = active
	output.DirtySessions = dirty
	output.AverageLoadTime = output.Opened > 0 and output.LoadTime / output.Opened or 0
	output.AverageSaveTime = output.Saved > 0 and output.SaveTime / output.Saved or 0
	return output
end

function NexusDataStore:GetHealth()
	local budgets = {}
	local requestMap = {
		StandardRead = REQUEST_GET,
		StandardWrite = REQUEST_UPDATE,
		OrderedRead = REQUEST_ORDERED_READ,
		OrderedWrite = REQUEST_ORDERED_WRITE,
		OrderedList = REQUEST_ORDERED_LIST,
		OrderedRemove = REQUEST_ORDERED_REMOVE,
	}
	for name, requestType in pairs(requestMap) do
		if requestType and not self.Config.MockMode then
			local ok, value = pcall(DataStoreService.GetRequestBudgetForRequestType, DataStoreService, requestType)
			budgets[name] = ok and value or -1
		end
	end
	return {
		Version = NexusDataStore.Version,
		RecordFormat = RECORD_FORMAT,
		CompressionVersion = self.CompressionEngineVersion,
		ModernCompressionVersion = self.ModernCompressionEngineVersion,
		ModernCompressionWrites = self.Config.EnableModernCompression,
		MockMode = self.Config.MockMode == true,
		Closed = self.Closed,
		Closing = self.Closing,
		JobId = self.JobId,
		Budgets = budgets,
		Metrics = self:GetMetrics(),
	}
end

function NexusDataStore:GetTemplate(): Data
	return clone(self.Template) :: Data
end

function NexusDataStore:GetSchema()
	return clone(self.Schema)
end

-- Preview migration and reconciliation entirely in memory. This never opens, locks,
-- or writes a DataStore key. Migration callbacks should not perform external actions.
function NexusDataStore:PreviewMigration(data: Data, fromVersion: number, key: string?): (any?, string?)
	if typeof(data) ~= "table" then return nil, "ROOT_DATA_MUST_BE_TABLE" end
	if not safeInteger(fromVersion) or fromVersion < 1 then return nil, "INVALID_SCHEMA_VERSION" end
	if key ~= nil and (typeof(key) ~= "string" or #key == 0) then return nil, "INVALID_PREVIEW_KEY" end
	local cloned, source = pcall(clone, data)
	if not cloned then return nil, "INVALID_PREVIEW_DATA:" .. tostring(source) end
	local migrated, migrationError = self:_ApplyMigrations(clone(source), fromVersion, key or "preview")
	if not migrated then return nil, migrationError end
	local reconciled, reconcileError = self:_Reconcile(migrated)
	if not reconciled then return nil, "RECONCILE_FAILED:" .. tostring(reconcileError) end
	local valid, validationError = self:Validate(reconciled)
	if not valid then return nil, "PREVIEW_VALIDATION_FAILED:" .. tostring(validationError) end
	local changes: {Change} = {}
	diffValues(source, reconciled, {}, changes, {})
	return {FromVersion = fromVersion, ToVersion = self.SchemaVersion, Data = clone(reconciled), Changes = changes, Changed = #changes > 0}
end

-- Estimate the actual stored-record envelope with the current codec and lock
-- options. Neither the supplied profile nor a backend key is modified.
function NexusDataStore:GetStorageForecast(dataOrSession: any, warningRatio: number?): (StorageForecast?, string?)
	local ratio = warningRatio == nil and 0.8 or warningRatio
	if not finiteNumber(ratio) or ratio < 0 or ratio > 1 then return nil, "INVALID_WARNING_RATIO" end
	local sessionReport = typeof(dataOrSession) == "table" and dataOrSession.Store == self and typeof(dataOrSession.IsActive) == "function" and dataOrSession:IsActive()
	local data = sessionReport and dataOrSession.Data or dataOrSession
	local valid, err = self:Validate(data)
	if not valid then return nil, err end
	local record = self:_BuildNewRecord(clone(data))
	record.LastCommitId = "b168f93d-89d3-4a72-8c90-53b7d124ea61"
	if sessionReport then
		record.Revision = dataOrSession.Revision
		self:_LockRecord(record, dataOrSession.SessionId)
	end
	local encoded, encodeError, report = self:_EncodeRecord(record)
	if encoded == nil then return nil, encodeError end
	local used = report.StorageBytes
	local capacity = self.Config.MaxStoredBytes
	local utilization = used / capacity
	return {StorageBytes = used, CapacityBytes = capacity, RemainingBytes = math.max(0, capacity - used),
		Utilization = utilization, WarningRatio = ratio, NearLimit = utilization >= ratio,
		Transport = report.Transport, IncludesSessionLock = sessionReport, RawStorageEstimate = report.RawStorageEstimate,
		SelectedCodec = report.SelectedCodec, Compressed = report.PersistedCompressed, SelectionReason = report.SelectionReason,
		SavedStorageBytes = report.SavedStorageBytes, ExpansionBytes = report.ExpansionBytes,
		CandidatesChecked = report.AlternativeCodecCandidates, CandidateFailures = report.CandidateFailures, RunLengthRuns = report.RunLengthRuns, RunLengthValues = report.RunLengthValues,
		PackedIntegerValues = report.PackedIntegerValues,
		PackedIntegerValueBits = report.PackedIntegerValueBits}
end

function NexusDataStore:GetVersion(): string
	return NexusDataStore.Version
end

function NexusDataStore:EncodeCompressed(data: any): (buffer?, any)
	if not self.CompressionEngine then
		return nil, "COMPRESSION_ENGINE_UNAVAILABLE:" .. tostring(self.CompressionEngineError)
	end
	local ok, encoded, report = pcall(self.CompressionEngine.CompressTablePacket, data, self.Config.CompressionOptions)
	if not ok then
		return nil, tostring(encoded)
	end
	return encoded, report
end

function NexusDataStore:DecodeCompressed(raw: buffer): (any?, string?)
	if not self.CompressionEngine then
		return nil, "COMPRESSION_ENGINE_UNAVAILABLE:" .. tostring(self.CompressionEngineError)
	end
	local ok, decoded = pcall(self.CompressionEngine.DecompressTable, raw, self.Config.CompressionOptions)
	if not ok then
		return nil, tostring(decoded)
	end
	return decoded
end

-- Reports packet and persistence transport sizes using the same JSON-size measurement Roblox documents for DataStore limits.
function NexusDataStore:GetCompressionReport(dataOrSession: any): (any?, string?)
	if not self.CompressionEngine then
		return nil, "COMPRESSION_ENGINE_UNAVAILABLE:" .. tostring(self.CompressionEngineError)
	end
	local data = dataOrSession
	if typeof(dataOrSession) == "table" and dataOrSession.Store == self then
		data = dataOrSession.Data
	end
	local valid, validationErr = self:Validate(data)
	if not valid then
		return nil, validationErr
	end

	-- Reuse the exact persistence selection path so reports cannot drift away from
	-- what SaveAsync will actually write.
	local record = self:_BuildNewRecord(clone(data))
	local sessionReport = typeof(dataOrSession) == "table" and dataOrSession.Store == self and typeof(dataOrSession.IsActive) == "function" and dataOrSession:IsActive()
	if sessionReport then
		record.Revision = dataOrSession.Revision
		self:_LockRecord(record, dataOrSession.SessionId)
	end
	local encoded, encodeErr, report = self:_EncodeRecord(record)
	if encoded == nil then
		return nil, encodeErr
	end
	report.IncludesSessionLock = sessionReport
	return report
end

local function normalizeOrderedKey(key: any): string
	assert(typeof(key) == "string" or typeof(key) == "number", "OrderedDataStore key must be a string or number")
	if typeof(key) == "number" then
		assert(finiteNumber(key), "Numeric OrderedDataStore key must be finite")
	end
	local output = tostring(key)
	assert(#output > 0 and #output <= 50, "OrderedDataStore key must be 1-50 bytes")
	return output
end

function OrderedStore.new(parent: any, alias: string, config: any)
	assert(typeof(alias) == "string" and #alias > 0, "OrderedDataStore alias must be a non-empty string")
	assert(typeof(config) == "table", "OrderedDataStore config must be a table")
	local name = config.Name or (parent.Config.Name .. "_" .. alias)
	local scope = config.Scope or parent.Config.Scope
	local mode = config.Mode or "max"
	assert(typeof(name) == "string" and #name > 0 and #name <= 50, "OrderedDataStore Name must be 1-50 bytes")
	assert(typeof(scope) == "string" and #scope > 0 and #scope <= 50, "OrderedDataStore Scope must be 1-50 bytes")
	assert(mode == "set" or mode == "max" or mode == "min", "OrderedDataStore Mode must be set, max, or min")
	if config.ToNumber ~= nil then
		assert(typeof(config.ToNumber) == "function", "OrderedDataStore ToNumber must be a function")
	end
	if config.KeyFromSession ~= nil then
		assert(typeof(config.KeyFromSession) == "function", "OrderedDataStore KeyFromSession must be a function")
	end
	if config.ClampMin ~= nil then
		assert(finiteNumber(config.ClampMin), "OrderedDataStore ClampMin must be finite")
	end
	if config.ClampMax ~= nil then
		assert(finiteNumber(config.ClampMax), "OrderedDataStore ClampMax must be finite")
	end
	if config.Round ~= nil then
		assert(config.Round == "nearest" or config.Round == "floor" or config.Round == "ceil", "OrderedDataStore Round must be nearest, floor, or ceil")
	end
	if config.Path ~= nil then
		local pathOK, pathErr = pcall(normalizePath, config.Path)
		assert(pathOK, "OrderedDataStore Path invalid: " .. tostring(pathErr))
	end
	if config.AutoSync == true then
		assert(config.Path ~= nil, "OrderedDataStore AutoSync requires Path")
	end
	if config.Integer == true then
		assert(config.ClampMin == nil or safeInteger(config.ClampMin), "OrderedDataStore integer ClampMin must be a safe integer")
		assert(config.ClampMax == nil or safeInteger(config.ClampMax), "OrderedDataStore integer ClampMax must be a safe integer")
	end
	if config.ClampMin ~= nil and config.ClampMax ~= nil then
		assert(config.ClampMax >= config.ClampMin, "OrderedDataStore ClampMax must be >= ClampMin")
	end
	return setmetatable({
		Parent = parent,
		Alias = alias,
		Name = name,
		Scope = scope,
		Path = config.Path,
		Mode = mode,
		AutoSync = config.AutoSync == true,
		ToNumber = config.ToNumber,
		KeyFromSession = config.KeyFromSession,
		ClampMin = config.ClampMin,
		ClampMax = config.ClampMax,
		Integer = config.Integer == true,
		Round = config.Round,
		RemoveWhenNil = config.RemoveWhenNil == true,
		DataStore = DataStoreService:GetOrderedDataStore(name, scope),
		KeyLocks = {},
	}, OrderedStore)
end

function OrderedStore:_WithKeyLock(key: string, callback)
	local deadline = now() + self.Parent.Config.SaveTimeout
	while self.KeyLocks[key] do
		if now() >= deadline then
			return false, "ORDERED_KEY_LOCK_TIMEOUT"
		end
		task.wait(0.02)
	end
	self.KeyLocks[key] = true
	local ok, a, b, c = pcall(callback)
	self.KeyLocks[key] = nil
	if not ok then
		return false, tostring(a)
	end
	return a, b, c
end

function OrderedStore:_NormalizeValue(value: any, session: any?): (number?, string?)
	if self.ToNumber then
		local ok, projected = pcall(self.ToNumber, value, session)
		if not ok then
			return nil, "ORDERED_TO_NUMBER_FAILED:" .. tostring(projected)
		end
		value = projected
	end
	if value == nil then
		return nil, "ORDERED_VALUE_NIL"
	end
	if not finiteNumber(value) then
		return nil, "ORDERED_VALUE_MUST_BE_FINITE_NUMBER"
	end
	if self.ClampMin ~= nil then
		value = math.max(value, self.ClampMin)
	end
	if self.ClampMax ~= nil then
		value = math.min(value, self.ClampMax)
	end
	if self.Round == "nearest" then
		value = value >= 0 and math.floor(value + 0.5) or math.ceil(value - 0.5)
	elseif self.Round == "floor" then
		value = math.floor(value)
	elseif self.Round == "ceil" then
		value = math.ceil(value)
	end
	if self.Integer and not safeInteger(value) then
		return nil, "ORDERED_VALUE_MUST_BE_SAFE_INTEGER"
	end
	return value
end

function OrderedStore:_SessionKey(session: any): (string?, string?)
	local rawKey
	if self.KeyFromSession then
		local ok, result = pcall(self.KeyFromSession, session)
		if not ok then
			return nil, "ORDERED_KEY_FROM_SESSION_FAILED:" .. tostring(result)
		end
		rawKey = result
	elseif session.UserId then
		rawKey = session.UserId
	else
		rawKey = session.Key
	end
	local ok, result = pcall(normalizeOrderedKey, rawKey)
	if not ok then
		return nil, tostring(result)
	end
	return result
end

-- Reads one numeric ordered value with backend and configured integer validation.
function OrderedStore:GetAsync(key: any): (boolean, any)
	key = normalizeOrderedKey(key)
	local success, result = self.Parent:_Retry(function()
		return self.DataStore:GetAsync(key)
	end, REQUEST_ORDERED_READ)
	if not success then
		self.Parent.Metrics.OrderedReadFailed += 1
		return false, tostring(result)
	end
	if result ~= nil and not finiteNumber(result) then
		return false, "ORDERED_BACKEND_RETURNED_INVALID_NUMBER"
	end
	if result ~= nil and self.Integer and not safeInteger(result) then
		return false, "ORDERED_BACKEND_RETURNED_NON_INTEGER"
	end
	self.Parent.Metrics.OrderedReads += 1
	return true, result
end

function OrderedStore:SetAsync(key: any, value: any): (boolean, any)
	key = normalizeOrderedKey(key)
	local normalized, err = self:_NormalizeValue(value)
	if normalized == nil then
		return false, err
	end
	return self:_WithKeyLock(key, function()
		local success, result = self.Parent:_Retry(function()
			return self.DataStore:SetAsync(key, normalized)
		end, REQUEST_ORDERED_WRITE)
		if not success then
			self.Parent.Metrics.OrderedWriteFailed += 1
			return false, tostring(result)
		end
		self.Parent.Metrics.OrderedWrites += 1
		return true, normalized
	end)
end

-- Atomically transforms one ordered value; the callback must remain non-yielding and retry-safe for Roblox UpdateAsync.
function OrderedStore:UpdateAsync(key: any, transform): (boolean, any, any?)
	key = normalizeOrderedKey(key)
	assert(typeof(transform) == "function", "OrderedDataStore UpdateAsync transform required")
	return self:_WithKeyLock(key, function()
		local callbackError
		local cancelled = false
		local nextValue
		local success, result = self.Parent:_Attempt(function()
			return self.DataStore:UpdateAsync(key, function(oldValue)
				callbackError = nil
				cancelled = false
				nextValue = nil
				if oldValue ~= nil and not finiteNumber(oldValue) then
					callbackError = "ORDERED_BACKEND_RETURNED_INVALID_NUMBER"
					error(callbackError)
				end
				if oldValue ~= nil and self.Integer and not safeInteger(oldValue) then
					callbackError = "ORDERED_BACKEND_RETURNED_NON_INTEGER"
					error(callbackError)
				end
				local ok, transformed = pcall(transform, oldValue)
				if not ok then
					callbackError = tostring(transformed)
					error(callbackError)
				end
				if transformed == nil then
					cancelled = true
					return nil
				end
				local normalized, normalizeErr = self:_NormalizeValue(transformed)
				if normalized == nil then
					callbackError = normalizeErr
					error(callbackError)
				end
				nextValue = normalized
				return normalized
			end)
		end, REQUEST_ORDERED_UPDATE)
		if not success then
			self.Parent.Metrics.OrderedWriteFailed += 1
			return false, callbackError or tostring(result)
		end
		self.Parent.Metrics.OrderedUpdates += 1
		if cancelled then
			self.Parent.Metrics.OrderedNoops += 1
			return true, result, "CANCELLED"
		end
		self.Parent.Metrics.OrderedWrites += 1
		return true, nextValue or result
	end)
end

function OrderedStore:MaxAsync(key: any, value: any)
	local normalized, err = self:_NormalizeValue(value)
	if normalized == nil then
		return false, err
	end
	return self:UpdateAsync(key, function(oldValue)
		if oldValue == nil or normalized > oldValue then
			return normalized
		end
		return nil
	end)
end

function OrderedStore:MinAsync(key: any, value: any)
	local normalized, err = self:_NormalizeValue(value)
	if normalized == nil then
		return false, err
	end
	return self:UpdateAsync(key, function(oldValue)
		if oldValue == nil or normalized < oldValue then
			return normalized
		end
		return nil
	end)
end

-- Increments ordered values without using IncrementAsync for floating-point stores, since Roblox IncrementAsync requires integer operands.
function OrderedStore:IncrementAsync(key: any, delta: number?): (boolean, any)
	key = normalizeOrderedKey(key)
	delta = delta or 1
	if not finiteNumber(delta) then
		return false, "ORDERED_DELTA_MUST_BE_FINITE_NUMBER"
	end
	if not self.Integer or self.ClampMin ~= nil or self.ClampMax ~= nil or self.Round ~= nil then
		return self:UpdateAsync(key, function(oldValue)
			return (oldValue or 0) + delta
		end)
	end
	if not safeInteger(delta) then
		return false, "ORDERED_DELTA_MUST_BE_SAFE_INTEGER"
	end
	return self:_WithKeyLock(key, function()
		local success, result = self.Parent:_Attempt(function()
			return self.DataStore:IncrementAsync(key, delta)
		end, REQUEST_ORDERED_WRITE)
		if not success then
			self.Parent.Metrics.OrderedWriteFailed += 1
			return false, tostring(result)
		end
		if not safeInteger(result) then
			return false, "ORDERED_BACKEND_RETURNED_INVALID_INTEGER"
		end
		self.Parent.Metrics.OrderedWrites += 1
		return true, result
	end)
end

function OrderedStore:RemoveAsync(key: any): (boolean, any)
	key = normalizeOrderedKey(key)
	return self:_WithKeyLock(key, function()
		local success, result = self.Parent:_Retry(function()
			return self.DataStore:RemoveAsync(key)
		end, REQUEST_ORDERED_REMOVE)
		if not success then
			self.Parent.Metrics.OrderedWriteFailed += 1
			return false, tostring(result)
		end
		self.Parent.Metrics.OrderedRemoves += 1
		return true, result
	end)
end

function OrderedStore:WriteAsync(key: any, value: any, mode: OrderedWriteMode?): (boolean, any)
	mode = mode or self.Mode
	if mode == "set" then
		return self:SetAsync(key, value)
	elseif mode == "max" then
		return self:MaxAsync(key, value)
	elseif mode == "min" then
		return self:MinAsync(key, value)
	end
	return false, "INVALID_ORDERED_MODE"
end

function OrderedStore:GetSortedAsync(ascending: boolean?, pageSize: number?, minimum: number?, maximum: number?): (boolean, any)
	pageSize = pageSize or 50
	assert(safeInteger(pageSize) and pageSize >= 1 and pageSize <= 100, "pageSize must be an integer from 1 to 100")
	if minimum ~= nil then
		assert(safeInteger(minimum), "minimum must be a safe integer")
	end
	if maximum ~= nil then
		assert(safeInteger(maximum), "maximum must be a safe integer")
	end
	if minimum ~= nil and maximum ~= nil then
		assert(maximum >= minimum, "maximum must be >= minimum")
	end
	local success, pages = self.Parent:_Retry(function()
		return self.DataStore:GetSortedAsync(ascending == true, pageSize, minimum, maximum)
	end, REQUEST_ORDERED_LIST)
	if not success then
		self.Parent.Metrics.OrderedReadFailed += 1
		return false, tostring(pages)
	end
	self.Parent.Metrics.OrderedReads += 1
	return true, pages
end

function OrderedStore:GetPageAsync(ascending: boolean?, pageSize: number?, minimum: number?, maximum: number?): (boolean, any)
	local ok, pages = self:GetSortedAsync(ascending, pageSize, minimum, maximum)
	if not ok then
		return false, pages
	end
	local entries = pages:GetCurrentPage()
	local output = table.create(#entries)
	for index, entry in ipairs(entries) do
		output[index] = {Key = entry.key, Value = entry.value, Rank = index}
	end
	return true, output
end

function OrderedStore:GetTopAsync(limit: number?, minimum: number?, maximum: number?)
	return self:GetPageAsync(false, limit or 10, minimum, maximum)
end

function OrderedStore:GetBottomAsync(limit: number?, minimum: number?, maximum: number?)
	return self:GetPageAsync(true, limit or 10, minimum, maximum)
end

function OrderedStore:GetRankAsync(key: any, ascending: boolean?, maxPages: number?): (boolean, any)
	key = normalizeOrderedKey(key)
	maxPages = maxPages or 10
	assert(safeInteger(maxPages) and maxPages >= 1, "maxPages must be a positive integer")
	local ok, pages = self:GetSortedAsync(ascending, 100)
	if not ok then
		return false, pages
	end
	local rank = 0
	for _ = 1, maxPages do
		local page = pages:GetCurrentPage()
		for _, entry in ipairs(page) do
			rank += 1
			if tostring(entry.key) == key then
				return true, {Rank = rank, Key = entry.key, Value = entry.value}
			end
		end
		if pages.IsFinished then
			return false, "ORDERED_KEY_NOT_FOUND"
		end
		local advanced, advanceErr = self.Parent:_Retry(function()
			return pages:AdvanceToNextPageAsync()
		end, REQUEST_ORDERED_LIST)
		if not advanced then
			return false, tostring(advanceErr)
		end
	end
	return false, "RANK_SCAN_LIMIT"
end

function OrderedStore:SyncSessionAsync(session: any): (boolean, any)
	if self.Path == nil then
		return false, "ORDERED_PATH_NOT_CONFIGURED"
	end
	if not session or not session:IsActive() then
		return false, "SESSION_INACTIVE"
	end
	local key, keyErr = self:_SessionKey(session)
	if not key then
		return false, keyErr
	end
	local rawValue = getAt(session.LastPersistedSnapshot or session.Data, self.Path)
	if rawValue == nil and self.RemoveWhenNil then
		return self:RemoveAsync(key)
	end
	local numberValue, valueErr = self:_NormalizeValue(rawValue, session)
	if numberValue == nil then
		return false, valueErr
	end
	return self:WriteAsync(key, numberValue, self.Mode)
end

function NexusDataStore:_SyncAutoOrdered(session: any): (boolean, string?)
	for alias, ordered in pairs(self.OrderedStores) do
		if ordered.AutoSync then
			local ok, value, state = ordered:SyncSessionAsync(session)
			if ok then
				self.Metrics.OrderedSyncs += 1
				self:_Fire("OrderedSyncCompleted", session, alias, value, state)
			else
				self.Metrics.OrderedSyncFailed += 1
				return false, tostring(alias) .. ":" .. tostring(value)
			end
		end
	end
	return true
end

function NexusDataStore:GetOrderedStore(alias: string): (any?, string?)
	local ordered = self.OrderedStores[alias]
	if not ordered then
		return nil, "ORDERED_STORE_NOT_FOUND:" .. tostring(alias)
	end
	return ordered
end

function NexusDataStore:SyncOrderedAsync(session: any, alias: string?): (boolean, string?)
	if not session or session.Store ~= self or not session:IsActive() then
		return false, "SESSION_INACTIVE"
	end
	if alias then
		local ordered, err = self:GetOrderedStore(alias)
		if not ordered then
			return false, err
		end
		local ok, value = ordered:SyncSessionAsync(session)
		if ok then
			return true
		end
		return false, tostring(value)
	end
	for name, ordered in pairs(self.OrderedStores) do
		local ok, value = ordered:SyncSessionAsync(session)
		if not ok then
			return false, tostring(name) .. ":" .. tostring(value)
		end
	end
	return true
end

function NexusDataStore:SyncAllOrderedAsync(alias: string?): (boolean, string?)
	for _, session in pairs(self.Sessions) do
		if session:IsActive() then
			local ok, err = self:SyncOrderedAsync(session, alias)
			if not ok then
				return false, session.Key .. ":" .. tostring(err)
			end
		end
	end
	return true
end

function Session:IsActive(): boolean
	return self.Active == true and self.Store.Closed ~= true
end

function Session:IsDirty(): boolean
	return self.Dirty == true
end

function Session:_CanMutate(): (boolean, string?)
	if not self:IsActive() then
		return false, "SESSION_INACTIVE"
	end
	if self.Releasing then
		return false, "SESSION_RELEASING"
	end
	if self.PendingCommit and self.PendingCommit.Release then return false, "RELEASE_UNCERTAIN" end
	if self.Store.SoftShutdownFrozen then return false, "SOFT_SHUTDOWN_FROZEN" end
	return true
end

function Session:_EmitChange(path: {PathKey}?, newValue: any, oldValue: any)
	local exact = self.Watchers[pathKey(path)]
	local wildcard = self.Watchers["*"]
	if exact == nil and wildcard == nil and self.Store.Events.Changed == nil then
		return
	end
	local callbacks = {}
	if exact then
		for _, callback in pairs(exact) do
			table.insert(callbacks, callback)
		end
	end
	if wildcard and wildcard ~= exact then
		for _, callback in pairs(wildcard) do
			table.insert(callbacks, callback)
		end
	end
	for _, callback in ipairs(callbacks) do
		task.spawn(callback, clone(newValue), clone(oldValue), self, path and clone(path) or nil)
	end
	if self.Store.Events.Changed then self.Store:_Fire("Changed", self, path and clone(path) or nil, clone(newValue), clone(oldValue)) end
end

function Session:_ScheduleDirtySave()
	local config = self.Store.Config
	if not config.AdaptiveAutoSave or not config.AutoSave then return end
	if self.MutationId - (self.LastSavedMutationId or 0) >= config.AutoSaveBurstThreshold then
		self.NextAutoSaveAt = math.min(self.NextAutoSaveAt, now() + config.AutoSaveMinInterval)
	end
end

function Session:_CommitDraft(draft: any, path: {PathKey}?, oldValue: any, newValue: any): (boolean, string?)
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then
		return false, mutableErr
	end
	local profilerStarted = self.Store.Config.ProfileOperations and now() or nil
	if self.Store.Config.ValidateOnWrite then
		local valid, err = self.Store:Validate(draft)
		if not valid then
			if profilerStarted ~= nil then self.Store:_RecordPerformance("MutationDraft", profilerStarted, false) end
			return false, "VALIDATION_FAILED:" .. tostring(err)
		end
	end
	-- Incrementally update the independent direct-change baseline for a known
	-- path instead of cloning every unrelated inventory/map on each mutation.
	-- For whole-profile transactions, or a stale/missing parent, clone fully.
	local observed: any = nil
	if self.Store.Config.DetectDirectChanges then
		local cloned, value = pcall(function()
			if path ~= nil and self.ObservedSnapshot ~= nil then
				local tracked, parent = draftAt(self.ObservedSnapshot, path)
				if tracked ~= nil then
					parent[path[#path]] = clone(newValue)
					return tracked
				end
			end
			return clone(draft)
		end)
		if not cloned then
			if profilerStarted ~= nil then self.Store:_RecordPerformance("MutationDraft", profilerStarted, false) end
			return false, "INVALID_OBSERVED_SNAPSHOT:" .. tostring(value)
		end
		observed = value
	end
	-- Nothing observable changes until all validation and snapshot work succeeds.
	self.Data = draft
	self.Dirty = true
	self.MutationId += 1
	self:_ScheduleDirtySave()
	self.ObservedSnapshot = observed
	self.Store.Metrics.Mutations += 1
	local journalLimit = self.Store.Config.ChangeJournalLimit
	if journalLimit > 0 then
		local journal = self.ChangeJournal
		journal[#journal + 1] = {At = unix(), MutationId = self.MutationId, Path = path and table.clone(path) or nil}
		if #journal > journalLimit then table.remove(journal, 1) end
	end
	self:_EmitChange(path, newValue, oldValue)
	if profilerStarted ~= nil then self.Store:_RecordPerformance("MutationDraft", profilerStarted, true) end
	return true
end

function Session:Get(path: Path): any
	return clone(getAt(self.Data, path))
end

-- Non-throwing, detached reads for optional data and untrusted paths.
function Session:TryGet(path: Path): (boolean, any)
	if not self:IsActive() then return false, "SESSION_INACTIVE" end
	local ok, value = pcall(function()
		return clone(getAt(self.Data, path))
	end)
	if not ok then return false, "INVALID_PATH:" .. tostring(value) end
	return true, value
end

function Session:GetOr(path: Path, fallback: any): any
	local value = getAt(self.Data, path)
	if value == nil then
		return clone(fallback)
	end
	return clone(value)
end

-- Returns an independent copy without allocating a retained restore slot.
function Session:GetDataSnapshot(): Data
	return clone(self.Data)
end

-- Inserts only when missing; false and zero are existing values.
function Session:SetDefault(path: Path, value: any): (boolean, any, boolean?)
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then return false, mutableErr end
	local valid, keys = pcall(normalizePath, path)
	if not valid then return false, "INVALID_PATH:" .. tostring(keys) end
	local current = getAt(self.Data, keys)
	if current ~= nil then return true, clone(current), false end
	if value == nil then return false, "DEFAULT_VALUE_REQUIRED" end
	local copied, detached = pcall(clone, value)
	if not copied then return false, "INVALID_DEFAULT_VALUE:" .. tostring(detached) end
	local ok, err = self:Set(keys, detached)
	if not ok then return false, err end
	return true, clone(detached), true
end

function Session:Has(path: Path): boolean
	return getAt(self.Data, path) ~= nil
end

-- Replaces one value through the validated copy-on-write mutation path.
function Session:Set(path: Path, value: any): (boolean, string?)
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then return false, mutableErr end
	local valid, keys = pcall(normalizePath, path)
	if not valid then return false, "INVALID_PATH:" .. tostring(keys) end
	-- Keep existing notification behavior unless this optimization is explicitly enabled.
	if self.Store.Config.SkipUnchangedMutations and deepEqual(getAt(self.Data, keys), value) then
		local validParent, parentError = validatePathParent(self.Data, keys)
		if not validParent then return false, parentError end
		self.Store.Metrics.NoopMutations += 1
		return true
	end
	local draft, parent, previous, err = draftAt(self.Data, keys)
	if draft == nil then return false, err end
	local cloned, nextValue = pcall(clone, value)
	if not cloned then return false, "INVALID_MUTATION_VALUE:" .. tostring(nextValue) end
	parent[keys[#keys]] = nextValue
	return self:_CommitDraft(draft, keys, previous, nextValue)
end

function Session:Delete(path: Path): (boolean, string?)
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then return false, mutableErr end
	local valid, keys = pcall(normalizePath, path)
	if not valid then return false, "INVALID_PATH:" .. tostring(keys) end
	if self.Store.Config.SkipUnchangedMutations and getAt(self.Data, keys) == nil then
		local validParent, parentError = validatePathParent(self.Data, keys)
		if not validParent then return false, parentError end
		self.Store.Metrics.NoopMutations += 1
		return true
	end
	local draft, parent, previous, err = draftAt(self.Data, keys)
	if draft == nil then return false, err end
	parent[keys[#keys]] = nil
	return self:_CommitDraft(draft, keys, previous, nil)
end

function Session:Increment(path: Path, amount: number?): (boolean, any)
	amount = amount or 1
	if not finiteNumber(amount) then
		return false, "INVALID_INCREMENT"
	end
	local current = getAt(self.Data, path)
	if not finiteNumber(current) then
		return false, "NOT_NUMBER"
	end
	local nextValue = current + amount
	if not finiteNumber(nextValue) then
		return false, "NON_FINITE_RESULT"
	end
	local ok, err = self:Set(path, nextValue)
	return ok, ok and nextValue or err
end

function Session:IncrementClamped(path: Path, amount: number?, minimum: number?, maximum: number?): (boolean, any)
	amount = amount or 1
	local current = getAt(self.Data, path)
	if not finiteNumber(current) or not finiteNumber(amount) then
		return false, "NOT_NUMBER"
	end
	if minimum ~= nil and not finiteNumber(minimum) then
		return false, "INVALID_MINIMUM"
	end
	if maximum ~= nil and not finiteNumber(maximum) then
		return false, "INVALID_MAXIMUM"
	end
	if minimum ~= nil and maximum ~= nil and maximum < minimum then
		return false, "INVALID_RANGE"
	end
	local nextValue = current + amount
	if not finiteNumber(nextValue) then
		return false, "NON_FINITE_RESULT"
	end
	if minimum ~= nil then
		nextValue = math.max(nextValue, minimum)
	end
	if maximum ~= nil then
		nextValue = math.min(nextValue, maximum)
	end
	local ok, err = self:Set(path, nextValue)
	return ok, ok and nextValue or err
end

function Session:Toggle(path: Path): (boolean, any)
	local current = getAt(self.Data, path)
	if typeof(current) ~= "boolean" then
		return false, "NOT_BOOLEAN"
	end
	local nextValue = not current
	local ok, err = self:Set(path, nextValue)
	if not ok then
		return false, err
	end
	return true, nextValue
end

function Session:Append(path: Path, value: any): (boolean, any)
	if value == nil then return false, "INVALID_APPEND_VALUE" end
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then return false, mutableErr end
	local valid, keys = pcall(normalizePath, path)
	if not valid then return false, "INVALID_PATH:" .. tostring(keys) end
	local current = getAt(self.Data, keys)
	if typeof(current) ~= "table" then return false, "NOT_ARRAY" end
	local isArray = inspectTable(current)
	if not isArray then return false, "NOT_ARRAY" end
	local draft, parent, _, err = draftAt(self.Data, keys)
	if draft == nil then return false, err end
	local nextArray = table.clone(current)
	table.insert(nextArray, clone(value))
	parent[keys[#keys]] = nextArray
	local ok, commitErr = self:_CommitDraft(draft, keys, current, nextArray)
	return ok, ok and #nextArray or commitErr
end

function Session:RemoveAt(path: Path, index: number): (boolean, any)
	if not safeInteger(index) or index < 1 then return false, "INVALID_INDEX" end
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then return false, mutableErr end
	local valid, keys = pcall(normalizePath, path)
	if not valid then return false, "INVALID_PATH:" .. tostring(keys) end
	local current = getAt(self.Data, keys)
	if typeof(current) ~= "table" then return false, "NOT_ARRAY" end
	local isArray, count = inspectTable(current)
	if not isArray or index > count then return false, "INDEX_OUT_OF_RANGE" end
	local draft, parent, _, err = draftAt(self.Data, keys)
	if draft == nil then return false, err end
	local nextArray = table.clone(current)
	local removed = table.remove(nextArray, index)
	parent[keys[#keys]] = nextArray
	local ok, commitErr = self:_CommitDraft(draft, keys, current, nextArray)
	if not ok then return false, commitErr end
	return true, clone(removed)
end

function Session:Award(path: Path, amount: number): (boolean, any)
	if not finiteNumber(amount) or amount < 0 then
		return false, "INVALID_AMOUNT"
	end
	return self:Increment(path, amount)
end

function Session:Spend(path: Path, amount: number): (boolean, any)
	if not finiteNumber(amount) or amount < 0 then
		return false, "INVALID_AMOUNT"
	end
	local current = getAt(self.Data, path)
	if not finiteNumber(current) then
		return false, "NOT_NUMBER"
	end
	if current < amount then
		return false, "INSUFFICIENT_VALUE"
	end
	return self:Increment(path, -amount)
end

-- Transforms one path and rejects stale results if the callback changes the live session while it runs.
function Session:UpdatePath(path: Path, callback): (boolean, any)
	assert(typeof(callback) == "function", "UpdatePath callback required")
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then
		return false, mutableErr
	end
	local valid, keys = pcall(normalizePath, path)
	if not valid then return false, "INVALID_PATH:" .. tostring(keys) end
	local baseMutationId = self.MutationId
	-- A yielding callback must not overwrite a direct edit of this path.
	local captured, original = pcall(function() return clone(getAt(self.Data, keys)) end)
	if not captured then return false, "INVALID_PATH_VALUE:" .. tostring(original) end
	local ok, transformed = pcall(callback, clone(original), self)
	if not ok then
		return false, tostring(transformed)
	end
	local stillMutable, lifecycleErr = self:_CanMutate()
	if not stillMutable then return false, lifecycleErr end
	if self.MutationId ~= baseMutationId then
		return false, "CONCURRENT_MUTATION"
	end
	if self.Store.Config.DetectDirectChanges and not deepEqual(getAt(self.Data, keys), original) then
		return false, "CONCURRENT_DIRECT_MUTATION"
	end
	if transformed == nil then
		return true, original, "CANCELLED"
	end
	local changed, err = self:Set(keys, transformed)
	if not changed then
		return false, err
	end
	return true, clone(transformed)
end

-- Runs an atomic in-memory draft mutation and rejects callbacks that mutate the live session concurrently.
function Session:Mutate(callback: (draft: Data, session: Session<Data>) -> any): (boolean, any, string?)
	assert(typeof(callback) == "function", "Mutate callback required")
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then
		return false, mutableErr
	end
	local draftOK, draft = pcall(clone, self.Data)
	if not draftOK then return false, "INVALID_MUTATION_SOURCE:" .. tostring(draft) end
	-- Preserve the callback-start state when direct edits can bypass MutationId.
	-- Without this guard, a yielding Mutate callback could silently replace newer
	-- direct changes with an outdated draft.
	local baseline = self.Store.Config.DetectDirectChanges and clone(self.Data) or nil
	local baseMutationId = self.MutationId
	local ok, result = pcall(callback, draft, self :: Session<Data>)
	if not ok then
		return false, tostring(result)
	end
	local stillMutable, lifecycleErr = self:_CanMutate()
	if not stillMutable then return false, lifecycleErr end
	if self.MutationId ~= baseMutationId then
		return false, "CONCURRENT_MUTATION"
	end
	if baseline ~= nil and not deepEqual(self.Data, baseline) then
		return false, "CONCURRENT_DIRECT_MUTATION"
	end
	if result == false then
		return true, nil, "CANCELLED"
	end
	if self.Store.Config.SkipUnchangedMutations and deepEqual(draft, self.Data) then
		self.Store.Metrics.NoopMutations += 1
		return true, result
	end
	-- The callback may retain the draft or return a nested reference to it.
	local copied, detached = pcall(clone, draft)
	if not copied then return false, "INVALID_MUTATION_DRAFT:" .. tostring(detached) end
	local before = self.Data
	local committed, commitErr = self:_CommitDraft(detached, nil, before, detached)
	if not committed then
		return false, commitErr
	end
	self.Store.Metrics.Transactions += 1
	return true, result
end

-- Applies multiple path changes as one validated mutation.
function Session:Patch(changes: {{Path: Path, Value: any}}): (boolean, string?)
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then return false, mutableErr end
	if typeof(changes) ~= "table" then return false, "PATCH_TABLE_REQUIRED" end
	local isArray, count = inspectTable(changes)
	if not isArray then return false, "PATCH_MUST_BE_DENSE_ARRAY" end
	if count == 0 then return true end
	local draft: any = self.Data
	local changed = false
	for _, patch in ipairs(changes) do
		if typeof(patch) ~= "table" or patch.Path == nil then return false, "INVALID_PATCH" end
		local valid, keys = pcall(normalizePath, patch.Path)
		if not valid then return false, "INVALID_PATCH_PATH:" .. tostring(keys) end
		local previous = getAt(draft, keys)
		if self.Store.Config.SkipUnchangedMutations and deepEqual(previous, patch.Value) then
			-- Validate each supplied path, but do not allocate another draft.
			local validParent, pathError = validatePathParent(draft, keys)
			if not validParent then return false, pathError end
		else
			local nextDraft, parent, _, err = draftAt(draft, keys)
			if nextDraft == nil then return false, err end
			parent[keys[#keys]] = clone(patch.Value)
			draft = nextDraft
			changed = true
		end
	end
	if not changed then
		self.Store.Metrics.NoopMutations += 1
		return true
	end
	return self:_CommitDraft(draft, nil, self.Data, draft)
end

function Session:Watch(path: Path?, callback)
	assert(typeof(callback) == "function", "Watch callback required")
	local normalized = path and normalizePath(path) or nil
	local key = pathKey(normalized)
	self.Watchers[key] = self.Watchers[key] or {}
	local bucket = self.Watchers[key]
	local id = HttpService:GenerateGUID(false)
	bucket[id] = callback
	local connection: any = {Connected = true}
	function connection:Disconnect()
		if not self.Connected then
			return
		end
		self.Connected = false
		bucket[id] = nil
	end
	return connection
end

function Session:Snapshot(label: string?): Snapshot<Data>
	local snapshot = {
		Id = HttpService:GenerateGUID(false),
		Label = label,
		CreatedAt = unix(),
		Data = clone(self.Data) :: Data,
		Revision = self.Revision,
	}
	table.insert(self.Snapshots, snapshot)
	while #self.Snapshots > self.Store.Config.MaxSnapshots do
		table.remove(self.Snapshots, 1)
	end
	return clone(snapshot) :: Snapshot<Data>
end

-- Restores a snapshot through the same active-session validation path as other mutations.
function Session:Restore(snapshot: Snapshot<Data>): (boolean, string?)
	local mutable, mutableErr = self:_CanMutate()
	if not mutable then
		return false, mutableErr
	end
	if typeof(snapshot) ~= "table" or typeof(snapshot.Data) ~= "table" then
		return false, "INVALID_SNAPSHOT"
	end
	-- Only restore a snapshot retained by this session; do not accept a
	-- foreign profile or caller-mutated snapshot as authoritative saved data.
	local ownedSnapshot = nil
	for _, saved in ipairs(self.Snapshots) do
		if saved.Id == snapshot.Id and saved.Revision == snapshot.Revision then
			ownedSnapshot = saved
			break
		end
	end
	if ownedSnapshot == nil then
		return false, "SNAPSHOT_NOT_OWNED"
	end
	local draft = clone(ownedSnapshot.Data) :: Data
	local valid, err = self.Store:Validate(draft)
	if not valid then
		return false, "SNAPSHOT_VALIDATION_FAILED:" .. tostring(err)
	end
	local before = self.Data
	local committed, commitErr = self:_CommitDraft(draft, nil, before, draft)
	if not committed then
		return false, commitErr
	end
	self.Store.Metrics.Rollbacks += 1
	return true
end

function Session:DiffFromPersisted(): {Change}
	local output: {Change} = {}
	diffValues(self.LastPersistedSnapshot, self.Data, {}, output, {})
	return output
end

function Session:IsPersisted(path: Path, expected: any): boolean
	if not self:IsActive() or self.LastPersistedSnapshot == nil then return false end
	local ok, value = pcall(getAt, self.LastPersistedSnapshot, path)
	return ok and value ~= nil and deepEqual(value, expected)
end

function Session:SaveAsync(priority: SavePriority?): (boolean, string?)
	return self.Store:SaveAsync(self, priority)
end

function Session:ReleaseAsync(): (boolean, string?)
	return self.Store:ReleaseAsync(self)
end

function Session:GetChangeJournal(limit: number?): {any}
	local available = #self.ChangeJournal
	local maxEntries = limit == nil and available or limit
	assert(safeInteger(maxEntries) and maxEntries >= 0, "Journal limit must be a non-negative safe integer")
	local output = {}
	for index = math.max(1, available - maxEntries + 1), available do output[#output + 1] = clone(self.ChangeJournal[index]) end
	return output
end

function Session:ClearChangeJournal(): number
	local count = #self.ChangeJournal
	self.ChangeJournal = {}
	return count
end

function Session:GetStatus(): SessionStatus
	return {
		Key = self.Key,
		SessionId = self.SessionId,
		Active = self.Active,
		Dirty = self.Dirty,
		Revision = self.Revision,
		SchemaVersion = self.SchemaVersion,
		Age = now() - self.OpenedAt,
		LastSaveAge = now() - self.LastSaveAt,
		LastHeartbeatAge = now() - self.LastHeartbeatAt,
		NextAutoSaveIn = math.max(0, self.NextAutoSaveAt - now()),
		CommitBusy = self.CommitBusy,
		Releasing = self.Releasing,
		SavePending = self.SavePending,
		HeartbeatPending = self.HeartbeatPending,
		Mutations = self.MutationId,
		UncertainCommit = self.PendingCommit ~= nil,
		LastStorageBytes = self.LastStorageBytes,
	}
end

function Session:GetStats()
	local valid, err = self.Store:Validate(self.Data)
	local state = {Nodes = 0, Bytes = 0, Seen = {}}
	validateSerializable(self.Data, state, "$", self.Store.Config.MaxDepth, self.Store.Config.MaxDataNodes, 0)
	return {
		Valid = valid,
		Error = err,
		Nodes = state.Nodes,
		EstimatedBytes = state.Bytes,
		Revision = self.Revision,
		Dirty = self.Dirty,
		Mutations = self.MutationId,
	}
end

-- Creates a v7 store, validates configuration and codec compatibility, and starts lifecycle/background handlers.
function NexusDataStore.new<T>(config: StoreConfig<T>): Store<T>
	assert(typeof(config) == "table", "Configuration table required")
	assert(typeof(config.Name) == "string" and #config.Name > 0 and #config.Name <= 50, "Name must be 1-50 bytes")
	assert(typeof(config.Template) == "table", "Template must be a table")
	assert(config.Scope == nil or (typeof(config.Scope) == "string" and #config.Scope > 0 and #config.Scope <= 50), "Scope must be 1-50 bytes")
	assert(config.Schema == nil or typeof(config.Schema) == "table", "Schema must be a table")
	local schemaOK, schemaErr = validateSchemaDefinition(config.Schema)
	assert(schemaOK, "Invalid Schema: " .. tostring(schemaErr))
	assert(config.Migrations == nil or typeof(config.Migrations) == "table", "Migrations must be a table")
	if config.Migrations ~= nil then
		for version, migration in pairs(config.Migrations) do
			assert(safeInteger(version) and version >= 2, "Migration versions must be safe integers >= 2")
			assert(typeof(migration) == "function", "Migration entries must be functions")
		end
	end
	assert(config.CompressionOptions == nil or typeof(config.CompressionOptions) == "table", "CompressionOptions must be a table")
	assert(config.ModernCompressionOptions == nil or typeof(config.ModernCompressionOptions) == "table", "ModernCompressionOptions must be a table")
	assert(config.EnableModernCompression == nil or typeof(config.EnableModernCompression) == "boolean", "EnableModernCompression must be a boolean")
	assert(config.EnableModernCompression ~= true or config.Compression ~= false, "Modern compression requires Compression = true")
	assert(config.ModernCompressionModule == nil or (typeof(config.ModernCompressionModule) == "Instance" and config.ModernCompressionModule:IsA("ModuleScript")), "ModernCompressionModule must be a ModuleScript")
	assert(config.CompressionTransport == nil or config.CompressionTransport == "auto" or config.CompressionTransport == "buffer" or config.CompressionTransport == "base64", "CompressionTransport must be auto, buffer, or base64")
	assert(config.CompressionStrategy == nil or config.CompressionStrategy == "balanced" or config.CompressionStrategy == "smallest", "CompressionStrategy must be balanced or smallest")
	assert(config.CompressionPolicy == nil or config.CompressionPolicy == "adaptive" or config.CompressionPolicy == "always-smallest", "CompressionPolicy must be adaptive or always-smallest")
	assert(config.CompressionPolicy ~= "always-smallest" or config.Compression ~= false, "CompressionPolicy always-smallest requires Compression = true")
	assert(config.CompressionPolicy ~= "always-smallest" or config.ForceCompressedBuffer ~= true, "CompressionPolicy always-smallest cannot combine with ForceCompressedBuffer")
	assert(config.CompactSessionLocks == nil or typeof(config.CompactSessionLocks) == "boolean", "CompactSessionLocks must be a boolean")
	assert(config.ForceCompressedBuffer == nil or typeof(config.ForceCompressedBuffer) == "boolean", "ForceCompressedBuffer must be a boolean")
	assert(config.ForceCompressedBuffer ~= true or config.Compression ~= false, "ForceCompressedBuffer requires Compression = true")
	assert(config.ForceCompressedBuffer ~= true or config.CompressionTransport == nil or config.CompressionTransport == "buffer", "ForceCompressedBuffer requires CompressionTransport = buffer")
	assert(config.SkipUnchangedMutations == nil or typeof(config.SkipUnchangedMutations) == "boolean", "SkipUnchangedMutations must be a boolean")
	assert(config.ProfileOperations == nil or typeof(config.ProfileOperations) == "boolean", "ProfileOperations must be a boolean")
	assert(config.WaitForSessionLock == nil or typeof(config.WaitForSessionLock) == "boolean", "WaitForSessionLock must be a boolean")
	assert(config.EnableSessionHandoff == nil or typeof(config.EnableSessionHandoff) == "boolean", "EnableSessionHandoff must be a boolean")
	assert(config.EnableSoftShutdown == nil or typeof(config.EnableSoftShutdown) == "boolean", "EnableSoftShutdown must be a boolean")
	assert(config.AutoRestartOnPublish == nil or typeof(config.AutoRestartOnPublish) == "boolean", "AutoRestartOnPublish must be a boolean")
	assert(config.AutoRestartOnPublish ~= true or config.EnableSoftShutdown == true, "AutoRestartOnPublish requires EnableSoftShutdown = true")
	assert(config.EnableSoftShutdown ~= true or config.AutoPlayerLifecycle ~= false, "Soft shutdown requires player lifecycle management")
	assert(config.SoftShutdownFreezeSeconds == nil or config.SoftShutdownPreSaveSeconds == nil or config.SoftShutdownFreezeSeconds <= config.SoftShutdownPreSaveSeconds, "SoftShutdownFreezeSeconds must not exceed SoftShutdownPreSaveSeconds")
	assert(config.OrderedDataStores == nil or typeof(config.OrderedDataStores) == "table", "OrderedDataStores must be a table")
	assert(config.PlayerKey == nil or typeof(config.PlayerKey) == "function", "PlayerKey must be a function")
	assert(config.KeyPrefix == nil or typeof(config.KeyPrefix) == "string", "KeyPrefix must be a string")
	assert(config.CompressionModule == nil or (typeof(config.CompressionModule) == "Instance" and config.CompressionModule:IsA("ModuleScript")), "CompressionModule must be a ModuleScript")
	assert(config.SchemaVersion == nil or (safeInteger(config.SchemaVersion) and config.SchemaVersion >= 1), "SchemaVersion must be a positive safe integer")
	assert(config.AdaptiveAutoSave == nil or typeof(config.AdaptiveAutoSave) == "boolean", "AdaptiveAutoSave must be boolean")
	assert(config.MemoryStoreHints == nil or typeof(config.MemoryStoreHints) == "boolean", "MemoryStoreHints must be boolean")
	assert(config.ShardingModule == nil or (typeof(config.ShardingModule) == "Instance" and config.ShardingModule:IsA("ModuleScript")), "ShardingModule must be a ModuleScript")
	assert((config.ShardingModule == nil) == (config.ShardStoreName == nil), "ShardingModule and ShardStoreName must be supplied together")
	if config.ShardingModule then
		assert(typeof(config.ShardStoreName) == "string" and #config.ShardStoreName >= 1 and #config.ShardStoreName <= 50 and config.ShardStoreName ~= config.Name, "ShardStoreName must be a distinct valid DataStore")
		assert(config.CompressionTransport == "base64" and config.ForceCompressedBuffer ~= true, "Sharding requires base64 compression transport")
		assert(not config.MockMode, "Use standalone sharding fixtures for mock tests")
	end
	assert(config.MockMode == nil or typeof(config.MockMode) == "boolean", "MockMode must be a boolean")
	if config.MockMode then
		assert(RunService:IsStudio(), "MockMode is Studio-only")
		assert(not config.EnableCrossServerEvents and not config.EnableSessionHandoff and not config.EnableSoftShutdown and not config.AutoRestartOnPublish and not config.MemoryStoreHints, "MockMode does not support cross-server coordination")
		assert(config.OrderedDataStores == nil or next(config.OrderedDataStores) == nil, "MockMode does not support ordered stores")
	end
	assert(config.SearchAllCodecs == nil or typeof(config.SearchAllCodecs) == "boolean", "SearchAllCodecs must be a boolean")
	assert(config.SearchAllCodecs ~= true or config.Compression ~= false, "SearchAllCodecs requires Compression")
	assert(config.SearchAllCodecs ~= true or config.CompressionStrategy == "smallest" or config.CompressionPolicy == "always-smallest", "SearchAllCodecs requires a smallest strategy or policy")
	local self: any = setmetatable({}, NexusDataStore)
	local lockTimeout = configNumber(config.LockTimeout, 120, 45, "LockTimeout")
	local requestedHeartbeat = configNumber(config.HeartbeatInterval, math.floor(lockTimeout / 3), 5, "HeartbeatInterval")
	local heartbeatInterval = math.min(requestedHeartbeat, math.max(5, math.floor(lockTimeout / 2)))
	local retryBaseDelay = configNumber(config.RetryBaseDelay, 0.5, 0.05, "RetryBaseDelay")
	local retryMaxDelay = configNumber(config.RetryMaxDelay, 10, 0.5, "RetryMaxDelay")
	retryMaxDelay = math.max(retryBaseDelay, retryMaxDelay)

	local crossServerTopic = config.CrossServerTopic or ("NexusDataStore:v7:" .. config.Name)
	assert(typeof(crossServerTopic) == "string" and #crossServerTopic >= 1 and #crossServerTopic <= 80, "CrossServerTopic must be 1-80 bytes")

	self.Config = {
		Name = config.Name,
		Scope = config.Scope or "Global",
		Template = clone(config.Template) :: Data,
		Schema = config.Schema,
		SchemaVersion = config.SchemaVersion or 1,
		Migrations = config.Migrations or {},
		Strict = config.Strict == true,
		Reconcile = config.Reconcile ~= false,
		EnforceTemplateTypes = config.EnforceTemplateTypes ~= false,
		ValidateOnWrite = config.ValidateOnWrite ~= false,
		DetectDirectChanges = config.DetectDirectChanges ~= false,
		SkipUnchangedMutations = config.SkipUnchangedMutations == true,
		ProfileOperations = config.ProfileOperations == true,
		ChangeJournalLimit = configNumber(config.ChangeJournalLimit, 0, 0, "ChangeJournalLimit", true, 1000),
		Compression = config.Compression ~= false,
		CompressionModule = config.CompressionModule,
		ModernCompressionModule = config.ModernCompressionModule,
		EnableModernCompression = config.EnableModernCompression == true,
		ModernCompressionOptions = clone(config.ModernCompressionOptions or {UseStringDictionary = true, RunLengthArrays = true, EntropyCoding = true, EntropyStrategy = "Auto"}),
		CompressionOptions = clone(config.CompressionOptions or {}),
		CompressionReports = config.CompressionReports == true,
		CompressionMinBytes = configNumber(config.CompressionMinBytes, 512, 0, "CompressionMinBytes", true),
		ForceCompressedBuffer = config.ForceCompressedBuffer == true,
		CompressionStrategy = config.CompressionStrategy or "balanced",
		CompressionPolicy = config.CompressionPolicy or "adaptive",
		CompactSessionLocks = config.CompactSessionLocks == true,
		CompressionTransport = config.ForceCompressedBuffer == true and "buffer" or (config.CompressionTransport or "auto"),
		AutoSave = config.AutoSave ~= false,
		AutoSaveInterval = configNumber(config.AutoSaveInterval, 30, 10, "AutoSaveInterval"),
		AutoSaveJitter = configNumber(config.AutoSaveJitter, 0, 0, "AutoSaveJitter", false, 0.5),
		AutoSaveRetryInterval = configNumber(config.AutoSaveRetryInterval, 5, 1, "AutoSaveRetryInterval", false, 60),
		MaxBackgroundWorkers = configNumber(config.MaxBackgroundWorkers, 8, 1, "MaxBackgroundWorkers", true, 64),
		AdaptiveAutoSave = config.AdaptiveAutoSave == true,
		AutoSaveBurstThreshold = configNumber(config.AutoSaveBurstThreshold, 100, 1, "AutoSaveBurstThreshold", true, 1000000),
		AutoSaveMinInterval = configNumber(config.AutoSaveMinInterval, 10, 5, "AutoSaveMinInterval"),
		CompressionCacheSaves = configNumber(config.CompressionCacheSaves, 0, 0, "CompressionCacheSaves", true, 20),
		MemoryStoreHints = config.MemoryStoreHints == true,
		ShardStoreName = config.ShardStoreName,
		ShardThresholdBytes = configNumber(config.ShardThresholdBytes, 3500000, 1000, "ShardThresholdBytes", true, 3900000),
		MaxShardedBytes = configNumber(config.MaxShardedBytes, 16000000, 3900000, "MaxShardedBytes", true, 32000000),
		DirectChangeScanInterval = configNumber(config.DirectChangeScanInterval, 1, 1, "DirectChangeScanInterval", false, 30),
		SearchAllCodecs = config.SearchAllCodecs == true,
		LockTimeout = lockTimeout,
		HeartbeatInterval = heartbeatInterval,
		WaitForSessionLock = config.WaitForSessionLock == true or config.EnableSessionHandoff == true or config.EnableSoftShutdown == true,
		SessionLockRetryInterval = configNumber(config.SessionLockRetryInterval, 2, 0.5, "SessionLockRetryInterval", false, 30),
		EnableSessionHandoff = config.EnableSessionHandoff == true,
		SessionHandoffCooldown = configNumber(config.SessionHandoffCooldown, 6, 1, "SessionHandoffCooldown", false, 60),
		RetryAttempts = configNumber(config.RetryAttempts, 6, 1, "RetryAttempts", true),
		RetryBaseDelay = retryBaseDelay,
		RetryMaxDelay = retryMaxDelay,
		MockMode = config.MockMode == true,
		BudgetAware = config.MockMode ~= true and config.BudgetAware ~= false,
		BudgetWaitTimeout = configNumber(config.BudgetWaitTimeout, 10, 1, "BudgetWaitTimeout"),
		MinimumSaveInterval = configNumber(config.MinimumSaveInterval, 3, 0, "MinimumSaveInterval"),
		LoadTimeout = configNumber(config.LoadTimeout, config.EnableSoftShutdown == true and 60 or 30, 5, "LoadTimeout"),
		SaveTimeout = configNumber(config.SaveTimeout, 30, 5, "SaveTimeout"),
		MaxDataNodes = configNumber(config.MaxDataNodes, 50000, 100, "MaxDataNodes", true),
		MaxDataBytes = configNumber(config.MaxDataBytes, 3900000, 1000, "MaxDataBytes", true),
		MaxStoredBytes = configNumber(config.MaxStoredBytes, if config.ShardingModule then (config.MaxShardedBytes or 16000000) else 3900000, 1000, "MaxStoredBytes", true, if config.ShardingModule then (config.MaxShardedBytes or 16000000) else 3900000),
		MaxDepth = configNumber(config.MaxDepth, 64, 8, "MaxDepth", true),
		MaxSnapshots = configNumber(config.MaxSnapshots, 10, 1, "MaxSnapshots", true),
		KeyPrefix = config.KeyPrefix or "",
		PlayerKey = config.PlayerKey,
		AutoPlayerLifecycle = config.AutoPlayerLifecycle == true,
		EnableSoftShutdown = config.EnableSoftShutdown == true,
		AutoRestartOnPublish = config.AutoRestartOnPublish == true,
		AutoPublishPollInterval = configNumber(config.AutoPublishPollInterval, 60, 30, "AutoPublishPollInterval", false, 600),
		AutoPublishCountdownSeconds = configNumber(config.AutoPublishCountdownSeconds, 45, 25, "AutoPublishCountdownSeconds", false, 600),
		SoftShutdownPreSaveSeconds = configNumber(config.SoftShutdownPreSaveSeconds, 20, 5, "SoftShutdownPreSaveSeconds"),
		SoftShutdownFreezeSeconds = configNumber(config.SoftShutdownFreezeSeconds, 6, 1, "SoftShutdownFreezeSeconds"),
		SoftShutdownCloseTimeout = configNumber(config.SoftShutdownCloseTimeout, 25, 5, "SoftShutdownCloseTimeout", false, 28),
		EnableCrossServerEvents = config.EnableCrossServerEvents == true,
		CrossServerTopic = crossServerTopic,
		OrderedDataStores = config.OrderedDataStores or {},
		Debug = config.Debug == true,
	}
	assert(self.Config.SoftShutdownFreezeSeconds <= self.Config.SoftShutdownPreSaveSeconds, "SoftShutdownFreezeSeconds must not exceed SoftShutdownPreSaveSeconds")
	assert(not self.Config.AdaptiveAutoSave or self.Config.AutoSaveMinInterval <= self.Config.AutoSaveInterval, "AutoSaveMinInterval must not exceed AutoSaveInterval")
	assert(self.Config.CompressionCacheSaves == 0 or (self.Config.SearchAllCodecs and self.Config.CompressionPolicy ~= "always-smallest" and not self.Config.EnableModernCompression), "CompressionCacheSaves requires adaptive legacy exhaustive search")
	if self.Config.CompressionOptions.MaxDepth == nil then
		self.Config.CompressionOptions.MaxDepth = self.Config.MaxDepth + 8
	end
	if self.Config.CompressionOptions.MaxNodes == nil then
		-- Codec nodes include map keys as well as values.
		self.Config.CompressionOptions.MaxNodes = self.Config.MaxDataNodes * 2 + 4096
	end
	if not self.Config.Compression then
		self.Config.MaxDataBytes = math.min(self.Config.MaxDataBytes, self.Config.MaxStoredBytes)
	end
	self.Template = clone(config.Template) :: Data
	self.Schema = config.Schema and clone(config.Schema) or nil
	self.SchemaVersion = self.Config.SchemaVersion
	self.DataStore = if self.Config.MockMode then NexusDataStore._CreateMockBackend() else DataStoreService:GetDataStore(self.Config.Name, self.Config.Scope)
	if config.ShardingModule then
		local Sharding = require(config.ShardingModule)
		local chunks = DataStoreService:GetDataStore(self.Config.ShardStoreName, self.Config.Scope)
		self.DataStore = Sharding.new(self.DataStore, chunks, {ThresholdBytes = math.min(self.Config.ShardThresholdBytes, self.Config.MaxStoredBytes), MaxBytes = self.Config.MaxStoredBytes, WaitForBudget = function() return self:_WaitForBudgets(REQUEST_STANDARD_UPDATE) end,
			PublishFence = function(value)
				local record, err = self:_DecodeRecord(value)
				assert(record, tostring(err))
				local expiresAt = if record.Lock then record.Lock.ExpiresAt else nil
				return function() return expiresAt == nil or unix() < expiresAt end
			end,
		})
	end
	if self.Config.MemoryStoreHints then
		local ok, map = pcall(function()
			return game:GetService("MemoryStoreService"):GetHashMap("NexoraHint:" .. tostring(#self.Config.Name) .. ":" .. self.Config.Name .. ":" .. self.Config.Scope)
		end)
		if ok then self.ReleaseHints = map end
	end
	self.JobId = game.JobId ~= "" and game.JobId or HttpService:GenerateGUID(false)
	self.Sessions = {}
	self.SessionById = {}
	self.SessionByPlayer = {}
	self.OpenLocks = {}
	self.OpenInFlight = 0
	self.BackgroundInFlight = 0
	self.Events = {}
	self.HandoffWakeGeneration = {}
	self.Performance = {}
	self.OrderedStores = {}
	self.Closed = false
	self.Closing = false
	self.LifecycleAttached = false
	self.BoundToClose = false
	self.SoftShutdownFrozen = false
	self.SoftShutdownState = nil
	self.SoftShutdownRemote = nil
	self.ServerRestartConnection = nil
	self.AutoPublishBaseline = nil
	self.AutoPublishCandidate = nil
	self.AutoPublishCandidatesSeen = 0
	self.AutoPublishLastError = nil
	self.AutoPublishTeleportOptions = nil
	self.AutoPublishTeleportBusy = false
	self.AutoPublishTeleportFailureConnection = nil
	self.AutoPublishWatchStarted = false
	self.Metrics = {
		Opened = 0,
		Released = 0,
		RestartsScheduled = 0,
		AutoPublishChecks = 0,
		AutoPublishCheckFailed = 0,
		AutoPublishDetected = 0,
		AutoPublishTeleportAttempts = 0,
		AutoPublishTeleportFailed = 0,
		SoftShutdownFlushes = 0,
		SoftShutdownFlushFailed = 0,
		LoadsFailed = 0,
		Saved = 0,
		SaveFailed = 0,
		Retries = 0,
		Mutations = 0,
		NoopMutations = 0,
		SavesCoalesced = 0,
		RecoveredCommits = 0,
		UncertainCommits = 0,
		Transactions = 0,
		Rollbacks = 0,
		Heartbeats = 0,
		SessionLost = 0,
		SessionLockRetries = 0,
		HandoffRequestsSent = 0,
		HandoffRequestsDeclined = 0,
		HandoffReleaseAttempts = 0,
		HandoffReleaseFailed = 0,
		HandoffWakeups = 0,
		HandoffMessagesFailed = 0,
		TypeErrors = 0,
		DirectChanges = 0,
		BytesEncoded = 0,
		LoadTime = 0,
		SaveTime = 0,
		OrderedReads = 0,
		OrderedReadFailed = 0,
		OrderedWrites = 0,
		OrderedWriteFailed = 0,
		OrderedUpdates = 0,
		OrderedNoops = 0,
		OrderedRemoves = 0,
		OrderedSyncs = 0,
		OrderedSyncFailed = 0,
		CrossServerPublishFailed = 0,
	}

	local compressionEngine, compressionError = compressionResolve(config.CompressionModule)
	self.CompressionEngine = compressionEngine
	self.CompressionEngineError = compressionError
	local versionOK, compressionVersion = true, nil
	if compressionEngine then
		versionOK, compressionVersion = pcall(compressionEngine.Version)
	end
	self.CompressionEngineVersion = versionOK and compressionVersion ~= nil and tostring(compressionVersion) or nil
	local modernEngine, modernError = modernCompressionResolve(config.ModernCompressionModule)
	self.ModernCompressionEngine = modernEngine
	self.ModernCompressionError = modernError
	self.ModernCompressionEngineVersion = modernEngine and "2.6.5" or nil
	assert(not self.Config.EnableModernCompression or modernEngine ~= nil, "ModernCompressionModule v2.6.5 required: " .. tostring(modernError))
	if self.Config.Compression then
		assert(compressionEngine ~= nil, "NexusDataStore compression requires compatible v2.3.x through v2.6.x engine (codec 230): " .. tostring(compressionError))
		if self.Config.CompressionOptions.CompactEncoding or self.Config.CompressionPolicy == "always-smallest" then assert(tonumber(compressionEngine.CompactCodecVersion) == 231, "Compact encoding and always-smallest policy require Compression v2.4.0 or later (codec 231)") end
		if self.Config.CompressionOptions.BitPackedIntegers or self.Config.CompressionOptions.RunLengthArrays then assert(tonumber(compressionEngine.PackedCodecVersion) == 232, "BitPackedIntegers requires Compression v2.5.0 or later (codec 232)") end
		if self.Config.CompressionOptions.RunLengthArrays then assert(tonumber(compressionEngine.RunLengthCodecVersion) == 233, "RunLengthArrays requires Compression v2.6.0 (codec 233)") end
	end

	-- Cache the JSON overhead for the compressed envelope once. Base64 payload
	-- characters are JSON-safe, so persisted size is base + #Payload exactly.
	local envelopeProbe = {
		Format = RECORD_FORMAT,
		Codec = compressionEngine and (tonumber(compressionEngine.CodecVersion) or 230) or 230,
		Compressed = true,
		Encoding = "base64",
		Payload = "",
	}
	local envelopeBaseBytes, envelopeBaseErr = self:_MeasureStoredValue(envelopeProbe)
	assert(envelopeBaseBytes ~= nil, "Failed to measure compression envelope: " .. tostring(envelopeBaseErr))
	self.CompressedEnvelopeBaseBytes = envelopeBaseBytes

	for alias, orderedConfig in pairs(self.Config.OrderedDataStores) do
		self.OrderedStores[alias] = OrderedStore.new(self, alias, orderedConfig)
	end

	local templateOK, templateErr = self:Validate(self.Template)
	assert(templateOK,  "Invalid Nexora template: " .. tostring(templateErr))
	if self.Config.Compression then
		local codecOK, codecErr = pcall(self.CompressionEngine.CompressTablePacket, self:_BuildNewRecord(clone(self.Template)), self.Config.CompressionOptions)
		assert(codecOK, "Invalid Compression v2.3.x–v2.6.x configuration or template: " .. tostring(codecErr))
	end

	if self.Config.EnableCrossServerEvents or self.Config.EnableSessionHandoff then
		local ok, subscription = pcall(MessagingService.SubscribeAsync, MessagingService, self.Config.CrossServerTopic, function(message)
			local packet = message.Data
			if typeof(packet) == "table" and self.Config.EnableSessionHandoff then self:_HandleHandoffPacket(packet) end
			if self.Config.EnableCrossServerEvents and typeof(packet) == "table"
				and packet.JobId ~= self.JobId
				and typeof(packet.Event) == "string"
				and #packet.Event > 0 then
				self:_Fire("CrossServerEvent", packet.Event, packet.Payload, packet)
			end
		end)
		if ok then
			self.CrossServerSubscription = subscription
		else
			self:_Fire("CrossServerError", tostring(subscription))
			if self.Config.EnableSessionHandoff then self:_Fire("SessionHandoffError", "SUBSCRIBE_FAILED:" .. tostring(subscription)) end
		end
	end

	if self.Config.EnableSoftShutdown then
		local remoteName = "NexusDataStoreRestart_" .. self.Config.Name
		local existing = ReplicatedStorage:FindFirstChild(remoteName)
		assert(existing == nil or existing:IsA("RemoteEvent"), "Soft shutdown remote name occupied by another instance")
		local remote = existing or Instance.new("RemoteEvent")
		remote.Name = remoteName
		remote:SetAttribute("Status", "idle")
		remote.Parent = ReplicatedStorage
		self.SoftShutdownRemote = remote
		self.ServerRestartConnection = game.ServerRestartScheduled:Connect(function(restartTime, source, attributes)
			self:_OnServerRestartScheduled(restartTime, source, attributes)
		end)
		self:BindToClose()
		activeSoftShutdownStores[self] = true
	end
	self:_BackgroundLoop()
	if self.Config.AutoRestartOnPublish and not RunService:IsStudio() and game.PlaceId > 0 then self:_StartAutoPublishWatch() end
	if self.Config.AutoPlayerLifecycle or self.Config.EnableSoftShutdown then
		self:AttachPlayerLifecycle()
	end
	return self :: Store<T>
end

NexusDataStore.StartSessionAsync = NexusDataStore.OpenAsync
NexusDataStore.StartPlayerSessionAsync = NexusDataStore.OpenPlayerAsync
NexusDataStore.GetProfile = NexusDataStore.GetSession
Session.EndSessionAsync = Session.ReleaseAsync

NexusDataStore.OrderedDataStore = table.freeze({
	Class = OrderedStore,
	Modes = table.freeze({Set = "set", Max = "max", Min = "min"}),
})

NexusDataStore.Compression = table.freeze({
	RequiredVersion = REQUIRED_COMPRESSION_VERSION,
	CompatibleSeries = "2.3.x–2.6.x",
	CompactCodecVersion = 231,
	CodecVersion = 230,
	ModernCodecVersion = MODERN_CODEC,
	ModernEngineVersion = "2.6.5",
	RecordFormat = RECORD_FORMAT,
})

return NexusDataStore :: NexoraModule
