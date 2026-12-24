# roblox-session-lock

Session locking for Roblox DataStores. Only one server can hold a player's save at a time, which prevents the classic item duplication bug.

Taken from my Roblox game *Steal a Hero Girl*.

## Usage

```lua
local store = DataStoreService:GetDataStore("PlayerData")
local key = `p_{player.UserId}`

local ok, data = pcall(LockedStore.load, store, key, game.JobId, os.time(), 1800, { Money = 0 })
if not ok then
	-- DataStore error: retry, and never save over this player's data
elseif data == nil then
	-- another server still holds the save: wait a few seconds and try again
end

-- autosave: also refreshes the lock, so run it well within the 1800 seconds
pcall(LockedStore.save, store, key, game.JobId, os.time(), data, false)

-- PlayerRemoving and BindToClose: save and release the lock
pcall(LockedStore.save, store, key, game.JobId, os.time(), data, true)
```

`save` returns `false` if another server took the save over. Nothing is written in that case.

## Test

Runs without Roblox Studio, using [Lune](https://github.com/lune-org/lune):

```bash
aftman install
lune run test
```
