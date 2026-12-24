--!strict
-- SessionLock - can this server claim a player's save? Prevents two servers
-- writing the same profile (the classic duplication bug).

export type Lock = { JobId: string, Time: number }

local SessionLock = {}

function SessionLock.canClaim(lock: Lock?, jobId: string, now: number, staleAfter: number): boolean
	if lock == nil then
		return true
	end
	if lock.JobId == jobId then
		return true
	end
	-- A lock nobody refreshed for staleAfter seconds belongs to a dead server.
	return now - lock.Time >= staleAfter
end

return SessionLock
