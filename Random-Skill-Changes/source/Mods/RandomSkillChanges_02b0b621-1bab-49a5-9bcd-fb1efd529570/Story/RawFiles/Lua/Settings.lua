-- Reads the mod menu settings and applies them to the skills.
-- The menu needs LeaderLib. Without it, every setting uses its default value.

local MOD_UUID = "02b0b621-1bab-49a5-9bcd-fb1efd529570"

-- toggle and slider are the setting names from ModSettingsConfig.json
-- original is the value from the base game, used when the toggle is off
-- status is for changing how many turns a status lasts, instead of an attribute
local SKILL_CHANGES = {
	{
		skill = "Target_Farsight",
		attribute = "Magic Cost",
		toggle = "RandomSkillChanges_Farsight",
		slider = "FarsightSP",
		default = 0,
		original = 1,
	},
	{
		skill = "Target_Flurry", -- Onslaught
		attribute = "Damage Multiplier",
		toggle = "RandomSkillChanges_Onslaught",
		slider = "OnslaughtDamage",
		default = 100,
		original = 60,
	},
	{
		skill = "Target_Flurry",
		attribute = "Magic Cost",
		toggle = "RandomSkillChanges_Onslaught",
		slider = "OnslaughtSP",
		default = 3,
		original = 2,
	},
	{
		skill = "MultiStrike_BlinkStrike", -- Blitz Attack
		attribute = "MaxAttacks",
		toggle = "RandomSkillChanges_BlitzAttack",
		slider = "BlitzTargets",
		default = 3,
		original = 2,
	},
	{
		skill = "Target_ElementalArrowheads",
		attribute = "TargetRadius",
		toggle = "RandomSkillChanges_ElementalArrowheads",
		slider = "ArrowheadsRange",
		default = 5,
		original = 3,
	},
	{
		skill = "Shout_Taunt", -- Provoke
		attribute = "ActionPoints",
		toggle = "RandomSkillChanges_Provoke",
		slider = "ProvokeAP",
		default = 1,
		original = 2,
	},
	{
		skill = "Shout_Taunt",
		attribute = "AreaRadius",
		toggle = "RandomSkillChanges_Provoke",
		slider = "ProvokeRadius",
		default = 10,
		original = 4,
	},
	{
		skill = "Shout_Taunt",
		status = "TAUNTED",
		toggle = "RandomSkillChanges_Provoke",
		default = 3, -- no slider, enemies could be taunted forever with a 5 turn cooldown
		original = 1,
	},
}

local SECONDS_PER_TURN = 6

local firstRun = true

local function GetSettings()
	local LeaderLib = Mods.LeaderLib
	if LeaderLib == nil or LeaderLib.SettingsManager == nil or LeaderLib.GlobalSettings == nil then
		return nil
	end

	local settings = LeaderLib.SettingsManager.GetMod(MOD_UUID, false, false)
	if settings == nil then
		return nil
	end

	return settings.Global
end

function IsSettingEnabled(name)
	local settings = GetSettings()
	if settings == nil or settings.Flags == nil or settings.Flags[name] == nil then
		return true
	end

	return settings.Flags[name].Enabled == true
end

local function GetSliderValue(name, default)
	local settings = GetSettings()
	if settings == nil or settings.Variables == nil or settings.Variables[name] == nil then
		return default
	end

	local value = tonumber(settings.Variables[name].Value)
	if value == nil then
		return default
	end

	-- Sliders can return decimals, but skills need whole numbers
	return math.floor(value + 0.5)
end

-- Both of these return true if something changed
local function SetAttribute(skill, attribute, value)
	if skill[attribute] == value then
		return false
	end

	skill[attribute] = value
	return true
end

local function SetStatusDuration(skill, statusId, turns)
	local duration = turns * SECONDS_PER_TURN
	local properties = skill.SkillProperties
	local changed = false

	for _, property in pairs(properties) do
		if property.Action == statusId and property.Duration ~= duration then
			property.Duration = duration
			changed = true
		end
	end

	if changed then
		-- Has to be assigned again, editing the table isn't enough
		skill.SkillProperties = properties
	end

	return changed
end

function ApplySkillSettings()
	local skillsToSync = {}

	for _, change in ipairs(SKILL_CHANGES) do
		local value = change.original
		if IsSettingEnabled(change.toggle) then
			value = change.default
			if change.slider then
				value = GetSliderValue(change.slider, change.default)
			end
		end

		local skill = Ext.Stats.Get(change.skill)
		if skill ~= nil then
			local changed
			if change.status then
				changed = SetStatusDuration(skill, change.status, value)
			else
				changed = SetAttribute(skill, change.attribute, value)
			end

			-- On the first run, make sure everyone in multiplayer starts with the same values
			if changed or firstRun then
				skillsToSync[change.skill] = true
			end
		end
	end

	for skillId in pairs(skillsToSync) do
		Ext.Stats.Sync(skillId, false) -- false = don't store it in the save
	end

	firstRun = false
end
