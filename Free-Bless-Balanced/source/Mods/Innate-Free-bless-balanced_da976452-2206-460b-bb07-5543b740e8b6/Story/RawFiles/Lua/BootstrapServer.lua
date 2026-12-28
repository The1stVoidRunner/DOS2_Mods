-- Fixes Bless disappearing in existing saves.
--
-- Bless costs 0 memory in this mod, so the game treats it as an innate skill. If a character
-- learned Bless before the mod was added but didn't have it memorized, the game stops showing it.
-- Teaching them Bless again turns it into a proper innate skill.

local BLESS = "Target_Bless"
local CHECK_INTERVAL = 1000 -- milliseconds
local MISSING_CHECKS = 30 -- how many checks to wait before giving back a missing Bless
local HOTBAR_SLOTS = 29

-- The story sets one of these when it teaches a character Bless
local STORY_FLAGS = {
	"FTJ_SW_LucienGaveBless",
	"FTJ_SW_CompanionHadHoEExperience",
}

local nextCheck = 0
local lastError = nil

local fixed = {} -- characters that were already fixed, so it's only tried once
local needsCheckup = {} -- characters that were fixed on the last check
local timesMissing = {}

local function Print(message)
	Ext.Utils.Print("[FreeBless] " .. message)
end

local function ShouldKnowBless(guid)
	for _, flag in ipairs(STORY_FLAGS) do
		if Osi.ObjectGetFlag(guid, flag) == 1 then
			return true
		end
	end

	return false
end

local function IsSlotEmpty(guid, slot)
	local skill = Osi.NRD_SkillBarGetSkill(guid, slot)
	local item = Osi.NRD_SkillBarGetItem(guid, slot)

	return skill == nil and item == nil
end

local function AddToHotbar(guid)
	if Osi.NRD_SkillBarFindSkill(guid, BLESS) ~= nil then
		return
	end

	for slot = 0, HOTBAR_SLOTS - 1 do
		if IsSlotEmpty(guid, slot) then
			Osi.NRD_SkillBarSetSkill(guid, slot, BLESS)
			return
		end
	end
end

local function TeachBless(guid)
	fixed[guid] = true
	needsCheckup[guid] = true
	Osi.CharacterAddSkill(guid, BLESS, 0)
end

-- Runs one check after Bless was given back
local function FinishFix(guid, character)
	needsCheckup[guid] = nil

	if character:GetSkillInfo(BLESS) == nil then
		Osi.CharacterAddSkill(guid, BLESS, 0)
	end

	local bless = character:GetSkillInfo(BLESS)
	if bless == nil then
		return
	end

	AddToHotbar(guid)

	Print("Done with " .. guid
		.. " (learned: " .. tostring(bless.IsLearned)
		.. ", active: " .. tostring(bless.IsActivated)
		.. ", innate: " .. tostring(bless.ZeroMemory) .. ")")
end

local function CheckCharacter(guid)
	local character = Ext.Entity.GetCharacter(guid)
	if character == nil then
		return
	end

	if needsCheckup[guid] then
		FinishFix(guid, character)
		return
	end

	if fixed[guid] then
		return
	end

	local bless = character:GetSkillInfo(BLESS)

	if bless ~= nil then
		timesMissing[guid] = nil

		if bless.IsLearned and not bless.IsActivated then
			Print("Bless is hidden on " .. guid .. ", fixing it")
			Osi.CharacterRemoveSkill(guid, BLESS)
			TeachBless(guid)
		end
	elseif ShouldKnowBless(guid) then
		-- Wait a bit first, the story might be about to teach it
		timesMissing[guid] = (timesMissing[guid] or 0) + 1

		if timesMissing[guid] >= MISSING_CHECKS then
			Print("Bless is missing on " .. guid .. ", giving it back")
			TeachBless(guid)
		end
	end
end

-- Only print an error once, otherwise it would fill the console
local function PrintError(message)
	if message ~= lastError then
		lastError = message
		Ext.Utils.PrintError("[FreeBless] " .. tostring(message))
	end
end

Ext.Events.Tick:Subscribe(function()
	local now = Ext.Utils.MonotonicTime()
	if now < nextCheck or Ext.Server.GetGameState() ~= "Running" then
		return
	end

	nextCheck = now + CHECK_INTERVAL

	for _, player in pairs(Osi.DB_IsPlayer:Get(nil) or {}) do
		local success, message = pcall(CheckCharacter, player[1])
		if not success then
			PrintError(message)
		end
	end
end)
