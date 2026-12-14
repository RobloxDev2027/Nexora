-- Portable protocol tests with explicit service/serialization doubles.
-- Not a substitute for Roblox network or JSON round-trip tests.
local protocolPassed = 0
local function protocolTest(name, callback)
	callback()
	protocolPassed += 1
	print("PASS", name)
end

local function protocolCopy(value)
	if typeof(value) ~= "table" then return value end
	local out = {}
	for key, child in pairs(value) do out[key] = protocolCopy(child) end
	return out
end

local function protocolBackend()
	local entries = {}
	local backend = {}
	function backend:GetAsync(key, _options)
		return protocolCopy(entries[key])
	end
	function backend:UpdateAsync(key, transform)
		local candidate = transform(protocolCopy(entries[key]), nil)
		if candidate == nil then return nil end
		entries[key] = protocolCopy(candidate)
		return protocolCopy(candidate)
	end
	return backend, entries
end

local function shardFixture()
	local root, records = protocolBackend()
	local chunks, parts = protocolBackend()
	local generation = 0
	local options = {
		ThresholdBytes = 10, MaxBytes = 1000, ChunkBytes = 8,
		Serialize = function(value) return value.Text end,
		Deserialize = function(value) return {Text = value} end,
		Hash = function(value)
			local h = 0
			for i = 1, #value do h = (h * 31 + string.byte(value, i)) % 2147483647 end
			return tostring(h)
		end,
		NewId = function() generation += 1; return string.format("%032x", generation) end,
		UncachedOptions = function() return {} end,
	}
	return Sharding.new(root, chunks, options), root, records, chunks, parts
end

protocolTest("Inline and automatically sharded values round-trip", function()
	local adapter, _, records = shardFixture()
	assert(adapter:UpdateAsync("a", function() return {Text = "small"} end).Text == "small")
	assert(records.a.NexoraShard == nil)
	local text = string.rep("🌲é", 10)
	assert(adapter:UpdateAsync("a", function(old) assert(old.Text == "small"); return {Text = text} end).Text == text)
	assert(records.a.NexoraShard == 1 and records.a.Count > 1)
	assert(adapter:GetAsync("a").Text == text)
end)

protocolTest("Partial shard write never publishes new manifest", function()
	local adapter, _, records, chunks = shardFixture()
	adapter:UpdateAsync("a", function() return {Text = "previous"} end)
	local update = chunks.UpdateAsync
	local calls = 0
	chunks.UpdateAsync = function(self, key, callback)
		calls += 1
		if calls == 2 then error("INJECTED_SHARD_WRITE_FAILURE") end
		return update(self, key, callback)
	end
	assert(not pcall(function() adapter:UpdateAsync("a", function() return {Text = string.rep("x", 40)} end) end))
	assert(records.a.Text == "previous")
	assert(adapter:GetAsync("a").Text == "previous")
end)

protocolTest("Missing and corrupted shards fail closed", function()
	local adapter, _, records, _, parts = shardFixture()
	adapter:UpdateAsync("a", function() return {Text = string.rep("x", 40)} end)
	local key = "n1:" .. records.a.Generation .. ":1"
	local first = parts[key]
	parts[key] = nil
	assert(not pcall(function() adapter:GetAsync("a") end))
	parts[key] = string.rep("z", #first)
	assert(not pcall(function() adapter:GetAsync("a") end))
	parts[key] = first
	assert(adapter:GetAsync("a").Text == string.rep("x", 40))
end)

protocolTest("Manifest conflict reruns against latest value", function()
	local adapter, root, records = shardFixture()
	adapter:UpdateAsync("a", function() return {Text = "initial"} end)
	local original = root.UpdateAsync
	local first = true
	root.UpdateAsync = function(self, key, transform)
		if first then first = false; records[key] = {Text = "other"} end
		return original(self, key, transform)
	end
	adapter:UpdateAsync("a", function(old) return {Text = old.Text .. "!"} end)
	assert(adapter:GetAsync("a").Text == "other!")
end)

protocolTest("Uncertain root acknowledgement leaves readable committed generation", function()
	local adapter, root = shardFixture()
	local original = root.UpdateAsync
	root.UpdateAsync = function(self, key, transform)
		original(self, key, transform)
		error("LOST_ROOT_ACK")
	end
	local text = string.rep("p", 48)
	assert(not pcall(function() adapter:UpdateAsync("a", function() return {Text = text} end) end))
	assert(adapter:GetAsync("a").Text == text)
end)

protocolTest("Yielding transforms cannot publish", function()
	local adapter, _, records = shardFixture()
	assert(not pcall(function() adapter:UpdateAsync("a", function() coroutine.yield(); return {Text = "no"} end) end))
	assert(records.a == nil)
end)

local function groupFixture()
	local backend, records = protocolBackend()
	local saved = {}
	local id = 0
	local group = AtomicGroup.new(backend, {
		Template = {Coins = 100}, Validate = function(value) return typeof(value.Coins) == "number" and value.Coins >= 0 and value.Coins % 1 == 0 end,
		Encode = function(value) id += 1; saved[tostring(id)] = protocolCopy(value); return tostring(id) end,
		Decode = function(value) return protocolCopy(saved[value]) end,
		UncachedOptions = function() return {} end,
	})
	return group, backend, records
end

local function transfer(members)
	members.A.Coins -= 25
	members.B.Coins += 25
	return true
end

protocolTest("Atomic group commit and duplicate receipt", function()
	local group = groupFixture()
	local ok, status = group:TransactAsync("group", "tx-1", {"A", "B"}, transfer)
	assert(ok and status == "committed")
	ok, status = group:TransactAsync("group", "tx-1", {"B", "A"}, function() error("DUPLICATE_CALLBACK") end)
	assert(ok and status == "already_committed")
	local data = group:ReadAsync("group")
	assert(data.A.Coins == 75 and data.B.Coins == 125)
	assert(not group:TransactAsync("group", "tx-1", {"C", "B"}, transfer))
end)

protocolTest("Rejected transaction changes no member", function()
	local group = groupFixture()
	assert(not group:TransactAsync("group", "bad", {"A", "B"}, function(data)
		data.A.Coins = -1; data.B.Coins = 201; return true
	end))
	assert(next(group:ReadAsync("group")) == nil)
	assert(not group:TransactAsync("group", "yield", {"A"}, function() coroutine.yield(); return true end))
	assert(next(group:ReadAsync("group")) == nil)
end)

protocolTest("Atomic transaction recovers lost acknowledgement", function()
	local group, backend = groupFixture()
	local original = backend.UpdateAsync
	backend.UpdateAsync = function(self, key, transform)
		original(self, key, transform)
		error("LOST_ACK")
	end
	assert(group:TransactAsync("group", "tx-2", {"A", "B"}, transfer))
	assert(group:TransactAsync("group", "tx-2", {"A", "B"}, transfer))
	local data = group:ReadAsync("group")
	assert(data.A.Coins == 75 and data.B.Coins == 125)
end)

protocolTest("Corrupt group members are never silently reset", function()
	local group, _, records = groupFixture()
	records.group = {GroupFormat = 1, Members = {A = false}, Receipts = {}}
	assert(not group:TransactAsync("group", "tx-corrupt", {"A", "B"}, transfer))
	assert(records.group.Members.A == false and records.group.Members.B == nil)
	records.group = false
	assert(not group:TransactAsync("group", "tx-corrupt", {"A", "B"}, transfer))
	assert(records.group == false)
end)

protocolTest("Expired staged lease cannot publish its root", function()
	local adapter, _, records = shardFixture()
	adapter:UpdateAsync("a", function() return {Text = "old"} end)
	adapter.PublishFence = function() return function() return false end end
	assert(not pcall(function() adapter:UpdateAsync("a", function() return {Text = string.rep("x", 40)} end) end))
	assert(records.a.Text == "old")
end)

print("Nexora protocol regressions passed:", protocolPassed)
