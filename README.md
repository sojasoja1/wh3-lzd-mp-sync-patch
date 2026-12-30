# WH3 Lizardmen Multiplayer Sync Patch (`zzz_lzd_mp_sync_patch.pack`)

A single override `.pack` mod for **Total War: Warhammer III** that fixes verified multiplayer desync bugs across:

1. **Lustria Rises - Lizardmen Overhaul** (`!obsidian_lustria_rises.pack`)
2. **Eternal Dynasties - Medallion of Chaqua** (`eternal_dynasties.pack`)
3. **Lost Calm: Jurassic Normal** (`!!!lost_calm_jurassic_normal.pack`)

> **Target Setup:** Designed for multiplayer campaigns with **1 human Lizardmen player** (e.g., co-op with a non-Lizardmen partner). Every player in the lobby must load the exact same `zzz_lzd_mp_sync_patch.pack`.

---

## Verified Fixes Included

### Lustria Rises (`!obsidian_lustria_rises.pack`)
- **`src/script/campaign/mod/obsidian_skink_priest_replacer.lua`**
  - Replaced unsynced `math.random(#replacement_trait_pool)` with synced `cm:random_number(...)`.
  - Replaced wall-clock `os.clock()` + `cm:repeat_callback(...)` polling with a deterministic `FactionTurnStart` queue processed in sorted CQI order.
  - Replaced non-deterministic `pairs(priest_replacement_map)` lookup with sorted key iteration.
- **`src/script/campaign/mod/obsidian_spawning_trait_replacer.lua`**
  - Replaced unsynced `math.random(#fallback_options)` with synced `cm:random_number(...)`.
  - Replaced non-deterministic `pairs(skill_to_artset)` iteration with sorted key iteration.
  - Removed wall-clock `cm:callback(..., 0.3)` around `cm:add_character_model_override`.
- **`src/script/campaign/mod/obsidian_recruitment_rework.lua`**
  - Fixed `get_province_key(region)` calling nonexistent `province:name()` (switched to `region:province_name()` with `:key()` fallback), eliminating ~25+ MB per 10 min of `RLH_global_error_log.txt` spam and reducing `Update starvation` hitches.
  - Replaced the `cm:get_local_faction(true)` gate around `update_province_pool(region)` with a deterministic loop over all human Lizardmen factions so every client updates pools identically.

### Eternal Dynasties — Medallion of Chaqua (`eternal_dynasties.pack`)
- **`src/script/campaign/mod/eternal_dynasties.lua`**
  - Resolved the single human Lizardmen faction deterministically across **all** clients in multiplayer instead of calling `cm:get_local_faction_name(true)`.
  - Simulation init now runs identically on every machine; UI resize/radial buttons run only on the Lizardmen player's client.
- **`src/script/campaign/mod/eternal_dynasties_settings_manager.lua`**
  - Locked configuration settings to built-in defaults in multiplayer so differing local `eternal_dynasties_settings.cfg` files cannot cause desyncs.
- **`src/script/campaign/mod/eternal_dynasties_lizardmen_ui_campaign_manager.lua`**
  - Gated toolbar/timer/welcome screen UI strictly on `cm:get_local_faction_name(true) == faction_name`.
  - Fixed `EternalDynasties_LizardmenTurnEndListener` so it fires only for the tracked Lizardmen faction instead of every human player's turn end.
  - Fixed `EternalDynasties_RegionFactionChangeEventListener` to use deterministic `m_LocalFactionName` instead of `cm:get_local_faction_name(true)`.

### Lost Calm: Jurassic Normal (`!!!lost_calm_jurassic_normal.pack`)
- **`src/script/campaign/wh3_main_combi/mod/rhox_fossil.lua`**
  - Removed the `cm:get_local_faction(true)` guard around `cm:set_script_state("caravan_camera_x"/"y", ...)`.
  - Deep-copied `units_excavated_template` per faction instead of assigning a shared table reference.
  - Applied `rhox_fossil_adjust_end_node_value(...)` synchronously instead of inside a 5-second wall-clock `cm:callback(..., 5)`.
- **`src/script/campaign/wh3_main_combi/mod/rhox_mar_replace_vanilla.lua`**
  - Applied `self:adjust_end_node_value(...)` synchronously instead of inside a 5-second wall-clock `cm:callback(..., 5)`.

---

## Installation & Load Order

> **CRITICAL (TW:WH3 Load Order Rule):** In Total War: Warhammer III, mods listed **at the TOP (first)** override mods listed **below (last)**. Because this filename starts with `zzz_`, you **must drag it ABOVE** all three target mods in the launcher!

1. Copy `dist/zzz_lzd_mp_sync_patch.pack` into your Warhammer 3 `data\` folder (e.g. `E:\SteamLibrary\steamapps\common\Total War WARHAMMER III\data\`), or subscribe via Steam Workshop.
2. Enable it in the launcher **for every player**.
3. Ensure the load order places **`zzz_lzd_mp_sync_patch.pack` ABOVE (before)** all three mods:
   1. **`zzz_lzd_mp_sync_patch.pack`** *(this patch — MUST be higher/above the 3 mods below!)*
   2. `MIXER - Mixu's Unlocker` (`!b_mixer.pack`)
   3. `Lustria Rises - Lizardmen Overhaul` (`!obsidian_lustria_rises.pack`)
   4. `Eternal Dynasties - Medallion of Chaqua` (`eternal_dynasties.pack`)
   5. `Lost Calm: Jurassic Normal` (`!!!lost_calm_jurassic_normal.pack`)
4. Start a **new campaign** to test (existing desynced saves may already carry divergent state).

## Rebuilding the `.pack`

After editing any script under `src/`:

```powershell
.\build_pack.ps1
```

This rebuilds `dist/zzz_lzd_mp_sync_patch.pack` (PFH5 Mod format, uncompressed for deterministic builds and easy diffing).

## Upstream Maintenance Note

Because this patch overrides entire Lua files from the upstream Workshop mods, check for diffs if any of the three mods updates on Steam Workshop and re-apply the `[MP SYNC PATCH]` sections accordingly.
