-- Obsidian Skink Priest Replacement Script (Final)

local priest_replacement_map = {
    ["obsidian_skill_innate_lzd_skink_priest_chotec"]   = "obsidian_lzd_cha_skink_priest_fire",
    ["obsidian_skill_innate_lzd_skink_priest_huanchi"]  = "obsidian_lzd_cha_skink_priest_shadows",
    ["obsidian_skill_innate_lzd_skink_priest_quetzl"]   = "obsidian_lzd_cha_skink_priest_light",
    ["obsidian_skill_innate_lzd_skink_priest_sotek"]    = "obsidian_lzd_cha_skink_priest_death",
    ["obsidian_skill_innate_lzd_skink_priest_tepok"]    = "obsidian_lzd_cha_skink_priest_metal",

    ["obsidian_skill_innate_lzd_skink_priest_tlaqua_chotec"]   = "obsidian_lzd_cha_skink_priest_fire_tlaqua",
    ["obsidian_skill_innate_lzd_skink_priest_tlaqua_huanchi"]  = "obsidian_lzd_cha_skink_priest_shadows_tlaqua",
    ["obsidian_skill_innate_lzd_skink_priest_tlaqua_quetzl"]   = "obsidian_lzd_cha_skink_priest_light_tlaqua",
    ["obsidian_skill_innate_lzd_skink_priest_tlaqua_sotek"]    = "obsidian_lzd_cha_skink_priest_death_tlaqua",
    ["obsidian_skill_innate_lzd_skink_priest_tlaqua_tepok"]    = "obsidian_lzd_cha_skink_priest_metal_tlaqua",
}

local target_agent_subtypes = {
    "wh2_main_lzd_skink_priest_beasts",
    "wh2_main_lzd_skink_priest_heavens",
    "wh2_dlc12_lzd_tlaqua_skink_priest_beasts",
    "wh2_dlc12_lzd_tlaqua_skink_priest_heavens"
}

local rank_to_xp = {
    [1] = 0,     [2] = 1000,  [3] = 2200,  [4] = 3600,  [5] = 5200,
    [6] = 7000,  [7] = 9000,  [8] = 11200, [9] = 13600, [10] = 16200,
    [11] = 19000, [12] = 22000, [13] = 25200, [14] = 28600, [15] = 32200,
    [16] = 36000, [17] = 40000, [18] = 44200, [19] = 48600, [20] = 53200,
    [21] = 58000, [22] = 63000, [23] = 68200, [24] = 73600, [25] = 79200,
    [26] = 85000, [27] = 91000, [28] = 97200, [29] = 103600, [30] = 110200,
    [31] = 117000, [32] = 124000, [33] = 131200, [34] = 138600, [35] = 146200,
    [36] = 154000, [37] = 162000, [38] = 170200, [39] = 178600, [40] = 187200,
    [41] = 196000, [42] = 205000, [43] = 214200, [44] = 223600, [45] = 233200,
    [46] = 243000, [47] = 253000, [48] = 263200, [49] = 273600, [50] = 284200
}

local pending_priests = {}

-- ==================== STARTPOS CLEANUP ====================
local lizardmen_subculture = "wh2_main_sc_lzd_lizardmen"

local unwanted_innate_skills = {
    "obsidian_skill_innate_lzd_skink_priest_chotec",
    "obsidian_skill_innate_lzd_skink_priest_huanchi",
    "obsidian_skill_innate_lzd_skink_priest_quetzl",
    "obsidian_skill_innate_lzd_skink_priest_sotek",
    "obsidian_skill_innate_lzd_skink_priest_tepok",
}

local replacement_trait_pool = {
    "obsidian_replacement_trait_innate_lzd_arrogant",
    "obsidian_replacement_trait_innate_lzd_humble",
    "obsidian_replacement_trait_innate_lzd_pompous",
    "obsidian_replacement_trait_innate_lzd_uncompromising",
    "obsidian_replacement_trait_innate_all_fleet_footed",
    "obsidian_replacement_trait_innate_all_cunning",
    "obsidian_replacement_trait_innate_all_determined",
    "obsidian_replacement_trait_innate_all_confident",
    "obsidian_replacement_trait_innate_all_disciplined",
    "obsidian_replacement_trait_innate_all_perceptive",
    "obsidian_replacement_trait_innate_all_aggressive",
    "obsidian_replacement_trait_innate_all_tough",
    "obsidian_replacement_trait_innate_all_knowledgeable",
    "obsidian_replacement_trait_innate_all_intelligent"
}

cm:add_first_tick_callback(function()
    if not cm:is_new_game() then return end

    local world = cm:model():world()
    if not world then return end

    local faction_list = world:faction_list()
    for i = 0, faction_list:num_items() - 1 do
        local faction = faction_list:item_at(i)
        if faction and faction:subculture() == lizardmen_subculture then
            local char_list = faction:character_list()
            for j = 0, char_list:num_items() - 1 do
                local char = char_list:item_at(j)
                if char then
                    local cqi = char:cqi()
                    local char_str = cm:char_lookup_str(char)
                    local has_unwanted = false

                    for _, skill_key in ipairs(unwanted_innate_skills) do
                        if char:has_skill(skill_key) then
                            has_unwanted = true
                            out("Obsidian: Found unwanted skill " .. skill_key .. " on CQI " .. cqi)
                            break
                        end
                    end

                    if has_unwanted then
                        -- [MP SYNC PATCH] Replaced unsynced math.random with cm:random_number
                        local random_trait = replacement_trait_pool[cm:random_number(#replacement_trait_pool)]
                        out("Obsidian: Attempting to add trait " .. random_trait .. " to CQI " .. cqi)

                        -- Add trait first
                        cm:disable_event_feed_events(true, "wh_event_category_traits_ancillaries", "", "")
                        cm:force_add_trait(char_str, random_trait, false, 1, true)
                        out("Obsidian: force_add_trait (1st attempt) called")

                        -- Then remove the background skills
                        cm:remove_all_background_skills(char_str)

                        -- Safety second attempt
                        cm:callback(function()
                            local fresh = cm:get_character_by_cqi(cqi)
                            if not fresh then
                                out("Obsidian: Character CQI " .. cqi .. " gone on 2nd attempt")
                                return
                            end

                            if not fresh:has_trait(random_trait) then
                                out("Obsidian: Trait missing on 2nd check – re-adding")
                                cm:force_add_trait(cm:char_lookup_str(fresh), random_trait, false, 1, true)
                            else
                                out("Obsidian: Trait confirmed present on CQI " .. cqi)
                            end

                            cm:callback(function()
                                cm:disable_event_feed_events(false, "wh_event_category_traits_ancillaries", "", "")
                            end, 0.3)
                        end, 0.8)
                    end
                end
            end
        end
    end
end)

-- ==================== RECRUITMENT REPLACEMENT ====================
-- [MP SYNC PATCH] Removed os.clock() + wall-clock cm:repeat_callback polling.
-- Replacements are queued deterministically and processed on FactionTurnStart
-- in sorted CQI order so all multiplayer clients stay strictly synchronized.
local function sorted_keys(tbl)
    local keys = {}
    for k, _ in pairs(tbl) do
        keys[#keys + 1] = k
    end
    table.sort(keys)
    return keys
end

local function process_pending_priests_for_faction(faction_name)
    local pending_keys = sorted_keys(pending_priests)
    if #pending_keys == 0 then return end

    local skill_keys = sorted_keys(priest_replacement_map)
    for _, cqi in ipairs(pending_keys) do
        local char = cm:get_character_by_cqi(cqi)
        if not char or char:is_null_interface() then
            pending_priests[cqi] = nil
        elseif not faction_name or char:faction():name() == faction_name then
            if not char:has_military_force() then
                local target_rank = char:rank() or 1
                local target_xp = rank_to_xp[target_rank] or ((target_rank - 1) * 2000)

                local faction = char:faction()
                local x = char:logical_position_x()
                local y = char:logical_position_y()
                local forename = char:get_forename()
                local surname = char:get_surname()

                local new_subtype = nil
                for _, skill in ipairs(skill_keys) do
                    if char:has_skill(skill) then
                        new_subtype = priest_replacement_map[skill]
                        break
                    end
                end

                if new_subtype then
                    cm:disable_event_feed_events(true, "wh_event_category_character", "", "")
                    cm:kill_character(cqi, true, true)

                    local new_char = cm:spawn_agent_at_position(faction, x, y, "wizard", new_subtype)
                    if new_char then
                        local new_cqi = new_char:command_queue_index()
                        local new_str = "character_cqi:" .. new_cqi

                        cm:change_character_localised_name(new_char, forename, surname, "", "")

                        if target_xp > 0 then
                            cm:add_agent_experience(new_str, target_xp)
                        end
                    end

                    cm:disable_event_feed_events(false, "wh_event_category_character", "", "")
                end
            end
            pending_priests[cqi] = nil
        end
    end
end

function obsidian_skink_priest_replacements()
    core:add_listener(
        "ObsidianMarkPriest",
        "CharacterCreated",
        function(context)
            local char = context:character()
            if not char then return false end
            local subtype = char:character_subtype_key()
            if not subtype then return false end

            if char:rank() > 1 or char:has_military_force() then
                return false
            end

            for _, tgt in ipairs(target_agent_subtypes) do
                if subtype == tgt then
                    for skill, _ in pairs(priest_replacement_map) do
                        if char:has_skill(skill) then
                            return true
                        end
                    end
                end
            end
            return false
        end,
        function(context)
            local cqi = context:character():command_queue_index()
            pending_priests[cqi] = true
        end,
        true
    )

    core:add_listener(
        "ObsidianPriestProcessorTurnStart",
        "FactionTurnStart",
        function(context)
            return context:faction():subculture() == "wh2_main_sc_lzd_lizardmen"
        end,
        function(context)
            process_pending_priests_for_faction(context:faction():name())
        end,
        true
    )
end

cm:add_first_tick_callback(obsidian_skink_priest_replacements)