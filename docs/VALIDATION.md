# Nexora 1.2.0 validation status

## Confirmed during source import

- Core version 1.2.0, record format 700.
- Original legacy and modern compression blobs match the pinned upstream hashes.
- Default messaging topic and restart identifiers retained for mixed-version deployments.
- All original regression and benchmark fixtures carried forward; sixteen focused behavioral cases added (thirteen core, three receipts); execution results are separate from source inspection.
- The portable CI runner uses real Luau with service stubs, not Roblox's live backend.

## Not yet confirmed

- Luau compile and portable runtime results: inspect GitHub Actions.
- Roblox-aware strict analysis, native code behavior, and end-to-end session locking: run in Studio and isolated published test universe.
- Benchmarks: run the million-operation scripts locally in Studio. Mock request timing is not live backend RTT.
- Market-leading status: requires head-to-head measurements using identical hardware, profile sizes, update patterns, concurrency and retry conditions.

Historical Studio test fixtures may require the upstream module name NexusDataStore and their documented sibling layout; these are test-only. Never run them against production keys or enable Studio API access on a production experience. Preserve actual existing templates and key settings during migration.

Measure p50/p95/p99 local operation latency, CPU, memory, actual save/load duration, requests per player-hour and JSON representation bytes across small, medium, large and incompressible profiles. Record failures separately from speed. Do not infer bandwidth or capacity from a compression ratio alone.

## v1.2.0 release gates

Automatic sharding, cross-key atomic transactions, MemoryStore leases, generic public type inference, and compression candidate caching are deliberately deferred. These require separate protocol design and cross-version failure testing. Bounded background work does not change platform budgets or guarantee lock renewal under overload. CI mocks are not proof of live Roblox behavior.
