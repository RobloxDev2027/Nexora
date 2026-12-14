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
	assert(DataStore.RecordFormat == 700 and DataStore.Version == "1.1.0")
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
print("Nexora focused regressions passed:", nexoraPassed)
