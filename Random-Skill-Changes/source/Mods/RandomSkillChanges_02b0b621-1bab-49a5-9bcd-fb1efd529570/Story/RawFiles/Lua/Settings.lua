-- Reads the mod menu settings and applies them to the skills.
-- The menu needs LeaderLib. Without it, every setting uses its default value.

local MOD_UUID = "02b0b621-1bab-49a5-9bcd-fb1efd529570"

-- toggle and slider are the setting names from ModSettingsConfig.json
-- original is the value from the base game, used when the toggle is off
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
}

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

function ApplySkillSettings()
	local skillsToSync = {}

	for _, change in ipairs(SKILL_CHANGES) do
		local value = change.original
		if IsSettingEnabled(change.toggle) then
			value = GetSliderValue(change.slider, change.default)
		end

		local skill = Ext.Stats.Get(change.skill)
		if skill ~= nil then
			if skill[change.attribute] ~= value then
				skill[change.attribute] = value
				skillsToSync[change.skill] = true
			elseif firstRun then
				-- Make sure everyone in multiplayer starts with the same values
				skillsToSync[change.skill] = true
			end
		end
	end

	for skillId in pairs(skillsToSync) do
		Ext.Stats.Sync(skillId, false) -- false = don't store it in the save
	end

	firstRun = false
end
