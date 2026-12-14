# Nexora 1.3.0 validation status

## Confirmed during source import

- Core version 1.3.0, record format 700.
- Original legacy and modern compression blobs match the pinned upstream hashes.
- Default messaging topic and restart identifiers retained for mixed-version deployments.
- All original regression and benchmark fixtures carried forward; the existing focused cases plus new adaptive, cache, hint, and protocol regressions; execution results are separate from source inspection.
- The portable CI runner uses real Luau with service stubs, not Roblox's live backend.

## Not yet confirmed

- Luau compile and portable runtime results: inspect GitHub Actions.
- Roblox-aware strict analysis, native code behavior, and end-to-end session locking: run in Studio and isolated published test universe.
- Benchmarks: run the million-operation scripts locally in Studio. Mock request timing is not live backend RTT.
- Market-leading status: requires head-to-head measurements using identical hardware, profile sizes, update patterns, concurrency and retry conditions.

Historical Studio test fixtures may require the upstream module name NexusDataStore and their documented sibling layout; these are test-only. Never run them against production keys or enable Studio API access on a production experience. Preserve actual existing templates and key settings during migration.

Measure p50/p95/p99 local operation latency, CPU, memory, actual save/load duration, requests per player-hour and JSON representation bytes across small, medium, large and incompressible profiles. Record failures separately from speed. Do not infer bandwidth or capacity from a compression ratio alone.

## v1.3.0 release gates

- The v1.2.0 final commit passed its CI run. Verify the exact new commit separately.
- Experimental sharding: immutable staged chunks and manifest CAS. No safe garbage collection or rollback to a manifest-unaware reader; verify real Roblox JSON, budgets, historical reads, metadata, and lock behavior before deployment.
- Group transactions: atomic within one logical group record only. Independent-key distributed transactions remain deferred.
- MemoryStore release hints are advisory; DataStore remains authoritative.
- Public generic constructor, bounded adaptive scheduling and candidate hints require Studio type analysis and performance comparison.
- Portable protocol tests use injected serializers and mocked service calls. They do not establish real multi-server correctness.
- Live multi-server failure test instructions are in docs/LIVE-TESTS.md. Actual Roblox execution remains pending.
