# Nexora

**Typed, session-aware Roblox DataStore persistence.** Built for safe player progression, efficient autosaving, lossless compression and recovery.

![Version](https://img.shields.io/badge/version-1.3.0--candidate-blue) ![Luau](https://img.shields.io/badge/Luau-strict-00a2ff) ![Record](https://img.shields.io/badge/record-700-informational)

> **Release candidate.** Compilation, portable behavioral tests and Roblox test-universe testing are distinct. Do not deploy to production data until validated. No claim of market-leading performance is made without comparative measurements.

## Installation

Create these server-only ModuleScripts under ServerScriptService:

```text
Data
├── Nexora                 (DataStore.lua)
│   ├── PlayersData        (your existing template, or PlayersData.lua)
│   ├── Compression        (Compression.lua)
│   └── CompressionLatest  (CompressionLatest.lua)
├── DataService
└── DataBootstrap
```

Install NexusReceipts.lua separately if handling developer products. Keep original restart client identifiers for mixed-version compatibility.

### DataService

```lua
--!strict
--!native
--!optimize 2

local Nexora = require(script.Parent.Nexora)
local PlayersData = require(script.Parent.Nexora.PlayersData)

local Store = Nexora.new({
    Name = "PlayerData",
    Template = PlayersData,
    Compression = true,
    CompressionPolicy = "adaptive",
    CompressionStrategy = "balanced",
    EnableModernCompression = false,
    AutoSave = true,
    AutoSaveInterval = 30,
    AutoSaveJitter = 0.15,
    AutoSaveRetryInterval = 5,
    MaxBackgroundWorkers = 8,
    DirectChangeScanInterval = 1,
    DetectDirectChanges = true,
    ValidateOnWrite = true,
    SkipUnchangedMutations = true,
    BudgetAware = true,
    WaitForSessionLock = true,
    EnableSessionHandoff = true,
})

return Store
```

### DataBootstrap

```lua
--!strict
local Players = game:GetService("Players")
local Store = require(script.Parent.DataService)

Store:On("PlayerLoadFailed", function(player, reason)
    warn("Nexora load failed:", player.UserId, reason)
    if player.Parent == Players then player:Kick("Data unavailable. Please rejoin.") end
end)

Store:On("SessionLost", function(profile, reason)
    warn("Nexora session lost:", profile.Key, reason)
    if profile.Player and profile.Player.Parent == Players then profile.Player:Kick("Data session lost. Please rejoin.") end
end)

Store:On("PlayerReleaseFailed", function(player, reason)
    warn("Nexora release failed:", player.UserId, reason)
end)

Store:AttachPlayerLifecycle()
Store:BindToClose()
```

Use one lifecycle manager per logical store. Do not run two competing persistence libraries against the same key.

### Player mutations

```lua
local profile, err = Store:WaitForSession(player, 10)
if not profile then return false, err end
local ok, reason = profile:Award("Coins", 100)
if not ok then return false, reason end
return true
```

Use server-authorized reward amounts. Prefer controlled mutations over direct table writes, especially during release. Direct changes during final release cannot be guaranteed to persist. Never acknowledge purchases from a normal/deferred save.

## API

| Store | Purpose |
| --- | --- |
| new(config) | Construct typed store |
| StartSessionAsync / OpenAsync | Acquire key with exclusive ownership |
| StartPlayerSessionAsync / OpenPlayerAsync | Acquire player profile |
| GetProfile / GetSession | Read active profile |
| WaitForSession | Wait with timeout |
| PeekAsync | Read without ownership |
| SaveAsync / ReleaseAsync / CloseAsync | Persist, release, shut down |
| ListVersionsAsync / GetVersionAsync / PreviewRestoreAsync | Read-only recovery |
| GetStorageForecast / GetCompressionReport | Inspect estimated persisted bytes |
| GetMetrics / GetHealth / GetPerformanceReport | Diagnostics |
| GetOrderedStore | Leaderboard integration |

| Profile | Purpose |
| --- | --- |
| Data | Typed player state |
| Get / TryGet / GetOr / Has | Read path |
| Set / Delete / Increment / Toggle | Mutate path |
| Award / Spend / Append / RemoveAt | Convenience mutations |
| Mutate / Patch / UpdatePath | Transaction helpers |
| Snapshot / Restore / DiffFromPersisted | Local recovery and inspection |
| IsPersisted(path, expected) | Check last locally confirmed durable snapshot (not a live backend read) |
| SaveAsync / EndSessionAsync / ReleaseAsync | Persistence lifecycle |
| Watch / GetStatus / GetStats | Observability |

See the [full upstream API reference](docs/NexusDataStore-v9-reference.md) for inherited configuration and methods. Its old version numbers are historical.

## Compression and capacity

- Balanced strategy selects a supported candidate and compares it with raw storage.
- For size-first operation use CompressionStrategy = "smallest", SearchAllCodecs = true, CompressionMinBytes = 0 and CompressionPolicy = "adaptive". This consumes more CPU than balanced.
- Both legacy codecs 230–233 and modern codec 250 remain readable with their corresponding modules. Modern writing is opt-in.
- JSON size is an estimate of storage representation, not an assertion of network bytes. The conservative per-record ceiling is 3,900,000 bytes. No compression scheme can guarantee that arbitrarily growing data fits. Monitor forecasts, bound inventories where appropriate, and design archival strategies before hitting limits.
- Do not remove receipt IDs to save bytes unless a separately proven deduplication strategy exists.

## Migrating from NexusDataStore v9

Keep Name, Scope, KeyPrefix, PlayerKey, schema version, template and codec modules unchanged. Record format 700, default messaging topic, and restart remote identifiers remain unchanged. Test in a separate universe with test keys. Do not enable codec 250 until all live readers support it. Do not replace the old codec with the modern module. Never create a new key prefix merely to rebrand. Inspect version history before any recovery action.

## 1.1.0 changes

Read-only template checks remove discarded reconciliation clones; reconciliation uses one root clone rather than cloning every nested branch. Optional exhaustive supported-codec search, exact candidate measurement, skipped redundant Base64 conversion, staggered initial autosave, shorter failed/deferred-save scheduling, release fences, typed aliases, persisted receipt proof, and guards for missing/replaced ledgers and yielding grants.

## 1.2.0 reliability and performance

- Recover uncertain commits from an uncached record before issuing a new commit ID; fence unresolved releases and preserve newer in-memory edits.
- Bound background work with `MaxBackgroundWorkers` (default 8, range 1–64). Overdue heartbeat deadlines take precedence over ordinary queued saves. Failed heartbeats back off, and autosave jitter is reapplied after saves.
- Schema validators and migrations must be non-yielding. Custom table validators receive a detached candidate, preventing validation from mutating live data. A repeated acknowledged commit reuses the existing encoded packet instead of recompressing it.
- Reject unsafe revision overflow; check for direct writes during final release even when direct-change detection is disabled.
- `GetStatus()` now exposes `UncertainCommit` and optional `LastStorageBytes` (most recent measured successful encoding; absent when unavailable), and store metrics expose background workers and recovered/uncertain commits.
- Bounded concurrent shutdown releases apply to both regular and soft shutdown paths. A timeout reports failure rather than claiming every profile was saved.
- `InspectRecordAsync(key)` performs an uncached, read-only structural/codec diagnostic and distinguishes missing, valid, and invalid records from backend read errors. It does not confirm schema compatibility or repair anything.
- Studio-only `MockMode = true` uses a separate in-memory backend per store, does not access live DataStore keys, and supports basic open/save/peek/release. Disable cross-server events, handoff, soft shutdown, auto restart, and ordered stores in mock mode. Version history is unsupported; mock data vanishes on restart. It is not a distributed-backend simulator.

If an ambiguous release is reported, stop writing to the profile and retry `ReleaseAsync`. Do not treat `COMMIT_UNCERTAIN` as success. Direct table writes bypass lifecycle guards; prefer controlled APIs. A successful save does not imply that mutations made while the write yielded were persisted.

## 1.3.0 architecture preview

The default store remains format 700. New options are opt-in. The 1.2.0 baseline passed portable CI; inspect Actions for the exact 1.3.0 revision.

| Option | Default | Effect |
| --- | --- | --- |
| AdaptiveAutoSave | false | Shortens pending save deadline after a mutation burst |
| AutoSaveBurstThreshold | 100 | Controlled mutations since confirmed save |
| AutoSaveMinInterval | 10 | Seconds until accelerated save; never extends original deadline |
| CompressionCacheSaves | 0 | Reuse a winning codec candidate for N subsequent saves, not old bytes |
| MemoryStoreHints | false | Advisory release wakeup; no ownership transfer |
| ShardingModule / ShardStoreName | nil | Opt-in manifest adapter |
| ShardThresholdBytes | 3500000 | Inline JSON size threshold |
| MaxShardedBytes | 16000000 | Upper bound for logical encoded record, up to 32000000 |

The public constructor now infers `Store<T>` from its template. The legacy PlayersData aliases remain. Internals still contain dynamic types; this is not a full Roblox-aware typecheck. Validation stops early at the configured byte cap, and cyclic Set values return errors rather than escaping as exceptions.

### Experimental sharding (isolated test universe only)

Install Sharding.lua as a ModuleScript and configure it explicitly:

```lua
ShardingModule = script.Parent.Sharding,
ShardStoreName = "Nexora_TestChunks",
CompressionTransport = "base64",
MaxDataBytes = 16000000,
MaxShardedBytes = 16000000,
ShardThresholdBytes = 3500000,
```

The adapter writes immutable UTF-8 chunks to a distinct DataStore and publishes a checksummed manifest with a compare-and-swap root update. Missing chunks, mismatches, failed writes, and conflicting root updates fail closed. Existing inline records remain readable. **All servers must support and use the same adapter before any sharded record is written.** Older readers reject the manifest; removing the adapter is not a rollback. Use a new test namespace first. No automated orphan cleanup is implemented; historical manifests can still refer to old chunks. Every oversized write (including heartbeat) may stage new chunks, so request and storage costs rise. Logical size forecasts exclude manifest and chunk overhead. Do not enable for production until real service tests and a safe retention plan are complete.

### Experimental group transactions

AtomicGroup.lua provides idempotent transactions over multiple participants stored in one shared record. It does not atomically modify separate existing Nexora profile keys. Use a distinct DataStore and keep group data authoritative; do not mirror balances into independently saved player profiles without a reconciliation design.

```lua
local AtomicGroup = require(script.Parent.AtomicGroup)
local DataStoreService = game:GetService("DataStoreService")
local Group = AtomicGroup.new(DataStoreService:GetDataStore("Nexora_Group_Test"), {
    Template = {Coins = 100},
    Validate = function(data) return data.Coins >= 0 and data.Coins % 1 == 0 end,
})
local ok, status = Group:TransactAsync("party-1", "unique-server-transaction-id", {"A", "B"}, function(data)
    if data.A.Coins < 25 then return false end
    data.A.Coins -= 25
    data.B.Coins += 25
    return true
end)
```

Transaction IDs must uniquely identify one operation and remain stable across retries. The callback is non-yielding and side-effect-free. Receipts are never silently pruned; a full ledger rejects new transactions. A transaction marked unconfirmed must be retried with the same ID. The group limit is 3,900,000 serialized bytes.

### Performance settings

Use `AdaptiveAutoSave = true` for high mutation rates. It only advances deadlines; it never postpones a dirty save. Set `CompressionCacheSaves = 3` only with adaptive, legacy exhaustive search (`SearchAllCodecs = true`, `CompressionStrategy = "smallest"`, modern compression disabled). It re-encodes every current record, periodically exhaustively checks candidates, and falls back if the cached candidate fails or loses to raw storage. Size-first optimality is not guaranteed between refreshes. Keep the cache disabled if every write must search all candidates.

## Live acceptance tests

See [live multi-server test instructions](docs/LIVE-TESTS.md). The new server test is disabled unless its explicit attributes are configured. Never run against production data.

## Validation

```bash
python3 tools/verify_nexora.py
python3 tools/check_luau_style.py
python3 tools/run_behavioral_tests.py --luau luau
```

See [Actions](https://github.com/RobloxDev2027/Nexora/actions) for actual CI outcomes. CLI compilation is not full Roblox-aware static analysis. Run Studio type analysis, real multi-server lock/handoff tests, backend failure and shutdown tests, codec round trips and comparable p50/p95/p99 latency, CPU, memory and bytes benchmarks before claiming production readiness or performance leadership.

## Provenance

Based on [NexusDataStore v9](https://github.com/SillyDev2026/NexusDataStore/tree/77393480a2439abccccbd66e5db820970010f078). Existing codec source and legacy wire identifiers are intentionally retained. This is an independent successor repository; no changes were made to the original.
