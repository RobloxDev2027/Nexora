--!strict
-- Explicit opt-in: publish to an isolated test universe; never run in production.
-- Start two distinct server jobs with the same RunId and Mode.
if script:GetAttribute("Enabled") ~= true then return end
local runId = script:GetAttribute("RunId")
local mode = script:GetAttribute("Mode")
assert(typeof(runId) == "string" and #runId >= 8 and #runId <= 30 and string.match(runId, "^[%w_-]+$"), "Set a fresh RunId")
assert(mode == "release" or mode == "expiry", "Set Mode to release or expiry")
assert(game.JobId ~= "", "Use published test servers, not a local play session")
local Nexora = require(script.Parent:WaitForChild("DataStore"))
local Store: any = Nexora.new({
	Name = "Nexora_LiveProtocol_TEST",
	Scope = "isolated",
	Template = {Coins = 0, OwnerJob = "", ContenderJob = ""},
	Compression = false,
	AutoSave = false,
	AutoPlayerLifecycle = false,
	WaitForSessionLock = false,
	LockTimeout = 45,
	HeartbeatInterval = 10,
	RetryAttempts = 3,
	MemoryStoreHints = true,
})
local key = "run:" .. runId .. ":" .. mode
local initial, firstError = Store:OpenAsync(key)
if initial then
	assert(initial.Data.OwnerJob == "", "RunId already used or contender arrived too late; choose a fresh RunId")
	assert(initial:Mutate(function(data)
		data.Coins = 123
		data.OwnerJob = game.JobId
	end))
	assert(initial:SaveAsync("critical"))
	print("[Nexora live] OWNER_READY", runId, mode, game.JobId)
	if mode == "expiry" then
		-- Deliberately suppress renewal in this test-only instance.
		-- This simulates lease loss, not an actual process crash.
		Store._Heartbeat = function() return false, "INJECTED_HEARTBEAT_FAILURE" end
		task.wait(75)
		assert(initial:Set("Coins", 999))
		local saved, reason = initial:SaveAsync("critical")
		assert(not saved and not initial:IsActive(), "Stale owner must not commit after contender takes over: " .. tostring(reason))
		print("[Nexora live] STALE_OWNER_REJECTED", tostring(reason))
	else
		task.wait(35)
		assert(initial:ReleaseAsync())
		print("[Nexora live] OWNER_RELEASED")
	end
else
	assert(firstError == "SESSION_LOCKED", "Unexpected initial acquisition failure: " .. tostring(firstError))
	print("[Nexora live] CONTENTION_CONFIRMED", game.JobId)
	Store.Config.WaitForSessionLock = true
	Store.Config.LoadTimeout = 90
	local contender, reason = Store:OpenAsync(key)
	assert(contender, "Contender failed: " .. tostring(reason))
	assert(contender.Data.OwnerJob ~= "" and contender.Data.OwnerJob ~= game.JobId and contender.Data.Coins == 123, "Ownership or persisted value mismatch")
	assert(contender:Mutate(function(data)
		data.Coins += 1
		data.ContenderJob = game.JobId
	end))
	assert(contender:SaveAsync("critical"))
	assert(contender:ReleaseAsync())
	print("[Nexora live] CONTENDER_COMMITTED", runId, mode, game.JobId)
end
assert(Store:CloseAsync())
local final, err = Store:PeekAsync(key)
-- Peek after close is intentionally unavailable; use a separate observer in test procedures.
assert(final == nil and err == "STORE_CLOSED")
