
-- constructor which kicks off the creation of campaign buttons, addition of campaign ui components
-- and the triggering of campaign mechanics for ai factions.
-- [MP SYNC PATCH] For 1-Lizardmen-player multiplayer campaigns:
-- Resolve the human Lizardmen faction deterministically across ALL clients so
-- simulation listeners/managers run identically on every machine, while keeping
-- UI creation/buttons strictly local to the Lizardmen player's client.
local function find_human_lizardmen_faction()
	local faction_list = cm:model():world():faction_list();
	for i = 0, faction_list:num_items() - 1 do
		local f = faction_list:item_at(i);
		if f and f:is_human() and f:culture() == "wh2_main_lzd_lizardmen" then
			return f;
		end
	end
	return nil;
end

function eternal_dynasties()

	WriteToLog("eternal_dynasties: script executed! [Version 1.3.2001 MP-SYNC-PATCH]", true);

	local local_faction_name = cm:get_local_faction_name(true);
	local target_faction = nil;

	if cm:is_multiplayer() then
		target_faction = find_human_lizardmen_faction();
	else
		target_faction = cm:get_faction(local_faction_name);
	end

	if not target_faction then
		WriteToLog("eternal_dynasties: no matching human Lizardmen faction found.", false);
		return;
	end

	local factionName = target_faction:name();
	local cultureName = target_faction:culture();
	local is_local_player = (local_faction_name == factionName);

	WriteToLog("eternal_dynasties: target factionName = " .. factionName .. " (local=" .. tostring(is_local_player) .. ")", false);

	if target_faction:is_human() then
		-- load configuration settings (MP patch locks these to defaults for deterministic sync)
		LoadConfigurationSettings();

		-- local-only UI layout & radial buttons
		if is_local_player then
			SetUIComponentsResizeState();
			AddCampaignButtonsForCultureAndFaction(cultureName, factionName, target_faction);
		end

		-- simulation init runs on ALL clients for the single human Lizardmen faction;
		-- UI elements inside AddCampaignUIForLizardmenFactions are gated on local player
		AddCampaignUIForCultureAndFaction(cultureName, factionName, target_faction);
	end

end