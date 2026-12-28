-- Gives party members the bonus from their own Leadership.
-- The statuses are in Stats/Generated/Data/LeadershipSelf.txt, one for each level.

local STATUS_PREFIX = "LEADERSHIP_SELF_"
local MAX_LEVEL = 20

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

function UpdateLeader(guid)
	local character = Ext.Entity.GetCharacter(guid)
	if character == nil or character.Stats == nil then
		return
	end

	local level = 0
	if IsSettingEnabled("RandomSkillChanges_LeaderBonus") then
		level = GetBonusLevel(guid, character)
	end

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

-- Lead Your Party has its own version of this script. If both mods are installed, this gives
-- that one an empty party so it does nothing and the mod menu here controls the bonus.
-- Its Leadership range still works.
Ext.Events.SessionLoaded:Subscribe(function()
	local LeadYourParty = Mods.LeadershipSelfBuff
	if LeadYourParty == nil then
		return
	end

	LeadYourParty.Osi = {
		DB_IsPlayer = {
			Get = function()
				return {}
			end,
		},
	}
end)
