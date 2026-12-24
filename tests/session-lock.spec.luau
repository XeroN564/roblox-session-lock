--!strict
local SessionLock = require("../src/SessionLock")
local LockedStore = require("../src/LockedStore")

-- Stands in for a DataStore: UpdateAsync keeps the old value when the callback returns nil.
local function fakeStore()
	local values: { [string]: any } = {}
	return {
		values = values,
		UpdateAsync = function(_self, key: string, transform: (any) -> any): any
			local new = transform(values[key])
			if new ~= nil then
				values[key] = new
			end
			return new
		end,
	}
end

return {
	["free, own and stale locks can be claimed, fresh foreign ones cannot"] = function()
		assert(SessionLock.canClaim(nil, "a", 0, 1800))
		assert(SessionLock.canClaim({ JobId = "a", Time = 0 }, "a", 10, 1800))
		assert(not SessionLock.canClaim({ JobId = "b", Time = 0 }, "a", 10, 1800))
		assert(SessionLock.canClaim({ JobId = "b", Time = 0 }, "a", 1800, 1800))
	end,

	["a second server cannot load until the first releases"] = function()
		local store = fakeStore()
		local data = LockedStore.load(store, "p_1", "a", 0, 1800, { Money = 0 })
		assert(data and data.Money == 0)
		assert(LockedStore.load(store, "p_1", "b", 10, 1800, { Money = 0 }) == nil)

		assert(LockedStore.save(store, "p_1", "a", 20, { Money = 50 }, true))
		local moved = LockedStore.load(store, "p_1", "b", 30, 1800, { Money = 0 })
		assert(moved and moved.Money == 50)
	end,

	["a server that lost its lock cannot overwrite the save"] = function()
		local store = fakeStore()
		LockedStore.load(store, "p_1", "a", 0, 1800, { Money = 0 })
		LockedStore.load(store, "p_1", "b", 1800, 1800, { Money = 0 })
		assert(not LockedStore.save(store, "p_1", "a", 1801, { Money = 999 }, false))
		assert(store.values["p_1"].Data.Money == 0)
	end,
}
