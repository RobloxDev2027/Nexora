--!strict
--!native
--!optimize 2

-- All participants must be stored in the same logical group record.
-- This does NOT atomically update independent active Nexora player keys.
local HttpService = game:GetService("HttpService")
local AtomicGroup = {}
AtomicGroup.__index = AtomicGroup

export type Members<T> = {[string]: T}
export type Result = "committed" | "already_committed"
export type Config<T> = {
	Template: T,
	Validate: (T) -> boolean,
	MaxMembers: number?,
	MaxReceipts: number?,
	Encode: ((any) -> string)?,
	Decode: ((string) -> any)?,
	UncachedOptions: (() -> any)?,
}
export type Group<T> = {
	TransactAsync: (self: Group<T>, key: string, transactionId: string, participants: {string}, callback: (Members<T>) -> boolean) -> (boolean, Result | string),
	ReadAsync: (self: Group<T>, key: string) -> (Members<T>?, string?),
}

local function clone(value: any): any
	if typeof(value) ~= "table" then return value end
	local out = {}
	for key, child in pairs(value) do out[key] = clone(child) end
	return out
end

local function equal(a: any, b: any): boolean
	if a == b then return true end
	if typeof(a) ~= "table" or typeof(b) ~= "table" then return false end
	for key, value in pairs(a) do if not equal(value, b[key]) then return false end end
	for key in pairs(b) do if a[key] == nil then return false end end
	return true
end

local function identifier(value: any, maximum: number): boolean
	return typeof(value) == "string" and #value > 0 and #value <= maximum and utf8.len(value) ~= nil
end

local function count(value: any): number
	local total = 0
	for _ in pairs(value) do total += 1 end
	return total
end

local function run(callback: (...any) -> ...any, ...: any): (boolean, any)
	local thread = coroutine.create(callback)
	local ok, result = coroutine.resume(thread, ...)
	if not ok then return false, result end
	if coroutine.status(thread) ~= "dead" then coroutine.close(thread); return false, "CALLBACK_YIELDED" end
	return true, result
end

local function options(): DataStoreGetOptions
	local value = Instance.new("DataStoreGetOptions")
	value.UseCache = false
	return value
end

function AtomicGroup.new<T>(backend: any, config: Config<T>): Group<T>
	assert(typeof(config.Template) == "table" and typeof(config.Validate) == "function", "INVALID_GROUP_CONFIG")
	local maxMembers = config.MaxMembers or 100
	local maxReceipts = config.MaxReceipts or 10000
	assert(maxMembers >= 1 and maxMembers <= 1000 and maxMembers % 1 == 0, "INVALID_MEMBER_LIMIT")
	assert(maxReceipts >= 1 and maxReceipts <= 100000 and maxReceipts % 1 == 0, "INVALID_RECEIPT_LIMIT")
	return setmetatable({
		Backend = backend, Template = clone(config.Template), Validate = config.Validate,
		MaxMembers = maxMembers, MaxReceipts = maxReceipts,
		Encode = config.Encode or function(value) return HttpService:JSONEncode(value) end,
		Decode = config.Decode or function(value) return HttpService:JSONDecode(value) end,
		UncachedOptions = config.UncachedOptions or options,
	}, AtomicGroup) :: any
end

local function validRecord(record: any): boolean
	if typeof(record) ~= "table" or record.GroupFormat ~= 1 or typeof(record.Members) ~= "table" or typeof(record.Receipts) ~= "table" then return false end
	for id, member in pairs(record.Members) do
		if not identifier(id, 128) or typeof(member) ~= "table" then return false end
	end
	for id, signature in pairs(record.Receipts) do
		if not identifier(id, 128) or typeof(signature) ~= "string" or #signature == 0 then return false end
	end
	return true
end

function AtomicGroup:ReadAsync(key: string): (any?, string?)
	if not identifier(key, 50) then return nil, "INVALID_GROUP_KEY" end
	local ok, record = pcall(self.Backend.GetAsync, self.Backend, key, self.UncachedOptions())
	if not ok then return nil, tostring(record) end
	if record == nil then return {} end
	if not validRecord(record) then return nil, "INVALID_GROUP_RECORD" end
	return clone(record.Members)
end

function AtomicGroup:TransactAsync(key: string, transactionId: string, participants: {string}, callback: (any) -> boolean): (boolean, string)
	if not identifier(key, 50) or not identifier(transactionId, 128) or typeof(callback) ~= "function" then return false, "INVALID_TRANSACTION" end
	if typeof(participants) ~= "table" or #participants == 0 or #participants > self.MaxMembers or count(participants) ~= #participants then return false, "INVALID_PARTICIPANTS" end
	for index in pairs(participants) do
		if typeof(index) ~= "number" or index % 1 ~= 0 or index < 1 or index > #participants then return false, "INVALID_PARTICIPANTS" end
	end
	local ids = table.clone(participants)
	local allowed: {[string]: boolean} = {}
	for _, id in ipairs(ids) do
		if not identifier(id, 128) or allowed[id] then return false, "INVALID_PARTICIPANTS" end
		allowed[id] = true
	end
	table.sort(ids)
	local signature = table.concat(ids, "\0")
	-- NUL is disallowed because it is the participant separator.
	for _, id in ipairs(ids) do if string.find(id, "\0", 1, true) then return false, "INVALID_PARTICIPANTS" end end
	local outcome = "TRANSACTION_UNCONFIRMED"
	local function committed(record: any): boolean
		return validRecord(record) and record.Receipts[transactionId] == signature
	end
	local ok, result = pcall(self.Backend.UpdateAsync, self.Backend, key, function(old, keyInfo)
		outcome = "TRANSACTION_UNCONFIRMED"
		local record = if old == nil then {GroupFormat = 1, Members = {}, Receipts = {}} else old
		if not validRecord(record) then outcome = "INVALID_GROUP_RECORD"; return nil end
		if record.Receipts[transactionId] ~= nil then
			outcome = if committed(record) then "already_committed" else "TRANSACTION_ID_CONFLICT"
			return nil
		end
		if count(record.Receipts) >= self.MaxReceipts then outcome = "RECEIPT_LIMIT_REACHED"; return nil end
		local draft = {}
		for _, id in ipairs(ids) do
			local member = record.Members[id]
			if member ~= nil then
				local valid, accepted = run(self.Validate, clone(member))
				if not valid or accepted ~= true then outcome = "INVALID_STORED_MEMBER"; return nil end
			end
			draft[id] = clone(if member == nil then self.Template else member)
		end
		local ran, decision = run(callback, draft)
		if not ran then outcome = "TRANSACTION_CALLBACK_FAILED:" .. tostring(decision); return nil end
		if decision ~= true then outcome = "TRANSACTION_CANCELLED"; return nil end
		if count(draft) ~= #ids then outcome = "INVALID_TRANSACTION_MEMBERS"; return nil end
		local members = table.clone(record.Members)
		for _, id in ipairs(ids) do
			if typeof(draft[id]) ~= "table" then outcome = "INVALID_TRANSACTION_MEMBER"; return nil end
			local valid, accepted = run(self.Validate, clone(draft[id]))
			if not valid or accepted ~= true then outcome = "TRANSACTION_VALIDATION_FAILED"; return nil end
			members[id] = clone(draft[id])
		end
		if count(members) > self.MaxMembers then outcome = "MEMBER_LIMIT_REACHED"; return nil end
		local receipts = table.clone(record.Receipts)
		receipts[transactionId] = signature
		local nextRecord = {GroupFormat = 1, Members = members, Receipts = receipts}
		local encoded = self.Encode(nextRecord)
		assert(#encoded <= 3900000, "GROUP_RECORD_LIMIT")
		-- Decode and reject lossy representations before publication.
		local decoded = self.Decode(encoded)
		assert(committed(decoded) and equal(decoded, nextRecord), "GROUP_SERIALIZATION_FAILED")
		outcome = "committed"
		if keyInfo then return nextRecord, keyInfo:GetUserIds(), keyInfo:GetMetadata() end
		return nextRecord
	end)
	if ok and outcome == "committed" and committed(result) then return true, "committed" end
	if ok and outcome ~= "committed" and outcome ~= "already_committed" and outcome ~= "TRANSACTION_UNCONFIRMED" then return false, outcome end
	-- Read after ambiguous acknowledgement or cancelled duplicate transform.
	local readOK, current = pcall(self.Backend.GetAsync, self.Backend, key, self.UncachedOptions())
	if readOK and committed(current) then return true, if ok and outcome == "already_committed" then "already_committed" else "committed" end
	return false, "TRANSACTION_UNCONFIRMED"
end

return AtomicGroup
