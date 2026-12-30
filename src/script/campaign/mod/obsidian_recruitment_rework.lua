local obsidian_lzd_pools = 0
local initialised_units = {}
local pool_counts = {}
local last_max = {}
local unit_meta = {}
local unowned_turns = {}
local faction_first_turn_done = {}
local meta_once_init = {}
local province_regions_cache = {}
local emergency_inits_this_turn = 0
local emergency_inits_turn_n = -1
local EMERGENCY_INITS_PER_TURN = 3
local special_grant_counts = {}
local REFRESH_AFTER_TURNS = 4
local RELEVANT_BUILDINGS = {
    ["wh2_main_lzd_skinks_1"] = true,
    ["wh2_main_lzd_skinks_2"] = true,
    ["wh2_main_lzd_skinks_3"] = true,
    ["obsidian_lzd_skinks_4"] = true,
    ["wh2_main_lzd_saurus_1"] = true,
    ["wh2_main_lzd_saurus_2"] = true,
    ["wh2_main_lzd_saurus_3"] = true,
    ["wh2_main_lzd_coldones_1"] = true,
    ["obsidian_lzd_coldones_2"] = true,
    ["wh2_main_lzd_terradons_1"] = true,
    ["wh2_main_lzd_terradons_1_tiktakto"] = true,
    ["wh2_dlc12_lzd_terradons_2"] = true,
    ["wh2_main_lzd_terradons_2_tiktakto"] = true,
    ["obsidian_lzd_terradons_3"] = true,
    ["obsidian_lzd_terradons_3_tiktakto"] = true,
    ["wh2_dlc12_special_sotek_snake_pit_1"] = true,
    ["wh2_main_special_axlotl_chameleon_shrine"] = true,
    ["wh2_main_special_fallen_gates_1"] = true,
    ["obsidian_special_lzd_oyxl_culchan_corral_arena"] = true,
    ["obsidian_special_lzd_tlaxtlan_gateway_of_tlaxtlan"] = true,
    ["wh2_main_special_oyxl_shrine_of_birds"] = true,
    ["wh2_main_lzd_worship_oldones_1"] = true,
    ["wh2_main_lzd_worship_oldones_2"] = true,
    ["wh2_main_lzd_worship_oldones_3"] = true,
    ["wh2_main_lzd_slann_1"] = true,
    ["obsidian_lzd_slann_2"] = true,
    ["wh2_main_lzd_worship_sotek_1"] = true,
    ["wh2_main_lzd_worship_sotek_2"] = true,
    ["wh2_main_lzd_worship_sotek_3"] = true,
    ["wh2_main_lzd_worship_sotek_4"] = true,
    ["wh2_main_lzd_resource_animals_2"] = true,
    ["wh2_main_lzd_resource_animals_3"] = true,
    ["wh2_main_lzd_industry_1"] = true,
    ["wh2_main_lzd_industry_2"] = true,
    ["wh2_main_lzd_industry_3"] = true,
    ["wh2_main_special_quetza_serpent_lairs"] = true,
    ["wh2_main_special_xlanhuapec_temple_of_mists"] = true,
    ["wh2_main_special_tlaxtlan_temple_of_the_eclipse"] = true,
    ["obsidian_special_lzd_itza_bridge_of_stars"] = true,
    ["wh2_main_special_itza_emerald_pools"] = true,
    ["wh2_main_special_itza_vaults_of_the_old_ones"] = true,
    ["obsidian_special_lzd_zlatlan_chamber_of_plaques"] = true,
}
local RELEVANT_TECHS = {
    ["obsidian_tech_lzd_skinks_1"] = true,
    ["obsidian_tech_lzd_saurus_1"] = true,
    ["obsidian_tech_lzd_kroxigor_1"] = true,
    ["obsidian_tech_lzd_pack_1"] = true,
    ["obsidian_tech_lzd_winged_1"] = true,
}
local MERC_GROUP = {
    ["wh2_main_lzd_inf_skink_cohort_0"] = "obsidian_lzd_skink_cohort_0",
    ["wh2_main_lzd_inf_skink_cohort_1"] = "obsidian_lzd_skink_cohort_1",
    ["wh2_dlc12_lzd_inf_skink_red_crested_0"] = "obsidian_lzd_skink_braves_0",
    ["wh2_main_lzd_inf_skink_skirmishers_0"] = "obsidian_lzd_skink_skirmishers_0",
    ["wh2_main_lzd_inf_chameleon_skinks_0"] = "obsidian_lzd_chameleon_skinks_0",
    ["wh2_dlc17_lzd_inf_chameleon_stalkers_0"] = "obsidian_lzd_chameleon_skink_stalkers_0",
    ["obsidian_lzd_inf_skink_altar_guardians"] = "obsidian_lzd_altar_guardians_0",
    ["wh2_main_lzd_mon_kroxigors"] = "obsidian_lzd_kroxigor_0",
    ["wh2_dlc13_lzd_mon_sacred_kroxigors_0"] = "obsidian_lzd_kroxigor_brawlers_0",
    ["wh2_main_lzd_inf_saurus_spearmen_0"] = "obsidian_lzd_saurus_spears_0",
    ["wh2_main_lzd_inf_saurus_warriors_0"] = "obsidian_lzd_saurus_warriors_0",
    ["wh2_main_lzd_inf_saurus_spearmen_1"] = "obsidian_lzd_saurus_spears_1",
    ["wh2_main_lzd_inf_saurus_warriors_1"] = "obsidian_lzd_saurus_warriors_1",
    ["wh2_main_lzd_inf_temple_guards"] = "obsidian_lzd_temple_guard",
    ["obsidian_lzd_inf_spawn_leaders"] = "obsidian_lzd_spawn_leaders_0",
    ["wh2_main_lzd_cav_cold_one_spearriders_0"] = "obsidian_lzd_cold_one_riders_1",
    ["wh2_main_lzd_cav_cold_ones_1"] = "obsidian_lzd_cold_one_riders_0",
    ["obsidian_lzd_cav_skink_culchan_riders"] = "obsidian_lzd_culchan_riders_0",
    ["wh2_main_lzd_cav_horned_ones_0"] = "obsidian_lzd_horned_one_riders_0",
    ["obsidian_lzd_skink_horned_one_riders_0"] = "obsidian_lzd_skink_horned_one_riders_0",
    ["wh2_main_lzd_cav_terradon_riders_0"] = "obsidian_lzd_terradon_riders_0",
    ["wh2_main_lzd_cav_terradon_riders_1"] = "obsidian_lzd_terradon_riders_1",
    ["wh2_dlc12_lzd_cav_ripperdactyl_riders_0"] = "obsidian_lzd_ripperdactyl_riders_0",
}
local SPECIAL_BUILDING_GRANTS = {
    ["wh2_main_lzd_worship_oldones_1"] = {
        {"wh2_main_lzd_inf_saurus_warriors_0", 1},
    },
    ["wh2_main_lzd_worship_oldones_2"] = {
        {"wh2_main_lzd_inf_saurus_warriors_1", 1},
    },
    ["wh2_main_lzd_worship_oldones_3"] = {
        {"obsidian_lzd_inf_spawn_leaders", 1},
    },
    ["wh2_main_lzd_slann_1"] = {
        {"wh2_main_lzd_inf_temple_guards", 1},
    },
    ["obsidian_lzd_slann_2"] = {
        {"wh2_main_lzd_inf_temple_guards", 1},
    },
    ["wh2_main_lzd_worship_sotek_1"] = {
        {"wh2_dlc12_lzd_inf_skink_red_crested_0", 1},
    },
    ["wh2_main_lzd_worship_sotek_2"] = {
        {"wh2_dlc12_lzd_inf_skink_red_crested_0", 1},
    },
    ["wh2_main_lzd_worship_sotek_3"] = {
        {"obsidian_lzd_inf_skink_altar_guardians", 1},
    },
    ["wh2_main_lzd_worship_sotek_4"] = {
        {"obsidian_lzd_inf_skink_altar_guardians", 1},
    },
    ["wh2_main_lzd_resource_animals_2"] = {
        {"wh2_main_lzd_cav_terradon_riders_0", 1},
        {"wh2_main_lzd_cav_terradon_riders_1", 1},
    },
    ["wh2_main_lzd_resource_animals_3"] = {
        {"wh2_main_lzd_cav_cold_ones_1", 1},
    },
    ["wh2_main_lzd_industry_1"] = {
        {"wh2_main_lzd_inf_skink_cohort_0", 1},
    },
    ["wh2_main_lzd_industry_2"] = {
        {"wh2_main_lzd_inf_skink_cohort_1", 1},
    },
    ["wh2_main_lzd_industry_3"] = {
        {"wh2_main_lzd_mon_kroxigors", 1},
    },
    ["wh2_main_special_quetza_serpent_lairs"] = {
        {"obsidian_lzd_inf_skink_altar_guardians", 1},
    },
    ["wh2_dlc12_special_sotek_snake_pit_1"] = {
        {"obsidian_lzd_inf_skink_altar_guardians", 1},
    },
    ["wh2_main_special_fallen_gates_1"] = {
        {"wh2_main_lzd_inf_temple_guards", 1},
    },
    ["wh2_main_special_xlanhuapec_temple_of_mists"] = {
        {"wh2_main_lzd_inf_temple_guards", 1},
    },
    ["wh2_main_special_tlaxtlan_temple_of_the_eclipse"] = {
        {"wh2_main_lzd_inf_temple_guards", 1},
    },
    ["wh2_main_special_axlotl_chameleon_shrine"] = {
        {"wh2_main_lzd_inf_chameleon_skinks_0", 2},
        {"wh2_dlc17_lzd_inf_chameleon_stalkers_0", 1},
    },
    ["obsidian_special_lzd_tlaxtlan_gateway_of_tlaxtlan"] = {
        {"wh2_main_lzd_mon_kroxigors", 1},
        {"wh2_dlc13_lzd_mon_sacred_kroxigors_0", 1},
    },
    ["wh2_main_special_oyxl_shrine_of_birds"] = {
        {"wh2_main_lzd_cav_terradon_riders_0", 1},
        {"wh2_main_lzd_cav_terradon_riders_1", 1},
        {"wh2_dlc12_lzd_cav_ripperdactyl_riders_0", 1},
    },
    ["obsidian_special_lzd_oyxl_culchan_corral_arena"] = {
        {"obsidian_lzd_cav_skink_culchan_riders", 2},
    },
    ["obsidian_special_lzd_itza_bridge_of_stars"] = {
        {"wh2_main_lzd_inf_temple_guards", 1},
    },
    ["wh2_main_special_itza_emerald_pools"] = {
        {"obsidian_lzd_inf_spawn_leaders", 1},
    },
    ["wh2_main_special_itza_vaults_of_the_old_ones"] = {
        {"wh2_main_lzd_inf_temple_guards", 1},
    },
    ["obsidian_special_lzd_zlatlan_chamber_of_plaques"] = {
        {"wh2_main_lzd_inf_temple_guards", 1},
    },
}
local function has_tech(faction, tech_key)
    return faction and not faction:is_null_interface() and faction:has_technology(tech_key)
end
local function get_cap_bonus(faction, group)
    if not faction then return 0 end
    if group == "skink"    and has_tech(faction, "obsidian_tech_lzd_skinks_1")  then return 2 end
    if group == "saurus"   and has_tech(faction, "obsidian_tech_lzd_saurus_1")  then return 2 end
    if group == "kroxigor" and has_tech(faction, "obsidian_tech_lzd_kroxigor_1") then return 1 end
    if group == "cavalry"  and has_tech(faction, "obsidian_tech_lzd_pack_1")    then return 2 end
    if group == "flier"    and has_tech(faction, "obsidian_tech_lzd_winged_1")  then return 2 end
    return 0
end
local function get_province_key(region)
    if not region then return nil end
    if region.is_null_interface and region:is_null_interface() then return nil end
    -- [MP SYNC PATCH] WH3 province interface has :key(), not :name(); prefer region:province_name()
    -- directly to eliminate thousands of pcall error logs per turn from RLH_global_error_logger.
    local success3, name2 = pcall(function() return region:province_name() end)
    if success3 and name2 and name2 ~= "" then return name2 end
    local success, province = pcall(function() return region:province() end)
    if success and province and not (province.is_null_interface and province:is_null_interface()) then
        if type(province.key) == "function" then
            local success2, name = pcall(function() return province:key() end)
            if success2 and name and name ~= "" then return name end
        end
    end
    local success4, region_name = pcall(function() return region:name() end)
    if success4 and region_name then return "fallback_" .. region_name end
    return nil
end
local function get_owner_province_key(region)
    local pk = get_province_key(region)
    if not pk then return nil end
    local ok, f = pcall(function() return region:owning_faction() end)
    if ok and f and not (f.is_null_interface and f:is_null_interface()) and not f:is_dead() then
        local ok_n, name = pcall(function() return f:name() end)
        if ok_n and name then
            return pk .. "|" .. name
        end
    end
    return pk
end
local function invalidate_province_regions_cache(province_key)
    if province_key then
        province_regions_cache[province_key] = nil
    else
        province_regions_cache = {}
    end
end
local function regions_from_name_list(names)
    local result = {}
    if not names then return result end
    for _, name in ipairs(names) do
        if name and name ~= "" then
            local r = nil
            pcall(function() r = cm:get_region(name) end)
            if r and not (r.is_null_interface and r:is_null_interface()) then
                result[#result + 1] = r
            end
        end
    end
    return result
end
local function get_regions_in_province(region)
    local province_key = get_province_key(region)
    if not province_key then return {region} end
    if string.sub(province_key, 1, 9) == "fallback_" then return {region} end
    local cached_names = province_regions_cache[province_key]
    if cached_names and #cached_names > 0 then
        local resolved = regions_from_name_list(cached_names)
        if #resolved > 0 then
            return resolved
        end
        province_regions_cache[province_key] = nil
    end
    local result = {}
    local names = {}
    local region_list = cm:model():world():region_manager():region_list()
    for i = 0, region_list:num_items() - 1 do
        local r = region_list:item_at(i)
        if get_province_key(r) == province_key then
            result[#result + 1] = r
            local ok, n = pcall(function() return r:name() end)
            if ok and n then
                names[#names + 1] = n
            end
        end
    end
    province_regions_cache[province_key] = names
    return result
end
local function count_building_in_province(regions, building_key)
    local count = 0
    for _, r in ipairs(regions) do
        if r and not (r.is_null_interface and r:is_null_interface()) then
            local success, exists = pcall(function() return r:building_exists(building_key) end)
            if success and exists then count = count + 1 end
        end
    end
    return count
end
local function grant_special_units_to_pool(province_key, region, unit_key, amount)
    if not province_key or not region or not unit_key or amount <= 0 then return end
    initialised_units[province_key] = initialised_units[province_key] or {}
    pool_counts[province_key] = pool_counts[province_key] or {}
    last_max[province_key] = last_max[province_key] or {}
    unit_meta[province_key] = unit_meta[province_key] or {}
    local fac = nil
    pcall(function() fac = region:owning_faction() end)
    local force_base = false
    pcall(function()
        if cm:model():turn_number() < 2 then
            force_base = true
        end
    end)
    for _ = 1, amount do
        obsidian_add_spawned_unit(province_key, region, unit_key, fac, true, force_base)
    end
end
local function apply_special_building_grants(province_key, region, regions)
    if not province_key or not region or not regions then return end
    special_grant_counts[province_key] = special_grant_counts[province_key] or {}
    for building_key, grants in pairs(SPECIAL_BUILDING_GRANTS) do
        local count = count_building_in_province(regions, building_key)
        local already = special_grant_counts[province_key][building_key] or 0
        if count < already then
            special_grant_counts[province_key][building_key] = count
        elseif count > already then
            local times = count - already
            for _ = 1, times do
                for _, g in ipairs(grants) do
                    grant_special_units_to_pool(province_key, region, g[1], g[2])
                end
            end
            special_grant_counts[province_key][building_key] = count
        end
    end
end
local function province_has_lizardmen_owner(regions)
    for _, r in ipairs(regions) do
        if r and not (r.is_null_interface and r:is_null_interface()) then
            local success, owner = pcall(function() return r:owning_faction() end)
            if success and owner and not (owner.is_null_interface and owner:is_null_interface()) then
                if owner:culture() == "wh2_main_lzd_lizardmen" then return true end
            end
        end
    end
    return false
end
local function region_has_building(region, key)
    if not region then return false end
    local success, exists = pcall(function() return region:building_exists(key) end)
    return success and exists
end
local function faction_has_bundle(faction, key)
    if not faction or faction:is_null_interface() then return false end
    local ok, result = pcall(function() return faction:has_effect_bundle(key) end)
    return ok and result
end
local function register_unit(province_key, region, unit_key, pool_key, chance, max_units, max_per_turn, merc_group, current)
    if not province_key or not region then return end
    local faction_key = ""
    pcall(function()
        local f = region:owning_faction()
        if f and not (f.is_null_interface and f:is_null_interface()) and not f:is_dead() then
            faction_key = f:name()
        end
    end)
    if faction_key == "" then return end
    -- Always 0 max_per_turn for the engine: script-controlled replenish only.
    -- Chance is kept for UI display of spawn likelihood.
    pcall(function()
        cm:add_unit_to_province_mercenary_pool(
            region, unit_key, pool_key, current, chance, max_units, 0,
            faction_key, "", "", false, merc_group
        )
    end)
end
local function add_units_to_pool(region, unit_key, amount)
    if not region or amount <= 0 then return end
    local success, region_key = pcall(function() return region:name() end)
    if not success or not region_key then return end
    pcall(function()
        cm:add_units_to_province_mercenary_pool_by_region(region_key, unit_key, amount)
    end)
end
local function ensure_unit(province_key, region, unit_key, pool_key, chance, max_units, max_per_turn, merc_group, initial_count)
    if not province_key or not region then return end
    if initial_count == nil then initial_count = 1 end
    if initial_count < 0 then initial_count = 0 end
    initialised_units[province_key] = initialised_units[province_key] or {}
    pool_counts[province_key]       = pool_counts[province_key] or {}
    last_max[province_key]          = last_max[province_key] or {}
    unit_meta[province_key]         = unit_meta[province_key] or {}
    local was_inactive = unit_meta[province_key][unit_key]
        and unit_meta[province_key][unit_key].active == false
    unit_meta[province_key][unit_key] = {
        chance = chance,
        max_per_turn = max_per_turn,
        pool = pool_key,
        merc = merc_group,
        active = true,
        stored_chance = chance,
        stored_max = max_units,
    }
    if not initialised_units[province_key][unit_key] then
        initialised_units[province_key][unit_key] = true
        last_max[province_key][unit_key] = max_units
        if initial_count > 0 then
            unit_meta[province_key][unit_key].skip_replenish_once = true
        end
        local fac = nil
        pcall(function() fac = region:owning_faction() end)
        local force_base = false
        pcall(function()
            if cm:model():turn_number() < 2 then
                force_base = true
            end
        end)
        for _ = 1, initial_count do
            obsidian_add_spawned_unit(province_key, region, unit_key, fac, true, force_base)
        end
        local base_current = pool_counts[province_key][unit_key] or 0
        register_unit(province_key, region, unit_key, pool_key, chance, max_units, max_per_turn, merc_group, base_current)
        return
    end
    local current = pool_counts[province_key][unit_key] or 0
    if current > max_units then current = max_units end
    if current < 0 then current = 0 end
    pool_counts[province_key][unit_key] = current
    last_max[province_key][unit_key] = max_units
    register_unit(province_key, region, unit_key, pool_key, chance, max_units, max_per_turn, merc_group, current)
    if was_inactive then
        unit_meta[province_key][unit_key].skip_replenish_once = true
    end
end
function update_province_pool(region)
    if not region or (region.is_null_interface and region:is_null_interface()) then return end
    local success, faction = pcall(function() return region:owning_faction() end)
    if not success or not faction or (faction.is_null_interface and faction:is_null_interface()) then return end
    if faction:is_dead() then return end
    if faction:culture() ~= "wh2_main_lzd_lizardmen" then return end
    local province_key = get_province_key(region)
    if not province_key then return end
    province_key = province_key .. "|" .. faction:name()
    local regions = get_regions_in_province(region)
    local owner_regions = {}
    local owner_name = faction:name()
    for _, r in ipairs(regions) do
        if r and not (r.is_null_interface and r:is_null_interface()) then
            local ok, f = pcall(function() return r:owning_faction() end)
            if ok and f and not (f.is_null_interface and f:is_null_interface()) then
                local ok_n, n = pcall(function() return f:name() end)
                if ok_n and n == owner_name then
                    table.insert(owner_regions, r)
                end
            end
        end
    end
    regions = owner_regions
    if #regions == 0 then return end
    local skinks_1 = count_building_in_province(regions, "wh2_main_lzd_skinks_1")
    local skinks_2 = count_building_in_province(regions, "wh2_main_lzd_skinks_2")
    local skinks_3 = count_building_in_province(regions, "wh2_main_lzd_skinks_3")
    local skinks_4 = count_building_in_province(regions, "obsidian_lzd_skinks_4")
    local saurus_1 = count_building_in_province(regions, "wh2_main_lzd_saurus_1")
    local saurus_2 = count_building_in_province(regions, "wh2_main_lzd_saurus_2")
    local saurus_3 = count_building_in_province(regions, "wh2_main_lzd_saurus_3")
    local coldones_1 = count_building_in_province(regions, "wh2_main_lzd_coldones_1")
    local coldones_2 = count_building_in_province(regions, "obsidian_lzd_coldones_2")
    local terradons_1_gen = count_building_in_province(regions, "wh2_main_lzd_terradons_1")
    local terradons_1_tik = count_building_in_province(regions, "wh2_main_lzd_terradons_1_tiktakto")
    local terradons_2_gen = count_building_in_province(regions, "wh2_dlc12_lzd_terradons_2")
    local terradons_2_tik = count_building_in_province(regions, "wh2_main_lzd_terradons_2_tiktakto")
    local terradons_3_gen = count_building_in_province(regions, "obsidian_lzd_terradons_3")
    local terradons_3_tik = count_building_in_province(regions, "obsidian_lzd_terradons_3_tiktakto")
    local terradons_1 = terradons_1_gen + terradons_1_tik
    local terradons_2 = terradons_2_gen + terradons_2_tik
    local terradons_3 = terradons_3_gen + terradons_3_tik
    local sotek_pit     = count_building_in_province(regions, "wh2_dlc12_special_sotek_snake_pit_1")
    local chameleon_shr = count_building_in_province(regions, "wh2_main_special_axlotl_chameleon_shrine")
    local fallen_gates  = count_building_in_province(regions, "wh2_main_special_fallen_gates_1")
    local culchan_arena = count_building_in_province(regions, "obsidian_special_lzd_oyxl_culchan_corral_arena")
    local tlaxtlan_gate = count_building_in_province(regions, "obsidian_special_lzd_tlaxtlan_gateway_of_tlaxtlan")
    local shrine_birds  = count_building_in_province(regions, "wh2_main_special_oyxl_shrine_of_birds")
    local skink_cohort_cap    = 5 + skinks_1*1 + skinks_2*2 + skinks_3*3 + skinks_4*4 + get_cap_bonus(faction, "skink")
    local skink_braves_cap    = 3 + skinks_2*1 + skinks_3*2 + skinks_4*3 + get_cap_bonus(faction, "skink")
    local chameleon_cap       = 2 + skinks_3*1 + skinks_4*2 + chameleon_shr*2 + get_cap_bonus(faction, "skink")
    local altar_guardians_cap = 2 + sotek_pit*2 + get_cap_bonus(faction, "skink")
    local krox_cap            = 2 + skinks_4*1 + tlaxtlan_gate*1 + get_cap_bonus(faction, "kroxigor")
    local sacred_krox_cap     = 2 + tlaxtlan_gate*1 + get_cap_bonus(faction, "kroxigor")
    local saurus_basic_cap    = 4 + saurus_2*1 + saurus_3*2 + get_cap_bonus(faction, "saurus")
    local saurus_upgraded_cap = 3 + saurus_3*1 + get_cap_bonus(faction, "saurus")
    local temple_guard_cap    = 2 + fallen_gates*1 + get_cap_bonus(faction, "saurus")
    local cold_one_cap   = 3 + coldones_2*1 + get_cap_bonus(faction, "cavalry")
    local culchan_cap    = 3 + culchan_arena*2 + get_cap_bonus(faction, "cavalry")
    local horned_one_cap = 2 + get_cap_bonus(faction, "cavalry")
    local terradon_cap = 0
    if terradons_1_gen > 0 then terradon_cap = math.max(terradon_cap, 4) end
    if terradons_1_tik > 0 then terradon_cap = math.max(terradon_cap, 6) end
    if terradons_2_gen > 0 then terradon_cap = math.max(terradon_cap, 5) end
    if terradons_2_tik > 0 then terradon_cap = math.max(terradon_cap, 7) end
    if terradons_3_gen > 0 then terradon_cap = math.max(terradon_cap, 6) end
    if terradons_3_tik > 0 then terradon_cap = math.max(terradon_cap, 8) end
    terradon_cap = terradon_cap + get_cap_bonus(faction, "flier")
    local ripperdactyl_cap = 0
    if terradons_2_gen > 0 then ripperdactyl_cap = math.max(ripperdactyl_cap, 3) end
    if terradons_2_tik > 0 then ripperdactyl_cap = math.max(ripperdactyl_cap, 4) end
    if terradons_3_gen > 0 then ripperdactyl_cap = math.max(ripperdactyl_cap, 4) end
    if terradons_3_tik > 0 then ripperdactyl_cap = math.max(ripperdactyl_cap, 5) end
    ripperdactyl_cap = ripperdactyl_cap + shrine_birds*1 + get_cap_bonus(faction, "flier")
    local t = region
    local allowed = {}
    local function allow_and_ensure(unit_key, pool_key, chance, max_units, max_per_turn, merc_group, initial_count)
        allowed[unit_key] = true
        ensure_unit(province_key, t, unit_key, pool_key, chance, max_units, max_per_turn, merc_group, initial_count)
    end
    local chameleon_per_turn = (skinks_3 > 0 or skinks_4 > 0) and 2 or 1
    local altar_krox_per_turn = (skinks_4 > 0) and 2 or 1
    local cold_one_per_turn = 2
    local culchan_per_turn = 2
    local terradon_per_turn = (terradons_2 > 0 or terradons_3 > 0) and 3 or 2
    local ripperdactyl_per_turn = (terradons_3 > 0) and 2 or 1
    local cohort_initial = 1
    local has_skink_mil = (skinks_1 > 0 or skinks_2 > 0 or skinks_3 > 0 or skinks_4 > 0)
    if has_skink_mil then
        local turn_n = 1
        pcall(function() turn_n = cm:model():turn_number() end)
        if turn_n <= 1 then
            cohort_initial = 0
        end
    end
    allow_and_ensure("wh2_main_lzd_inf_skink_cohort_0", "obsidian_spawning_province_pool", 40, skink_cohort_cap, 3, MERC_GROUP["wh2_main_lzd_inf_skink_cohort_0"], cohort_initial)
    allow_and_ensure("wh2_main_lzd_inf_skink_cohort_1", "obsidian_spawning_province_pool", 40, skink_cohort_cap, 3, MERC_GROUP["wh2_main_lzd_inf_skink_cohort_1"], cohort_initial)
    pcall(function()
        if faction:is_human() then
            out("Obsidian: province=" .. tostring(province_key)
                .. " owner=" .. tostring(faction:name())
                .. " skinks_1=" .. tostring(skinks_1)
                .. " saurus_1=" .. tostring(saurus_1)
                .. " cohort_cap=" .. tostring(skink_cohort_cap)
                .. " registered cohorts")
        end
    end)
    if skinks_1 > 0 or skinks_2 > 0 or skinks_3 > 0 or skinks_4 > 0 then
        allow_and_ensure("wh2_dlc12_lzd_inf_skink_red_crested_0", "obsidian_spawning_province_pool", 33, skink_braves_cap, 2, MERC_GROUP["wh2_dlc12_lzd_inf_skink_red_crested_0"])
        allow_and_ensure("wh2_main_lzd_inf_skink_skirmishers_0", "obsidian_spawning_province_pool", 33, skink_braves_cap, 2, MERC_GROUP["wh2_main_lzd_inf_skink_skirmishers_0"])
    end
    if skinks_2 > 0 or skinks_3 > 0 or skinks_4 > 0 then
        allow_and_ensure("wh2_main_lzd_inf_chameleon_skinks_0", "obsidian_spawning_province_pool", 26, chameleon_cap, chameleon_per_turn, MERC_GROUP["wh2_main_lzd_inf_chameleon_skinks_0"])
        allow_and_ensure("wh2_dlc17_lzd_inf_chameleon_stalkers_0", "obsidian_spawning_province_pool", 26, chameleon_cap, chameleon_per_turn, MERC_GROUP["wh2_dlc17_lzd_inf_chameleon_stalkers_0"])
    end
    if skinks_3 > 0 or skinks_4 > 0 then
        allow_and_ensure("obsidian_lzd_inf_skink_altar_guardians", "obsidian_spawning_province_pool", 20, altar_guardians_cap, altar_krox_per_turn, MERC_GROUP["obsidian_lzd_inf_skink_altar_guardians"])
        allow_and_ensure("wh2_main_lzd_mon_kroxigors", "obsidian_spawning_province_pool", 20, krox_cap, altar_krox_per_turn, MERC_GROUP["wh2_main_lzd_mon_kroxigors"])
    end
    if skinks_4 > 0 then
        allow_and_ensure("wh2_dlc13_lzd_mon_sacred_kroxigors_0", "obsidian_spawning_province_pool", 16, sacred_krox_cap, 1, MERC_GROUP["wh2_dlc13_lzd_mon_sacred_kroxigors_0"])
    end
    if saurus_1 > 0 or saurus_2 > 0 or saurus_3 > 0 then
        allow_and_ensure("wh2_main_lzd_inf_saurus_spearmen_0", "obsidian_spawning_province_pool", 26, saurus_basic_cap, 2, MERC_GROUP["wh2_main_lzd_inf_saurus_spearmen_0"])
        allow_and_ensure("wh2_main_lzd_inf_saurus_warriors_0", "obsidian_spawning_province_pool", 26, saurus_basic_cap, 2, MERC_GROUP["wh2_main_lzd_inf_saurus_warriors_0"])
    end
    if saurus_2 > 0 or saurus_3 > 0 then
        allow_and_ensure("wh2_main_lzd_inf_saurus_spearmen_1", "obsidian_spawning_province_pool", 22, saurus_upgraded_cap, 2, MERC_GROUP["wh2_main_lzd_inf_saurus_spearmen_1"])
        allow_and_ensure("wh2_main_lzd_inf_saurus_warriors_1", "obsidian_spawning_province_pool", 22, saurus_upgraded_cap, 2, MERC_GROUP["wh2_main_lzd_inf_saurus_warriors_1"])
    end
    if saurus_3 > 0 then
        allow_and_ensure("wh2_main_lzd_inf_temple_guards", "obsidian_spawning_province_pool", 18, temple_guard_cap, 1, MERC_GROUP["wh2_main_lzd_inf_temple_guards"])
        allow_and_ensure("obsidian_lzd_inf_spawn_leaders", "obsidian_spawning_province_pool", 18, temple_guard_cap, 1, MERC_GROUP["obsidian_lzd_inf_spawn_leaders"])
    end
    if coldones_1 > 0 or coldones_2 > 0 then
        allow_and_ensure("wh2_main_lzd_cav_cold_one_spearriders_0", "obsidian_spawning_province_pool", 22, cold_one_cap, cold_one_per_turn, MERC_GROUP["wh2_main_lzd_cav_cold_one_spearriders_0"])
        allow_and_ensure("wh2_main_lzd_cav_cold_ones_1", "obsidian_spawning_province_pool", 22, cold_one_cap, cold_one_per_turn, MERC_GROUP["wh2_main_lzd_cav_cold_ones_1"])
    end
    if coldones_1 > 0 or coldones_2 > 0 or culchan_arena > 0 then
        allow_and_ensure("obsidian_lzd_cav_skink_culchan_riders", "obsidian_spawning_province_pool", 22, culchan_cap, culchan_per_turn, MERC_GROUP["obsidian_lzd_cav_skink_culchan_riders"])
    end
    if coldones_2 > 0 then
        allow_and_ensure("wh2_main_lzd_cav_horned_ones_0", "obsidian_spawning_province_pool", 16, horned_one_cap, 1, MERC_GROUP["wh2_main_lzd_cav_horned_ones_0"])
        allow_and_ensure("obsidian_lzd_skink_horned_one_riders_0", "obsidian_spawning_province_pool", 16, horned_one_cap, 1, MERC_GROUP["obsidian_lzd_skink_horned_one_riders_0"])
    end
    if terradons_1 > 0 or terradons_2 > 0 or terradons_3 > 0 then
        allow_and_ensure("wh2_main_lzd_cav_terradon_riders_0", "obsidian_spawning_province_pool", 26, terradon_cap, terradon_per_turn, MERC_GROUP["wh2_main_lzd_cav_terradon_riders_0"])
        allow_and_ensure("wh2_main_lzd_cav_terradon_riders_1", "obsidian_spawning_province_pool", 26, terradon_cap, terradon_per_turn, MERC_GROUP["wh2_main_lzd_cav_terradon_riders_1"])
    end
    if terradons_2 > 0 or terradons_3 > 0 then
        allow_and_ensure("wh2_dlc12_lzd_cav_ripperdactyl_riders_0", "obsidian_spawning_province_pool", 18, ripperdactyl_cap, ripperdactyl_per_turn, MERC_GROUP["wh2_dlc12_lzd_cav_ripperdactyl_riders_0"])
    end
    initialised_units[province_key] = initialised_units[province_key] or {}
    unit_meta[province_key] = unit_meta[province_key] or {}
    pool_counts[province_key] = pool_counts[province_key] or {}
    last_max[province_key] = last_max[province_key] or {}
    for unit_key, _ in pairs(initialised_units[province_key]) do
        if not allowed[unit_key] then
            local meta = unit_meta[province_key][unit_key]
            if not meta then
                meta = {
                    pool = "obsidian_spawning_province_pool",
                    merc = MERC_GROUP[unit_key] or unit_key,
                    chance = 20,
                    stored_chance = 20,
                    stored_max = 3,
                    max_per_turn = 0,
                }
                unit_meta[province_key][unit_key] = meta
            end
            if not meta.stored_chance or meta.stored_chance <= 0 then
                meta.stored_chance = (meta.chance and meta.chance > 0) and meta.chance or 20
            end
            if not meta.stored_max or meta.stored_max < 1 then
                meta.stored_max = last_max[province_key][unit_key] or 3
            end
            meta.active = false
            meta.merc = MERC_GROUP[unit_key] or meta.merc or unit_key
            meta.pool = meta.pool or "obsidian_spawning_province_pool"
            meta.max_per_turn = 0
            meta.chance = meta.stored_chance
            local current = pool_counts[province_key][unit_key] or 0
            if current < 0 then current = 0 end
            local freeze_max = meta.stored_max
            if freeze_max < current then freeze_max = current end
            pcall(function()
                local faction_key = ""
                local f = t:owning_faction()
                if f and not (f.is_null_interface and f:is_null_interface()) and not f:is_dead() then
                    faction_key = f:name()
                end
                if faction_key == "" then return end
                cm:add_unit_to_province_mercenary_pool(
                    t,
                    unit_key,
                    meta.pool,
                    current,
                    meta.stored_chance,
                    freeze_max,
                    0,
                    faction_key,
                    "",
                    "",
                    false,
                    meta.merc
                )
            end)
            last_max[province_key][unit_key] = freeze_max
        end
    end
    obsidian_clamp_variant_caps_in_region(t)
    apply_special_building_grants(province_key, t, regions)
end
local function replenish_province(region)
    if not region or (region.is_null_interface and region:is_null_interface()) then return end
    local success, faction = pcall(function() return region:owning_faction() end)
    if not success or not faction or (faction.is_null_interface and faction:is_null_interface()) then return end
    if faction:culture() ~= "wh2_main_lzd_lizardmen" then return end
    local province_key = get_owner_province_key(region)
    if not province_key then return end
    if not unit_meta[province_key] then
        if meta_once_init[province_key] then
            return
        end
        local turn_now = 1
        pcall(function() turn_now = cm:model():turn_number() end)
        if emergency_inits_turn_n ~= turn_now then
            emergency_inits_turn_n = turn_now
            emergency_inits_this_turn = 0
        end
        if emergency_inits_this_turn >= EMERGENCY_INITS_PER_TURN then
            return
        end
        meta_once_init[province_key] = true
        emergency_inits_this_turn = emergency_inits_this_turn + 1
        pcall(function() update_province_pool(region) end)
        province_key = get_owner_province_key(region)
        if not province_key or not unit_meta[province_key] then
            return
        end
    end
    local turn = 1
    pcall(function() turn = cm:model():turn_number() end)
    if turn < 2 then
        return
    end
    for unit_key, meta in pairs(unit_meta[province_key]) do
        if meta.active and not meta.is_variant then
            if meta.skip_replenish_once then
                meta.skip_replenish_once = nil
            else
                local max_units = (last_max[province_key] and last_max[province_key][unit_key])
                    or meta.stored_max
                    or 0
                local chance = meta.chance or meta.stored_chance or 0
                local per_turn = meta.max_per_turn or 1
                if max_units > 0 and chance > 0 then
                    for _ = 1, per_turn do
                        if obsidian_shared_pool_count(province_key, unit_key) >= max_units then
                            break
                        end
                        if cm:random_number(100) <= chance then
                            obsidian_add_spawned_unit(province_key, region, unit_key, faction, false)
                        end
                    end
                end
            end
        end
    end
end
local province_unit_keys = {
    ["wh2_main_lzd_inf_skink_cohort_0"] = true,
    ["wh2_main_lzd_inf_skink_cohort_1"] = true,
    ["wh2_dlc12_lzd_inf_skink_red_crested_0"] = true,
    ["wh2_main_lzd_inf_skink_skirmishers_0"] = true,
    ["wh2_main_lzd_inf_chameleon_skinks_0"] = true,
    ["wh2_dlc17_lzd_inf_chameleon_stalkers_0"] = true,
    ["obsidian_lzd_inf_skink_altar_guardians"] = true,
    ["wh2_main_lzd_mon_kroxigors"] = true,
    ["wh2_dlc13_lzd_mon_sacred_kroxigors_0"] = true,
    ["wh2_main_lzd_inf_saurus_spearmen_0"] = true,
    ["wh2_main_lzd_inf_saurus_warriors_0"] = true,
    ["wh2_main_lzd_inf_saurus_spearmen_1"] = true,
    ["wh2_main_lzd_inf_saurus_warriors_1"] = true,
    ["wh2_main_lzd_inf_temple_guards"] = true,
    ["obsidian_lzd_inf_spawn_leaders"] = true,
    ["wh2_main_lzd_cav_cold_one_spearriders_0"] = true,
    ["wh2_main_lzd_cav_cold_ones_1"] = true,
    ["obsidian_lzd_cav_skink_culchan_riders"] = true,
    ["wh2_main_lzd_cav_horned_ones_0"] = true,
    ["obsidian_lzd_skink_horned_one_riders_0"] = true,
    ["wh2_main_lzd_cav_terradon_riders_0"] = true,
    ["wh2_main_lzd_cav_terradon_riders_1"] = true,
    ["wh2_dlc12_lzd_cav_ripperdactyl_riders_0"] = true,
}
local faction_preference = {
    ["wh2_dlc12_lzd_cult_of_sotek"] = "sotek",
    ["wh2_main_lzd_hexoatl"] = "chotec",
    ["wh2_dlc13_lzd_spirits_of_the_jungle"] = "quetzl",
    ["wh2_dlc17_lzd_oxyotl"] = "conalxa",
    ["wh3_main_lzd_tepoks_spawn"] = "tepok",
    ["wh2_main_lzd_tlaxtlan"] = "tlazcotl",
    ["wh2_main_lzd_sentinels_of_xeti"] = "tlazcotl",
    ["wh2_main_lzd_southern_sentinels"] = "sotek",
}
local FACTION_BUNDLE_PREFERENCE = {
    ["obsidian_lizardmen_ritual_blessing_chotec"] = { chotec = 150 },
    ["obsidian_lizardmen_ritual_blessing_huanchi"] = { huanchi = 150 },
    ["obsidian_lizardmen_ritual_blessing_quetzl"] = { quetzl = 150 },
    ["obsidian_lizardmen_ritual_blessing_sotek"] = { sotek = 150 },
    ["obsidian_lizardmen_ritual_blessing_tepok"] = { tepok = 150 },
    ["obsidian_lizardmen_ritual_blessing_tlazcotl"] = { tlazcotl = 150 },
    ["obsidian_lizardmen_ritual_blessing_tzunki"] = { tzunki = 150 },
    ["wh2_dlc12_prophecy_of_sotek_stage_3"] = { sotek = 120 },
}
local FACTION_BUNDLE_VARIANT_CHANCE = {
    ["obsidian_effect_bundle_blessed_spawning_boost_dummy_low"] = 4,
    ["obsidian_effect_bundle_blessed_spawning_boost_dummy_medium"] = 6,
    ["obsidian_effect_bundle_blessed_spawning_boost_dummy_high"] = 10,
    ["wh2_dlc12_prophecy_of_sotek_stage_2"] = 8,
    ["wh2_dlc12_prophecy_of_sotek_stage_3"] = 15,
    ["wh2_dlc12_tehenhauin_sacrifice_tier2_recruitment"] = 4,
}
local province_replacement_pools = {
    ["wh2_main_lzd_inf_skink_cohort_0"] = {
        "obsidian_lzd_inf_skink_cohort_chotec", "obsidian_lzd_inf_skink_cohort_huanchi",
        "obsidian_lzd_inf_skink_cohort_quetzl", "obsidian_lzd_inf_skink_cohort_sotek",
        "obsidian_lzd_inf_skink_cohort_tepok", "obsidian_lzd_inf_skink_cohort_tlazcotl",
        "obsidian_lzd_inf_skink_cohort_tzunki"
    },
    ["wh2_main_lzd_inf_skink_cohort_1"] = {
        "obsidian_lzd_inf_skink_cohort_javelin_chotec", "obsidian_lzd_inf_skink_cohort_javelin_huanchi",
        "obsidian_lzd_inf_skink_cohort_javelin_quetzl", "obsidian_lzd_inf_skink_cohort_javelin_sotek",
        "obsidian_lzd_inf_skink_cohort_javelin_tepok", "obsidian_lzd_inf_skink_cohort_javelin_tlazcotl",
        "obsidian_lzd_inf_skink_cohort_javelin_tzunki"
    },
    ["wh2_dlc12_lzd_inf_skink_red_crested_0"] = {
        "obsidian_lzd_inf_skink_braves_chotec", "obsidian_lzd_inf_skink_braves_huanchi",
        "obsidian_lzd_inf_skink_braves_quetzl", "obsidian_lzd_inf_skink_braves_sotek",
        "obsidian_lzd_inf_skink_braves_tepok", "obsidian_lzd_inf_skink_braves_tlazcotl",
        "obsidian_lzd_inf_skink_braves_tzunki"
    },
    ["wh2_main_lzd_inf_skink_skirmishers_0"] = {
        "obsidian_lzd_inf_skink_skirmishers_chotec", "obsidian_lzd_inf_skink_skirmishers_huanchi",
        "obsidian_lzd_inf_skink_skirmishers_quetzl", "obsidian_lzd_inf_skink_skirmishers_sotek",
        "obsidian_lzd_inf_skink_skirmishers_tepok", "obsidian_lzd_inf_skink_skirmishers_tlazcotl",
        "obsidian_lzd_inf_skink_skirmishers_tzunki"
    },
    ["wh2_main_lzd_inf_chameleon_skinks_0"] = {
        "obsidian_lzd_inf_chameleon_skinks_chotec", "obsidian_lzd_inf_chameleon_skinks_conalxa",
        "obsidian_lzd_inf_chameleon_skinks_huanchi", "obsidian_lzd_inf_chameleon_skinks_quetzl",
        "obsidian_lzd_inf_chameleon_skinks_sotek", "obsidian_lzd_inf_chameleon_skinks_tepok",
        "obsidian_lzd_inf_chameleon_skinks_tlazcotl", "obsidian_lzd_inf_chameleon_skinks_tzunki"
    },
    ["wh2_dlc17_lzd_inf_chameleon_stalkers_0"] = {
        "obsidian_lzd_inf_chameleon_skink_stalkers_chotec", "obsidian_lzd_inf_chameleon_skink_stalkers_conalxa",
        "obsidian_lzd_inf_chameleon_skink_stalkers_huanchi", "obsidian_lzd_inf_chameleon_skink_stalkers_quetzl",
        "obsidian_lzd_inf_chameleon_skink_stalkers_sotek", "obsidian_lzd_inf_chameleon_skink_stalkers_tepok",
        "obsidian_lzd_inf_chameleon_skink_stalkers_tlazcotl", "obsidian_lzd_inf_chameleon_skink_stalkers_tzunki"
    },
    ["obsidian_lzd_inf_skink_altar_guardians"] = {
        "obsidian_lzd_inf_skink_altar_guardians_chotec", "obsidian_lzd_inf_skink_altar_guardians_huanchi",
        "obsidian_lzd_inf_skink_altar_guardians_quetzl", "obsidian_lzd_inf_skink_altar_guardians_sotek",
        "obsidian_lzd_inf_skink_altar_guardians_tepok", "obsidian_lzd_inf_skink_altar_guardians_tlazcotl",
        "obsidian_lzd_inf_skink_altar_guardians_tzunki"
    },
    ["wh2_main_lzd_mon_kroxigors"] = {
        "obsidian_lzd_kroxigor_chotec", "obsidian_lzd_kroxigor_huanchi", "obsidian_lzd_kroxigor_quetzl",
        "obsidian_lzd_kroxigor_sotek", "obsidian_lzd_kroxigor_tepok", "obsidian_lzd_kroxigor_tlazcotl",
        "obsidian_lzd_kroxigor_tzunki"
    },
    ["wh2_dlc13_lzd_mon_sacred_kroxigors_0"] = {
        "obsidian_lzd_sacred_kroxigor_chotec", "obsidian_lzd_sacred_kroxigor_huanchi", "obsidian_lzd_sacred_kroxigor_quetzl",
        "obsidian_lzd_sacred_kroxigor_sotek", "obsidian_lzd_sacred_kroxigor_tepok", "obsidian_lzd_sacred_kroxigor_tlazcotl",
        "obsidian_lzd_sacred_kroxigor_tzunki"
    },
    ["wh2_main_lzd_inf_saurus_spearmen_0"] = {
        "obsidian_lzd_inf_saurus_spear_chotec", "obsidian_lzd_inf_saurus_spear_huanchi", "obsidian_lzd_inf_saurus_spear_quetzl",
        "obsidian_lzd_inf_saurus_spear_sotek", "obsidian_lzd_inf_saurus_spear_tepok", "obsidian_lzd_inf_saurus_spear_tlazcotl",
        "obsidian_lzd_inf_saurus_spear_tzunki"
    },
    ["wh2_main_lzd_inf_saurus_warriors_0"] = {
        "obsidian_lzd_inf_saurus_warrior_chotec", "obsidian_lzd_inf_saurus_warrior_huanchi", "obsidian_lzd_inf_saurus_warrior_quetzl",
        "obsidian_lzd_inf_saurus_warrior_sotek", "obsidian_lzd_inf_saurus_warrior_tepok", "obsidian_lzd_inf_saurus_warrior_tlazcotl",
        "obsidian_lzd_inf_saurus_warrior_tzunki"
    },
    ["wh2_main_lzd_inf_saurus_spearmen_1"] = {
        "obsidian_lzd_inf_saurus_spear_shield_chotec", "obsidian_lzd_inf_saurus_spear_shield_huanchi", "obsidian_lzd_inf_saurus_spear_shield_quetzl",
        "obsidian_lzd_inf_saurus_spear_shield_sotek", "obsidian_lzd_inf_saurus_spear_shield_tepok", "obsidian_lzd_inf_saurus_spear_shield_tlazcotl",
        "obsidian_lzd_inf_saurus_spear_shield_tzunki"
    },
    ["wh2_main_lzd_inf_saurus_warriors_1"] = {
        "obsidian_lzd_inf_saurus_warrior_shield_chotec", "obsidian_lzd_inf_saurus_warrior_shield_huanchi", "obsidian_lzd_inf_saurus_warrior_shield_quetzl",
        "obsidian_lzd_inf_saurus_warrior_shield_sotek", "obsidian_lzd_inf_saurus_warrior_shield_tepok", "obsidian_lzd_inf_saurus_warrior_shield_tlazcotl",
        "obsidian_lzd_inf_saurus_warrior_shield_tzunki"
    },
    ["wh2_main_lzd_inf_temple_guards"] = {
        "obsidian_lzd_inf_temple_guard_chotec", "obsidian_lzd_inf_temple_guard_huanchi", "obsidian_lzd_inf_temple_guard_quetzl",
        "obsidian_lzd_inf_temple_guard_sotek", "obsidian_lzd_inf_temple_guard_tepok", "obsidian_lzd_inf_temple_guard_tlazcotl",
        "obsidian_lzd_inf_temple_guard_tzunki"
    },
    ["obsidian_lzd_inf_spawn_leaders"] = {
        "obsidian_lzd_inf_spawn_leaders_chotec", "obsidian_lzd_inf_spawn_leaders_huanchi", "obsidian_lzd_inf_spawn_leaders_quetzl",
        "obsidian_lzd_inf_spawn_leaders_sotek", "obsidian_lzd_inf_spawn_leaders_tepok", "obsidian_lzd_inf_spawn_leaders_tlazcotl",
        "obsidian_lzd_inf_spawn_leaders_tzunki"
    },
    ["wh2_main_lzd_cav_cold_one_spearriders_0"] = {
        "obsidian_lzd_cav_cold_ones_spears_chotec", "obsidian_lzd_cav_cold_ones_spears_huanchi",
        "obsidian_lzd_cav_cold_ones_spears_quetzl", "obsidian_lzd_cav_cold_ones_spears_sotek",
        "obsidian_lzd_cav_cold_ones_spears_tepok", "obsidian_lzd_cav_cold_ones_spears_tlazcotl"
    },
    ["wh2_main_lzd_cav_cold_ones_1"] = {
        "obsidian_lzd_cav_cold_ones_chotec", "obsidian_lzd_cav_cold_ones_huanchi",
        "obsidian_lzd_cav_cold_ones_quetzl", "obsidian_lzd_cav_cold_ones_sotek",
        "obsidian_lzd_cav_cold_ones_tepok", "obsidian_lzd_cav_cold_ones_tlazcotl"
    },
    ["obsidian_lzd_cav_skink_culchan_riders"] = {
        "obsidian_lzd_cav_skink_culchan_riders_chotec", "obsidian_lzd_cav_skink_culchan_riders_huanchi",
        "obsidian_lzd_cav_skink_culchan_riders_quetzl", "obsidian_lzd_cav_skink_culchan_riders_sotek",
        "obsidian_lzd_cav_skink_culchan_riders_tepok", "obsidian_lzd_cav_skink_culchan_riders_tlazcotl"
    },
    ["wh2_main_lzd_cav_horned_ones_0"] = {
        "obsidian_lzd_cav_horned_ones_chotec", "obsidian_lzd_cav_horned_ones_huanchi",
        "obsidian_lzd_cav_horned_ones_quetzl", "obsidian_lzd_cav_horned_ones_sotek",
        "obsidian_lzd_cav_horned_ones_tepok", "obsidian_lzd_cav_horned_ones_tlazcotl"
    },
    ["obsidian_lzd_skink_horned_one_riders_0"] = {
        "obsidian_lzd_cav_horned_ones_skinks_chotec", "obsidian_lzd_cav_horned_ones_skinks_huanchi",
        "obsidian_lzd_cav_horned_ones_skinks_quetzl", "obsidian_lzd_cav_horned_ones_skinks_sotek",
        "obsidian_lzd_cav_horned_ones_skinks_tepok", "obsidian_lzd_cav_horned_ones_skinks_tlazcotl"
    },
    ["wh2_main_lzd_cav_terradon_riders_0"] = {
        "obsidian_lzd_cav_terradon_riders_chotec", "obsidian_lzd_cav_terradon_riders_huanchi",
        "obsidian_lzd_cav_terradon_riders_quetzl", "obsidian_lzd_cav_terradon_riders_sotek",
        "obsidian_lzd_cav_terradon_riders_tepok", "obsidian_lzd_cav_terradon_riders_tlazcotl"
    },
    ["wh2_main_lzd_cav_terradon_riders_1"] = {
        "obsidian_lzd_cav_terradon_riders_fireleech_chotec", "obsidian_lzd_cav_terradon_riders_fireleech_huanchi",
        "obsidian_lzd_cav_terradon_riders_fireleech_quetzl", "obsidian_lzd_cav_terradon_riders_fireleech_sotek",
        "obsidian_lzd_cav_terradon_riders_fireleech_tepok", "obsidian_lzd_cav_terradon_riders_fireleech_tlazcotl"
    },
    ["wh2_dlc12_lzd_cav_ripperdactyl_riders_0"] = {
        "obsidian_lzd_cav_ripperdactyl_riders_chotec", "obsidian_lzd_cav_ripperdactyl_riders_huanchi",
        "obsidian_lzd_cav_ripperdactyl_riders_quetzl", "obsidian_lzd_cav_ripperdactyl_riders_sotek",
        "obsidian_lzd_cav_ripperdactyl_riders_tepok", "obsidian_lzd_cav_ripperdactyl_riders_tlazcotl"
    },
}
VARIANT_TO_BASE = {}
for _base_key, _variants in pairs(province_replacement_pools) do
    for _, _vkey in ipairs(_variants) do
        VARIANT_TO_BASE[_vkey] = _base_key
    end
end

local function is_skink_unit(unit_key)
    return unit_key:find("skink") or unit_key:find("chameleon")
        or unit_key == "obsidian_lzd_inf_skink_altar_guardians"
end
local function is_skink_cavalry(unit_key)
    return unit_key == "obsidian_lzd_cav_skink_culchan_riders"
        or unit_key == "obsidian_lzd_skink_horned_one_riders_0"
end
local function is_chameleon_unit(unit_key)
    return unit_key:find("chameleon")
end
local function is_flier_unit(unit_key)
    return unit_key:find("terradon") or unit_key:find("ripperdactyl")
end
local function get_faction_bundle_variant_chance_bonus(faction)
    local bonus = 0
    if not faction then return bonus end
    for bundle_key, amount in pairs(FACTION_BUNDLE_VARIANT_CHANCE) do
        if faction_has_bundle(faction, bundle_key) then
            bonus = bonus + amount
        end
    end
    return bonus
end
local function merge_preference_boosts(target, source)
    if not source then return end
    for suffix, amount in pairs(source) do
        target[suffix] = (target[suffix] or 0) + amount
    end
end
local function get_faction_bundle_preference_boosts(faction)
    local boosts = {}
    if not faction then return boosts end
    for bundle_key, prefs in pairs(FACTION_BUNDLE_PREFERENCE) do
        if faction_has_bundle(faction, bundle_key) then
            merge_preference_boosts(boosts, prefs)
        end
    end
    return boosts
end
local function get_variant_chance(faction, region, unit_key)
    local chance = 8
    if has_tech(faction, "obsidian_tech_lzd_eminent_4") then
        chance = chance + 5
    end
    if region then
        if region_has_building(region, "wh3_main_minor_cult_spawning_pool_1") then
            chance = chance + 10
        end
        if region_has_building(region, "obsidian_special_lzd_zlatlan_chamber_of_plaques") then
            chance = chance + 6
        end
        if (is_skink_unit(unit_key) or is_skink_cavalry(unit_key))
            and region_has_building(region, "wh2_dlc12_special_sotek_snake_pit_1") then
            chance = chance + 6
        end
        if is_chameleon_unit(unit_key) and region_has_building(region, "wh2_main_special_axlotl_chameleon_shrine") then
            chance = chance + 8
        end
        if is_flier_unit(unit_key) and region_has_building(region, "wh2_main_special_oyxl_shrine_of_birds") then
            chance = chance + 6
        end
    end
    chance = chance + get_faction_bundle_variant_chance_bonus(faction)
    if chance > 100 then chance = 100 end
    return chance
end
local function get_region_preference_boosts(region, unit_key, faction)
    local boosts = {}
    if not region then return boosts end
    if region_has_building(region, "wh2_dlc12_special_sotek_snake_pit_1") then
        boosts["sotek"] = (boosts["sotek"] or 0) + 60
    end
    if region_has_building(region, "wh2_main_special_quetza_serpent_lairs") then
        boosts["sotek"] = (boosts["sotek"] or 0) + 150
    end
    if is_chameleon_unit(unit_key) and region_has_building(region, "wh2_main_special_axlotl_chameleon_shrine") then
        boosts["conalxa"] = (boosts["conalxa"] or 0) + 150
    end
    if region_has_building(region, "wh2_main_special_oyxl_shrine_of_birds") then
        boosts["tepok"] = (boosts["tepok"] or 0) + 60
    end
    if region_has_building(region, "obsidian_special_lzd_ssildra_tor_mirror_pool_of_tepok") then
        boosts["tepok"] = (boosts["tepok"] or 0) + 120
    end
    if region_has_building(region, "wh2_main_special_tlaxtlan_temple_of_the_eclipse") then
        boosts["tlazcotl"] = (boosts["tlazcotl"] or 0) + 120
    end
    if region_has_building(region, "wh2_main_special_ziggurat_of_dawn_beacon_lzd") then
        boosts["chotec"] = (boosts["chotec"] or 0) + 120
    end

    local faction_key = ""
    if faction and not (faction.is_null_interface and faction:is_null_interface()) then
        pcall(function() faction_key = faction:name() end)
    end
    if faction_key == "wh2_dlc12_lzd_cult_of_sotek" then

        if region_has_building(region, "wh2_main_lzd_worship_sotek_4") then
            boosts["sotek"] = (boosts["sotek"] or 0) + 90
        elseif region_has_building(region, "wh2_main_lzd_worship_sotek_3") then
            boosts["sotek"] = (boosts["sotek"] or 0) + 60
        elseif region_has_building(region, "wh2_main_lzd_worship_sotek_2") then
            boosts["sotek"] = (boosts["sotek"] or 0) + 36
        elseif region_has_building(region, "wh2_main_lzd_worship_sotek_1") then
            boosts["sotek"] = (boosts["sotek"] or 0) + 18
        end
    end
    return boosts
end
local function get_province_variant(unit_key, faction, region)
    local pool = province_replacement_pools[unit_key]
    if not pool or #pool == 0 then return nil end
    local faction_key = faction and faction:name() or ""
    local preferred_suffix = faction_preference[faction_key]
    local region_boosts = get_region_preference_boosts(region, unit_key, faction)
    local bundle_boosts = get_faction_bundle_preference_boosts(faction)
    local weights = {}
    local total = 0
    local baseline = 100
    for _, variant in ipairs(pool) do
        local suffix = string.match(variant, "_(%w+)$")
        local w = baseline
        if preferred_suffix and suffix == preferred_suffix then
            w = w + 200
        end
        if suffix and region_boosts[suffix] then
            w = w + region_boosts[suffix]
        end
        if suffix and bundle_boosts[suffix] then
            w = w + bundle_boosts[suffix]
        end
        weights[#weights + 1] = { variant = variant, w = w }
        total = total + w
    end
    local roll = cm:random_number(total)
    local acc = 0
    for _, entry in ipairs(weights) do
        acc = acc + entry.w
        if roll <= acc then
            return entry.variant
        end
    end
    return pool[1]
end

function obsidian_shared_pool_count(province_key, base_key)
    if not province_key or not base_key then return 0 end
    local counts = pool_counts[province_key]
    if not counts then return 0 end
    local n = counts[base_key] or 0
    local pool = province_replacement_pools[base_key]
    if pool then
        for _, vkey in ipairs(pool) do
            n = n + (counts[vkey] or 0)
        end
    end
    return n
end
function obsidian_clamp_variant_caps_in_region(region)
    if not region or (region.is_null_interface and region:is_null_interface()) then return end
    if not VARIANT_TO_BASE then return end
    local province_key = get_owner_province_key(region)
    if not province_key then
        province_key = get_province_key(region)
    end
    if not province_key or not pool_counts[province_key] then return end
    local faction_key = ""
    pcall(function()
        local f = region:owning_faction()
        if f and not (f.is_null_interface and f:is_null_interface()) and not f:is_dead() then
            faction_key = f:name()
        end
    end)
    if faction_key == "" then return end
    last_max[province_key] = last_max[province_key] or {}
    unit_meta[province_key] = unit_meta[province_key] or {}
    for unit_key, current in pairs(pool_counts[province_key]) do
        if VARIANT_TO_BASE[unit_key] then
            if current < 0 then current = 0 end
            pool_counts[province_key][unit_key] = current
            last_max[province_key][unit_key] = 1
            local meta = unit_meta[province_key][unit_key]
            if not meta then
                meta = {
                    chance = 0, stored_chance = 0, max_per_turn = 0,
                    pool = "obsidian_spawning_province_pool",
                    merc = MERC_GROUP[unit_key] or unit_key,
                    active = false, stored_max = 1,
                    is_variant = true, base_key = VARIANT_TO_BASE[unit_key],
                }
                unit_meta[province_key][unit_key] = meta
            else
                meta.stored_max = 1
                meta.chance = 0
                meta.stored_chance = 0
                meta.max_per_turn = 0
                meta.active = false
                meta.is_variant = true
            end
            local merc = meta.merc or MERC_GROUP[unit_key] or unit_key
            pcall(function()
                cm:add_unit_to_province_mercenary_pool(
                    region, unit_key, "obsidian_spawning_province_pool", current, 0, 1, 0,
                    faction_key, "", "", false, merc
                )
            end)
        end
    end
end

function obsidian_clamp_all_variant_caps()
    if not VARIANT_TO_BASE then return end
    local ok, region_list = pcall(function() return cm:model():world():region_manager():region_list() end)
    if not ok or not region_list then return end
    local seen = {}
    for i = 0, region_list:num_items() - 1 do
        local region = region_list:item_at(i)
        local pk = nil
        pcall(function() pk = get_owner_province_key(region) or get_province_key(region) end)
        if pk and pool_counts[pk] and not seen[pk] then
            seen[pk] = true
            local okf, fac = pcall(function() return region:owning_faction() end)
            if okf and fac and not (fac.is_null_interface and fac:is_null_interface())
                and not fac:is_dead() and fac:culture() == "wh2_main_lzd_lizardmen" then
                obsidian_clamp_variant_caps_in_region(region)
            end
        end
    end
end

function obsidian_register_pool_unit(region, unit_key, current, chance, max_units, max_per_turn, merc)
    if not region or not unit_key then return end
    local faction_key = ""
    pcall(function()
        local f = region:owning_faction()
        if f and not (f.is_null_interface and f:is_null_interface()) and not f:is_dead() then
            faction_key = f:name()
        end
    end)
    if faction_key == "" then return end
    pcall(function()
        cm:add_unit_to_province_mercenary_pool(
            region, unit_key, "obsidian_spawning_province_pool", current, chance, max_units, max_per_turn,
            faction_key, "", "", false, merc or unit_key
        )
    end)
end
function obsidian_add_spawned_unit(province_key, region, base_key, faction, allow_over_cap, force_base)
    if not province_key or not region or not base_key then return nil end
    pool_counts[province_key] = pool_counts[province_key] or {}
    last_max[province_key] = last_max[province_key] or {}
    unit_meta[province_key] = unit_meta[province_key] or {}
    local max_units = last_max[province_key][base_key]
    if not max_units and unit_meta[province_key][base_key] then
        max_units = unit_meta[province_key][base_key].stored_max
    end
    max_units = max_units or 0
    local shared = obsidian_shared_pool_count(province_key, base_key)
    if not allow_over_cap and max_units > 0 and shared >= max_units then
        return nil
    end
    local chosen = base_key
    if not force_base and province_replacement_pools[base_key] then
        local vchance = get_variant_chance(faction, region, base_key)
        if cm:random_number(100) <= vchance then
            local v = get_province_variant(base_key, faction, region)
            if v then
                chosen = v
            end
        end
    end
    local new_count = (pool_counts[province_key][chosen] or 0) + 1
    pool_counts[province_key][chosen] = new_count
    local is_variant = (chosen ~= base_key)
    local merc = MERC_GROUP[chosen] or chosen
    -- Shared soft-cap is the base unit max. Engine max_per_turn is always 0 so only
    -- this script adds units (engine would ignore variant counts otherwise).
    local shared_max = last_max[province_key][base_key] or max_units or 0
    if shared_max < 1 then shared_max = math.max(new_count, 1) end
    local chance_ui = 0
    local meta = unit_meta[province_key][base_key]
    if meta and meta.active then
        chance_ui = meta.chance or meta.stored_chance or 0
    end
    if is_variant then
        -- UI: marks always max 1 (e.g. 2/1 if two of the same mark). Shared soft-cap is script-only.
        local variant_max = 1
        if not unit_meta[province_key][chosen] then
            unit_meta[province_key][chosen] = {
                chance = 0,
                stored_chance = 0,
                max_per_turn = 0,
                pool = "obsidian_spawning_province_pool",
                merc = merc,
                active = false,
                stored_max = variant_max,
                is_variant = true,
                base_key = base_key,
            }
        else
            unit_meta[province_key][chosen].stored_max = variant_max
        end
        last_max[province_key][chosen] = variant_max
        obsidian_register_pool_unit(region, chosen, new_count, 0, 1, 0, merc)
        local base_current = pool_counts[province_key][base_key] or 0
        local base_max = last_max[province_key][base_key] or shared_max
        obsidian_register_pool_unit(region, base_key, base_current, chance_ui, base_max, 0, MERC_GROUP[base_key] or base_key)
        -- Effects can bump capacity after register; force 1 again shortly after
        cm:callback(function()
            obsidian_clamp_variant_caps_in_region(region)
        end, 0.2)
        cm:callback(function()
            obsidian_clamp_variant_caps_in_region(region)
        end, 1.0)
    else
        if shared_max < new_count then shared_max = new_count end
        last_max[province_key][base_key] = last_max[province_key][base_key] or shared_max
        if last_max[province_key][base_key] < shared_max then
            last_max[province_key][base_key] = shared_max
        end
        obsidian_register_pool_unit(region, chosen, new_count, chance_ui, last_max[province_key][base_key], 0, merc)
    end
    return chosen
end
core:add_listener(
    "ObsidianUnitTrainedPoolTrack",
    "UnitTrained",
    function(context)
        local unit = context:unit()
        if not unit then return false end
        local key = unit:unit_key()
        return province_unit_keys[key] or VARIANT_TO_BASE[key]
    end,
    function(context)
        local unit = context:unit()
        local force = unit:military_force()
        if not force or force:is_null_interface() then return end
        local general = force:general_character()
        if not general or general:is_null_interface() or not general:has_region() then return end
        local region = general:region()
        local province_key = get_owner_province_key(region)
        if not province_key then return end
        local unit_key = unit:unit_key()
        if pool_counts[province_key] and pool_counts[province_key][unit_key] ~= nil then
            pool_counts[province_key][unit_key] = math.max(0, pool_counts[province_key][unit_key] - 1)
        end
    end,
    true
)
local function process_unowned_provinces()
    local region_list = cm:model():world():region_manager():region_list()
    local checked = {}
    for i = 0, region_list:num_items() - 1 do
        local region = region_list:item_at(i)
        local province_key = get_province_key(region)
        if province_key and not checked[province_key] then
            checked[province_key] = true
            local regions = get_regions_in_province(region)
            if province_has_lizardmen_owner(regions) then
                unowned_turns[province_key] = 0
            else
                unowned_turns[province_key] = (unowned_turns[province_key] or 0) + 1
                if unowned_turns[province_key] >= REFRESH_AFTER_TURNS then
                    initialised_units[province_key] = nil
                    pool_counts[province_key] = nil
                    last_max[province_key] = nil
                    unit_meta[province_key] = nil
                    special_grant_counts[province_key] = nil
                    unowned_turns[province_key] = 0
                end
            end
        end
    end
end
local POOL_ACCESS_MODE = 5
local pool_access_mode_saved = 0
local function run_world_initialisation(force)
    if not force and obsidian_lzd_pools == 1 then return end
    out("Obsidian: world pool registration (force=" .. tostring(force and true or false) .. ")")
    local region_list = cm:model():world():region_manager():region_list()
    local processed = {}
    local ai_regions = {}
    local human_regions = {}
    for r = 0, region_list:num_items() - 1 do
        local region = region_list:item_at(r)
        local prov_key = get_province_key(region)
        if prov_key and not processed[prov_key] then
            local ok, fac = pcall(function() return region:owning_faction() end)
            if ok and fac and not (fac.is_null_interface and fac:is_null_interface()) and not fac:is_dead() then
                local ok_c, culture = pcall(function() return fac:culture() end)
                if ok_c and culture == "wh2_main_lzd_lizardmen" then
                    processed[prov_key] = true
                    local ok_h, human = pcall(function() return fac:is_human() end)
                    if ok_h and human then
                        table.insert(human_regions, region)
                    else
                        table.insert(ai_regions, region)
                    end
                end
            end
        end
    end
    for _, region in ipairs(ai_regions) do
        update_province_pool(region)
    end
    for _, region in ipairs(human_regions) do
        update_province_pool(region)
    end
    out("Obsidian: world pool registration done, ai=" .. tostring(#ai_regions) .. " human=" .. tostring(#human_regions))
    obsidian_lzd_pools = 1
    pool_access_mode_saved = POOL_ACCESS_MODE
end
cm:add_first_tick_callback(function()
    cm:callback(function()
        local force = (pool_access_mode_saved ~= POOL_ACCESS_MODE)
        run_world_initialisation(force)
    end, 2.0)
    cm:callback(function()
        -- [MP SYNC PATCH] Refresh pools for ALL human Lizardmen factions identically on every client
        -- instead of gating a model-mutating update_province_pool() call on cm:get_local_faction(true).
        local all_factions = cm:model():world():faction_list()
        for fi = 0, all_factions:num_items() - 1 do
            local fac = all_factions:item_at(fi)
            if fac and not (fac.is_null_interface and fac:is_null_interface())
               and fac:is_human() and fac:culture() == "wh2_main_lzd_lizardmen" then
                local fname = "?"
                pcall(function() fname = fac:name() end)
                out("Obsidian: player pool refresh faction=" .. tostring(fname))
                local region_list = fac:region_list()
                local processed = {}
                for i = 0, region_list:num_items() - 1 do
                    local region = region_list:item_at(i)
                    local prov_key = get_province_key(region)
                    if prov_key and not processed[prov_key] then
                        processed[prov_key] = true
                        local rname = "?"
                        pcall(function() rname = region:name() end)
                        out("Obsidian: updating player province " .. tostring(prov_key) .. " region=" .. tostring(rname))
                        update_province_pool(region)
                    end
                end
                out("Obsidian: player pool refresh done, provinces=" .. tostring((function()
                    local n = 0
                    for _ in pairs(processed) do n = n + 1 end
                    return n
                end)()))
            end
        end
    end, 4.0)
end)
cm:add_faction_turn_start_listener_by_culture(
    "obsidian_lzd_first_turn_refresh",
    "wh2_main_lzd_lizardmen",
    function(context)
        local faction = context:faction()
        local fname = faction:name()
        if faction_first_turn_done[fname] then return end
        faction_first_turn_done[fname] = true
        cm:callback(function()
            if faction:is_null_interface() or faction:is_dead() then return end
            local region_list = faction:region_list()
            local processed = {}
            for i = 0, region_list:num_items() - 1 do
                local region = region_list:item_at(i)
                local prov_key = get_province_key(region)
                if prov_key and not processed[prov_key] then
                    processed[prov_key] = true
                    local owner_pk = get_owner_province_key(region)
                    if owner_pk and unit_meta[owner_pk] then
                    else
                        if owner_pk then meta_once_init[owner_pk] = nil end
                        update_province_pool(region)
                    end
                end
            end
            obsidian_lzd_pools = 1
            if faction:is_human() then
                out("Obsidian: human first-turn pool refresh done for " .. tostring(fname))
            end
        end, 2.0)
    end,
    true
)
cm:add_faction_turn_start_listener_by_culture(
    "obsidian_lzd_replenish",
    "wh2_main_lzd_lizardmen",
    function(context)
        local faction = context:faction()
        if not faction or faction:is_null_interface() or faction:is_dead() then return end
        pcall(function()
            local region_list = faction:region_list()
            local processed = {}
            for i = 0, region_list:num_items() - 1 do
                local region = region_list:item_at(i)
                if region and not (region.is_null_interface and region:is_null_interface()) then
                    local prov_key = get_province_key(region)
                    if prov_key and not processed[prov_key] then
                        processed[prov_key] = true
                        replenish_province(region)
                    end
                end
            end
        end)
    end,
    true
)
cm:add_faction_turn_start_listener_by_culture(
    "obsidian_unowned_province_check",
    "wh2_main_lzd_lizardmen",
    function(context)
        local faction = context:faction()
        if not faction or faction:is_null_interface() or not faction:is_human() then return end
        pcall(process_unowned_provinces)
    end,
    true
)
cm:add_faction_turn_start_listener_by_culture(
    "obsidian_lzd_human_last_register",
    "wh2_main_lzd_lizardmen",
    function(context)
        local faction = context:faction()
        if not faction or faction:is_null_interface() or not faction:is_human() then return end
        cm:callback(function()
            if faction:is_null_interface() or faction:is_dead() then return end
            local region_list = faction:region_list()
            local processed = {}
            for i = 0, region_list:num_items() - 1 do
                local region = region_list:item_at(i)
                local prov_key = get_province_key(region)
                if prov_key and not processed[prov_key] then
                    processed[prov_key] = true
                    update_province_pool(region)
                end
            end
        end, 1.0)
    end,
    true
)
cm:add_faction_turn_start_listener_by_culture(
    "obsidian_lzd_variant_cap_clamp",
    "wh2_main_lzd_lizardmen",
    function(context)
        local faction = context:faction()
        if not faction or faction:is_null_interface() then return end
        -- Capacity effects apply on turn start after script; re-clamp marks to max 1 after that.
        cm:callback(function()
            pcall(obsidian_clamp_all_variant_caps)
        end, 0.5)
        cm:callback(function()
            pcall(obsidian_clamp_all_variant_caps)
        end, 2.0)
    end,
    true
)
core:add_listener(
    "ObsidianBuildingCompleted",
    "BuildingCompleted",
    function(context)
        local building = context:building()
        return building and RELEVANT_BUILDINGS[building:name()]
    end,
    function(context)
        pcall(function()
            local region = context:building():region()
            local pk = get_owner_province_key(region)
            if pk then meta_once_init[pk] = nil end
            update_province_pool(region)
        end)
    end,
    true
)
core:add_listener(
    "ObsidianBuildingDestroyed",
    "BuildingDestroyed",
    function(context)
        local building = context:building()
        return building and RELEVANT_BUILDINGS[building:name()]
    end,
    function(context)
        local region = context:building():region()
        cm:callback(function()
            update_province_pool(region)
        end, 0.1)
    end,
    true
)
core:add_listener(
    "ObsidianRegionFactionChange",
    "RegionFactionChangeEvent",
    function(context)
        local region = context:region()
        if not region then return false end
        local success, faction = pcall(function() return region:owning_faction() end)
        return success and faction and not (faction.is_null_interface and faction:is_null_interface())
               and faction:culture() == "wh2_main_lzd_lizardmen"
    end,
    function(context)
        local region = context:region()
        pcall(function()
            local pk = get_owner_province_key(region)
            if pk then meta_once_init[pk] = nil end
            local bare = get_province_key(region)
            invalidate_province_regions_cache(bare)
        end)
        cm:callback(function()
            if region and not (region.is_null_interface and region:is_null_interface()) then
                update_province_pool(region)
            end
        end, 0.25)
    end,
    true
)
core:add_listener(
    "ObsidianTechPoolRefresh",
    "ResearchCompleted",
    function(context)
        local faction = context:faction()
        if not faction or faction:culture() ~= "wh2_main_lzd_lizardmen" then
            return false
        end
        local tech = context:technology()
        return tech and RELEVANT_TECHS[tech]
    end,
    function(context)
        local faction = context:faction()
        local region_list = faction:region_list()
        local processed = {}
        for i = 0, region_list:num_items() - 1 do
            local region = region_list:item_at(i)
            local prov_key = get_province_key(region)
            if prov_key and not processed[prov_key] then
                processed[prov_key] = true
                update_province_pool(region)
            end
        end
    end,
    true
)
local function character_in_owned_territory(character)
    if not character or (character.is_null_interface and character:is_null_interface()) then
        return false
    end
    local ok, region = pcall(function() return character:region() end)
    if not ok or not region or (region.is_null_interface and region:is_null_interface()) then
        return false
    end
    local ok_f, owner = pcall(function() return region:owning_faction() end)
    if not ok_f or not owner or (owner.is_null_interface and owner:is_null_interface()) then
        return false
    end
    local ok_c, char_fac = pcall(function() return character:faction() end)
    if not ok_c or not char_fac or (char_fac.is_null_interface and char_fac:is_null_interface()) then
        return false
    end
    return owner:name() == char_fac:name()
end
local function character_is_army_general(character)
    if not character or (character.is_null_interface and character:is_null_interface()) then
        return false
    end
    local ok_e, embedded = pcall(function() return character:is_embedded_in_military_force() end)
    if ok_e and embedded then return false end
    local ok_c, is_gen = pcall(function()
        if cm.char_is_general then
            return cm:char_is_general(character)
        end
        return nil
    end)
    if ok_c and is_gen == true then return true end
    local ok_t, ctype = pcall(function() return character:character_type_key() end)
    if not ok_t or ctype ~= "general" then return false end
    local ok_m, has_mf = pcall(function() return character:has_military_force() end)
    return ok_m and has_mf and true or false
end
local function find_uicomponent_by_name(parent, name, depth)
    if not parent or depth < 0 then return nil end
    local ok, n = pcall(function() return parent:Id() end)
    if ok and n == name then return parent end
    local ok_c, count = pcall(function() return parent:ChildCount() end)
    if not ok_c or not count then return nil end
    for i = 0, count - 1 do
        local ok_ch, child = pcall(function() return UIComponent(parent:Find(i)) end)
        if ok_ch and child then
            local found = find_uicomponent_by_name(child, name, depth - 1)
            if found then return found end
        end
    end
    return nil
end
local function set_merc_hire_button_visible(allowed)
    local root = core:get_ui_root()
    if not root then return end
    local button = find_uicomponent_by_name(root, "button_mercenary_recruit_raise_dead", 12)
    if not button then return end
    pcall(function()
        button:SetVisible(allowed)
    end)
end
local function refresh_merc_hire_button_for_character(character)
    if not character or (character.is_null_interface and character:is_null_interface()) then
        return
    end
    local ok_f, fac = pcall(function() return character:faction() end)
    if not ok_f or not fac or not fac:is_human() then return end
    if fac:culture() ~= "wh2_main_lzd_lizardmen" then return end
    if not character_is_army_general(character) then
        return
    end
    set_merc_hire_button_visible(character_in_owned_territory(character))
end
core:add_listener(
    "ObsidianMercButton_CharacterSelected",
    "CharacterSelected",
    function(context)
        local character = context:character()
        if not character or (character.is_null_interface and character:is_null_interface()) then return false end
        local ok, fac = pcall(function() return character:faction() end)
        if not ok or not fac or (fac.is_null_interface and fac:is_null_interface()) then return false end
        if not (fac:is_human() and fac:culture() == "wh2_main_lzd_lizardmen") then return false end
        return character_is_army_general(character)
    end,
    function(context)
        local character = context:character()
        cm:callback(function()
            refresh_merc_hire_button_for_character(character)
        end, 0.15)
    end,
    true
)
core:add_listener(
    "ObsidianMercButton_FinishedMoving",
    "CharacterFinishedMovingEvent",
    function(context)
        local character = context:character()
        if not character or (character.is_null_interface and character:is_null_interface()) then return false end
        local ok, fac = pcall(function() return character:faction() end)
        if not ok or not fac or (fac.is_null_interface and fac:is_null_interface()) then return false end
        if not (fac:is_human() and fac:culture() == "wh2_main_lzd_lizardmen") then return false end
        return character_is_army_general(character)
    end,
    function(context)
        local character = context:character()
        cm:callback(function()
            refresh_merc_hire_button_for_character(character)
        end, 0.1)
    end,
    true
)
core:add_listener(
    "ObsidianMercButton_PanelOpened",
    "PanelOpenedCampaign",
    function(context)
        return context.string == "units_panel" or context.string == "recruitment_options"
    end,
    function(context)
        cm:callback(function()
            local fac = cm:get_local_faction(true)
            if not fac or fac:is_null_interface() then return end
            local char = nil
            pcall(function()
                if cm.get_campaign_ui_manager then
                    local uim = cm:get_campaign_ui_manager()
                    if uim and uim.get_char_selected then
                        local cqi = uim:get_char_selected()
                        if cqi and cqi ~= "" then
                            char = cm:get_character_by_cqi(tonumber(cqi) or cqi)
                        end
                    end
                end
            end)
            if not char then
                pcall(function() char = fac:faction_leader() end)
            end
            if char and character_is_army_general(char) then
                refresh_merc_hire_button_for_character(char)
            end
        end, 0.15)
    end,
    true
)
cm:add_saving_game_callback(function(context)
    cm:save_named_value("obsidian_warband_pools", obsidian_lzd_pools, context)
    cm:save_named_value("ObsidianInitialisedUnits", initialised_units, context)
    cm:save_named_value("ObsidianPoolCounts", pool_counts, context)
    cm:save_named_value("ObsidianLastMax", last_max, context)
    cm:save_named_value("ObsidianUnitMeta", unit_meta, context)
    cm:save_named_value("ObsidianUnownedTurns", unowned_turns, context)
    cm:save_named_value("ObsidianFactionFirstTurn", faction_first_turn_done, context)
    cm:save_named_value("ObsidianPoolAccessMode", pool_access_mode_saved, context)
    cm:save_named_value("ObsidianSpecialGrants", special_grant_counts, context)
end)
cm:add_loading_game_callback(function(context)
    obsidian_lzd_pools      = cm:load_named_value("obsidian_warband_pools", 0, context)
    initialised_units       = cm:load_named_value("ObsidianInitialisedUnits", {}, context)
    pool_counts             = cm:load_named_value("ObsidianPoolCounts", {}, context)
    last_max                = cm:load_named_value("ObsidianLastMax", {}, context)
    unit_meta               = cm:load_named_value("ObsidianUnitMeta", {}, context)
    unowned_turns           = cm:load_named_value("ObsidianUnownedTurns", {}, context)
    faction_first_turn_done = cm:load_named_value("ObsidianFactionFirstTurn", {}, context)
    pool_access_mode_saved  = cm:load_named_value("ObsidianPoolAccessMode", 0, context)
    special_grant_counts   = cm:load_named_value("ObsidianSpecialGrants", {}, context)
end)
