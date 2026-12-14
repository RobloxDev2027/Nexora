--!strict
--!native
--!optimize 2

-- Experimental manifest adapter. Never delete a staged or historical chunk.
-- The root UpdateAsync is the sole publication point.
local HttpService = game:GetService("HttpService")
local EncodingService = game:GetService("EncodingService")
local Sharding = {}
Sharding.__index = Sharding

export type Config = {
	ThresholdBytes: number?,
	MaxBytes: number?,
	ChunkBytes: number?,
	Attempts: number?,
	WaitForBudget: (() -> boolean)?,
	PublishFence: ((any) -> (() -> boolean)?)?,
	Serialize: ((any) -> string)?,
	Deserialize: ((string) -> any)?,
	Hash: ((string) -> string)?,
	NewId: (() -> string)?,
	UncachedOptions: (() -> any)?,
}

local function equal(a: any, b: any): boolean
	if a == b then return true end
	if typeof(a) ~= typeof(b) then return false end
	if typeof(a) == "buffer" then return buffer.tostring(a) == buffer.tostring(b) end
	if typeof(a) ~= "table" then return false end
	for key, value in pairs(a) do if not equal(value, b[key]) then return false end end
	for key in pairs(b) do if a[key] == nil then return false end end
	return true
end

local function copy(value: any): any
	if typeof(value) == "buffer" then
		local out = buffer.create(buffer.len(value))
		buffer.copy(out, 0, value)
		return out
	end
	if typeof(value) ~= "table" then return value end
	local out = {}
	for key, child in pairs(value) do out[key] = copy(child) end
	return out
end

local function numberOption(value: number?, default: number, minimum: number, maximum: number): number
	local result = value or default
	assert(result >= minimum and result <= maximum and result % 1 == 0, "INVALID_SHARD_OPTION")
	return result
end

local function defaultOptions(): DataStoreGetOptions
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	return options
end

local function defaultHash(value: string): string
	local hash = EncodingService:ComputeBufferHash(buffer.fromstring(value), Enum.HashAlgorithm.Sha256)
	return buffer.tostring(EncodingService:Base64Encode(hash))
end

local function validId(id: any): boolean
	return typeof(id) == "string" and #id == 32 and string.match(id, "^[0-9a-fA-F]+$") ~= nil
end

local function shardKey(id: string, index: number): string
	return "n1:" .. id .. ":" .. tostring(index)
end

local function infoEqual(a: any, b: any): boolean
	if a == nil or b == nil then return a == b end
	if a.Version ~= nil and b.Version ~= nil and a.Version ~= b.Version then return false end
	return equal(a:GetUserIds(), b:GetUserIds()) and equal(a:GetMetadata(), b:GetMetadata())
end

function Sharding.new(root: any, chunks: any, config: Config?): any
	assert(root ~= chunks, "SHARD_STORE_MUST_BE_DISTINCT")
	local options = config or {}
	local maximum = numberOption(options.MaxBytes, 16000000, 1000, 32000000)
	local threshold = numberOption(options.ThresholdBytes, math.min(maximum, 3500000), 1, math.min(maximum, 3900000))
	return setmetatable({
		Root = root,
		Chunks = chunks,
		Threshold = threshold,
		Maximum = maximum,
		ChunkBytes = numberOption(options.ChunkBytes, 500000, 8, 500000),
		Attempts = numberOption(options.Attempts, 4, 1, 12),
		WaitForBudget = options.WaitForBudget,
		PublishFence = options.PublishFence,
		Serialize = options.Serialize or function(value) return HttpService:JSONEncode(value) end,
		Deserialize = options.Deserialize or function(value) return HttpService:JSONDecode(value) end,
		Hash = options.Hash or defaultHash,
		NewId = options.NewId or function() return (HttpService:GenerateGUID(false):gsub("-", "")) end,
		UncachedOptions = options.UncachedOptions or defaultOptions,
	}, Sharding)
end

function Sharding:_Budget()
	if self.WaitForBudget and not self.WaitForBudget() then error("SHARD_BUDGET_TIMEOUT") end
end

function Sharding:_Hydrate(raw: any): any
	if typeof(raw) ~= "table" or raw.NexoraShard == nil then return raw end
	assert(raw.NexoraShard == 1 and validId(raw.Generation), "INVALID_SHARD_MANIFEST")
	assert(typeof(raw.Count) == "number" and raw.Count % 1 == 0 and raw.Count >= 1 and raw.Count <= 8192, "INVALID_SHARD_COUNT")
	assert(typeof(raw.Bytes) == "number" and raw.Bytes % 1 == 0 and raw.Bytes >= 1 and raw.Bytes <= self.Maximum and raw.Count <= raw.Bytes, "INVALID_SHARD_BYTES")
	assert(typeof(raw.Hash) == "string" and #raw.Hash > 0 and #raw.Hash <= 128, "INVALID_SHARD_HASH")
	local parts = table.create(raw.Count)
	local total = 0
	for index = 1, raw.Count do
		self:_Budget()
		local chunk = self.Chunks:GetAsync(shardKey(raw.Generation, index), self.UncachedOptions())
		assert(typeof(chunk) == "string" and #chunk > 0 and #chunk <= 500000, "MISSING_OR_INVALID_SHARD")
		total += #chunk
		assert(total <= raw.Bytes, "SHARD_SIZE_MISMATCH")
		parts[index] = chunk
	end
	local serialized = table.concat(parts)
	assert(#serialized == raw.Bytes and self.Hash(serialized) == raw.Hash, "SHARD_INTEGRITY_FAILED")
	local decoded = self.Deserialize(serialized)
	assert(typeof(decoded) == "table" and decoded.NexoraShard == nil, "INVALID_SHARD_PAYLOAD")
	return decoded
end

function Sharding:_Stage(value: any): any
	assert(typeof(value) == "table" and value.NexoraShard == nil, "INVALID_SHARD_PAYLOAD")
	local serialized = self.Serialize(value)
	assert(#serialized <= self.Maximum, "SHARDED_BYTES_EXCEEDED")
	if #serialized <= self.Threshold then return value end
	-- Refuse lossy JSON round trips, including unsupported/mixed table shapes.
	assert(equal(self.Deserialize(serialized), value), "SHARD_SERIALIZATION_NOT_LOSSLESS")
	local id = self.NewId()
	assert(validId(id), "INVALID_SHARD_GENERATION")
	local count, offset = 0, 1
	while offset <= #serialized do
		local stop = math.min(#serialized, offset + self.ChunkBytes - 1)
		-- Keep every individual persisted string valid UTF-8.
		while stop < #serialized do
			local byte = string.byte(serialized, stop + 1)
			if byte < 128 or byte >= 192 then break end
			stop -= 1
		end
		assert(stop >= offset, "SHARD_UTF8_SPLIT_FAILED")
		local chunk = string.sub(serialized, offset, stop)
		count += 1
		assert(count <= 8192, "SHARD_COUNT_EXCEEDED")
		self:_Budget()
		local written = self.Chunks:UpdateAsync(shardKey(id, count), function(old)
			if old ~= nil and old ~= chunk then error("SHARD_GENERATION_COLLISION") end
			return chunk
		end)
		assert(written == chunk, "SHARD_WRITE_UNCONFIRMED")
		offset = stop + 1
	end
	return {NexoraShard = 1, Generation = id, Count = count, Bytes = #serialized, Hash = self.Hash(serialized)}
end

function Sharding:GetAsync(key: string, options: any?): (any, any)
	self:_Budget()
	local raw, info = self.Root:GetAsync(key, options or self.UncachedOptions())
	return self:_Hydrate(raw), info
end

function Sharding:GetVersionAsync(key: string, version: string): (any, any)
	self:_Budget()
	local raw, info = self.Root:GetVersionAsync(key, version)
	return self:_Hydrate(raw), info
end

function Sharding:ListVersionsAsync(key: string, ...: any): any
	self:_Budget()
	return self.Root:ListVersionsAsync(key, ...)
end

function Sharding:UpdateAsync(key: string, transform: (any, any) -> (any, any?, any?)): any
	for _ = 1, self.Attempts do
		self:_Budget()
		local before, beforeInfo = self.Root:GetAsync(key, self.UncachedOptions())
		-- Snapshot the original root independently from the callback's mutable input.
		local input = self:_Hydrate(before)
		if input == before and before ~= nil then input = copy(before) end
		local thread = coroutine.create(transform)
		local ok, value, userIds, metadata = coroutine.resume(thread, input, beforeInfo)
		if not ok then error(tostring(value)) end
		if coroutine.status(thread) ~= "dead" then coroutine.close(thread); error("SHARD_TRANSFORM_YIELDED") end
		if value == nil then return nil end
		local fence = if self.PublishFence then self.PublishFence(value) else nil
		local staged = self:_Stage(value)
		self:_Budget()
		local accepted = false
		local result = self.Root:UpdateAsync(key, function(current, currentInfo)
			accepted = false
			if not equal(current, before) or not infoEqual(currentInfo, beforeInfo) then return nil end
			if fence and not fence() then error("SHARD_PUBLICATION_LEASE_EXPIRED") end
			accepted = true
			return staged, userIds, metadata
		end)
		if accepted then
			assert(equal(result, staged), "SHARD_ROOT_COMMIT_UNCONFIRMED")
			return value
		end
		-- Another writer won. Re-read the latest root, re-run the pure transform.
		-- Orphan generations are intentionally retained, never deleted on uncertainty.
	end
	error("SHARD_ROOT_CONFLICT")
end

return Sharding
