Ext.Require("Shared.lua")
Ext.Require("MenuText.lua")
Ext.Require("LeadershipRange.lua")
Ext.Require("Settings.lua")
Ext.Require("LeaderBonus.lua")

local CHECK_INTERVAL = 1000 -- milliseconds

local nextCheck = 0
local lastError = nil

-- Only print an error once, otherwise it would fill the console
local function PrintError(message)
	if message ~= lastError then
		lastError = message
		Ext.Utils.PrintError("[RandomSkillChanges] " .. tostring(message))
	end
end

Ext.Events.Tick:Subscribe(function()
	local now = Ext.Utils.MonotonicTime()
	if now < nextCheck or Ext.Server.GetGameState() ~= "Running" then
		return
	end

	nextCheck = now + CHECK_INTERVAL

	local success, message = pcall(ApplySkillSettings)
	if not success then
		PrintError(message)
	end

	for _, player in pairs(Osi.DB_IsPlayer:Get(nil) or {}) do
		success, message = pcall(UpdateLeader, player[1])
		if not success then
			PrintError(message)
		end
	end
end)
