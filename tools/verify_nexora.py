from pathlib import Path
import hashlib
root = Path(__file__).resolve().parents[1]
s = (root / "DataStore.lua").read_text(encoding="utf-8")
checks = [
    '--!strict', 'NexusDataStore.Version = "1.3.0"', 'local RECORD_FORMAT = 700',
    'local MODERN_CODEC = 250', 'NexusDataStore:v7:', 'NexusDataStoreRestart_',
    'function Session:IsPersisted(', 'SearchAllCodecs', 'AutoSaveRetryInterval',
    'function NexusDataStore:_RecoverPendingCommit(', 'MaxBackgroundWorkers', 'MockMode',
    'new: <T>(config: StoreConfig<T>) -> Store<T>', 'CompressionCacheSaves', 'ShardStoreName', 'MemoryStoreHints',
    'reconcileTemplate(data, self.Template, true, self.Config.Strict, true)',
]
for needle in checks:
    assert needle in s, needle
for name, expected in [
    ("Compression.lua", "4ca299d8a57ef344015c1aee73c5ab54d75f311d"),
    ("CompressionLatest.lua", "4f1646a90e774e7b6cac1afbd8c7664ecafd787f"),
]:
    raw = (root / name).read_bytes()
    actual = hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()
    assert actual == expected, (name, actual)
assert 'profile:IsPersisted({self.Field, purchaseId}, true)' in (root / "NexusReceipts.lua").read_text()
print("PASS: version, wire compatibility, codec hashes and receipt proof invariants")
