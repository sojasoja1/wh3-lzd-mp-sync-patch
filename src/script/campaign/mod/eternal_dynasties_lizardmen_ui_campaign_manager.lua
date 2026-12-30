
-- constants
local TABLET_GAINED_REASON_BATTLE = "battle";
local TABLET_GAINED_REASON_EVENT = "event";
local TABLET_GAINED_REASON_RAIDING = "raiding";

local FACTION_NAKAI = "wh2_dlc13_lzd_spirits_of_the_jungle";
local FACTION_NAKAI_VASSAL = "wh2_dlc13_lzd_defenders_of_the_great_plan";

-- general
local m_LocalCultureName = "";
local m_LocalFactionName = "";
local m_LocalFactionIsPlayerControlled = false;
local m_LizardmenControlZeroSpawningPools = false;
local m_PlayableLizardmenFactions = {};
local m_PlayableLizardmenFactionsPopulated = false;

local m_GeomanticTower1Level = 0;
local m_GeomanticTower2Level = 0;
local m_GeomanticTower3Level = 0;

local m_MedallionButtonVisible = true;
local m_MedallionButtonEnabled = true;

-- ui components
local m_MedallionButtonComponent = nil;
local m_SpawningPoolsButtonComponent = nil;
local m_MedallionTeleportButtonComponent = nil;
local m_MedallionTeleportPanelComponent = nil;
local m_SpawningTabletsIconComponent = nil;

local m_GeomanticTower1Component = nil;
local m_GeomanticTower2Component = nil;
local m_GeomanticTower3Component = nil;

-- --------------------------------------------------------
-- LizardmenFactionInfo object
-- --------------------------------------------------------
-- Contains information on the lizardmen factions that are playable with the medallion and/or spawning pool mechanics.
-- ------------------------------------------------------------------------------------------------------
local LizardmenPlayableFactionInfo = {
    Faction=""
};

function LizardmenPlayableFactionInfo:new(obj)

    obj = obj or {};
    setmetatable(obj, self);
    self.__index = self;

    return obj;
end

-- --------------------------------------------------------
-- eternal_dynasties_lizardmen_ui_campaign_manager
-- --------------------------------------------------------
-- The constructor for the class. Must match the name of the lua file for it to be processed correctly.
-- ------------------------------------------------------------------------------------------------------
function eternal_dynasties_lizardmen_ui_campaign_manager()

end

-- --------------------------------------------------------
-- IsPlayableLizardmenFaction
-- --------------------------------------------------------
-- Searches for the faction name in the list of playable lizardmen factions. Returns a boolean based on success.
-- ------------------------------------------------------------------------------------------------------
function IsPlayableLizardmenFaction(faction_name)

    local is_playable = false;

    for _, item in ipairs(m_PlayableLizardmenFactions) do
        if item.Faction == faction_name then
            is_playable = true;
            break;
        end
    end
    
    return is_playable;
end

-- --------------------------------------------------------
-- PopulatePlayableLizardmenFactionsCollection
-- --------------------------------------------------------
-- Populates the collection of playable faction objects.
-- ------------------------------------------------------------------------------------------------------
function PopulatePlayableLizardmenFactionsCollection()

    if m_PlayableLizardmenFactionsPopulated then
        return;
    end
    
    m_PlayableLizardmenFactions = {};
    
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_hexoatl"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_itza"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_dlc12_lzd_cult_of_sotek"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_tlaqua"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_last_defenders"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_dlc13_lzd_spirits_of_the_jungle"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_dlc17_lzd_oxyotl"});
    
    -- added with release 1.1.0
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_xlanhuapec"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_tlaxtlan"});
    
    -- added with release 1.2.0
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_sentinels_of_xeti"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh3_main_lzd_tepoks_spawn"});
    
    -- added with release 1.3.0
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_southern_sentinels"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_dlc16_lzd_wardens_of_the_living_pools"});
    table.insert(m_PlayableLizardmenFactions, LizardmenPlayableFactionInfo:new {Faction="wh2_main_lzd_zlatan"});
    

    m_PlayableLizardmenFactionsPopulated = true;
    
end

-- --------------------------------------------------------
-- AddCampaignUIForLizardmenFactions
-- --------------------------------------------------------
-- True entry point into the class. Ensures that the faction is player controlled before calling
-- the functions to setup event listeners and create the medallion toolbar ui
-- ------------------------------------------------------------------------------------------------------
function AddCampaignUIForLizardmenFactions(culture_name, faction_name, faction)
    
    --WriteToLog("UI_Campaign_Manager:AddCampaignUIForLizardmenFactions: Enter", true);
    
    m_LocalCultureName = culture_name;
    m_LocalFactionName = faction_name;
    
    if faction:is_human() then
        m_LocalFactionIsPlayerControlled = true;
    end
    
    if m_LocalFactionIsPlayerControlled then
        -- populate the collection of playable lizardmen factions
        PopulatePlayableLizardmenFactionsCollection();

        -- we only load the medallion of chaqua mechanics for lizardmen factions which are playable with it.
        -- using this filter allows us to add extra playable factions over time without a non-playable faction
        -- causing any errors if the player tries to use them
        if IsPlayableLizardmenFaction(faction_name) then
        
            local is_local_lzd_player = (cm:get_local_faction_name(true) == faction_name);

            -- setup the event listeners used by the mechanics (ALL clients in MP)
            InitializeLizardmenCampaignEventListeners();
            
            -- add the toolbar components to the main campaign toolbar (local Lizardmen player only)
            if is_local_lzd_player then
                AddLizardmenMedallionToolbarComponents();
            end

            -- populate collections related to medallion fragments and geomantic gems (ALL clients)
            PopulateMedallionFragmentsCollectionForFaction(faction_name);
            
            -- populate collections related to spawning pools and spawning tablets (ALL clients)
            PopulateSpawningPoolAndTabletCollections(faction_name, culture_name);
            
            -- initialize the auto liberation manager (ALL clients)
            SetupAutoLiberationManager(faction_name);
            
            -- initialize the random event manager (ALL clients)
            SetupLizardmenRandomEventsManager(faction_name);
            
            -- setup the incursion manager (ALL clients)
            SetupLizardmenChaosIncursionManager(faction_name);
            
            -- setup the geomantic energy reserves manager (ALL clients)
            SetupGeomanticEnergyReservesManager(faction_name);
            
            -- setup the spawning pool reset state manager (ALL clients)
            SetupSpawningPoolResetStateManager();
            
            -- update the toolbar timer based on the current interval and duration timer values (local UI only)
            if is_local_lzd_player then
                UpdateMedallionToolbarPortalTimerComponent();
            end
            
        else
            WriteToLog("UI_Campaign_Manager:AddCampaignUIForLizardmenFactions: Faction " .. faction_name .. " is not currently supported!", true);
        end
    end
    
    --WriteToLog("UI_Campaign_Manager:AddCampaignUIForLizardmenFactions: Exit", false);
    
end

-- --------------------------------------------------------
-- InitializeLizardmenCampaignEventListeners
-- --------------------------------------------------------
-- Setup the event listeners which are required by the class.
-- ------------------------------------------------------------------------------------------------------
function InitializeLizardmenCampaignEventListeners()

    core:add_listener(
        "EternalDynasties_LizardmenCampaignIntroCutsceneCompleted",
        "ScriptEventCampaignIntroCutsceneCompleted",
        function(context)
            return true;
        end,
        function(context)
            
            -- determine if the welcome screen for the lizardmen mechanics has been turned off 
            local enabled = GetConfigurationSettingValueByKey("Lizardmen-ShowWelcomeScreen");
            
            if enabled == 1 and cm:get_local_faction_name(true) == m_LocalFactionName then
                -- [MP SYNC PATCH] Show welcome screen only on the Lizardmen player's client
                OpenLizardmenWelcomeScreen();
            end
            
        end,
        true
    );

	
	cm:add_faction_turn_start_listener_by_name(
        "EternalDynasties_LizardmenTurnStartListener",
        m_LocalFactionName,
        OnEternalDynasties_LizardmenTurnStart,
        true
	);
	
	core:add_listener(
        "EternalDynasties_LizardmenTurnEndListener",
        "FactionTurnEnd",
        function(context)
            -- [MP SYNC PATCH] Scope strictly to the tracked Lizardmen faction instead of all human players
            return m_LocalFactionIsPlayerControlled and context:faction():name() == m_LocalFactionName;
        end,
        function(context)
            OnEternalDynasties_LizardmenTurnEnd();
        end,
        true
	);	
	
	core:add_listener(
        "EternalDynasties_LizardmenBattleCompletedListener",
        "BattleCompleted",
        true,
        OnEternalDynasties_LizardmenBattleCompleted,
        true
	);
	
	core:add_listener(
        "EternalDynasties_LizardmenFactionJoinsConfederation",
        "FactionJoinsConfederation",
        function(context)
            return context:faction():culture() == "wh2_main_lzd_lizardmen";
        end,
        function(context)
            
            -- NOTE:
            -- context:confederation() is a reference to the faction that is absorbing another faction into it
            -- context:faction() is a reference to the faction that has been confederated and is losing it's tablets and settlements'
            
            -- determine if the child faction has any tablets socketed in any of the spawning pools and transfer them
            -- to the parent faction which they have been confederated into
            ProcessLizardmenFactionConfederation(context:faction():name(), context:confederation():name());
        
        end,
        true
	);
	
    -- add the event listener for the RegionFactionChangeEvent as this needs to call the 
    -- HideMedallionFragmentMarker function when the player takes the settlement
    core:add_listener(
        "EternalDynasties_RegionFactionChangeEventListener",
        "RegionFactionChangeEvent",
        function(context)
            -- [MP SYNC PATCH] Use deterministic m_LocalFactionName instead of cm:get_local_faction_name(true)
            local faction_name = m_LocalFactionName;
            
            if faction_name == FACTION_NAKAI then
                faction_name = FACTION_NAKAI_VASSAL;
            end
        
            return context:region():owning_faction():name() == faction_name;
        end,
        function(context)
            HandleLizardmenRegionFactionChanged(context:region():name(), context:previous_faction():name());
        end,
        true
    );
    
    -- add a second region changed event listener which is there for monitoring geomantic towers being gained or lost
    core:add_listener(
        "EternalDynasties_GeomanticTowerRegionFactionChangeEventListener",
        "RegionFactionChangeEvent",
        true,
        function(context)
        
            local previous_owner = context:previous_faction():name();
            local current_owner = context:region():owning_faction():name();
            
            --WriteToLog("*** " .. previous_owner .. " lost a region to " .. current_owner .. " ***", true);
            
            local update_geomantic_towers = false;
            
            if previous_owner == m_LocalFactionName then
                -- indicates the player has lost the region. we need to recalculate the geomantic strength
                -- incase one of their geomantic towers was in the region lost
                update_geomantic_towers = true;
                
                -- when the player loses a region then some medallion fragment effects may be affected. 
                -- refresh the medallion fragments that have effects using the effect_calc_regions_owned calculation type
                RefreshMedallionFragmentEffectsWithMatchingCalculationType("effect_calc_regions_owned");
                
            elseif current_owner == m_LocalFactionName then
                -- indicates the player conquered the region. we need to recalculate the geomantic strength
                -- incase the settlement already has a geomantic tower            
                update_geomantic_towers = true;
                
                -- when the player captures any region then some medallion fragment effects may be affected.
                -- refresh the medallion fragments that have effects using the effect_calc_regions_owned calculation type
                RefreshMedallionFragmentEffectsWithMatchingCalculationType("effect_calc_regions_owned");
                
            end
            
            if update_geomantic_towers then
            
                -- we pass the ui components to a function in medallion manager which will set the states based on towers built
                -- these variables should have already been setup by this point so they are good to use
                UpdateGeomanticTowerLevelsComponentStates(
                    m_LocalFactionName, 
                    m_GeomanticTower1Component, 
                    m_GeomanticTower2Component, 
                    m_GeomanticTower3Component
                );
                
                -- geomantic towers have changed, refresh the medallion fragment effects that use the effect_calc_geomantic_towers calculation type
                RefreshMedallionFragmentEffectsWithMatchingCalculationType("effect_calc_geomantic_towers");
                
                -- ensure the max portal interval is updated based on the region change
                UpdateMedallionPortalIntervalMax(GetMaxMedallionPortalIntervalChange());
            
            end
        
        end,
        true
    );
    
    -- add the event listener for the building completed event
    core:add_listener(
        "EternalDynasties_BuildingCompletedEventListener",
        "BuildingCompleted",
        function(context)
            return context:building():faction():name() == m_LocalFactionName;
        end,
        function(context)
        
            -- we pass the ui components to a function in medallion manager which will set the states based on towers built
            -- these variables should have already been setup by this point so they are good to use
            UpdateGeomanticTowerLevelsComponentStates(
                m_LocalFactionName, 
                m_GeomanticTower1Component, 
                m_GeomanticTower2Component, 
                m_GeomanticTower3Component
            );
            
            -- geomantic towers have changed, refresh the medallion fragment effects that use the effect_calc_geomantic_towers calculation type
            RefreshMedallionFragmentEffectsWithMatchingCalculationType("effect_calc_geomantic_towers");
            
            -- ensure the max portal interval is updated based on the region change
            UpdateMedallionPortalIntervalMax(GetMaxMedallionPortalIntervalChange());
        
        end,
        true
    );
    
    -- add the event listener for the teleportation recall dilemma
    core:add_listener(
        "EternalDynasties_FragmentClaimedDilemmaChoiceMadeEventListener",
        "DilemmaChoiceMadeEvent",
        function(context)
            return context:dilemma() == "eternal_dynasties_perform_teleport_on_fragment_claimed";
        end,
        function(context)
        
            if context:choice() == 0 then
            
                -- if the player chooses option 1 we set the portal duration timer to 0 and force the teleportation of the expeditionary army
                SetMedallionPortalDuration(-1);
                ForceLizardmenExpeditionaryForceRecall();
                
                -- teleport has ended so we reset the interval timer so we can repeat the cycle
                ResetMedallionPortalInterval();
                
                -- update the timer component on the campaign toolbar to reflect the recall
                UpdateMedallionToolbarPortalTimerComponent();
            
            elseif context:choice() == 1 then
            
                -- if the player chooses option 2 we do nothing and the expeditionary force will be teleported when the portal duration timer expires
            
            end
        
        end,
        true
    );

end

-- --------------------------------------------------------
-- ProcessLizardmenSpawningPoolLiberationState
-- --------------------------------------------------------
-- Check each of the Ancient Spawning Pool locations that begin the campaign in the hands of enemy races to determine if their culture has changed to 
-- the Lizardmen culture. If we discover a settlement which has been liberated by an ai Lizardmen faction we display a message to the player and open 
-- the spawning pool up for factions to add sockets into.
-- ------------------------------------------------------------------------------------------------------
function ProcessLizardmenSpawningPoolLiberationState(region_name)

    local spawning_pool = GetSpawningPoolByRegion(region_name);
    
    if spawning_pool then
    
        -- we only want to process the settlement if it has not been controlled by Lizardmen at any point
        if not spawning_pool.IsLizardmenControlled then
        
            -- get the culture of the faction that owns the region associated with the spawning pool
            local region = cm:get_region(region_name);
            local owning_faction = region:owning_faction();
            
            if owning_faction then
                local culture = owning_faction:culture();
                
                -- if the culture is now Lizardmen then it means the settlement has been liberated
                if culture == "wh2_main_lzd_lizardmen" then
                    
                    -- unlock the spawning pool for factions to add tablets into
                    spawning_pool.IsLizardmenControlled = true;
                    
                    -- update the campaign ui to reflect the change of ownership/control
                    SetLizardmenSpawningPoolsButtonTooltipText(nil);        

                    -- display an event message dialog to indicate that the spawning pool can now have tablets socketed into it
                    cm:show_message_event(
                        m_LocalFactionName,
                        "eternal_dynasties_lzd_event_feed_medallion_title",
                        "eternal_dynasties_lzd_event_feed_spawning_pool_region_liberated_subtitle",
                        spawning_pool.RegionLiberatedText,
                        true,
                        6008
                    );
        
                end
            end
    
        end
    end

end

-- --------------------------------------------------------
-- OnEternalDynasties_LizardmenTurnStart
-- --------------------------------------------------------
-- Handles the turn start for the player's faction. We still allow this to be called even if the player is not a lizardmen faction 
-- as we need to handle the A.I. Lizardmen factions placing spawn tablets into the spawning pools.
-- ------------------------------------------------------------------------------------------------------
function OnEternalDynasties_LizardmenTurnStart()

    if cm:turn_number() > 1 then
    
        -- adds tablets at random to open spawning pool slots for all ai factions 
        SlotFactionTabletsIntoSpawnPools();
        
        -- update the tooltip of the medallion map button
        SetMedallionMapButtonTooltip(nil);
        
        -- update the tooltip of the spawning pool button
        SetLizardmenSpawningPoolsButtonTooltipText(nil);
        
        -- update the tooltip of the spawning tablets icon
        SetLizardmenSpawningTabletsIconTooltip(nil);
        
        -- change the updating of the faction owner based on dead faction to gifting the edead faction's tablets to the most
        -- friendly lizardmen faction that is still living. we then update the spawning pool ownership based on the tablet changes
        -- we then need to display an event message based on the changes
        TransferSpawningPoolTabletsForRecentlyDeceasedFactions();
        
        -- check the culture of the owners of the spawning pools that began in enemy hands
        ProcessLizardmenSpawningPoolLiberationState("wh3_main_combi_region_great_turtle_isle");
        ProcessLizardmenSpawningPoolLiberationState("wh3_main_combi_region_the_star_tower");
        ProcessLizardmenSpawningPoolLiberationState("wh3_main_combi_region_oyxl");
        
        -- when the player is using nakai, kroqgar or tiktaq'to they do not have easy access to lustria, and as such the ability
        -- to liberate the ancient spawning pools that start the game captured by other races. unfortunately we can not always 
        -- rely on gorrok and tehenuain to liberate the pools near them. as such we want to auto-liberate these pools
        ProcessAutoLiberationOfCapturedSpawningPools(cm:turn_number());
        
        -- process the defined random events. each event's trigegr chance is checked and if it passes the event is displayed
        ProcessLizardmenRandomEvents(cm:turn_number());
        
        -- process the chaos and special incursion that have been generated to see if any should be triggered this turn
        ProcessPendingIncursionsIntoLizardmenLands();
        
        -- TESTING
        --AddValueToGeomanticEnergyReservesDueToEvent(20);
        
        -- check if the player has reached the geomantic energy reserves target that triggers tge ability to claim a rival factions spawning tablet
        CheckGeomanticEnergyReservesTargetReached();
        
        -- process the timer states
        ProcessMedallionPortalTimersOnTurnStart();
        
        -- update the Cooldown property of the SpawningPoolResetState objects, reducing them by 1 where required
        UpdateSpawningPoolResetStateCooldownValues();
        
    end

end

-- --------------------------------------------------------
-- OnEternalDynasties_LizardmenTurnEnd
-- --------------------------------------------------------
-- Handles the turn end for the player's faction. We still allow this to be called even if the player is not a lizardmen faction
-- as we need to process the spawning cycles for any A.I. Lizardmen factions.
-- ------------------------------------------------------------------------------------------------------
function OnEternalDynasties_LizardmenTurnEnd()

    -- check the relations between lizardmen factions to find the ones with the highest attitude values
    UpdateSupportedLizardmenFactionAttitudes();

    -- a number of the smaller lizardmen faction are too passive to gain spawning tablets and participate in the spawning pool race.
    -- for these factions we will implement an additional way of gaining tablets, here at the end of the players turn
    GiftTabletsToPassiveLizardmenFactions();

    -- decrease the spawning cycle counters for any active and running spawning pools
    UpdateSpawningCycleTimers();
    
    -- process spawning pools that have reached the end of their cycles
    ProcessAllSpawningPoolCycleStates();
    
    -- update ui to reflect the actual medallion duration timer
    UpdateMedallionPortalTimersOnTurnEnd();

end

-- --------------------------------------------------------
-- OnEternalDynasties_LizardmenBattleCompleted
-- --------------------------------------------------------
-- Handles the battle completed event and determines who the winner was and if they are a supported lizardmen faction.
-- If they are a supported faction, then we can call the function to add a random tablet to their tablet counters collection.
-- ------------------------------------------------------------------------------------------------------
function OnEternalDynasties_LizardmenBattleCompleted()

    local attacker_faction_name = cm:pending_battle_cache_get_attacker_faction_name(1);
    local defender_faction_name = cm:pending_battle_cache_get_defender_faction_name(1);
    
    --WriteToLog("OnEternalDynasties_LizardmenBattleCompleted: attacker_faction_name = " .. attacker_faction_name, true);
    
    if cm:pending_battle_cache_attacker_victory() then
        if IsSupportedLizardmenFaction(attacker_faction_name) then
        
            -- the attacker won the battle and is one of the supported lizardmen factions
            -- this means we can randomly add a spawn tablet to the faction's tablet counters collection
            AddTabletToLizardmenFactionTabletsCollection(attacker_faction_name, TABLET_GAINED_REASON_BATTLE);
            
        end
    end
    
    if cm:pending_battle_cache_defender_victory() then
        if IsSupportedLizardmenFaction(defender_faction_name) then

            -- the defender won the battle and is one of the supported lizardmen factions
            -- this means we can randomly add a spawn tablet to the faction's tablet counters collection
            AddTabletToLizardmenFactionTabletsCollection(defender_faction_name, TABLET_GAINED_REASON_BATTLE);
        
        end    
    end

end

-- --------------------------------------------------------
-- SetLizardmenSpawningTabletsIconTooltip
-- --------------------------------------------------------
-- Sets the tooltip for the spawning tablets icon on the campaign toolbar.
-- ------------------------------------------------------------------------------------------------------
function SetLizardmenSpawningTabletsIconTooltip(component)

    local total_number_of_tablets = 0;

    if not component then
        component = m_SpawningTabletsIconComponent;
    end
    
    if component then
    
        local tooltip = GetLocalisedString("eternal_dynasties_spawning_tablets_icon_tooltip_header");
        tooltip = tooltip .. GetLocalisedString("eternal_dynasties_spawning_tablets_icon_tooltip_lore_text") .. "\n\n";
        tooltip = tooltip .. GetLocalisedString("eternal_dynasties_spawning_tablets_icon_tooltip") .. "\n\n";
        
        local tablets_collection = GetSpawnTabletCountersCollectionForFaction(m_LocalFactionName);
        
        for _, item in ipairs(tablets_collection) do
            local tabs = "";
            
            if item.TabCount == 1 then
                tabs = "\t";
            elseif item.TabCount == 2 then
                tabs = "\t\t";
            elseif item.TabCount == 3 then
                tabs = "\t\t\t";
            elseif item.TabCount == 4 then
                tabs = "\t\t\t\t";
            end
        
            local localisedString = GetLocalisedString(item.Title) .. tabs .. item.Count .. "\n";
            
            if item.Count > 0 then
                tooltip = tooltip .. "[[col:green]]" .. localisedString .. "[[/col]]";
            else
                tooltip = tooltip .. localisedString;
            end
            
            total_number_of_tablets = total_number_of_tablets + item.Count;
        end
        
        tooltip = tooltip .. "\n" .. GetLocalisedString("eternal_dynasties_total_spawning_tablets_tooltip");
        tooltip = string.gsub(tooltip, "<TOTAL_TABLETS>", total_number_of_tablets);
        
        tooltip = tooltip .. "\n\n";
        tooltip = tooltip .. "[[col:yellow]][[i]]" .. GetLocalisedString("eternal_dynasties_chance_to_gain_tablet_tooltip") .. "[[/i]][[/col]]";
        tooltip = string.gsub(tooltip, "<CHANCE_TO_GAIN_TABLET>", GetChanceToGainSpawnTabletAfterBattle());

        component:SetTooltipText(tooltip, "", true);
        
    end

end

-- --------------------------------------------------------
-- AddLizardmenMedallionToolbarComponents
-- --------------------------------------------------------
-- Adds the medallion toolbar component based on the eternal_dynasties_medallion_toolbar xml template. Also obtains 
-- references to the child components (buttons and tier indicators) so their tooltips and states can be set.
-- ------------------------------------------------------------------------------------------------------
function AddLizardmenMedallionToolbarComponents()
    
	local resources_bar = find_uicomponent(core:get_ui_root(), "hud_campaign", "resources_bar_holder", "resources_bar");
		
	if resources_bar then
        
        -- create the medallion toolbar component. this will be added to the end of the childlist of the resources_bar
        local toolbar_component = UIComponent(resources_bar:CreateComponent("gt_eternal_dynasties_medallion_toolbar", "ui/templates/eternal_dynasties_medallion_toolbar"));
        
        if toolbar_component then
        
            --toolbar_component:SetImagePath("ui/skins/culture/lizardmen/components/campaign_ui/medallion_toolbar.png");
            toolbar_component:SetTooltipText(GetLocalisedString("eternal_dynasties_lzd_toolbar_component_tooltip"), "", true);
            
            -- remove the new medallion toolbar item from it's parent so we can insert it at the front of the
            -- parent's childlist, which in turn ensures it is displayed infront of any other lizardmen ui components
            
            -- when the toolbar_component is created it is not a part of the resources_bar's childlist, as such we need
            -- to get the new component's address and add it to the childlist to ensure it is displayed on the campaign screen
            resources_bar:Adopt(toolbar_component:Address(), 1);
            
            -- now that we have the main toolbar component in place we need to update it's children. this includes the buttons 
            -- for the medallion and ancient spawning pool screens, along with the three geomantic tower tier components
            m_MedallionButtonComponent = InitializeLizardmenMedallionButton(toolbar_component);
            m_SpawningPoolsButtonComponent = InitializeLizardmenSpawningPoolsButton(toolbar_component);
                       
            -- update the tooltips on the three geomantic tower components
            m_GeomanticTower1Component = find_uicomponent(toolbar_component, "geomantic_tower_1_tier");
            InitializeLizardmenGeomanticTowerComponentTooltip(m_GeomanticTower1Component);
            
            m_GeomanticTower2Component = find_uicomponent(toolbar_component, "geomantic_tower_2_tier");
            InitializeLizardmenGeomanticTowerComponentTooltip(m_GeomanticTower2Component);
            
            m_GeomanticTower3Component = find_uicomponent(toolbar_component, "geomantic_tower_3_tier");
            InitializeLizardmenGeomanticTowerComponentTooltip(m_GeomanticTower3Component);
            
            -- we pass the ui components to a function in medallion manager which will set the states based on towers built
            UpdateGeomanticTowerLevelsComponentStates(m_LocalFactionName, m_GeomanticTower1Component, m_GeomanticTower2Component, m_GeomanticTower3Component);
            
            -- initialize the teleport button and it's holder
            m_MedallionTeleportPanelComponent, m_MedallionTeleportButtonComponent = InitializeMedallionTeleportButton(toolbar_component);
            
            local timer_component = find_uicomponent(toolbar_component, "portal_timer");
            timer_component:SetVisible(false);
                        
        end

        -- create component to display the spawning tablets the player has collected
        local tablet_toolbar_component = UIComponent(resources_bar:CreateComponent("gt_eternal_dynasties_spawn_tablets_toolbar", "ui/templates/eternal_dynasties_tablets_toolbar"));
        
        if tablet_toolbar_component then
        
            resources_bar:Adopt(tablet_toolbar_component:Address(), 2);
            m_SpawningTabletsIconComponent = find_uicomponent(tablet_toolbar_component, "tablets_icon");
            
            if m_SpawningTabletsIconComponent then
                SetLizardmenSpawningTabletsIconTooltip(m_SpawningTabletsIconComponent);
            end
        
        end
        
        -- create component to ensure the pooled resource for Astromantic Power is displayed
        local astromantic_power_component = UIComponent(resources_bar:CreateComponent("gt_eternal_dynasties_astromantic_power", "ui/templates/eternal_dynasties_astromantic_power_holder"));
        
        if astromantic_power_component then
            resources_bar:Adopt(astromantic_power_component:Address(), 3);
        end
        
	end

end

-- --------------------------------------------------------
-- SetLizardmenMedallionButtonTooltipText
-- --------------------------------------------------------
-- Updates the tooltip for the Medallion screen button on the main toolbar component when playing with any 
-- Lizardmen faction except Oxyotl (who does not use the Medallion of Chaqua mechanic).
-- ------------------------------------------------------------------------------------------------------
function SetLizardmenMedallionButtonTooltipText(button_component)

    if not button_component then
        button_component = m_MedallionButtonComponent;
    end
   
    if button_component then
        if m_LocalFactionName ~= "wh2_dlc17_lzd_oxyotl" then
        
            -- get the base tooltip for the medallion button
            local tooltip = GetLocalisedString("eternal_dynasties_lzd_toolbar_medallion_button_active_tooltip");
            
            tooltip = tooltip .. "\n\n";
            tooltip = tooltip .. "[[col:green]]" .. GetLocalisedString("eternal_dynasties_lzd_medallion_fragment_counter_tooltip") .. " ";
            tooltip = tooltip .. GetNumberOfMedallionFragmentsClaimed() .. "[[/col]]"
            
            button_component:SetTooltipText(tooltip, "", true);            
        
        end
    end

end

-- --------------------------------------------------------
-- InitializeLizardmenMedallionButton
-- --------------------------------------------------------
-- Obtains a reference to the medallion button component which is defined as part of the medallion toolbar
-- template. Once we have the reference then the tooltip and state are updated, and the button click 
-- event listener is setup.
-- ------------------------------------------------------------------------------------------------------
function InitializeLizardmenMedallionButton(parent_component)

    -- get a reference to the medallion button on the toolbar component
    local button_component = find_uicomponent(parent_component, "button_medallion_of_chaqua");

    if button_component then
        
        -- NOTE: Oxyotl does not use the medallion mechanic
        if m_LocalFactionName == "wh2_dlc17_lzd_oxyotl" then
            -- disable the button by setting it's state to inactive
            button_component:SetState("inactive");
            
            -- even though the button is inactive we can still show a tooltip. in this case we inform the player that then
            -- current lizardmen faction does not use the medallion mechanic
            button_component:SetTooltipText(GetLocalisedString("eternal_dynasties_lzd_toolbar_medallion_button_inactive_tooltip"), "", true);
        else
            SetLizardmenMedallionButtonTooltipText(button_component);
                
            -- add the button pressed listener which will be used to open the medallion screen
            core:add_listener(
                "EternalDynasties_LizardmenMedallionButtonPressedListener",
                "ComponentLClickUp",
                function(context)
                    return button_component == UIComponent(context.component);
                end,
                OnEternalDynasties_LizardmenMedallionButtonPressed,
                true
            );
        end
        
    end
    
    return button_component;
end

-- --------------------------------------------------------
-- OnEternalDynasties_LizardmenMedallionButtonPressed
-- --------------------------------------------------------
-- The event handler for the medallion button click event.
-- ------------------------------------------------------------------------------------------------------
function OnEternalDynasties_LizardmenMedallionButtonPressed()
        
    OpenLizardmenMedallionWindow();
    
end

-- --------------------------------------------------------
-- SetLizardmenSpawningPoolsButtonTooltipText
-- --------------------------------------------------------
-- Sets the tooltip for the spawning pool button on the campaign toolbar component.
-- ------------------------------------------------------------------------------------------------------
function SetLizardmenSpawningPoolsButtonTooltipText(button_component)

    if not button_component then
        button_component = m_SpawningPoolsButtonComponent;
    end
    
    if button_component then    
        local tooltip = GetLocalisedString("eternal_dynasties_lzd_toolbar_spawn_pool_button_active_tooltip");
    
        tooltip = tooltip .. "\n\n";
        tooltip = tooltip .. GetSpawningPoolTooltipInfo();
        
        button_component:SetTooltipText(tooltip, "", true);
    end

end

-- --------------------------------------------------------
-- InitializeLizardmenSpawningPoolsButton
-- --------------------------------------------------------
-- Obtains a reference to the spawning pool button component which is defined as part of the medallion toolbar
-- template. Once we have the reference then the tooltip and state are updated, and the button click 
-- event listener is setup.
-- ------------------------------------------------------------------------------------------------------
function InitializeLizardmenSpawningPoolsButton(parent_component)

    -- get a reference to the spawning pools button on the toolbar component
    local button_component = find_uicomponent(parent_component, "button_ancient_spawning_pools");

    if button_component then
    
        SetLizardmenSpawningPoolsButtonTooltipText(button_component);
    
        if m_LizardmenControlZeroSpawningPools then
            -- if all of the ancient spawning pool regions are controlled by non-lizardmen factions then we
            -- disable the spawning pools button and update the tooltip to indicate the reason
            button_component:SetState("inactive");
        else
            -- it only takes 1 spawning pool to be under the control of a lizardmen faction for the button to be active
            button_component:SetState("active");
        end
                
        -- add the button pressed listener which will be used to open the ancient spawning pools screen
        core:add_listener(
            "EternalDynasties_LizardmenSpawningPoolsButtonPressedListener",
            "ComponentLClickUp",
            function(context)
                return button_component == UIComponent(context.component);
            end,
            OnEternalDynasties_LizardmenSpawningPoolsButtonPressed,
            true
        );
        
    end
    
    return button_component;
end

-- --------------------------------------------------------
-- OnEternalDynasties_LizardmenSpawningPoolsButtonPressed
-- --------------------------------------------------------
-- The event handler for the spawning pools button click event.
-- ------------------------------------------------------------------------------------------------------
function OnEternalDynasties_LizardmenSpawningPoolsButtonPressed()
    
    OpenLizardmenSpawnPoolsWindow(m_LocalCultureName, m_LocalFactionName);
    
end

-- --------------------------------------------------------
-- UpdateLizardmenGeomanticTowerComponentTooltip
-- --------------------------------------------------------
-- Simple function to set the tooltip for the specified geomantic tower component.
-- ------------------------------------------------------------------------------------------------------
function InitializeLizardmenGeomanticTowerComponentTooltip(tower_component)

    if tower_component then
        tower_component:SetTooltipText(GetLocalisedString("eternal_dynasties_lzd_toolbar_geomantic_tower_tier_tooltip"), "", true);
    end

end

-- --------------------------------------------------------
-- UpdateLizardmenGeomanticTowerComponentState
-- --------------------------------------------------------
-- Simple function to update the state for the specified geomantic tower component.
-- ------------------------------------------------------------------------------------------------------
function InitializeLizardmenGeomanticTowerComponentState(tower_component, new_state)

    if tower_component then
        tower_component:SetState(new_state);
    end

end

-- --------------------------------------------------------
-- SetMedallionMapButtonTooltip
-- --------------------------------------------------------
-- Sets the tooltip for the medallion map button on the campaign toolbar component.
-- ------------------------------------------------------------------------------------------------------
function SetMedallionMapButtonTooltip(button_component)

    if not button_component then
        button_component = m_MedallionTeleportButtonComponent;
    end
    
    if button_component then
        button_component:SetTooltipText(GetLocalisedString("eternal_dynasties_lzd_teleport_button_active_tooltip"), "", true);
    end

end

-- --------------------------------------------------------
-- InitializeMedallionTeleportButton
-- --------------------------------------------------------
-- Obtains a reference to both the teleport_panel and button which are children of the medallion toolbar
-- component. if the button is visible then we need to perform a further check to see if the button should be 
-- active (a geomantic gem is socketed in the medallion and the portal is not on cooldown). Based on this we set the tooltip and state.
-- ------------------------------------------------------------------------------------------------------
function InitializeMedallionTeleportButton(parent_component)

    -- get a reference to the panel that the teleport button sits upon
    local teleport_panel = find_uicomponent(parent_component, "teleport_panel");
    
    if teleport_panel then
    
        if m_LocalFactionName == "wh2_dlc17_lzd_oxyotl" then
            teleport_panel:SetVisible(false);
    
        else
            teleport_panel:SetState("NewState");
        
            -- get a reference to the teleport button component
            local button_component = find_uicomponent(parent_component, "button_teleport");
            
            if button_component then
            
                if m_MedallionButtonVisible then
                    -- when the teleport button is visible we need to ensure that the panel is also visible
                    teleport_panel:SetVisible(true);
                    button_component:SetVisible(true);
                    
                    -- update the state of the button and it's tooltip based on the enabled flag
                    if m_MedallionButtonEnabled then
                        button_component:SetState("active");
                        SetMedallionMapButtonTooltip(button_component);                    
                    else
                        button_component:SetState("inactive");
                        button_component:SetTooltipText(GetLocalisedString("eternal_dynasties_lzd_teleport_button_inactive_tooltip"), "", true);
                    end
                    
                else
                    -- when the teleport button is not shown, hide the panel too
                    teleport_panel:SetVisible(false);
                    
                    button_component:SetVisible(false);
                    button_component:SetState("inactive");
                end
                
                -- add the button pressed listener which will be used to perform the teleport
                core:add_listener(
                    "EternalDynasties_LizardmenTeleportButtonPressedListener",
                    "ComponentLClickUp",
                    function(context)
                        return button_component == UIComponent(context.component);
                    end,
                    OnEternalDynasties_LizardmenTeleportButtonPressed,
                    true
                );
                
            end
        end
    end

    return teleport_panel, button_component;
end

-- --------------------------------------------------------
-- UpdateMedallionToolbarPortalTimerComponent
-- --------------------------------------------------------
-- Updates the teleport timer component attached to the campaign toolbar based on the current interval or duration states.
-- ------------------------------------------------------------------------------------------------------
function UpdateMedallionToolbarPortalTimerComponent()

    local resources_bar = find_uicomponent(core:get_ui_root(), "hud_campaign", "resources_bar_holder", "resources_bar");

    if resources_bar then
        local toolbar_component = find_uicomponent(resources_bar, "gt_eternal_dynasties_medallion_toolbar");
        
        if toolbar_component then        
            local timer_component = find_uicomponent(toolbar_component, "portal_timer");
            
            if timer_component then
            
                if m_LocalFactionName == "wh2_dlc17_lzd_oxyotl" then
                    -- oxyotl does not use the medallion teleport so we ensure the timer for it is never shown
                    timer_component:SetVisible(false);
                    
                else
                    local portal_unlocked = GetMedallionPortalTimerAvailable();

                    if portal_unlocked then
                                                
                        local portal_interval = GetMedallionPortalTimerInterval();
                        local portal_duration = GetMedallionPortalDuration();
                        
                        -- since we create the image path based on the timer value we need to account for the case where the neutral value has been set
                        if portal_interval < 0 then
                            portal_interval = 0;
                        end
                        
                        local portal_enabled = GetMedallionPortalTimerEnabled();
                        local tooltip = "";
                        
                        -- the image displayed is based upon the current interval, duration and enabled state of the medallion timer
                        if portal_enabled then
                            -- since we create the image path based on the timer value we need to account for the case where the neutral value has been set
                            if portal_duration < 0 then
                                portal_duration = 0;
                            end
                        
                            timer_component:SetImagePath("ui/skins/culture/lizardmen/components/timers/duration_timer_value_" .. portal_duration .. ".png");
                            tooltip = GetLocalisedString("eternal_dynasties_medallion_toolbar_portal_component_duration_tooltip");
                            
                        elseif GetMedallionPortalTimerIsPaused() then
                            timer_component:SetImagePath("ui/skins/culture/lizardmen/components/timers/paused_timer_value_" .. portal_interval .. ".png");
                            
                            tooltip = GetLocalisedString("eternal_dynasties_medallion_toolbar_portal_component_interval_tooltip");
                            tooltip = tooltip .. "\n\n" .. GetLocalisedString("eternal_dynasties_medallion_portal_paused_tooltip");
                            
                        else                        
                            timer_component:SetImagePath("ui/skins/culture/lizardmen/components/timers/interval_timer_value_" .. portal_interval .. ".png");                    
                            tooltip = GetLocalisedString("eternal_dynasties_medallion_toolbar_portal_component_interval_tooltip");
                            
                        end

                        timer_component:SetVisible(true);
                        timer_component:SetTooltipText(tooltip, "", false);

                    else
                        timer_component:SetVisible(false);
                    end
                    
                end
            end
            
            local button_component = find_uicomponent(toolbar_component, "button_teleport");
            
            if button_component then
                if GetMedallionPortalDuration() > 0 then
                    button_component:SetState("inactive");
                else
                    button_component:SetState("active");
                end
            end
        
        end
    end
    
end

-- --------------------------------------------------------
-- OnEternalDynasties_LizardmenTeleportButtonPressed
-- --------------------------------------------------------
-- The event handler for the medallion teleport button click event.
-- ------------------------------------------------------------------------------------------------------
function OnEternalDynasties_LizardmenTeleportButtonPressed()
    
    OpenLizardmenMedallionMapWindow(m_LocalFactionName);

end

