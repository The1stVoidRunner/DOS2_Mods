-- Text for the leader's own Leadership status

local MAX_LEVEL = 20

local function RegisterNames()
	Ext.L10N.CreateTranslatedString("LEADERSHIP_SELF_DisplayName", "Leadership")
	Ext.L10N.CreateTranslatedString("LEADERSHIP_SELF_Description", "Benefiting from your own Leadership.")

	-- These show up as the source of the bonus in stat tooltips
	for level = 1, MAX_LEVEL do
		Ext.L10N.CreateTranslatedString("LEADERSHIP_SELF_" .. level, "Leadership")
		Ext.L10N.CreateTranslatedString("Stats_LEADERSHIP_SELF_" .. level, "Leadership")
	end
end

Ext.Events.StatsLoaded:Subscribe(RegisterNames)
Ext.Events.SessionLoaded:Subscribe(RegisterNames)
