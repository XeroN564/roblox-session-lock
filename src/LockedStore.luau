--!strict
-- LockedStore - load and save one key while holding its session lock.
-- Both functions yield and pass DataStore errors on, so call them with pcall.

local SessionLock = require("./SessionLock")

local LockedStore = {}

--- Claim the key and return its data. Returns nil while another server holds it.
function LockedStore.load(
	store: any,
	key: string,
	jobId: string,
	now: number,
	staleAfter: number,
	default: any
): any?
	local saved = store:UpdateAsync(key, function(old: any)
		old = old or { Data = default }
		if not SessionLock.canClaim(old.Lock, jobId, now, staleAfter) then
			return nil
		end
		old.Lock = { JobId = jobId, Time = now }
		return old
	end)
	return if saved then saved.Data else nil
end

--- Save, refreshing the lock or releasing it. Returns false, writing nothing,
--- if another server has taken the key over.
function LockedStore.save(
	store: any,
	key: string,
	jobId: string,
	now: number,
	data: any,
	release: boolean
): boolean
	local saved = store:UpdateAsync(key, function(old: any)
		if old and old.Lock and old.Lock.JobId ~= jobId then
			return nil
		end
		return {
			Data = data,
			Lock = if release then nil else { JobId = jobId, Time = now },
		}
	end)
	return saved ~= nil
end

return LockedStore
