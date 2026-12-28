Ext.Require("Shared.lua")
Ext.Require("MenuText.lua")
Ext.Require("LeadershipRange.lua")

-- Internal names that sometimes show up in tooltips
local INTERNAL_NAMES = {
	"[Ss][Tt][Aa][Tt][Ss]_LEADERSHIP_SELF_%d+",
	"LEADERSHIP_SELF_%d+",
	"LEADERSHIP_SELF_[Dd][Ii][Ss][Pp][Ll][Aa][Yy][Nn][Aa][Mm][Ee]",
}

local function CleanText(text)
	for _, name in ipairs(INTERNAL_NAMES) do
		text = string.gsub(text, name, "Leadership")
	end

	return text
end

local function CleanTooltip(request, tooltip)
	if tooltip == nil or type(tooltip.Data) ~= "table" then
		return
	end

	for _, element in pairs(tooltip.Data) do
		if type(element) == "table" and type(element.Label) == "string" then
			element.Label = CleanText(element.Label)
		end
	end
end

Ext.Events.SessionLoaded:Subscribe(function()
	if Game.Tooltip.Register and Game.Tooltip.Register.Global then
		Game.Tooltip.Register.Global(CleanTooltip)
	end
end)
