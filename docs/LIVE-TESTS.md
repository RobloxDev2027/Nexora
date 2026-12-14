# Live multi-server acceptance gates

Run only in a dedicated published Roblox test universe. Never reuse production store names, scopes, or player keys. The portable CI suite is not a distributed Roblox emulator.

## Session ownership and stale writer

1. Place the DataStore module (with its PlayersData child) and `tests/LiveMultiServer.server.lua` beside each other in ServerScriptService. Use the sample template types or a test-specific template.
2. Set the Script attributes Enabled = true, RunId = a fresh 8–30 character identifier, Mode = "release". Publish.
3. Start one server; wait for OWNER_READY in its server logs. Start a second distinct server job immediately, before the 35-second release. It must log CONTENTION_CONFIRMED, then CONTENDER_COMMITTED after the owner logs OWNER_RELEASED.
4. Repeat with a new RunId and Mode = "expiry". The owner suppresses heartbeat renewal after its first confirmed save. The contender must acquire after the lease expires and commit 124 coins. The stale owner must log STALE_OWNER_REJECTED. This simulates missed lease renewals, not an actual process crash.
5. Read final data from a separate observer store with the same test name/scope and key, without acquiring or resetting it. Confirm Coins = 124, distinct OwnerJob and ContenderJob, and unlocked state. Disable/remove the test Script after the run.

Record job IDs, timestamps, each expected log line, and failures. A contender started too late is an invalid test, not a pass.

## Sharding acceptance (not executed by CI)

Use distinct root and chunk DataStores in the test universe and an explicitly enabled ShardingModule. Start with a fresh key. Force a small threshold to exercise the protocol; also test a real oversized UTF-8 profile, including non-ASCII data and nested tables. Verify legacy inline reads, exact round trips, metadata preservation, concurrent manifest conflicts, root acknowledgement loss, partial chunk write failure, missing chunks, historical manifest reads, and lock expiration during staging. Do not manually delete chunks unless every current and historical reference is proven absent. Record all extra requests, encoded bytes, total persisted bytes and p95 latency. Do not enable sharding for production before a retention and rollback plan is verified.

## Group transactions acceptance

Use a separate test DataStore. Execute the same transaction ID in two servers, confirm one balance transfer only. Retry after an ambiguous acknowledgment using the same ID. Test rejection of invalid balances, yielding callbacks, duplicate IDs with different participant sets and exhausted receipt limits. Confirm a single shared record is authoritative; this API does not provide independent-key atomicity.

## Typechecking and benchmarks

Run Roblox Studio script analysis with actual engine types. Verify inferred profile types from two different templates. Run the existing million-operation scripts and compare p50/p95/p99, CPU, allocations, request counts and actual encoded sizes against v1.2.0. For live failure injection, use isolated mock/fault wrappers and a separate published experience. Keep performance measurements separate from source or portable test results.
