-- Real core methods with portable service stubs; no live DataStore requests.
local nexoraPassed = 0
local function nexoraTest(name, callback)
	callback()
	nexoraPassed += 1
	print("PASS", name)
end

nexoraTest("API aliases preserve existing implementations", function()
	local session = profile()
	assert(DataStore.StartSessionAsync == DataStore.OpenAsync)
	assert(DataStore.StartPlayerSessionAsync == DataStore.OpenPlayerAsync)
	assert(DataStore.GetProfile == DataStore.GetSession)
	assert(session.EndSessionAsync == session.ReleaseAsync)
	assert(DataStore.RecordFormat == 700 and DataStore.Version == "1.3.0")
end)

nexoraTest("Persisted proof is detached from pending edits", function()
	local session = profile()
	assert(session:IsPersisted("Coins", 10))
	assert(session:Set("Coins", 11))
	assert(session:IsPersisted("Coins", 10))
	assert(not session:IsPersisted("Coins", 11))
	assert(not session:IsPersisted({}, true))
	session.Active = false
	assert(not session:IsPersisted("Coins", 10))
end)

nexoraTest("Validation does not fill or mutate missing template fields", function()
	local session = profile({EnforceTemplateTypes = true})
	local store = session.Store
	store.Template = {Coins = 0, Nested = {Level = 1}}
	local data = {Coins = 5, Nested = {}}
	assert(store:Validate(data))
	assert(data.Nested.Level == nil)
	store.Config.Reconcile = true
	local out = store:_Reconcile(data)
	assert(out.Nested.Level == 1 and data.Nested.Level == nil)
	assert(not store:Validate({Coins = "wrong", Nested = {}}))
end)

nexoraTest("Exhaustive codec selector checks all supported legacy modes", function()
	local store, calls = newPolicyStore(100)
	store.Config.CompressionPolicy = "adaptive"
	store.Config.CompressionMinBytes = 0
	store.Config.CompressionStrategy = "smallest"
	store.Config.SearchAllCodecs = true
	local output, err, report = store:_EncodeRecord({Data = {Coins = 1}})
	assert(output, tostring(err))
	assert(output.Codec == 233 and report.AlternativeCodecCandidates == 8 and #calls == 8)
	assert(store.Config.CompressionOptions.RunLengthArrays == nil)
end)

nexoraTest("Save rejects a releasing session", function()
	local session = profile()
	session.Releasing = true
	local ok, err = session:SaveAsync("critical")
	assert(not ok and err == "SESSION_RELEASING")
end)

nexoraTest("Modern decoder does not require legacy encoder", function()
	local store = v9MockStore()
	store.CompressionEngine = nil
	local decoded, err = store:_DecodeRecord({Format = 700, Codec = 250, Compressed = true, Encoding = "buffer", Payload = buffer.create(4)})
	assert(decoded and decoded.Data.Coins == 51, tostring(err))
end)

nexoraTest("Mock backend detaches values, buffers and key metadata", function()
	local backend = DataStore._CreateMockBackend()
	local payload = buffer.fromstring("abc")
	local value = {Coins = 5, Payload = payload}
	assert(backend:UpdateAsync("one", function(old, info)
		assert(old == nil and info == nil)
		return value, {42}, {Owner = "test"}
	end))
	value.Coins = 99
	buffer.writeu8(payload, 0, 0)
	local read = backend:GetAsync("one")
	assert(read.Coins == 5 and buffer.tostring(read.Payload) == "abc")
	read.Coins = 100
	assert(backend:GetAsync("one").Coins == 5)
	assert(backend:UpdateAsync("one", function(old, info)
		assert(old.Coins == 5 and info:GetUserIds()[1] == 42)
		assert(info:GetMetadata().Owner == "test")
		return nil
	end) == nil)
	assert(backend:GetAsync("one").Coins == 5)
	assert(not pcall(function() backend:UpdateAsync("one", function() coroutine.yield(); return {} end) end))
	assert(backend:GetAsync("one").Coins == 5)
	assert(DataStore._CreateMockBackend():GetAsync("one") == nil)
end)

local function recoveryFixture()
	local session = profile()
	local store = session.Store
	store.JobId = "job"
	store.Config.LockTimeout = 120
	store.Config.SaveTimeout = 30
	store.Config.MinimumSaveInterval = 0
	store.Config.AutoSave = true
	store.Config.HeartbeatInterval = 40
	store.Config.AutoSaveRetryInterval = 5
	store.Config.EnableCrossServerEvents = false
	store.Config.EnableSessionHandoff = false
	store.OrderedStores = {}
	store.Metrics.Saved = 0
	store.Metrics.SaveTime = 0
	store.Metrics.SaveFailed = 0
	store.Metrics.SavesCoalesced = 0
	store.Metrics.BytesEncoded = 0
	store.Metrics.SessionLost = 0
	store.Metrics.Released = 0
	store.Metrics.Heartbeats = 0
	local backend = DataStore._CreateMockBackend()
	local record = store:_BuildNewRecord(session:GetDataSnapshot())
	store:_LockRecord(record, session.SessionId)
	backend:UpdateAsync(session.Key, function() return record end)
	store.DataStore = backend
	store._EncodeRecord = function(_, value) return value, nil, {StorageBytes = 100} end
	store._ReadUncachedRecord = function(_, key) return backend:GetAsync(key) end
	store._Retry = function(_, callback) return pcall(callback) end
	local guid = 0
	services.HttpService.GenerateGUID = function() guid += 1; return "commit-" .. guid end
	return session, store, backend
end

nexoraTest("Lost save acknowledgement and failed verification recover on next save", function()
	local session, store, backend = recoveryFixture()
	local update = backend.UpdateAsync
	local writes = 0
	backend.UpdateAsync = function(self, key, transform)
		writes += 1
		local value = update(self, key, transform)
		if writes == 1 then error("LOST_ACK") end
		return value
	end
	store._ReadUncachedRecord = function() return nil, "OFFLINE" end
	assert(session:Set("Coins", 20))
	local ok, err = session:SaveAsync("critical")
	assert(not ok and string.find(err, "COMMIT_UNCERTAIN:", 1, true) == 1)
	assert(session:GetStatus().UncertainCommit and not session:IsPersisted("Coins", 20))
	assert(session:Set("Coins", 30))
	store._ReadUncachedRecord = function(_, key) return backend:GetAsync(key) end
	assert(session:SaveAsync("critical"))
	assert(writes == 2 and session.Revision == 2 and session:IsPersisted("Coins", 30))
	assert(not session:GetStatus().UncertainCommit and store.Metrics.RecoveredCommits == 1)
end)

nexoraTest("Pending release is fenced and confirmed without rewriting", function()
	local session, store, backend = recoveryFixture()
	local update = backend.UpdateAsync
	local writes = 0
	backend.UpdateAsync = function(self, key, transform)
		writes += 1
		update(self, key, transform)
		error("LOST_RELEASE_ACK")
	end
	store._ReadUncachedRecord = function() return nil, "OFFLINE" end
	assert(session:Set("Coins", 25))
	local ok = session:ReleaseAsync()
	assert(not ok and session:IsActive() and session.PendingCommit.Release)
	local changed, err = session:Set("Coins", 26)
	assert(not changed and err == "RELEASE_UNCERTAIN")
	store._ReadUncachedRecord = function(_, key) return backend:GetAsync(key) end
	assert(session:ReleaseAsync())
	assert(not session:IsActive() and writes == 1)
	assert(backend:GetAsync(session.Key).Data.Coins == 25 and backend:GetAsync(session.Key).Lock == nil)
end)

nexoraTest("Uncertain commit never overwrites another owner", function()
	local session, store, backend = recoveryFixture()
	session.PendingCommit = {Id = "unknown", BaseRevision = 0, Release = false, PersistData = true}
	backend:UpdateAsync(session.Key, function(old)
		old.Lock.SessionId = "new-owner"
		return old
	end)
	local ok, err = store:_RecoverPendingCommit(session)
	assert(not ok and err == "UNRESOLVED_COMMIT_CONFLICT" and not session:IsActive())
	assert(backend:GetAsync(session.Key).Lock.SessionId == "new-owner")
end)

nexoraTest("Background concurrency cap and overdue lock priority", function()
	local session, store = recoveryFixture()
	store.Config.MaxBackgroundWorkers = 2
	store.Config.DetectDirectChanges = false
	store.Config.AutoSave = true
	local timestamp = os.clock()
	session.Dirty = true
	session.NextAutoSaveAt = timestamp - 100
	session.LastHeartbeatAt = timestamp
	local heartbeat = store:_CreateSession("urgent", store:_BuildNewRecord({Coins = 10}), "urgent-session", {})
	heartbeat.LastHeartbeatAt = timestamp - 100
	local another = store:_CreateSession("later", store:_BuildNewRecord({Coins = 10}), "later-session", {})
	another.Dirty = true
	another.NextAutoSaveAt = timestamp - 50
	another.LastHeartbeatAt = timestamp
	local queued = {}
	local spawn = task.spawn
	task.spawn = function(callback) queued[#queued + 1] = callback end
	local ran, reason = pcall(function()
		store:_BackgroundStep(timestamp)
		assert(#queued == 2 and store.BackgroundInFlight == 2)
		assert(heartbeat.HeartbeatPending and session.SavePending and not another.SavePending)
		store:_BackgroundStep(timestamp)
		assert(#queued == 2)
	end)
	task.spawn = spawn
	assert(ran, tostring(reason))
end)

nexoraTest("Recurring jitter stays within configured durability window", function()
	local session = profile()
	local store = session.Store
	store.Config.AutoSaveJitter = 0.2
	for _ = 1, 1000 do
		local delta = store:_NextSaveAt(100) - 100
		assert(delta >= 24 and delta <= 30)
	end
end)


nexoraTest("Read-only diagnostics distinguish missing, malformed and valid records", function()
	local session, store = recoveryFixture()
	assert(store:_InspectRawRecord(nil).State == "missing")
	assert(store:_InspectRawRecord("bad").State == "invalid")
	local record = store:_BuildNewRecord(session:GetDataSnapshot())
	local report = store:_InspectRawRecord(record)
	assert(report.State == "valid" and report.Revision == 0 and report.Locked == false)
	record.Data.Coins = math.huge
	assert(store:_InspectRawRecord(record).State == "invalid")
end)


nexoraTest("Custom validators cannot yield or mutate the live candidate", function()
	local session = profile()
	local store = session.Store
	store.Schema = {Inventory = {Validate = function(items) items[1] = "changed"; return true end}}
	assert(store:Validate(session.Data))
	assert(session.Data.Inventory[1] == "Potion")
	store.Schema = {Coins = {Validate = function() coroutine.yield(); return true end}}
	local ok, reason = session:Set("Coins", 999)
	assert(not ok and string.find(reason, "CALLBACK_YIELDED", 1, true) ~= nil)
	assert(session.Data.Coins == 10)
end)

nexoraTest("Yielding migrations are rejected without modifying input", function()
	local session = profile()
	local store = session.Store
	store.SchemaVersion = 2
	store.Config.Name = "MigrationFixture"
	store.Config.Migrations = {[2] = function(data) data.Coins = 999; coroutine.yield() end}
	local data = session:GetDataSnapshot()
	local migrated, err = store:_ApplyMigrations(data, 1, session.Key)
	assert(migrated == nil and string.find(err, "CALLBACK_YIELDED", 1, true) ~= nil)
	assert(data.Coins == 10)
end)


nexoraTest("Adaptive autosave accelerates bursts but not isolated edits", function()
	local session = profile()
	local store = session.Store
	store.Config.AdaptiveAutoSave = true
	store.Config.AutoSave = true
	store.Config.AutoSaveBurstThreshold = 3
	store.Config.AutoSaveMinInterval = 5
	local deadline = os.clock() + 30
	session.NextAutoSaveAt = deadline
	assert(session:Set("Coins", 11))
	assert(session.NextAutoSaveAt == deadline)
	assert(session:Set("Coins", 12))
	assert(session:Set("Coins", 13))
	assert(session.NextAutoSaveAt <= os.clock() + 5)
	local accelerated = session.NextAutoSaveAt
	assert(session:Set("Coins", 14))
	assert(session.NextAutoSaveAt <= accelerated)
end)

nexoraTest("Cyclic path values fail cleanly without mutating profile", function()
	local session = profile()
	local value = {}
	value.Self = value
	local ok, err = session:Set("Inventory", value)
	assert(not ok and string.find(err, "INVALID_MUTATION_VALUE:", 1, true) == 1)
	assert(session.Data.Inventory[1] == "Potion")
end)

nexoraTest("MemoryStore hints are optional and owner-specific", function()
	local session = profile()
	local store = session.Store
	assert(not store:_ReadReleaseHint("key", "owner"))
	store.ReleaseHints = {GetAsync = function() error("UNAVAILABLE") end}
	assert(not store:_ReadReleaseHint("key", "owner"))
	store.ReleaseHints.GetAsync = function() return {SessionId = "other"} end
	assert(not store:_ReadReleaseHint("key", "owner"))
	store.ReleaseHints.GetAsync = function() return {SessionId = "owner"} end
	assert(store:_ReadReleaseHint("key", "owner"))
end)

nexoraTest("Compression hints encode current content and fall back if unsuitable", function()
	local store, calls = newPolicyStore(100)
	store.Config.CompressionPolicy = "adaptive"
	store.Config.CompressionMinBytes = 0
	store.Config.CompressionStrategy = "smallest"
	store.Config.SearchAllCodecs = true
	store.Config.CompressionCacheSaves = 3
	local raw = {Data = {Coins = 1}}
	local output, err, report = store:_EncodeRecord(raw)
	assert(output, tostring(err))
	assert(report.CandidateMode == "rle" and #calls == 8)
	local hint = {Mode = report.CandidateMode, Dictionary = report.DictionaryEnabled, RawBytes = report.RawStorageEstimate}
	raw.Data.Coins = 2
	local _, _, cached = store:_EncodeRecord(raw, hint)
	assert(cached.CandidateHintUsed and #calls == 9)
	local count = #calls
	hint.RawBytes = 1
	local _, _, full = store:_EncodeRecord(raw, hint)
	assert(not full.CandidateHintUsed and #calls == count + 8)
end)

print("Nexora focused regressions passed:", nexoraPassed)
