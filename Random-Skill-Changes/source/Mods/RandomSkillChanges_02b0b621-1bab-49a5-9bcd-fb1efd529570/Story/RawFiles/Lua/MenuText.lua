-- Text for the mod menu. The settings themselves are in ModSettingsConfig.json.

local TEXT = {
	Section_Farsight = "Farsight",
	Farsight = "Enable Farsight Changes",
	Farsight_Description = "When off, Farsight goes back to its original cost of 1 SP.",
	FarsightSP = "Farsight: SP Cost",
	FarsightSP_Description = "Original: 1. This mod's default: 0.",

	Section_Onslaught = "Onslaught",
	Onslaught = "Enable Onslaught Changes",
	Onslaught_Description = "When off, Onslaught goes back to 60% damage per hit and 2 SP.",
	OnslaughtDamage = "Onslaught: Damage Per Hit (%)",
	OnslaughtDamage_Description = "Percentage of basic attack damage. Original: 60. This mod's default: 100.",
	OnslaughtSP = "Onslaught: SP Cost",
	OnslaughtSP_Description = "Original: 2. This mod's default: 3.",

	Section_Blitz = "Blitz Attack",
	BlitzAttack = "Enable Blitz Attack Changes",
	BlitzAttack_Description = "When off, Blitz Attack goes back to hitting 2 enemies.",
	BlitzTargets = "Blitz Attack: Max Enemies Hit",
	BlitzTargets_Description = "Original: 2. This mod's default: 3.",

	Section_Arrowheads = "Elemental Arrowheads",
	ElementalArrowheads = "Enable Elemental Arrowheads Changes",
	ElementalArrowheads_Description = "When off, Elemental Arrowheads goes back to a range of 3m.",
	ArrowheadsRange = "Elemental Arrowheads: Range (m)",
	ArrowheadsRange_Description = "Original: 3. This mod's default: 5.",

	Section_Provoke = "Provoke",
	Provoke = "Enable Provoke Changes",
	Provoke_Description = "Provoke lasts 3 turns. When off, Provoke goes back to 2 AP, a 4m radius and 1 turn.",
	ProvokeAP = "Provoke: AP Cost",
	ProvokeAP_Description = "Original: 2. This mod's default: 1.",
	ProvokeRadius = "Provoke: Radius (m)",
	ProvokeRadius_Description = "Original: 4. This mod's default: 10.",

	Section_Leadership = "Leadership",
	LeaderBonus = "Enable Leader Bonus",
	LeaderBonus_Description = "Party members with Leadership also get its bonus themselves: +2% Dodging and +3% to elemental and poison resistances per level. This also controls the leader bonus from the Lead Your Party mod.",
}

local function RegisterText()
	for key, text in pairs(TEXT) do
		Ext.L10N.CreateTranslatedString("RandomSkillChanges_" .. key, text)
	end
end

Ext.Events.StatsLoaded:Subscribe(RegisterText)
Ext.Events.SessionLoaded:Subscribe(RegisterText)
