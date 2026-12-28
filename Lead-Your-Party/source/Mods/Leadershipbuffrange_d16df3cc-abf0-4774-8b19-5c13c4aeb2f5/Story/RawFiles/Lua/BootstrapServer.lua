Ext.Require("Shared.lua")

-- Gives characters the bonus from their own Leadership.
-- The statuses are in Stats/Generated/Data/LeadershipSelf.txt, one for each level.

local STATUS_PREFIX = "LEADERSHIP_SELF_"
local MAX_LEVEL = 20
local CHECK_INTERVAL = 1000 -- milliseconds

local nextCheck = 0
local lastError = nil

-- The level of Leadership this character is getting from another leader
local function GetLevelFromOthers(character)
	local status = character:GetStatus("LEADERSHIP")
	if status == nil then
		return 0
	end

	local leader = Ext.Entity.GetCharacter(status.StatusSourceHandle)
	if leader == nil or leader.Stats == nil then
		-- Can't tell who it came from, so don't add anything on top
		return MAX_LEVEL
	end

	return leader.Stats.Leadership
end

local function GetBonusLevel(guid, character)
	if Osi.CharacterIsDead(guid) == 1 then
		return 0
	end

	-- Only add the difference so two leaders don't stack
	local level = character.Stats.Leadership - GetLevelFromOthers(character)

	if level < 0 then
		return 0
	elseif level > MAX_LEVEL then
		return MAX_LEVEL
	end

	return level
end

local function IsLeaderStatus(statusId)
	return string.sub(statusId, 1, #STATUS_PREFIX) == STATUS_PREFIX
end

local function UpdateLeader(guid)
	local character = Ext.Entity.GetCharacter(guid)
	if character == nil or character.Stats == nil then
		return
	end

	local level = GetBonusLevel(guid, character)
	local newStatus = nil
	if level > 0 then
		newStatus = STATUS_PREFIX .. level
	end

	-- Remove the bonus from any other level
	local alreadyActive = false
	for _, statusId in pairs(character:GetStatuses()) do
		if statusId == newStatus then
			alreadyActive = true
		elseif IsLeaderStatus(statusId) then
			Osi.RemoveStatus(guid, statusId)
		end
	end

	if newStatus and not alreadyActive then
		Osi.ApplyStatus(guid, newStatus, -1.0, 1, guid)
	end
end

-- Only print an error once, otherwise it would fill the console
local function PrintError(message)
	if message ~= lastError then
		lastError = message
		Ext.Utils.PrintError("[LeadershipSelfBuff] " .. tostring(message))
	end
end

Ext.Events.Tick:Subscribe(function()
	local now = Ext.Utils.MonotonicTime()
	if now < nextCheck or Ext.Server.GetGameState() ~= "Running" then
		return
	end

	nextCheck = now + CHECK_INTERVAL

	for _, player in pairs(Osi.DB_IsPlayer:Get(nil) or {}) do
		local success, message = pcall(UpdateLeader, player[1])
		if not success then
			PrintError(message)
		end
	end
end)
