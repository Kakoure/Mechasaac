local EvaluateCache = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MediaPlayer = require("mechasaac_scripts.items.mediaplayer")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local CharacterSheet = require("mechasaac_scripts.items.charactersheet")
local MedicalDrone = require("mechasaac_scripts.familiars.medicalDrone")
local MedicalHarpoon = require("mechasaac_scripts.projectiles.medicalHarpoon")
local MechChainsaw = require("mechasaac_scripts.effects.mechChainsaw")
local TearConcentrate = require("mechasaac_scripts.trinkets.tearConcentrate")


function EvaluateCache:init(mod)
    mod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, EvaluateCache.main)
    mod:AddPriorityCallback(ModCallbacks.MC_EVALUATE_CACHE, CallbackPriority.LATE, EvaluateCache.mainLate)
end


function EvaluateCache:main(player, cacheFlag)
    MediaPlayer:EvaluateCache(player, cacheFlag)
    MechaDrone:EvaluateCache(player, cacheFlag)
    Mechasaac:EvaluateCache(player, cacheFlag)
    StratagemBall:EvaluateCache(player, cacheFlag)
    CharacterSheet:EvaluateCache(player, cacheFlag)
    MedicalDrone:EvaluateCache(player, cacheFlag)
    MedicalHarpoon:EvaluateCache(player, cacheFlag)
    MechChainsaw:EvaluateCache(player, cacheFlag)
end

function EvaluateCache:mainLate(player, cacheFlag)
    Mechasaac:EvaluateCacheLate(player, cacheFlag)
    TearConcentrate:EvaluateCacheLate(player, cacheFlag)
end

return EvaluateCache