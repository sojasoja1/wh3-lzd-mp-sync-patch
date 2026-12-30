local rhox_fossile_events_cooldown = {}
local rhox_fossil_max_event_cooldown = 10
UNITS_EXCAVATED = {}

local enemy_to_kill = {}

rhox_fossil_character_fm_cqi_option = {}

RHOX_FOSSIL_CHECK_TABLE = {}

local units_excavated_template = {
	calm_nuatl = false,
	calm_arceopteryx = false,
	calm_ornisornis = false,
	calm_colossodon = false,
	calm_culchan = false,
	calm_culchan_cav = false,
	calm_pachy = false,
	calm_vulture = false,
	calm_ictlamimus = false,
	calm_cerapod = false,
	calm_parasaur = false,
	calm_parasaur_feral = false,
	calm_croc = false,
	calm_terror_bird = false,
	calm_xholadocus = false,
	calm_dilophiraptor = false,
	calm_cherupins = false,
	calm_feral_cherupins = false,
	calm_pleuridon = false,
	calm_rodan = false,
	calm_croc_cav = false,
	calm_stegasaur = false,
	calm_ankylosaur = false,
	calm_stegasaur_artillery = false,
	calm_ankylosaur_artillery = false,
	calm_cerapod_riders = false,
	calm_allosaur = false,
	calm_allosaur_riders = false,
	calm_rex = false,               --extra reward
	calm_quatzelotus = false,       --extra reward
	calm_thunder_lizard = false,    --extra reward
	calm_custodian = false, --extra reward
	calm_pirhajara = false,         --everywhere
	calm_spitter_proto = false,
	calm_feral_proto = false,
	calm_armoured_proto = false,
	calm_shield_proto = false,
}


RHOX_FOSSIL_REGION_TO_REWARD = {
	["wh3_main_combi_region_great_turtle_isle"]     = {
		["calm_feral_cherupins"] = 1,
		["calm_stegasaur"] = 2,
		["calm_cherupins"] = 3,
		["calm_stegasaur_artillery"] = 4
	},
	["wh3_main_combi_region_montenas"]              = {
		["calm_pachy"] = 1,
		["calm_ankylosaur"] = 2,
		["calm_colossodon"] = 3,
		["calm_ankylosaur_artillery"] = 4
	},
	["wh3_main_combi_region_great_desert_of_araby"] = {
		["calm_culchan"] = 1,
		["calm_culchan_cav"] = 2,
		["calm_vulture"] = 3,
		["calm_terror_bird"] = 4
	},
	["wh3_main_combi_region_lost_plateau"]          = {
		["calm_cerapod"] = 1,
		["calm_cerapod_riders"] = 2,
		["calm_dilophiraptor"] = 3,
		["calm_rodan"] = 4
	},
	["wh3_main_combi_region_dragon_fang_mount"]     = {
		["calm_nuatl"] = 1,
		["calm_allosaur"] = 2,
		["calm_allosaur_riders"] = 3,
		["calm_pleuridon"] = 4
	},
	["wh3_main_combi_region_jungles_of_chian"]      = {
		["calm_parasaur_feral"] = 1,
		["calm_parasaur"] = 2,
		["calm_ornisornis"] = 3,
		["calm_xholadocus"] = 4
	},
	["wh3_main_combi_region_tower_of_the_sun"]      = {
		["calm_arceopteryx"] = 1,
		["calm_croc"] = 2,
		["calm_croc_cav"] = 3,
		["calm_ictlamimus"] = 4
	},
	["wh3_main_combi_region_itza"]                  = {
		["calm_pirhajara"] = 1,
		["calm_feral_proto"] = 2,
		["calm_armoured_proto"] = 2,
		["calm_shield_proto"] = 2,
		["calm_spitter_proto"] = 2,
		["calm_rex"] = 4,
		["calm_quatzelotus"] = 4,
		["calm_thunder_lizard"] = 4,
		["calm_custodian"] = 4
	}
}



cm:add_first_tick_callback(
	function()
		if cm:model():campaign_name_key() == "cr_combi_expanded" then
			RHOX_FOSSIL_REGION_TO_REWARD["cr_combi_region_tarangnagar"] = {
				["calm_arceopteryx"] = 1,
				["calm_croc"] = 2,
				["calm_croc_cav"] = 3,
				["calm_ictlamimus"] = 4
			}
			RHOX_FOSSIL_REGION_TO_REWARD["wh3_main_combi_region_tower_of_the_sun"] = nil
		end
	end
);


local function rhox_trigger_end_reward(faction, character, region_name, caravan_master)
	--out("Rhox fossil: Inside the end reward function")
	local dino_pool = RHOX_FOSSIL_REGION_TO_REWARD[region_name]
	if not dino_pool then
		out("Rhox fossil: I think you used the wrong region name")
		return; --error, don't do it.
	end

	local amount = faction:pooled_resource_manager():resource("rhox_fossil_egg_temp"):value()
	out("Rhox Fossil: Current Egg count: " .. amount)
	cm:faction_add_pooled_resource(faction:name(), "rhox_fossil_egg_temp", "rhox_fossil_expedition", -100); --remove all the eggs

	out("Rhox Fossil: Your cqi: " .. caravan_master:command_queue_index())
	local level = rhox_fossil_character_fm_cqi_option[caravan_master:command_queue_index()]
	if not level then
		out("Rhox Fossil: This guy didn't have a level applying 0 for him")
	end

	out("Rhox Fossil: Your level: " .. level)
	local payload_builder = cm:create_payload()

	local dino_level = {}

	for dino, value in pairs(dino_pool) do
		dino_level[value] = dino
	end

	if level == 0 then
		local effect_bundle = cm:create_new_custom_effect_bundle("rhox_fossil_field_research")
		effect_bundle:add_effect("wh_main_effect_technology_research_points", "faction_to_faction_own_unseen",
			20 + 5 * amount);
		effect_bundle:set_duration(5)
		payload_builder:effect_bundle_to_faction(effect_bundle)
	elseif level == 1 then
		for i = 1, amount do
			local target
			local dice = cm:random_number(100, 1)
			if i % 4 == 1 then
				target = dino_level[1]
			elseif dice < 20 then
				target = dino_level[2]
			elseif dice < 80 then
				target = dino_level[1]
			else
				target = "calm_pirhajara"
			end

			if not target then
				target = "calm_pirhajara"
			end

			out("Rhox Fossil: Target unit: " .. target)
			UNITS_EXCAVATED[faction:name()][target] = true;
			payload_builder:add_mercenary_to_faction_pool(target, 1)
		end
	elseif level == 2 then
		if not RHOX_FOSSIL_CHECK_TABLE[faction:name()].herd_extraction_places[region_name] then
			RHOX_FOSSIL_CHECK_TABLE[faction:name()].herd_extraction_places[region_name] = true
			RHOX_FOSSIL_CHECK_TABLE[faction:name()].herd_extraction_number = RHOX_FOSSIL_CHECK_TABLE[faction:name()]
			.herd_extraction_number + 1
		end
		for i = 1, amount do
			local target
			local dice = cm:random_number(100, 1)
			if i % 4 == 1 then
				target = dino_level[2]
			elseif dice < 50 then
				target = dino_level[3]
			elseif dice < 80 then
				target = dino_level[2]
			else
				target = dino_level[1]
			end

			if not target then
				target = "calm_pirhajara" --failsafe
			end

			out("Rhox Fossil: Target unit: " .. target)
			UNITS_EXCAVATED[faction:name()][target] = true;
			payload_builder:add_mercenary_to_faction_pool(target, 1)
		end
	elseif level == 3 then
		if not RHOX_FOSSIL_CHECK_TABLE[faction:name()].live_capture_places[region_name] then
			RHOX_FOSSIL_CHECK_TABLE[faction:name()].live_capture_places[region_name] = true
			RHOX_FOSSIL_CHECK_TABLE[faction:name()].live_capture_number = RHOX_FOSSIL_CHECK_TABLE[faction:name()]
			.live_capture_number + 1
		end
		for i = 1, amount do
			local target
			local dice = cm:random_number(100, 1)
			if i % 4 == 1 then
				target = dino_level[3]
			elseif i % 4 == 2 then
					target = dino_level[4]
			elseif dice < 20 then
				target = dino_level[4]
			else
				target = dino_level[3]
			end

			if not target then
				target = "calm_pirhajara" --failsafe
			end

			out("Rhox Fossil: Target unit: " .. target)
			UNITS_EXCAVATED[faction:name()][target] = true;
			payload_builder:add_mercenary_to_faction_pool(target, 1)
		end
	else --failsafe
		for i = 1, amount do
			local target = "calm_pirhajara"

			out("Rhox Fossil: Target unit: " .. target)
			UNITS_EXCAVATED[faction:name()][target] = true;
			payload_builder:add_mercenary_to_faction_pool(target, 1)
		end
	end



	local incident_builder = cm:create_incident_builder("rhox_fossil_expedition_complete")
	incident_builder:add_target(character)
	incident_builder:set_payload(payload_builder)
	cm:launch_custom_incident_from_builder(incident_builder, faction)


	if not RHOX_FOSSIL_CHECK_TABLE[faction:name()].excavated_places[region_name] then
		RHOX_FOSSIL_CHECK_TABLE[faction:name()].excavated_places[region_name] = true
		RHOX_FOSSIL_CHECK_TABLE[faction:name()].excavated_places_number = RHOX_FOSSIL_CHECK_TABLE[faction:name()]
		.excavated_places_number + 1
	end
end


local function rhox_fossil_trigger_innate_dilemma(faction, fm, mf)
	out("Rhox Fossil: going to trigger a dilemma")
	core:remove_listener("rhox_fossil_innate_choice_made")
	core:add_listener(
		"rhox_fossil_innate_choice_made",
		"DilemmaChoiceMadeEvent",
		function(context)
			return context:dilemma() == "rhox_fossil_start"
		end,
		function(context)
			local choice = context:choice();
			rhox_fossil_character_fm_cqi_option[fm:command_queue_index()] = choice
			out("Rhox fossil: CQI: " .. fm:command_queue_index() .. " Choice: " .. choice)
			out("Rhox fossil: value in it: " .. rhox_fossil_character_fm_cqi_option[fm:command_queue_index()])
		end,
		false
	);


	local dilemma_builder = cm:create_dilemma_builder("rhox_fossil_start");
	local payload_builder = cm:create_payload();

	dilemma_builder:add_choice_payload("FIRST", payload_builder);

	dilemma_builder:add_choice_payload("SECOND", payload_builder);

	if fm:character_details():has_skill("lzd_expedition_leader_animal_wrangler") then
		dilemma_builder:add_choice_payload("THIRD", payload_builder);
	end

	if fm:character_details():has_skill("lzd_expedition_leader_animal_tracker") then
		dilemma_builder:add_choice_payload("FOURTH", payload_builder);
	end



	dilemma_builder:add_target("default", mf);
	dilemma_builder:add_target("target_military_1", mf);

	cm:launch_custom_dilemma_from_builder(dilemma_builder, faction);
end


local force_to_faction_name = {
	["rhox_fossil_pestilens"] = "wh2_dlc13_skv_skaven_invasion", --pestilens giving bugs and just using invasion faction
	["rhox_fossil_undead"] = "wh_main_vmp_vampire_counts_qb1",
	["rhox_fossil_chorf"] = "wh3_dlc23_chd_chaos_dwarfs_qb1",
	["rhox_fossil_crusader"] = "wh_main_brt_bretonnia_qb1",
	["rhox_fossil_tomb_raider"] = "wh2_dlc11_emp_empire_dil",
	["rhox_fossil_rex"] = "wh2_dlc11_emp_empire_dil",
	["rhox_fossil_quatzelotus_1"] = "wh3_main_ksl_kislev_qb1",
	["rhox_fossil_quatzelotus_2"] = "wh3_main_ksl_kislev_qb1",
	["rhox_fossil_quatzelotus_3"] = "wh3_main_ogr_ogre_kingdoms_qb1",
	["rhox_fossil_thunder"] = "wh3_main_cth_cathay_qb1",
	["rhox_fossil_geqolo_series"] = "wh2_dlc11_emp_empire_dil",
	["rhox_fossil_qeqolo_ambush"] = "wh2_main_lzd_lizardmen_qb1",
	["rhox_fossil_greenskin"] = "wh2_dlc13_grn_greenskins_invasion",
	["rhox_fossil_dark_elf"] = "wh2_main_def_dark_elves_qb1",
	["rhox_fossil_high_elf"] = "wh2_main_hef_high_elves_qb1",
	["rhox_fossil_wood_elf"] = "wh_dlc05_wef_wood_elves_qb1",
}


local function rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
	local random_units = {
		"calm_culchan_cav",
		"calm_parasaur",
		"calm_croc",
		"calm_cerapod_riders",
		"calm_cherupins",
		"calm_ornisornis",
		"calm_colossodon",
		"calm_allosaur",
		"calm_dilophiraptor",
		"calm_culchan_cav",
		"calm_parasaur",
		"calm_cerapod_riders"
	}

    local random_agent_unit = {
		"wh2_main_lzd_cha_skink_chief_1",
		"wh2_main_lzd_cha_saurus_scar_veteran_1",
		"wh2_dlc17_lzd_cha_skink_oracle_troglodon_0"
	}
	local index = cm:random_number(5, 1)
	    if index == 1 then    --moeny
        payload_builder:treasury_adjustment(2000);
    elseif index == 2 or index == 3 then --egg
        payload_builder:faction_pooled_resource_transaction("rhox_fossil_egg_temp", "rhox_fossil_expedition", 2, false)
    elseif index == 4 then --units
        payload_builder:add_unit(caravan_handle:caravan_force(), random_units[cm:random_number(#random_units, 1)], 1, 0);
    else                  --hero (just unit not the agent)
        payload_builder:add_unit(caravan_handle:caravan_force(), random_agent_unit[cm:random_number(#random_agent_unit, 1)], 1, 0);
    end
end


--Events

local rhox_fossil_rex_probability = 70
local rhox_fossil_quatzelotus_probability = 70
local rhox_fossil_thunder_probability = 70
local rhox_fossil_geqolo_probability = 70

local rhox_fossil_geqolo_small_ones_probability = 3

--[[
rhox_fossil_rex_probability = 2000
rhox_fossil_quatzelotus_probability = 2000
rhox_fossil_thunder_probability = 2000
rhox_fossil_geqolo_probability = 2000
]]
local event_table = {
	["InterventionBattleA"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "InterventionBattleA" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = math.floor(bandit_threat / 20) + 3;
		--local probability = math.floor(bandit_threat/20) +300;

		local caravan_faction = world_conditions["faction"];
		if enemy_faction:name() == caravan_faction:name() then
			probability = 0;
		end;

		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_intervention_battle_a"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end


		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("InterventionBattleA action called")
			local dilemma_name = "rhox_fossil_intervention_battle_a";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);


			local is_ambush = false;
			local bonus_value = caravan_handle:caravan_master():character_details():character():bonus_values()
			:scripted_value("rhox_fossil_ambush_bonus", "value");
			if cm:model():random_percent(35 + bonus_value) then
				is_ambush = true
			end
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "ib_a",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				is_ambush,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			payload_builder:clear()
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },

	["InterventionBattleB"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "InterventionBattleB" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = math.floor(bandit_threat / 20) + 3;
		--probability = 8000

		local caravan_faction = world_conditions["faction"];
		if enemy_faction:name() == caravan_faction:name() then
			probability = 0;
		end;

		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_intervention_battle_b"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("InterventionBattleB action called")
			local dilemma_name = "rhox_fossil_intervention_battle_b";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = false;
			local bonus_value = caravan_handle:caravan_master():character_details():character():bonus_values()
			:scripted_value("rhox_fossil_ambush_bonus", "value");
			if cm:model():random_percent(35 + bonus_value) then
				is_ambush = true
			end
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "ib_b",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				is_ambush,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			payload_builder:clear()
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },

	["InterventionBattleC"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "InterventionBattleC" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = math.floor(bandit_threat / 20) + 3;
		--local probability = math.floor(bandit_threat/20) +300;

		local caravan_faction = world_conditions["faction"];
		if enemy_faction:name() == caravan_faction:name() then
			probability = 0;
		end;

		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_intervention_battle_c"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("InterventionBattleC action called")
			local dilemma_name = "rhox_fossil_intervention_battle_c";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = false;
			local bonus_value = caravan_handle:caravan_master():character_details():character():bonus_values()
			:scripted_value("rhox_fossil_ambush_bonus", "value");
			if cm:model():random_percent(35 + bonus_value) then
				is_ambush = true
			end
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "ib_c",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				is_ambush,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			payload_builder:clear()
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },

	["InterventionBattleD"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "InterventionBattleD" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = math.floor(bandit_threat / 20) + 3;
		--local probability = math.floor(bandit_threat/20) +300;

		local caravan_faction = world_conditions["faction"];
		if enemy_faction:name() == caravan_faction:name() then
			probability = 0;
		end;

		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_intervention_battle_d"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("InterventionBattleD action called")
			local dilemma_name = "rhox_fossil_intervention_battle_d";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = false;
			local bonus_value = caravan_handle:caravan_master():character_details():character():bonus_values()
			:scripted_value("rhox_fossil_ambush_bonus", "value");
			if cm:model():random_percent(35 + bonus_value) then
				is_ambush = true
			end
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "ib_d",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				is_ambush,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			payload_builder:clear()
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },

	["InterventionBattleE"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "InterventionBattleE" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = math.floor(bandit_threat / 20) + 3;
		--probability = 8000

		local caravan_faction = world_conditions["faction"];
		if enemy_faction:name() == caravan_faction:name() then
			probability = 0;
		end;

		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_intervention_battle_e"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("InterventionBattleE action called")
			local dilemma_name = "rhox_fossil_intervention_battle_e";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = false;
			local bonus_value = caravan_handle:caravan_master():character_details():character():bonus_values()
			:scripted_value("rhox_fossil_ambush_bonus", "value");
			if cm:model():random_percent(35 + bonus_value) then
				is_ambush = true
			end
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "ib_e",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				is_ambush,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			payload_builder:clear()
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },

	["InterventionBattleF"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "InterventionBattleF" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = math.floor(bandit_threat / 20) + 3;
		--probability = 3000 --temp

		local caravan_faction = world_conditions["faction"];
		if enemy_faction:name() == caravan_faction:name() then
			probability = 0;
		end;

		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_intervention_battle_f"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("InterventionBattleF action called")
			local dilemma_name = "rhox_fossil_intervention_battle_f";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = false;
			local bonus_value = caravan_handle:caravan_master():character_details():character():bonus_values()
			:scripted_value("rhox_fossil_ambush_bonus", "value");
			if cm:model():random_percent(35 + bonus_value) then
				is_ambush = true
			end
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "ib_f",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				is_ambush,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			payload_builder:clear()
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },
	["InterventionBattleG"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "InterventionBattleG" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = math.floor(bandit_threat / 20) + 3;
		--probability = 3000 --temp

		local caravan_faction = world_conditions["faction"];
		if enemy_faction:name() == caravan_faction:name() then
			probability = 0;
		end;

		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_intervention_battle_g"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("InterventionBattleG action called")
			local dilemma_name = "rhox_fossil_intervention_battle_g";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = false;
			local bonus_value = caravan_handle:caravan_master():character_details():character():bonus_values()
			:scripted_value("rhox_fossil_ambush_bonus", "value");
			if cm:model():random_percent(35 + bonus_value) then
				is_ambush = true
			end
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "ib_g",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				is_ambush,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			payload_builder:clear()
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },
	["InterventionBattleH"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "InterventionBattleH" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = math.floor(bandit_threat / 20) + 3;
		--probability = 3000 --temp

		local caravan_faction = world_conditions["faction"];
		if enemy_faction:name() == caravan_faction:name() then
			probability = 0;
		end;

		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_intervention_battle_h"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("InterventionBattleH action called")
			local dilemma_name = "rhox_fossil_intervention_battle_h";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = false;
			local bonus_value = caravan_handle:caravan_master():character_details():character():bonus_values()
			:scripted_value("rhox_fossil_ambush_bonus", "value");
			if cm:model():random_percent(35 + bonus_value) then
				is_ambush = true
			end
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "ib_h",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				is_ambush,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			rhox_fossil_add_intervention_reward(payload_builder, caravan_handle)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			payload_builder:clear()
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },

	["SpecialRexA"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialRexA" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_rex_probability;
		if cm:get_saved_value("rhox_fossil_special_rex_1_complete") == true then
			probability = 0
		end
		
		if event_region:province_name() ~= "wh3_main_combi_province_irrana_mountains" then
			probability = 0
		end

		local faction = world_conditions["faction"];
		if RHOX_FOSSIL_CHECK_TABLE[faction:name()].excavated_places_number < 7 then
			probability = 0 --you need to excavate all seven places at least once to see this event
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialRex1 action called")
			local dilemma_name = "rhox_fossil_rex_1";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "rex",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("rex_1_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialRexB"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialRexB" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_rex_probability;
		
		if event_region:province_name() ~= "wh3_main_combi_province_irrana_mountains" then
			probability = 0
		end
		
		if cm:get_saved_value("rhox_fossil_special_rex_2_complete") == true or cm:get_saved_value("rhox_fossil_special_rex_1_complete") ~= true then --have to pass previous round for it
			probability = 0
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialRex2 action called")
			local dilemma_name = "rhox_fossil_rex_2";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "rex",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				true,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("rex_2_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialRexC"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialRexC" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_rex_probability;
		
		if event_region:province_name() ~= "wh3_main_combi_province_irrana_mountains" then
			probability = 0
		end
		
		
		if cm:get_saved_value("rhox_fossil_special_rex_3_complete") == true or cm:get_saved_value("rhox_fossil_special_rex_2_complete") ~= true then
			probability = 0
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialRex3 action called")
			local dilemma_name = "rhox_fossil_rex_3";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "rex",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			cm:apply_effect_bundle_to_force("rhox_fossil_rex_assist",
				caravan_handle:caravan_force():command_queue_index(), 2)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("rex_3_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialQuatzelotusA"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialQuatzelotusA" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_quatzelotus_probability;
		if cm:get_saved_value("rhox_fossil_special_quatzelotus_1_complete") == true then
			probability = 0
		end
		
		if event_region:province_name() ~= "wh3_main_combi_province_great_desert_of_araby" then
			probability = 0
		end

		local faction = world_conditions["faction"];
		if RHOX_FOSSIL_CHECK_TABLE[faction:name()].herd_extraction_number < 4 then
			probability = 0 --you have to do herd extraction 4 times
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialQuatzelotus1 action called")
			local dilemma_name = "rhox_fossil_quatzelotus_1";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "quatzelotus_1",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("quatzelotus_1_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialQuatzelotusB"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialQuatzelotusB" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_quatzelotus_probability;
		
		if event_region:province_name() ~= "wh3_main_combi_province_great_desert_of_araby" then
			probability = 0
		end
		
		if cm:get_saved_value("rhox_fossil_special_quatzelotus_2_complete") == true or cm:get_saved_value("rhox_fossil_special_quatzelotus_1_complete") ~= true then
			probability = 0
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialQuatzelotus2 action called")
			local dilemma_name = "rhox_fossil_quatzelotus_2";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "quatzelotus_2",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)

			cm:apply_effect_bundle_to_force("rhox_fossil_quatzelotus_assist",
				caravan_handle:caravan_force():command_queue_index(), 2)

			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("quatzelotus_2_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialQuatzelotusC"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialQuatzelotusC" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_quatzelotus_probability;
		
		if event_region:province_name() ~= "wh3_main_combi_province_great_desert_of_araby" then
			probability = 0
		end
		
		if cm:get_saved_value("rhox_fossil_special_quatzelotus_3_complete") == true or cm:get_saved_value("rhox_fossil_special_quatzelotus_2_complete") ~= true then
			probability = 0
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialQuatzelotus3 action called")
			local dilemma_name = "rhox_fossil_quatzelotus_3";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "quatzelotus_3",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("quatzelotus_3_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialThunderA"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialThunderA" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_thunder_probability;
		
		if event_region:province_name() ~= "wh3_main_combi_province_jungles_of_chian" then
			probability = 0
		end
		
		if cm:get_saved_value("rhox_fossil_special_thunder_1_complete") == true then
			probability = 0
		end

		local faction = world_conditions["faction"];
		if RHOX_FOSSIL_CHECK_TABLE[faction:name()].live_capture_number < 3 then
			probability = 0 --you have to do live capture 3 times
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialThunder1 action called")
			local dilemma_name = "rhox_fossil_thunder_1";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "thunder",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("thunder_1_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialThunderB"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialThunderB" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_thunder_probability;
		if event_region:province_name() ~= "wh3_main_combi_province_jungles_of_chian" then
			probability = 0
		end
		
		if cm:get_saved_value("rhox_fossil_special_thunder_2_complete") == true or cm:get_saved_value("rhox_fossil_special_thunder_1_complete") ~= true then
			probability = 0
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialThunder2 action called")
			local dilemma_name = "rhox_fossil_thunder_2";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "thunder",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("thunder_2_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialThunderC"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialThunderC" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_thunder_probability;
		if event_region:province_name() ~= "wh3_main_combi_province_jungles_of_chian" then
			probability = 0
		end
		if cm:get_saved_value("rhox_fossil_special_thunder_3_complete") == true or cm:get_saved_value("rhox_fossil_special_thunder_2_complete") ~= true then
			probability = 0
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialThunder3 action called")
			local dilemma_name = "rhox_fossil_thunder_3";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "thunder",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)

			cm:apply_effect_bundle_to_force("rhox_fossil_thunder_assist",
				caravan_handle:caravan_force():command_queue_index(), 2)

			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("thunder_3_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialGeqoloA"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialGeqoloA" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_geqolo_probability;
		if event_region:province_name() ~= "wh3_main_combi_province_eastern_colonies" and event_region:province_name() ~= "cr_combi_province_lizard_coast" then
			probability = 0
		end
		if cm:get_saved_value("rhox_fossil_special_geqolo_1_complete") == true then
			probability = 0
		end

		local faction = world_conditions["faction"];
		if RHOX_FOSSIL_CHECK_TABLE[faction:name()].ignore_intruder < 4 then
			probability = 0 --you have to do ignore intruder at least 4 times
		end


		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialGeqolo1 action called")
			local dilemma_name = "rhox_fossil_geqolo_1";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "geqolo_series",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("geqolo_1_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialGeqoloB"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialGeqoloB" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_geqolo_probability;
		if event_region:province_name() ~= "wh3_main_combi_province_eastern_colonies" and event_region:province_name() ~= "cr_combi_province_lizard_coast" then
			probability = 0
		end
		if cm:get_saved_value("rhox_fossil_special_geqolo_2_complete") == true or cm:get_saved_value("rhox_fossil_special_geqolo_1_complete") ~= true then
			probability = 0
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialGeqolo2 action called")
			local dilemma_name = "rhox_fossil_geqolo_2";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "geqolo_series",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)


			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("geqolo_2_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["SpecialGeqoloC"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1";

		local eventname = "SpecialGeqoloC" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_geqolo_probability;
		if event_region:province_name() ~= "wh3_main_combi_province_eastern_colonies" and event_region:province_name() ~= "cr_combi_province_lizard_coast" then
			probability = 0
		end
		if cm:get_saved_value("rhox_fossil_special_geqolo_3_complete") == true or cm:get_saved_value("rhox_fossil_special_geqolo_2_complete") ~= true then
			probability = 0
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("SpecialGeqolo3 action called")
			local dilemma_name = "rhox_fossil_geqolo_3";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);


			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "geqolo_series",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)

			cm:apply_effect_bundle_to_force("rhox_fossil_geqolo_assist",
				caravan_handle:caravan_force():command_queue_index(), 2)

			local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan,
				attacking_force,
				false,
				target_faction,
				enemy_faction,
				target_region,
				custom_option
			);

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local settlement_target = cm:get_region(target_region):settlement();

			out.design("Triggering dilemma:" .. dilemma_name)

			--Trigger dilemma to be handled by above function
			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
			dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:set_saved_value("geqolo_3_triggered", true) --it will set to false after the battle
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
		end,
		true },

	["genericShortcut"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "genericShortcut" .. "?";
		local probability = 2;


		local has_scouting = world_conditions["caravan_master"]:character_details():has_skill(
			"lzd_expedition_leader_pathfinder");

		if has_scouting == true then
			probability = probability + 6
		end

		local character = world_conditions["caravan_master"]:character_details():character()
		if character:has_effect_bundle("rhox_fossil_took_shortcut") then
			probaility = 0
		end

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "genericShortcut"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("genericShortcut action called")
			local dilemma_list = { "rhox_fossil_shortcut_a", "rhox_fossil_shortcut_b", "rhox_fossil_shortcut_d",
				"rhox_fossil_shortcut_e" }
			local dilemma_name = dilemma_list[cm:random_number(2, 1)];

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			--Trigger dilemma to be handled by aboove function
			local force_cqi = caravan_handle:caravan_force():command_queue_index();

			function extra_move()
				--check if more than 1 move from the end
				out.design(force_cqi);
				cm:move_caravan(caravan_handle);
			end

			custom_option = extra_move;

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				custom_option);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			local scout_skill = caravan_handle:caravan_master():character_details():character():bonus_values():scripted_value("caravan_scouting", "value");
			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();


			local shortcut_took = cm:create_new_custom_effect_bundle("rhox_fossil_took_shortcut");
			shortcut_took:set_duration(5);
			payload_builder:effect_bundle_to_character(caravan_handle:caravan_master():character_details():character(),
				shortcut_took);
			payload_builder:treasury_adjustment(math.floor(-200 * ((100 + scout_skill) / 100)));
			payload_builder:text_display("dummy_convoy_guide_second")
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key]["genericShortcut"] = rhox_fossil_max_event_cooldown
		end,
		false },


	["superShortcut"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "superShortcut" .. "?";
		local probability = 2;
		local character = world_conditions["caravan_master"]:character_details():character()
		if character:has_effect_bundle("rhox_fossil_took_shortcut") then
			probaility = 0
		end

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_shortcut_c"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("superShortcut action called")
			local dilemma_name = "rhox_fossil_shortcut_c";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			--Trigger dilemma to be handled by aboove function
			local force_cqi = caravan_handle:caravan_force():command_queue_index();

			function double_extra_move()
				--check if more than 1 move from the end
				out.design(force_cqi);
				cm:move_caravan(caravan_handle);
				cm:move_caravan(caravan_handle);
			end

			custom_option = double_extra_move;

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				custom_option);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();


			local replenish = cm:create_new_custom_effect_bundle("wh3_main_dilemma_cth_caravan_2");
			replenish:add_effect("wh_main_effect_force_all_campaign_replenishment_rate", "force_to_force_own", 8);
			replenish:add_effect("wh_main_effect_force_army_campaign_enable_replenishment_in_foreign_territory",
				"force_to_force_own", 1);
			replenish:add_effect("wh_main_effect_force_stat_vigour_loss_reduction", "force_to_force_own", -40);
			replenish:set_duration(4);
			payload_builder:effect_bundle_to_force(caravan_handle:caravan_force(), replenish);
			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();

			local shortcut_took = cm:create_new_custom_effect_bundle("rhox_fossil_took_shortcut");
			shortcut_took:set_duration(5);
			payload_builder:effect_bundle_to_character(caravan_handle:caravan_master():character_details():character(),
				shortcut_took);
			payload_builder:text_display("rhox_fossil_reduce_time_no_replenish")
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },


	["genericSupportA"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "genericSupportA" .. "?";

		local probability = 4;
		--local probability = 400;

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_support_a"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("genericSupportA action called")
			local dilemma_name = "rhox_fossil_support_a";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local force_cqi = caravan_handle:caravan_force():command_queue_index();


			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();

			local damage_bundle = cm:create_new_custom_effect_bundle("rhox_fossil_enemy_damage");
			damage_bundle:add_effect("rhox_fossil_enemy_damage", "force_to_force_own", 1);
			damage_bundle:set_duration(4);

			payload_builder:treasury_adjustment(-400);
			payload_builder:effect_bundle_to_force(caravan_handle:caravan_force(), damage_bundle);
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },

	["genericSupportB"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "genericSupportB" .. "?";

		local probability = 4;
		--local probability = 400;

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_support_b"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end


		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("genericSupportB action called")
			local dilemma_name = "rhox_fossil_support_b";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local force_cqi = caravan_handle:caravan_force():command_queue_index();


			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();

			local damage_bundle = cm:create_new_custom_effect_bundle("rhox_fossil_reinforcement");
			damage_bundle:add_effect("rhox_fossil_reinforcement", "force_to_force_own", 1);
			damage_bundle:set_duration(4);

			payload_builder:treasury_adjustment(-500);
			payload_builder:effect_bundle_to_force(caravan_handle:caravan_force(), damage_bundle);
			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },


	["genericgiftA"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "genericgiftA" .. "?";
		local turn_number = cm:turn_number();

		local probability = 5 + math.floor(turn_number / 100);
		local caravan_master = world_conditions
		["caravan_master"]                                                                                                                                                                                             --world_conditions["caravan_master"] is familiy member but still can access to the trait

		if caravan_master:has_trait("rhox_fossil_buff_a_1") or caravan_master:has_trait("rhox_fossil_buff_a_2") or caravan_master:has_trait("rhox_fossil_buff_a_3") or caravan_master:has_trait("rhox_fossil_buff_a_4") then --half the chance when the leader has one of the gifs already
			probability = math.floor(probability / 2);
		end

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_gift_a"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end


		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("genericgiftA action called")
			local dilemma_name = "rhox_fossil_gift_a";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				"rhox_fossil_buff_a_1", false)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();

			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				"rhox_fossil_buff_a_2", false)
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();

			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				"rhox_fossil_buff_a_3", false)
			dilemma_builder:add_choice_payload("THIRD", payload_builder);
			payload_builder:clear();

			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				"rhox_fossil_buff_a_4", false)
			dilemma_builder:add_choice_payload("FOURTH", payload_builder);
			payload_builder:clear();

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },


	["genericgiftB"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "genericgiftB" .. "?";
		local turn_number = cm:turn_number();

		local probability = 5 + math.floor(turn_number / 100);

		local caravan_master = world_conditions
		["caravan_master"]                                                                                                                                         --world_conditions["caravan_master"] is familiy member but still can access to the trait

		if caravan_master:has_trait("rhox_fossil_buff_b_1") or caravan_master:has_trait("rhox_fossil_buff_b_2") or caravan_master:has_trait("rhox_fossil_buff_b_3") then --half the chance when the leader has one of the gifs already
			probability = math.floor(probability / 2);
		end

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_gift_b"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("genericgiftB action called")
			local dilemma_name = "rhox_fossil_gift_b";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			--FIRST double cargo capacity and value, and additional cargo
			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				"rhox_fossil_buff_b_1", false)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();

			--SECOND trait and free units
			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				"rhox_fossil_buff_b_2", false)
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();

			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				"rhox_fossil_buff_b_3", false)
			dilemma_builder:add_choice_payload("THIRD", payload_builder);
			payload_builder:clear();



			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },


	["genericgiftC"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "genericgiftC" .. "?";
		local turn_number = cm:turn_number();

		local probability = 5 + math.floor(turn_number / 100);

		local caravan_master = world_conditions
		["caravan_master"]                                  --world_conditions["caravan_master"] is familiy member but still can access to the trait

		if caravan_master:has_trait("rhox_fossil_buff_c_1") or caravan_master:has_trait("rhox_fossil_buff_c_2") or caravan_master:has_trait("rhox_fossil_buff_c_3") or
			caravan_master:has_trait("rhox_fossil_buff_c_4") or caravan_master:has_trait("rhox_fossil_buff_c_5") or caravan_master:has_trait("rhox_fossil_buff_c_6")
			or caravan_master:has_trait("rhox_fossil_buff_c_7") or caravan_master:has_trait("rhox_fossil_buff_c_8") then --half the chance when the leader has one of the gifs already
			probability = math.floor(probability / 2);
		end


		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_gift_c"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end
		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("genericgiftC action called")
			local dilemma_name = "rhox_fossil_gift_c";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			local buff_table = {
				"rhox_fossil_buff_c_1",
				"rhox_fossil_buff_c_2",
				"rhox_fossil_buff_c_3",
				"rhox_fossil_buff_c_4",
				"rhox_fossil_buff_c_5",
				"rhox_fossil_buff_c_6",
				"rhox_fossil_buff_c_7",
				"rhox_fossil_buff_c_8"
			}

			local buffs = buff_table


			local target_index = cm:random_number(#buffs, 1)

			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				buffs[target_index], false)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();
			table.remove(buffs, target_index)

			target_index = cm:random_number(#buffs, 1)
			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				buffs[target_index], false)
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();
			table.remove(buffs, target_index)

			target_index = cm:random_number(#buffs, 1)
			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				buffs[target_index], false)
			dilemma_builder:add_choice_payload("THIRD", payload_builder);
			payload_builder:clear();
			table.remove(buffs, target_index)

			target_index = cm:random_number(#buffs, 1)
			payload_builder:character_trait_change(caravan_handle:caravan_master():character_details():character(),
				buffs[target_index], false)
			dilemma_builder:add_choice_payload("FOURTH", payload_builder);
			payload_builder:clear();
			table.remove(buffs, target_index)



			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },


	["recruitmentChoiceA"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "recruitmentChoiceA" .. "?";
		local army_size = world_conditions["caravan"]:caravan_force():unit_list():num_items()

		local probability = math.floor((20 - army_size) / 2);


		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_recruit_a"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end


		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("recruitmentChoiceA action called")
			local dilemma_name = "rhox_fossil_recruit_a";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_main_lzd_inf_skink_skirmishers_0", 2, 0);
			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();

			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_main_lzd_inf_skink_cohort_1", 2, 0);
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();

			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_main_lzd_mon_kroxigors", 1, 0);
			dilemma_builder:add_choice_payload("THIRD", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },

	["recruitmentChoiceB"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "recruitmentChoiceB" .. "?";
		local army_size = world_conditions["caravan"]:caravan_force():unit_list():num_items()

		local probability = math.floor((20 - army_size) / 2);


		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_recruit_b"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("recruitmentChoiceB action called")
			local dilemma_name = "rhox_fossil_recruit_b";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_dlc13_lzd_mon_sacred_kroxigors_0", 1, 0);
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();

			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_dlc12_lzd_inf_skink_red_crested_0", 2, 0);
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },

	["recruitmentChoiceC"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "recruitmentChoiceC" .. "?";
		local army_size = world_conditions["caravan"]:caravan_force():unit_list():num_items()

		local probability = math.floor((20 - army_size) / 2);


		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_recruit_c"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("recruitmentChoiceC action called")
			local dilemma_name = "rhox_fossil_recruit_c";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_main_lzd_inf_chameleon_skinks_0", 2, 0);
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();

			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_dlc17_lzd_inf_chameleon_stalkers_0", 2, 0);
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },

	["recruitmentChoiceD"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "recruitmentChoiceD" .. "?";
		local army_size = world_conditions["caravan"]:caravan_force():unit_list():num_items()

		local probability = math.floor((20 - army_size) / 2);

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_recruit_d"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("recruitmentChoiceD action called")
			local dilemma_name = "rhox_fossil_recruit_d";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_main_lzd_inf_saurus_spearmen_1", 2, 0);
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();

			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_main_lzd_inf_saurus_warriors_1", 2, 0);
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },

	["recruitmentChoiceE"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "recruitmentChoiceE" .. "?";
		local army_size = world_conditions["caravan"]:caravan_force():unit_list():num_items()

		local probability = math.floor((20 - army_size) / 2);

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_recruit_e"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("recruitmentChoiceE action called")
			local dilemma_name = "rhox_fossil_recruit_e";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();



			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_dlc13_lzd_mon_razordon_pack_0", 2, 0);
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();

			payload_builder:add_unit(caravan_handle:caravan_force(), "wh2_dlc12_lzd_mon_salamander_pack_0", 2, 0);
			dilemma_builder:add_choice_payload("FIRST", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },

	["genericSpecimen"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "genericSpecimen" .. "?";

		local probability = 4;
		--local probability = 400;

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "genericSpecimen"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end


		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("genericSpecimen action called")
			local dilemma_list = { "rhox_fossil_specimen_1", "rhox_fossil_specimen_2" }

			local level = rhox_fossil_character_fm_cqi_option[caravan_handle:caravan_master():command_queue_index()]
			
			--out("Rhox Fossil: Level is : "..level)
			if level == 0 then
				table.insert(dilemma_list, "rhox_fossil_field_research_1")
				table.insert(dilemma_list, "rhox_fossil_field_research_2")
			elseif level == 1 then
				table.insert(dilemma_list, "rhox_fossil_egg_collect_1")
				table.insert(dilemma_list, "rhox_fossil_egg_collect_2")
			elseif level == 2 then
				table.insert(dilemma_list, "rhox_fossil_herd_extraction_1")
				table.insert(dilemma_list, "rhox_fossil_herd_extraction_2")
			elseif level == 3 then
				table.insert(dilemma_list, "rhox_fossil_live_capture_1")
				table.insert(dilemma_list, "rhox_fossil_live_capture_2")
			end


			local dilemma_name = dilemma_list[cm:random_number(#dilemma_list, 1)];

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			--Trigger dilemma to be handled by aboove function
			local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
			local force_cqi = caravan_handle:caravan_force():command_queue_index();


			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);

			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			payload_builder:treasury_adjustment(-200);
			payload_builder:faction_pooled_resource_transaction("rhox_fossil_egg_temp", "rhox_fossil_expedition",
				cm:random_number(3, 1), false)
			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();

			dilemma_builder:add_choice_payload("SECOND", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());

			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key]["genericSpecimen"] = rhox_fossil_max_event_cooldown
		end,
		false },
	["geqoloAmbush"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction = event_region:owning_faction();

		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1"; --not using it

		local eventname = "geqoloAmbush" .. "?"
			.. event_region:name() .. "*"
			.. enemy_faction_name .. "*"
			.. tostring(bandit_threat) .. "*";

		local probability = rhox_fossil_geqolo_small_ones_probability;
		local faction = world_conditions["faction"];
		if RHOX_FOSSIL_CHECK_TABLE[faction:name()].ignore_intruder < 3 then
			probability = 0
		end

        --[[
		if cm:get_saved_value("rhox_fossil_special_geqolo_3_complete") == true then --calm wanted to see this even after the string finish
			probability = 0 --if you finished custodian chain, it won't happen
		end
        ]]

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_geqolo_ambush_1"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		
		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("geqoloAmbush action called")
			local dilemma_name = "rhox_fossil_geqolo_ambush_1";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = true;
			local target_faction = decoded_args[2];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option;

			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "geqoloambush",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: force name: " .. target_force_name)
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)

			--If anti ambush skill, then roll for detected event, if passed trigger event with battle
			-- else just ambush
			if caravan:caravan_master():character_details():has_skill("rhox_fossil_patient") or caravan:caravan_master():character_details():has_skill("lzd_expedition_leader_subtle") or cm:random_number(3, 0) == 3 then
				local enemy_cqi = rhox_fossil_attach_battle_to_dilemma(
					dilemma_name,
					caravan,
					attacking_force,
					false,
					target_faction,
					enemy_faction,
					target_region,
					custom_option
				);

				--Trigger dilemma to be handled by aboove function
				local faction_cqi = caravan_handle:caravan_force():faction():command_queue_index();
				local settlement_target = cm:get_region(target_region):settlement();

				out.design("Triggering dilemma:" .. dilemma_name)

				--Trigger dilemma to be handled by above function
				local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
				local payload_builder = cm:create_payload();

				dilemma_builder:add_choice_payload("FIRST", payload_builder);

				payload_builder:treasury_adjustment(-400);

				dilemma_builder:add_choice_payload("SECOND", payload_builder);

				dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_cqi));
				dilemma_builder:add_target("target_military_1", caravan_handle:caravan_force());

				out.design("Triggering dilemma:" .. dilemma_name)
				cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
			else
				--Immidiately ambush
				cm:set_saved_value("rhox_fossil_geqolo_battle_" .. caravan_handle:caravan_force():faction():name(), true);
				rhox_fossil_spawn_caravan_battle_force(caravan, attacking_force, target_region, true, true, enemy_faction,
					dilemma_name);
			end;

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },

	["geqoloHungry"] =
	--returns its probability [1]
	{ function(world_conditions)
		local bandit_threat = world_conditions["bandit_threat"];
		local event_region = world_conditions["event_region"];
		local enemy_faction_name = "wh3_main_ogr_ogre_kingdoms_qb1"; --not using it


		local enemy_faction = cm:get_faction(enemy_faction_name);

		local random_unit = "NONE";
		local caravan_force_unit_list = world_conditions["caravan"]:caravan_force():unit_list()

		if caravan_force_unit_list:num_items() > 1 then
			random_unit = caravan_force_unit_list:item_at(cm:random_number(caravan_force_unit_list:num_items() - 1, 1))
			:unit_key();

			if random_unit == "lzd_expedition_leader" then
				random_unit = "NONE";
			end
			out.design("Random unit to be eaten: " .. random_unit);
		end;

		--Construct targets
		local eventname = "geqoloHungry" .. "?"
			.. event_region:name() .. "*"
			.. random_unit .. "*"
			.. tostring(bandit_threat) .. "*"
			.. enemy_faction_name .. "*";


		--Calculate probability
		local probability = 0;
		--local probability = 300;

		if random_unit == "NONE" then
			probability = 0;
		else
			probability = rhox_fossil_geqolo_small_ones_probability;
		end

		local caravan_faction = world_conditions["faction"];
		if RHOX_FOSSIL_CHECK_TABLE[caravan_faction:name()].ignore_intruder < 3 then
			probability = 0
		end

		--[[
		if cm:get_saved_value("rhox_fossil_special_geqolo_3_complete") == true then --removing this
			probability = 0 --if you finished custodian chain, it won't happen
		end]]

		
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_geqolo_ambush_2"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		--probability = 5000

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("geqoloHungry action called")
			local dilemma_name = "rhox_fossil_geqolo_ambush_2";
			local caravan = caravan_handle;

			--Decode the string into arguments-- Need to specify the argument encoding
			local decoded_args = rhox_fossil_read_out_event_params(event_conditions, 3);

			local is_ambush = true;
			local target_faction = decoded_args[4];
			local enemy_faction;
			local target_region = decoded_args[1];
			local custom_option = nil;

			local random_unit = decoded_args[2];
			local bandit_threat = tonumber(decoded_args[3]);
			local attacking_force, target_force_name = rhox_fossil_generate_attackers(bandit_threat, "geqoloambush",
				caravan_handle:caravan_force())
			enemy_faction = force_to_faction_name[target_force_name]
			out("Rhox fossil: Enemy faction name: " .. enemy_faction)

			--Eat unit to option 2
			function eat_unit_outcome()
				if random_unit ~= nil then
					local caravan_master_lookup = cm:char_lookup_str(caravan:caravan_force():general_character()
					:command_queue_index())
					cm:remove_unit_from_character(
						caravan_master_lookup,
						random_unit);
				else
					out("Script error - should have a unit to eat?")
				end
			end

			custom_option = nil; --eat_unit_outcome;

			--If anti ambush skill, then roll for detected event, if passed trigger event with battle
			-- else just ambush
			if caravan:caravan_master():character_details():has_skill("rhox_fossil_patient") or caravan:caravan_master():character_details():has_skill("lzd_expedition_leader_subtle") or cm:random_number(3, 0) == 3 then 
				--Battle to option 1, eat unit to 2
				local enemy_force_cqi = rhox_fossil_attach_battle_to_dilemma(
					dilemma_name,
					caravan,
					attacking_force,
					false,
					target_faction,
					enemy_faction,
					target_region,
					custom_option
				);

				--Trigger dilemma to be handled by above function

				local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
				local payload_builder = cm:create_payload();

				dilemma_builder:add_choice_payload("FIRST", payload_builder);

				local target_faction_object = cm:get_faction(target_faction);
				local own_faction = caravan_handle:caravan_force():faction();

				payload_builder:remove_unit(caravan:caravan_force(), random_unit);
				dilemma_builder:add_choice_payload("SECOND", payload_builder);

				out.design("Triggering dilemma:" .. dilemma_name)
				dilemma_builder:add_target("default", cm:get_military_force_by_cqi(enemy_force_cqi));

				dilemma_builder:add_target("target_military_1", caravan:caravan_force());

				cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());
			else
				--Immidiately ambush
				cm:set_saved_value("rhox_fossil_geqolo_battle_" .. caravan_handle:caravan_force():faction():name(), true);
				rhox_fossil_spawn_caravan_battle_force(caravan, attacking_force, target_region, true, true, enemy_faction,
					dilemma_name);
			end;

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		true },

	["geqoloRecruitment"] =
	--returns its probability [1]
	{ function(world_conditions)
		local eventname = "geqoloRecruitment" .. "?";
		--local army_size = world_conditions["caravan"]:caravan_force():unit_list():num_items() -- you can use the global pool so still possible to see it

		local probability = rhox_fossil_geqolo_small_ones_probability;

		if cm:get_saved_value("rhox_fossil_special_geqolo_3_complete") ~= true then
			probability = 0 --you need to recruit custodian to see this event
		end

		local caravan_faction = world_conditions["faction"];
		local faction_key = caravan_faction:name()
		local dilemma_name = "rhox_fossil_geqolo_recruit_with_prime"
		if rhox_fossile_events_cooldown[faction_key][dilemma_name] ~= nil and rhox_fossile_events_cooldown[faction_key][dilemma_name] > 0 then
			probability = 0;
		end

		return { probability, eventname }
	end,
		--enacts everything for the event: creates battle, fires dilemma etc. [2]
		function(event_conditions, caravan_handle)
			out.design("geqoloRecruitment action called")
			local dilemma_name = "rhox_fossil_geqolo_recruit_with_prime";

			--Decode the string into arguments-- Need to specify the argument encoding
			--none to decode

			rhox_fossil_attach_battle_to_dilemma(
				dilemma_name,
				caravan_handle,
				nil,
				false,
				nil,
				nil,
				nil,
				nil);


			local dilemma_builder = cm:create_dilemma_builder(dilemma_name);
			local payload_builder = cm:create_payload();

			payload_builder:add_unit(caravan_handle:caravan_force(), "calm_feral_proto", 1, 0);
			payload_builder:add_unit(caravan_handle:caravan_force(), "calm_armoured_proto", 1, 0);
			payload_builder:add_unit(caravan_handle:caravan_force(), "calm_shield_proto", 1, 0);
			payload_builder:add_unit(caravan_handle:caravan_force(), "calm_spitter_proto", 1, 0);
			dilemma_builder:add_choice_payload("FIRST", payload_builder);
			payload_builder:clear();

			payload_builder:add_mercenary_to_faction_pool("calm_feral_proto", 1);
			payload_builder:add_mercenary_to_faction_pool("calm_armoured_proto", 1);
			payload_builder:add_mercenary_to_faction_pool("calm_shield_proto", 1);
			payload_builder:add_mercenary_to_faction_pool("calm_spitter_proto", 1);
			dilemma_builder:add_choice_payload("SECOND", payload_builder);
			payload_builder:clear();


			dilemma_builder:add_choice_payload("THIRD", payload_builder);

			dilemma_builder:add_target("default", caravan_handle:caravan_force());
			out.design("Triggering dilemma:" .. dilemma_name)
			cm:launch_custom_dilemma_from_builder(dilemma_builder, caravan_handle:caravan_force():faction());

			local faction_key = caravan_handle:caravan_force():faction():name()
			rhox_fossile_events_cooldown[faction_key][dilemma_name] = rhox_fossil_max_event_cooldown
		end,
		false },
};










local function rhox_fossil_add_effectbundle(caravan)
	--local force_cqi = caravan:caravan_force():command_queue_index();
	local caravan_master_lookup = cm:char_lookup_str(caravan:caravan_force():general_character():command_queue_index())

	cm:force_character_force_into_stance(caravan_master_lookup, "MILITARY_FORCE_ACTIVE_STANCE_TYPE_FIXED_CAMP")
end;



core:add_listener(
	"rhox_fossil_add_inital_bundles",
	"CaravanSpawned",
	function(context)
		return context:faction():subculture() == "wh2_main_sc_lzd_lizardmen"
	end,
	function(context)
		local faction = context:faction()
		out.design("*** Caravan deployed ***");
		local caravan = context:caravan();
		rhox_fossil_add_effectbundle(caravan)
		cm:set_saved_value("caravans_dispatched_" .. context:faction():name(), true);
		cm:set_character_excluded_from_trespassing(context:caravan():caravan_master():character(), true)
		if faction:is_human() then
			rhox_fossil_trigger_innate_dilemma(faction, context:caravan_master(), context:caravan():caravan_force())
		end
	end,
	true
);



--Setup
cm:add_first_tick_callback_new(
	function()
		rhox_fossil_initalise_end_node_values();

		-- [MP SYNC PATCH] Execute set_script_state identically on all clients (no local-faction divergence)
		cm:set_script_state("caravan_camera_x", 177);
		cm:set_script_state("caravan_camera_y", 240);

		local function rhox_mp_deep_copy(orig)
			if type(orig) ~= "table" then return orig end
			local copy = {}
			for k, v in pairs(orig) do
				copy[k] = rhox_mp_deep_copy(v)
			end
			return copy
		end

		local all_factions = cm:model():world():faction_list();
		local faction = nil;
		for i = 0, all_factions:num_items() - 1 do
			faction = all_factions:item_at(i)
			if faction:subculture() == "wh2_main_sc_lzd_lizardmen" then
				if faction:is_human() then
					-- [MP SYNC PATCH] Deep-copy template per faction instead of sharing a table reference
					UNITS_EXCAVATED[faction:name()] = rhox_mp_deep_copy(units_excavated_template)
					rhox_fossile_events_cooldown[faction:name()] = {
						genericShortcut = 0,      --4 shortcut
						rhox_fossil_shortcut_c = 0, --super shortcut
						rhox_fossil_recruit_a = 0,
						rhox_fossil_recruit_b = 0,
						rhox_fossil_recruit_c = 0,
						rhox_fossil_recruit_d = 0,
						rhox_fossil_recruit_e = 0,
						rhox_fossil_gift_a = 0,
						rhox_fossil_gift_b = 0,
						rhox_fossil_gift_c = 0,
						rhox_fossil_support_a = 0,
						rhox_fossil_support_b = 0,
						rhox_fossil_ambush_a = 0,
						rhox_fossil_ambush_b = 0,
						rhox_fossil_intervention_battle_a = 0,
						rhox_fossil_intervention_battle_b = 0,
						rhox_fossil_intervention_battle_c = 0,
						rhox_fossil_intervention_battle_d = 0,
						rhox_fossil_intervention_battle_e = 0,
						rhox_fossil_intervention_battle_f = 0,
						rhox_fossil_intervention_battle_g = 0,
						rhox_fossil_intervention_battle_h = 0,
						genericSpecimen = 0, --8speciemen dilemmas
						rhox_fossil_geqolo_ambush_1 = 0,
						rhox_fossil_geqolo_ambush_2 = 0,
						rhox_fossil_geqolo_recruit_with_prime = 0,
					}
				else
					cm:apply_effect_bundle("wh3_main_caravan_AI_threat_reduction", faction:name(), 0)
				end
			end
		end
	end
);



function rhox_fossil_initalise_end_node_values()
	--randomise the end node values
	local end_nodes = {}

	if cm:model():campaign_name_key() == "cr_combi_expanded" then
		end_nodes = {
			["cr_combi_region_tarangnagar"]                     = 0,
			["wh3_main_combi_region_montenas"]              = 0,
			["wh3_main_combi_region_jungles_of_chian"]      = 0,
			["wh3_main_combi_region_great_desert_of_araby"] = 0,
			["wh3_main_combi_region_lost_plateau"]          = 0,
			["wh3_main_combi_region_great_turtle_isle"]     = 0,
			["wh3_main_combi_region_dragon_fang_mount"]     = 0
		};
	else
		end_nodes = {
			["wh3_main_combi_region_tower_of_the_sun"]      = 0,
			["wh3_main_combi_region_montenas"]              = 0,
			["wh3_main_combi_region_jungles_of_chian"]      = 0,
			["wh3_main_combi_region_great_desert_of_araby"] = 0,
			["wh3_main_combi_region_lost_plateau"]          = 0,
			["wh3_main_combi_region_great_turtle_isle"]     = 0,
			["wh3_main_combi_region_dragon_fang_mount"]     = 0
		};
	end

	--save them
	cm:set_saved_value("rhox_fossil_demand", end_nodes);
	local temp_end_nodes = rhox_fossil_safe_get_saved_value_ivory_road_demand()

	--apply the effect bundles
	for key, val in pairs(temp_end_nodes) do
		out.design("Key: " .. key .. " and value: " .. val)
		rhox_fossil_adjust_end_node_value(key, val, "replace")
	end
end

function rhox_fossil_adjust_end_node_value(region_name, value, operation)
	local region = cm:get_region(region_name);
	local cargo_value_bundle = cm:create_new_custom_effect_bundle("wh3_main_ivory_road_end_node_value");
	cargo_value_bundle:set_duration(0);

	if operation == "replace" then
		local temp_end_nodes = rhox_fossil_safe_get_saved_value_ivory_road_demand()
		cargo_value_bundle:add_effect("wh3_main_effect_caravan_cargo_value_regions", "region_to_region_own", value);

		temp_end_nodes[region_name] = value;
		cm:set_saved_value("rhox_fossil_demand", temp_end_nodes);
		out.design("Change trade to " .. value .. " demand for caravans in " .. region_name)
	elseif operation == "add" then
		local temp_end_nodes = rhox_fossil_safe_get_saved_value_ivory_road_demand()
		local old_value = temp_end_nodes[region_name];

		if old_value == nil then
			out.design("*******   Error in ivory road script    *********")
			return 0;
		end

		local new_value = math.min(old_value + value, 200)
		new_value = math.max(old_value + value, -60)

		out.design("new value is " .. new_value)
		cargo_value_bundle:add_effect("wh3_main_effect_caravan_cargo_value_regions", "region_to_region_own", new_value);

		temp_end_nodes[region_name] = new_value;
		cm:set_saved_value("rhox_fossil_demand", temp_end_nodes);
		out.design("Change trade to " .. new_value .. " demand for caravans in " .. region_name)
	end

	if region:has_effect_bundle("wh3_main_ivory_road_end_node_value") then
		cm:remove_effect_bundle_from_region("wh3_main_ivory_road_end_node_value", region_name);
	end;

	cm:apply_custom_effect_bundle_to_region(cargo_value_bundle, region);
end

function rhox_fossil_safe_get_saved_value_ivory_road_demand()
	local ivory_road_demand = cm:get_saved_value("rhox_fossil_demand");

	if ivory_road_demand ~= nil then
		return ivory_road_demand
	else
		rhox_fossil_initalise_end_node_values()
		ivory_road_demand = cm:get_saved_value("rhox_fossil_demand");
		if ivory_road_demand ~= nil then
			return ivory_road_demand
		else
			script_error("Cannot load the caravan supply/demand list")
		end
	end
end

function rhox_fossil_read_out_event_key(event_string)
	t = {}
	s = event_string --format is "banditAttack?first*second*third*"
	for v in string.gmatch(s, "(%a+)?") do
		table.insert(t, v)
	end

	return (t[1])
end;

function rhox_fossil_waylaid_caravan_handler(context)
	local event_name_formatted = context:context();
	local caravan_handle = context:caravan();

	out.design("Formatted string caught by handler: " .. event_name_formatted);

	local event_key = rhox_fossil_read_out_event_key(event_name_formatted);
	out.design(tostring(event_key));

	--call the action side of the event
	event_table[event_key][2](event_name_formatted, caravan_handle);
end

local dilemma_with_player_ambushing = {
	rhox_fossil_rex_2 = true,
	rhox_fossil_intervention_battle_a = true,
	rhox_fossil_intervention_battle_b = true,
	rhox_fossil_intervention_battle_c = true,
	rhox_fossil_intervention_battle_d = true,
	rhox_fossil_intervention_battle_e = true,
	rhox_fossil_intervention_battle_f = true,
	rhox_fossil_intervention_battle_g = true,
	rhox_fossil_intervention_battle_h = true,
}

function rhox_fossil_attach_battle_to_dilemma(
	dilemma_name,
	caravan,
	attacking_force,
	is_ambush,
	target_faction,
	enemy_faction,
	target_region,
	custom_option)
	--Create the enemy force
	local enemy_force_cqi = nil;
	local x = nil;
	local y = nil;

	if attacking_force ~= nil then
		out.design("Create enemy force")
		enemy_force_cqi, x, y = rhox_fossil_spawn_caravan_battle_force(caravan, attacking_force, target_region, is_ambush,
			false, enemy_faction, dilemma_name)
	end

	function rhox_fossil_ivory_road_dilemma_choice(context)
		local dilemma = context:dilemma();
		local choice = context:choice();
		local faction = context:faction();
		local faction_key = faction:name();
		out.design("Caught a dilemma: " .. dilemma);
		out.design("Choice made: " .. tostring(choice));

		if dilemma == dilemma_name then
			--if battle option is chosen
			core:remove_listener("cth_DilemmaChoiceMadeEvent_" .. faction_key);

			if choice == 0 and attacking_force ~= nil then
				local is_player_ambush = false
				if is_ambush and dilemma_with_player_ambushing[dilemma] then
					is_player_ambush = true
				end
				rhox_fossil_create_caravan_battle(caravan, enemy_force_cqi, x, y, is_ambush, is_player_ambush);
				out.design("Battle option chosen in dilemma " .. dilemma_name)
			end

			if custom_option ~= nil and choice == 1 then
				custom_option();
			end

			if choice ~= 0 then
				out.design("Complete the carvan move");
				cm:move_caravan(caravan);
			end;

			if choice == 0 and attacking_force == nil then
				out.design("Complete the carvan move");
				cm:move_caravan(caravan)
			end
		else
			out.design("Wrong dilemma...");
		end
	end

	local faction_key = caravan:caravan_master():character():faction():name()

	core:add_listener(
		"cth_DilemmaChoiceMadeEvent_" .. faction_key,
		"DilemmaChoiceMadeEvent",
		true,
		function(context)
			rhox_fossil_ivory_road_dilemma_choice(context)
		end,
		true
	);

	return enemy_force_cqi
end;

core:add_listener(
	"rhox_fossil_intervention_battle_listener",
	"DilemmaChoiceMadeEvent",
	function(context)
		return context:dilemma():starts_with("rhox_fossil_intervention_battle_")
	end,
	function(context)
		local choice = context:choice();
		local faction = context:faction()
		if choice == 1 then --you avoided it
			RHOX_FOSSIL_CHECK_TABLE[faction:name()].ignore_intruder = RHOX_FOSSIL_CHECK_TABLE[faction:name()]
			.ignore_intruder + 1
			if RHOX_FOSSIL_CHECK_TABLE[faction:name()].ignore_intruder == 3 then
				local incident_builder = cm:create_incident_builder("rhox_fossil_geqolo_warning")
				cm:launch_custom_incident_from_builder(incident_builder, faction) --warning that says you'll encounter geqolo from now on
			end
		end
	end,
	true
);

core:add_listener(
	"rhox_fossil_geqolo_dilemma_listener",
	"DilemmaChoiceMadeEvent",
	function(context)
		return context:dilemma():starts_with("rhox_fossil_geqolo_ambush_")
	end,
	function(context)
		local choice = context:choice();
		local faction = context:faction()
		if choice == 0 then --you fought them
			cm:set_saved_value("rhox_fossil_geqolo_battle_" .. faction:name(), true);
		end
	end,
	true
);



local function rhox_fossil_find_battle_coords_from_region(faction_key, region_key)
	local x, y = cm:find_valid_spawn_location_for_character_from_settlement(
		faction_key,
		region_key,
		false,
		true,
		20
	);

	return x, y
end


local attacking_force_with_special_general = {
	rhox_fossil_geqolo_1 = "wh2_dlc13_emp_cha_huntsmarshal",
	rhox_fossil_geqolo_2 = "wh2_dlc13_emp_cha_huntsmarshal",
	rhox_fossil_geqolo_3 = "wh2_dlc13_emp_cha_huntsmarshal",
	rhox_fossil_geqolo_ambush_1 = "calm_gek_general",
	rhox_fossil_geqolo_ambush_2 = "calm_gek_general",
}


function rhox_fossil_spawn_caravan_battle_force(caravan, attacking_force, region, is_ambush, immediate_battle,
												optional_faction, dilemma_name)
	out.design("Battle created");

	local enemy_faction = optional_faction or "wh3_main_ogr_ogre_kingdoms_qb1"
	local caravan_faction = caravan:caravan_force():faction();
	local enemy_force_cqi = 0;

	local x, y = rhox_fossil_find_battle_coords_from_region(caravan_faction:name(), region);



	if caravan:caravan_force():has_effect_bundle("rhox_fossil_reinforcement") then                                  --give army ability 50% chance
		if cm:model():random_percent(50) then
			cm:apply_effect_bundle_to_force("rhox_fossil_summon", caravan:caravan_force():command_queue_index(), 2) --this is causing a CTD bug?
		end
	end

	--spawn enemy army
	if dilemma_name and attacking_force_with_special_general[dilemma_name] then
		out("Rhox fossil:")
		cm:create_force_with_general(
			enemy_faction,
			attacking_force,
			region,
			x,
			y,
			"general",
			attacking_force_with_special_general[dilemma_name],
			"",
			"",
			"",
			"",
			false,
			function(char_cqi, force_cqi)
				enemy_force_cqi = force_cqi;

				cm:disable_event_feed_events(true, "", "", "diplomacy_war_declared");
				cm:force_declare_war(enemy_faction, caravan_faction:name(), false, false);
				cm:callback(function() cm:disable_event_feed_events(false, "", "", "diplomacy_war_declared") end, 0.2);
				cm:disable_movement_for_character(cm:char_lookup_str(char_cqi));
				cm:set_force_has_retreated_this_turn(cm:get_military_force_by_cqi(force_cqi));
				if caravan:caravan_force():has_effect_bundle("rhox_fossil_enemy_damage") then --add winded or something
					if cm:model():random_percent(50) then
						out("Rhox Fossil: Enemy is getting winded")
						cm:apply_effect_bundle_to_force("rhox_fossil_winded", force_cqi, 2)
					else
						out("Rhox Fossil: Going to remove a unit from the army")
						local unit_list = cm:get_military_force_by_cqi(force_cqi):unit_list()
						local target = cm:random_number(unit_list:num_items() - 1, 1) --except for general
						local unit_to_delete = unit_list:item_at(target)
						out("Rhox Fossil: Going to delete: " .. unit_to_delete:unit_key())
						cm:remove_unit_from_character(cm:char_lookup_str(char_cqi), unit_to_delete:unit_key())
					end
				end
				table.insert(enemy_to_kill, char_cqi)
			end
		);
	else
		cm:create_force(
			enemy_faction,
			attacking_force,
			region,
			x,
			y,
			true,
			function(char_cqi, force_cqi)
				enemy_force_cqi = force_cqi;

				cm:disable_event_feed_events(true, "", "", "diplomacy_war_declared");
				cm:force_declare_war(enemy_faction, caravan_faction:name(), false, false);
				cm:callback(function() cm:disable_event_feed_events(false, "", "", "diplomacy_war_declared") end, 0.2);
				cm:disable_movement_for_character(cm:char_lookup_str(char_cqi));
				cm:set_force_has_retreated_this_turn(cm:get_military_force_by_cqi(force_cqi));
				if caravan:caravan_force():has_effect_bundle("rhox_fossil_enemy_damage") then --add winded or something
					if cm:model():random_percent(50) then
						out("Rhox Fossil: Enemy is getting winded")
						cm:apply_effect_bundle_to_force("rhox_fossil_winded", force_cqi, 2)
					else
						out("Rhox Fossil: Going to remove a unit from the army")
						local unit_list = cm:get_military_force_by_cqi(force_cqi):unit_list()
						local target = cm:random_number(unit_list:num_items() - 1, 1) --except for general
						local unit_to_delete = unit_list:item_at(target)
						out("Rhox Fossil: Going to delete: " .. unit_to_delete:unit_key())
						cm:remove_unit_from_character(cm:char_lookup_str(char_cqi), unit_to_delete:unit_key())
					end
				end
				table.insert(enemy_to_kill, char_cqi)
			end
		);
	end






	if immediate_battle == true then
		if cm:is_multiplayer() then
			rhox_fossil_create_caravan_battle(caravan, enemy_force_cqi, x, y, is_ambush, false)
		else
			cm:trigger_transient_intervention(
				"spawn_caravan_battle_force",
				function(inv)
					rhox_fossil_create_caravan_battle(caravan, enemy_force_cqi, x, y, is_ambush, false)
					inv:complete()
				end
			);
		end
	elseif immediate_battle == false then
		return enemy_force_cqi, x, y
	end
end

function rhox_fossil_create_caravan_battle(caravan, enemy_force_cqi, x, y, is_ambush, is_player_ambush)
	out.design("Move armies for battle")
	local caravan_faction = caravan:caravan_force():faction();

	--find caravan army spawn
	--find move coords for caravan
	local caravan_x, caravan_y = cm:find_valid_spawn_location_for_character_from_position(
		caravan_faction:name(),
		x,
		y,
		false
	);

	local caravan_teleport_cqi = caravan:caravan_force():general_character():command_queue_index();
	local caravan_lookup = cm:char_lookup_str(caravan_teleport_cqi)
	out.design(caravan_lookup);

	--move the carvan here
	cm:teleport_to(caravan_lookup, caravan_x, caravan_y);

	out.design("Attack opportunity:");
	out.design("1 Passed CQI " .. tostring(enemy_force_cqi));
	out.design("2 Passed CQI " .. tostring(caravan:caravan_master():command_queue_index()));
	out.design("Ambush: " .. tostring(is_ambush));

	--add callack to delete enemy force after battle
	local uim = cm:get_campaign_ui_manager();
	uim:override("retreat"):lock();
	out.design("Disable retreat button");

	--suppress events
	cm:disable_event_feed_events(true, "", "", "diplomacy_faction_destroyed");
	cm:disable_event_feed_events(true, "", "", "character_dies_battle");


	if is_player_ambush then
		--attack of opportunity
		cm:force_attack_of_opportunity(
			caravan:caravan_force():command_queue_index(),
			enemy_force_cqi,
			true
		);
	else
		--attack of opportunity
		cm:force_attack_of_opportunity(
			enemy_force_cqi,
			caravan:caravan_force():command_queue_index(),
			is_ambush
		);
	end
end;

core:add_listener(
	"rhox_fossil_caravan_waylay_query",
	"QueryShouldWaylayCaravan",
	function(context)
		return context:faction():is_human() and context:faction():subculture() == "wh2_main_sc_lzd_lizardmen"
	end,
	function(context)
		out.design("Roll for Ivory Road Event");
		if rhox_fossil_ivory_road_event_handler(context) == false then
			out.design("Caravan not valid for event");
		end;
	end,
	true
);

core:add_listener(
	"rhox_fossil_caravan_waylaid",
	"CaravanWaylaid",
	function(context)
		return context:faction():subculture() == "wh2_main_sc_lzd_lizardmen"
	end,
	function(context)
		out.design("Handle a waylaid caravan");
		rhox_fossil_waylaid_caravan_handler(context);
	end,
	true
);


core:add_listener(
	"rhox_fossil_caravan_finished",
	"CaravanCompleted",
	function(context)
		return context:faction():subculture() == "wh2_main_sc_lzd_lizardmen"
	end,
	function(context)
		-- store a total value of goods moved for this faction and then trigger an onwards event, narrative scripts use this
		local node = context:complete_position():node()
		local region_name = node:region_key()
		local region_owner = node:region_data():region():owning_faction();
		local character = context:caravan_master():character()
		out.design("Rhox Fossil Caravan (player) arrived in: " .. region_name)

		local faction = context:faction()
		local faction_key = faction:name();
		local prev_total_goods_moved = cm:get_saved_value("caravan_goods_moved_" .. faction_key) or 0;
		local num_caravans_completed = cm:get_saved_value("caravans_completed_" .. faction_key) or 0;
		cm:set_saved_value("caravan_goods_moved_" .. faction_key, prev_total_goods_moved + context:cargo());
		cm:set_saved_value("caravans_completed_" .. faction_key, num_caravans_completed + 1);
		--core:trigger_event("ScriptEventCaravanCompleted", context);

		if faction:is_human() then
			rhox_trigger_end_reward(faction, character, region_name, context:caravan_master())
		end


		--Reduce demand
		local cargo = context:caravan():cargo()
		local value = math.floor(-cargo / 18);
		out.design("Reduce " .. region_name)

		-- [MP SYNC PATCH] Apply end-node adjustment synchronously instead of via 5s wall-clock cm:callback
		rhox_fossil_adjust_end_node_value(region_name, value, "add");
	end,
	true
);

core:add_listener(
	"rhox_fossil_caravan_master_heal",
	"CaravanMoved",
	function(context)
		return context:faction():subculture() == "wh2_main_sc_lzd_lizardmen"
	end,
	function(context)
		--Heal Lord
		local caravan_force_list = context:caravan_master():character():military_force():unit_list();
		local unit = nil;
		for i = 0, caravan_force_list:num_items() - 1 do
			unit = caravan_force_list:item_at(i);
			if unit:unit_key() == "lzd_expedition_leader" then
				cm:set_unit_hp_to_unary_of_maximum(unit, 1);
			end
		end
		--Spread out caravans
		local caravan_lookup = cm:char_lookup_str(context:caravan():caravan_force():general_character()
		:command_queue_index())
		local x, y = cm:find_valid_spawn_location_for_character_from_character(
			context:faction():name(),
			caravan_lookup,
			true,
			cm:random_number(15, 5)
		)
		cm:teleport_to(caravan_lookup, x, y);
	end,
	true
);

core:add_listener(
	"rhox_fossil_kill_spawns",
	"WorldStartRound",
	true,
	function(context)
		for j = 1, #enemy_to_kill do
			cm:disable_event_feed_events(true, "", "", "diplomacy_faction_destroyed");
			cm:kill_character("character_cqi:" .. enemy_to_kill[j], true)
			cm:callback(function() cm:disable_event_feed_events(false, "", "", "diplomacy_faction_destroyed") end, 0.2);
		end
		enemy_to_kill = {}
        
        local temp_end_nodes = rhox_fossil_safe_get_saved_value_ivory_road_demand()
        for region_key, val in pairs(temp_end_nodes) do
            rhox_fossil_adjust_end_node_value(region_key, 2, "add")
        end

	end,
	true
);





local rhox_fossil_special_string = {
	"rex",
	"quatzelotus",
	"thunder",
	"geqolo"
}

local rhox_fossil_keyword_to_unit = {
	rex = "calm_rex",
	quatzelotus = "calm_quatzelotus",
	thunder = "calm_thunder_lizard",
	geqolo = "calm_custodian"
}
--below are the incident names
--rhox_fossil_rex_reward
--rhox_fossil_quatzelotus_reward
--rhox_fossil_thunder_reward


local function rhox_fossil_trigger_reward_incident(character, keyword)
	local incident_key = "rhox_fossil_" .. keyword .. "_reward"
	local faction = character:faction()

	local target = rhox_fossil_keyword_to_unit[keyword]
	local payload_builder = cm:create_payload()
	UNITS_EXCAVATED[faction:name()][target] = true;
	payload_builder:add_mercenary_to_faction_pool(target, 1)
	cm:remove_event_restricted_unit_record_for_faction(target, faction:name())


	local incident_builder = cm:create_incident_builder(incident_key)
	incident_builder:add_target(character)
	incident_builder:set_payload(payload_builder)
	cm:launch_custom_incident_from_builder(incident_builder, faction)
end

core:add_listener(
	"rhox_fossil_battle_completed",
	"CharacterCompletedBattle",
	function(context)
		return context:character():character_subtype_key() == "lzd_expedition_leader" and
		context:character():faction():is_human() and context:character():won_battle()                                                                           --only for human
	end,
	function(context)
		local character = context:character()
		local faction = character:faction()
		cm:remove_effect_bundle_from_force("rhox_fossil_summon", character:military_force():command_queue_index()) --don't have to remove it for defeats as the force will be destroyed anyway
		cm:remove_effect_bundle_from_force("rhox_fossil_rex_assist", character:military_force():command_queue_index())
		cm:remove_effect_bundle_from_force("rhox_fossil_quatzelotus_assist",
			character:military_force():command_queue_index())
		cm:remove_effect_bundle_from_force("rhox_fossil_thunder_assist", character:military_force():command_queue_index())
		cm:remove_effect_bundle_from_force("rhox_fossil_geqolo_assist", character:military_force():command_queue_index())


		for j = 1, 4 do
			for i = 1, 3 do
				local special = rhox_fossil_special_string[j]
				local string = special .. "_" .. i .. "_triggered"
				if cm:get_saved_value(string) == true then
					local check_string = "rhox_fossil_special_" .. special .. "_" .. i .. "_complete"
					cm:set_saved_value(check_string, true)                    --going to the next round
					out("Rhox Fossil: Setting this to true: " .. check_string) 
					if i == 3 then
						rhox_fossil_trigger_reward_incident(character, special)
					else -- just trigger story incident
						local incident_key = "rhox_fossil_special_" .. special .. "_complete_" .. i
						local incident_builder = cm:create_incident_builder(incident_key)
						incident_builder:add_target(character)
						cm:launch_custom_incident_from_builder(incident_builder, faction)
					end
					cm:set_saved_value(string, false) --set to false again.
					out("Rhox Fossil: Reverting this to false again: " .. string)
				end
			end
		end
	end,
	true
);

core:add_listener(
	"rhox_fossil_battle_completed",
	"CharacterCompletedBattle",
	function(context)
		return context:character():character_subtype_key() == "lzd_expedition_leader" and
		context:character():faction():is_human() and
		not context:character():won_battle()                                                                                                                        --for losing the battle this is to not trigger the win the battle event on the wrong battle win
	end,
	function(context)
		local character = context:character()
		local faction = character:faction()

		for j = 1, 3 do
			for i = 1, 3 do
				local special = rhox_fossil_special_string[j]
				local string = special .. "_" .. i .. "_triggered"
				if cm:get_saved_value(string) == true then
					cm:set_saved_value(string, false) --set to false again.
					out("Rhox Fossil: Reverting this to false again: " .. string)
				end
			end
		end
	end,
	true
);


core:add_listener(
	"rhox_fossil_eqolo_battle_completed",
	"CharacterCompletedBattle",
	function(context)
		return context:character():character_subtype_key() == "lzd_expedition_leader" and
		context:character():faction():is_human()                                                                           --only for human
	end,
	function(context)
		local character = context:character()
		local faction = character:faction()

		if cm:get_saved_value("rhox_fossil_geqolo_battle_" .. faction:name()) == true then
			cm:set_saved_value("rhox_fossil_geqolo_battle_" .. faction:name(), false); --whether you have won or lose, set this to false
			if context:character():won_battle() then
				local dilemma_builder = cm:create_dilemma_builder("rhox_fossil_geqolo_recruit");
				local payload_builder = cm:create_payload();

				payload_builder:add_unit(character:military_force(), "calm_feral_proto", 1, 0);
				payload_builder:add_unit(character:military_force(), "calm_armoured_proto", 1, 0);
				payload_builder:add_unit(character:military_force(), "calm_shield_proto", 1, 0);
				payload_builder:add_unit(character:military_force(), "calm_spitter_proto", 1, 0);
				dilemma_builder:add_choice_payload("FIRST", payload_builder);
				payload_builder:clear();

				payload_builder:add_mercenary_to_faction_pool("calm_feral_proto", 1);
				payload_builder:add_mercenary_to_faction_pool("calm_armoured_proto", 1);
				payload_builder:add_mercenary_to_faction_pool("calm_shield_proto", 1);
				payload_builder:add_mercenary_to_faction_pool("calm_spitter_proto", 1);
				dilemma_builder:add_choice_payload("SECOND", payload_builder);
				payload_builder:clear();


				dilemma_builder:add_choice_payload("THIRD", payload_builder);

				dilemma_builder:add_target("default", character:military_force());

				cm:launch_custom_dilemma_from_builder(dilemma_builder, faction);
			end
		end
	end,
	true
);

core:add_listener(
	"rhox_fossil_event_update",
	"WorldStartRound",
	true,
	function(context)
		for _, faction_cooldowns in pairs(rhox_fossile_events_cooldown) do
			for dilemma_key, cooldown in pairs(faction_cooldowns) do
				if cooldown > 0 then
					faction_cooldowns[dilemma_key] = cooldown - 1
				end
			end
		end
	end,
	true
);





function rhox_fossil_ivory_road_event_handler(context)
	--package up some world state
	--generate an event

	local caravan_master = context:caravan_master();
	local faction = context:faction();

	if context:from():is_null_interface() or context:to():is_null_interface() then
		return false
	end;

	local from_node = context:caravan():position():network():node_for_position(context:from());
	local to_node = context:caravan():position():network():node_for_position(context:to());

	local route_segment = context:caravan():position():network():segment_between_nodes(
		from_node, to_node);

	if route_segment:is_null_interface() then
		return false
	end

	local list_of_regions = route_segment:regions();

	local num_regions;
	local event_region;
	--pick a region from the route at random - don't crash the game if empty
	if list_of_regions:is_empty() ~= true then
		num_regions = list_of_regions:num_items()
		event_region = list_of_regions:item_at(cm:random_number(num_regions - 1, 0)):region();
	else
		out.design("*** No Regions in an Ivory Road segment - Need to fix data in DaVE: campaign_map_route_segments ***")
		out.design("*** Rest of this script will fail ***")
	end;

	local bandit_list_of_regions = {};

	--override region if one is at war
	for i = 0, num_regions - 1 do
		out.design("iterate regions: " .. i)
		table.insert(bandit_list_of_regions, list_of_regions:item_at(i):region():name())

		out.design("Bandit for region: ")
		out.design(cm:model():world():caravans_system():banditry_for_region_by_key(
			list_of_regions:item_at(i):region():name()))

		if list_of_regions:item_at(i):region():owning_faction():at_war_with(context:faction()) then
			event_region = list_of_regions:item_at(i):region()
		end;
	end


	local bandit_threat = math.floor(cm:model():world():caravans_system():total_banditry_for_regions_by_key(
	bandit_list_of_regions) / num_regions);
	out.design("Average bandit threat: " .. tostring(bandit_threat));

	local conditions = {
		["caravan"] = context:caravan(),
		["caravan_master"] = caravan_master,
		["list_of_regions"] = list_of_regions,
		["event_region"] = event_region,
		["bandit_threat"] = bandit_threat,
		["faction"] = faction
	};

	out.design("Call generate event")
	local contextual_event, is_battle = rhox_fossil_generate_event(conditions);

	--if battle then waylay

	if is_battle == true and contextual_event ~= nil then
		out.design("Generated event " .. contextual_event .. ". Waylay a caravan")
		context:flag_for_waylay(contextual_event);
	elseif is_battle == false and contextual_event ~= nil then
		out.design("Generated event " .. contextual_event)
		context:flag_for_waylay(contextual_event);
		--needs to survive a save load at this point
	elseif is_battle == nil and contextual_event == nil then
		out.design("No caravan event this turn");
	end;
end

function rhox_fossil_generate_event(conditions)
	--look throught the events table and create a table for weighted roll
	--pick one and return the event name

	local weighted_random_list = {};
	local total_probability = 0;
	local i = 0;

	--build table for weighted roll
	for key, val in pairs(event_table) do
		i = i + 1;

		--Returns the probability of the event
		local args = val[1](conditions)
		local prob = args[1];
		total_probability = prob + total_probability;
		--Returns the name and target of the event
		local name_args = args[2];

		--Returns if a battle is possible from this event
		--i.e. does it need to waylay
		local is_battle = val[3];

		out.design("Adding " .. name_args .. " with probability: " .. prob)
		weighted_random_list[i] = { total_probability, name_args, is_battle }
	end

	--check all the probabilites until matched
	--local no_event_chance = 25;
	local no_event_chance = 1; --calm wants it active so 1 rather than 25
	local random_int = cm:random_number(total_probability + no_event_chance, 1);
	local is_battle = nil;
	local contextual_event_name = nil;

	out.design("********")
	out.design("Caravan Event -> Random number: " .. random_int .. " out of: " .. total_probability)
	out.design("********")
	for j = 1, i do
		if weighted_random_list[j][1] >= random_int then
			--out.design(tostring(weighted_random_list[j][1]).." is greater than "..tostring(random_int))
			contextual_event_name = weighted_random_list[j][2];
			is_battle = weighted_random_list[j][3];
			break;
		end
	end

	if cm:tol_campaign_key() then
		contextual_event_name = nil;
	end;

	return contextual_event_name, is_battle
end;

function rhox_fossil_read_out_event_params(event_string, num_args)
	local arg_table = {};

	local i = 0;
	for v in string.gmatch(event_string, "[_%w]+*") do
		i = i + 1;

		local substring = v:sub(1, #v - 1)
		arg_table[i] = substring;
	end

	return (arg_table)
end;

local function rhox_fossil_get_all_value(military_force)
	local total = 0;
	if is_militaryforce(military_force) then
		local unit_list = military_force:unit_list()
		for i = 1, unit_list:num_items() - 1 do --start at 1 to exclude the general
			local unit = unit_list:item_at(i)
			local unit_value = unit:get_unit_custom_battle_cost()
			total = total + unit_value
		end
	else
		out("Rhox fossil: No military_force found")
	end

	return total
end

function rhox_fossil_generate_attackers(bandit_threat, force_name, military_force)
	local difficulty = cm:get_difficulty(false);
	local turn_number = cm:turn_number();
	local caravan_army_strength = rhox_fossil_get_all_value(military_force)

	out("Rhox fossil: Current diffuiculty: " .. tostring(difficulty))
	out("Rhox fossil: Current army strength: " .. tostring(caravan_army_strength))

	out("Rhox fossil: Force name: " .. force_name)
	out.design("Generate caravan attackers for banditry: " .. bandit_threat)

	local size = 2
	local quality = 3 --TODO change this to other thing

	size = size + difficulty
	size = size + math.floor(turn_number / 10)
	size = size + math.floor(caravan_army_strength / 3000)

	if force_name == "thunder" then
		size = size + 4
	end

    if force_name == "geqoloambush" then
        size = math.floor(size/2)
    end

	if size > 19 then
		size = 19
	end


	if force_name == "ib_a" then
		force_name = { "rhox_fossil_pestilens" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return
		WH_Random_Army_Generator:generate_random_army("rhox_fossil_pestilens", "wh2_main_sc_skv_skaven", size, quality,
			true, false), enemy_force;                                                                                                                    --return force name so we can figure
	elseif force_name == "ib_b" then
		force_name = { "rhox_fossil_greenskin" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force; --return force name so we can figure out who to declare war
	elseif force_name == "ib_c" then
		force_name = { "rhox_fossil_crusader" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force; --return force name so we can figure out who to declare war
	elseif force_name == "ib_d" then
		force_name = { "rhox_fossil_tomb_raider" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force; --return force name so we can figure out who to declare war out who to declare war
	elseif force_name == "ib_e" then
		force_name = { "rhox_fossil_dark_elf" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return
		WH_Random_Army_Generator:generate_random_army("rhox_fossil_dark_elf", "wh2_main_sc_def_dark_elves", size, quality,
			true, false), enemy_force;                                                                                                                       --return force name so we can figure out who to declare war
	elseif force_name == "ib_f" then
		force_name = { "rhox_fossil_chorf" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force; --return force name so we can figure out who to declare war
	elseif force_name == "ib_g" then
		force_name = { "rhox_fossil_high_elf" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return
		WH_Random_Army_Generator:generate_random_army("rhox_fossil_high_elf", "wh2_main_sc_hef_high_elves", size, quality,
			true, false), enemy_force;                                                                                                                       --return force name so we can figure out who to declare war
	elseif force_name == "ib_h" then
		force_name = { "rhox_fossil_wood_elf" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return
		WH_Random_Army_Generator:generate_random_army("rhox_fossil_wood_elf", "wh_dlc05_sc_wef_wood_elves", size, quality,
			true, false), enemy_force;                                                                                                                       --return force name so we can figure out who to declare war
	elseif force_name == "rex" then
		force_name = { "rhox_fossil_rex" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force;
	elseif force_name == "quatzelotus_1" then
		force_name = { "rhox_fossil_quatzelotus_1" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force;
	elseif force_name == "quatzelotus_2" then
		force_name = { "rhox_fossil_quatzelotus_2" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force;
	elseif force_name == "quatzelotus_3" then
		force_name = { "rhox_fossil_quatzelotus_3" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return
		WH_Random_Army_Generator:generate_random_army("rhox_fossil_quatzelotus_3", "wh3_main_sc_ogr_ogre_kingdoms", size,
			quality, true, false), enemy_force;                                                                                                                      --return force name so we can figure
	elseif force_name == "thunder" then
		force_name = { "rhox_fossil_thunder" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force;
	elseif force_name == "geqolo_series" then
		force_name = { "rhox_fossil_geqolo_series" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force;
	elseif force_name == "geqoloambush" then
		force_name = { "rhox_fossil_qeqolo_ambush" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return random_army_manager:generate_force(enemy_force, size, false), enemy_force;
	else --failsafe
		force_name = { "rhox_fossil_tomb_raider" }
		local target_index = cm:random_number(#force_name, 1)
		local enemy_force = force_name[target_index]
		return
		WH_Random_Army_Generator:generate_random_army("rhox_fossil_tomb_raider", "wh_main_sc_emp_empire", size, quality,
			true, false), enemy_force;                                                                                                                     --return force name so we can figure out who to declare war
	end
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
cm:add_saving_game_callback(
	function(context)
		cm:save_named_value("rhox_fossil_units_excavated", UNITS_EXCAVATED, context)
		cm:save_named_value("rhox_fossil_check_table", RHOX_FOSSIL_CHECK_TABLE, context)
		cm:save_named_value("rhox_fossile_events_cooldown", rhox_fossile_events_cooldown, context)
		cm:save_named_value("rhox_fossil_rhox_fossil_character_fm_cqi_option", rhox_fossil_character_fm_cqi_option,
			context)
	end
)
cm:add_loading_game_callback(
	function(context)
		if cm:is_new_game() == false then
			UNITS_EXCAVATED = cm:load_named_value("rhox_fossil_units_excavated", UNITS_EXCAVATED, context)
			RHOX_FOSSIL_CHECK_TABLE = cm:load_named_value("rhox_fossil_check_table", RHOX_FOSSIL_CHECK_TABLE, context)
			rhox_fossile_events_cooldown = cm:load_named_value("rhox_fossile_events_cooldown",
				rhox_fossile_events_cooldown, context)
			rhox_fossil_character_fm_cqi_option = cm:load_named_value("rhox_fossil_rhox_fossil_character_fm_cqi_option",
				rhox_fossil_character_fm_cqi_option, context)
		end
	end
)