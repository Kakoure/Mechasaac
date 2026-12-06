local SaveManager = require("mechasaac_scripts.util.save_manager")
local MechCore = {}
local version = "1.0.1"

local LoadedScripts = {}
local LoadedPriorityScripts = {}

function MechCore:init()
    Mechasaac = RegisterMod("Mechasaac", 1)
    SaveManager.Init(Mechasaac)
    if not REPENTANCE then return end
    if not REPENTOGON then
        print("MECHASAAC: REPENTOGON not enabled! Cancelling mod script loading...")
        return
    end


    local CallbacksToLoad = {
        "(chapi)pre_add_health",
        "(custom)post_call_mech",
        "(custom)post_mech_doubletap",
        "(custom)post_mech_harpoon",
        "(custom)post_mech_laser",
        "(custom)post_mech_missile",
        "(custom)post_mech_self_destruct",
        "entity_take_dmg",
        "evaluate_cache",
        "familiar_init",
        "familiar_update",
        "get_shader_params",
        "input_action",
        "npc_update",
        "player_grid_collision",
        "post_add_collectible",
        "post_bomb_init",
        "post_bomb_update",
        "post_completion_event",
        "post_effect_init",
        "post_effect_render",
        "post_effect_update",
        "post_entity_kill",
        "post_entity_remove",
        "post_familiar_collision",
        "post_familiar_render",
        "post_fire_bomb",
        "post_fire_brimstone",
        "post_fire_tear",
        "post_fire_tech_laser",
        "post_game_started",
        "post_laser_collision",
        "post_laser_update",
        "post_new_level",
        "post_new_room",
        "post_npc_death",
        "post_npc_init",
        "post_npc_render",
        "post_peffect_update",
        "post_pickup_init",
        "post_pickup_render",
        "post_pickup_update",
        "post_player_init",
        "post_pickup_selection",
        "post_player_render",
        "post_player_revive",
        "post_player_update",
        "post_player_use_bomb",
        "post_playerhud_render_hearts",
        "post_projectile_init",
        "post_projectile_update",
        "post_render",
        "post_saveslot_load",
        "post_tear_init",
        "post_tear_update",
        "post_trigger_collectible_removed",
        "post_trigger_trinket_added",
        "post_trigger_trinket_removed",
        "post_update",
        "post_weapon_fire",
        "pre_add_collectible",
        "pre_bomb_collision",
        "pre_bomb_render",
        "pre_devil_apply_items",
        "pre_effect_render",
        "pre_entity_spawn",
        "pre_familiar_render",
        "pre_new_room",
        "pre_npc_update",
        "pre_pickup_collision",
        "pre_pickup_get_loot_list",
        "pre_planetarium_apply_items",
        "pre_player_use_bomb",
        "pre_player_add_hearts",
        "pre_player_collision",
        "pre_player_render",
        "pre_playerhud_render_hearts",
        "pre_room_exit",
        "pre_spawn_clean_award",
        "pre_use_item",
        "trigger_player_death_post_check_revives",
        "use_card",
        "use_item",
        "use_pill",
    }

    local PriorityScriptsToLoad = {
        "mechasaac_scripts.compat.CHAPI",
        "mechasaac_scripts.misc.imgui",
    }

    local ScriptsToLoad = {
        "mechasaac_scripts.compat.EID",
        "mechasaac_scripts.compat.TheFuture",
        "mechasaac_scripts.compat.UniqueProgressBarIcons",
        "mechasaac_scripts.compat.FF",
        "mechasaac_scripts.compat.Sheriff",
        "mechasaac_scripts.compat.Epiphany",
        "mechasaac_scripts.compat.CustomCoopGhosts",
        "mechasaac_scripts.compat.BirthcakeRebaked",
        "mechasaac_scripts.compat.UniqueMinisaacs",
    }

    --load required scripts--
    for i = 1, #PriorityScriptsToLoad do
        LoadedPriorityScripts[i] = require(PriorityScriptsToLoad[i])
    end

    for i = 1, #ScriptsToLoad do
        LoadedScripts[i] = require(ScriptsToLoad[i])
    end

    MechCore:LoadPriority()

    --load required callbacks--
    for i = 1, #CallbacksToLoad do
        local callback = require("mechasaac_scripts.callbacks." .. CallbacksToLoad[i])
        callback:init(Mechasaac)
    end
    

    Mechasaac:AddCallback(ModCallbacks.MC_POST_MODS_LOADED, MechCore.LoadCompat)



    local debugMessage = Mechasaac.Name .. " v" .. version .. " loaded successfully\n"
    Isaac.ConsoleOutput(debugMessage)
    Isaac.DebugString(debugMessage)
end

function MechCore:LoadPriority()
    for i = 1, #LoadedPriorityScripts do
        local script = LoadedPriorityScripts[i]
        script:init()
    end
end

function MechCore:LoadCompat()
    for i = 1, #LoadedScripts do
        local script = LoadedScripts[i]
        script:init()
    end
end

return MechCore

