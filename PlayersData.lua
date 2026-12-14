--!strict
-- Example template. Keep your existing template when upgrading.
local PlayersData = {
	Coins = 0,
	Gems = 0,
	Level = 1,
	ProcessedReceipts = {} :: {[string]: boolean},
	Inventory = {} :: {string},
}
export type Data = typeof(PlayersData)
return PlayersData
