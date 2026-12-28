-- Uses the Leadership range from Lead Your Party if it's installed, no matter the load order.
-- Without it, the range is the 13m set in Data.txt.

local LEAD_YOUR_PARTY = "d16df3cc-abf0-4774-8b19-5c13c4aeb2f5"
local DATA_FILE = "Public/Leadershipbuffrange_" .. LEAD_YOUR_PARTY .. "/Stats/Generated/Data/Data.txt"

Ext.Events.StatsLoaded:Subscribe(function()
	if not Ext.Mod.IsModLoaded(LEAD_YOUR_PARTY) then
		return
	end

	local data = Ext.IO.LoadFile(DATA_FILE, "data")
	if data == nil then
		return
	end

	-- Looks for: key "LeadershipRange","13"
	local range = string.match(data, '"LeadershipRange"%s*,%s*"([%d%.]+)"')
	if range then
		Ext.ExtraData.LeadershipRange = tonumber(range)
	end
end)
