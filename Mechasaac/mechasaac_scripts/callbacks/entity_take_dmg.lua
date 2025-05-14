local EntityTakeDmg = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")
local MechaDefenseDrone = require("mechasaac_scripts.familiars.mechadefensedrone")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local MediaPlayer = require("mechasaac_scripts.items.mediaplayer")
local PowerCore = require("mechasaac_scripts.items.powercore")
local StratagemSphere = require("mechasaac_scripts.items.stratagemsphere")
local EAT17 = require("mechasaac_scripts.pickups.eat17")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local ATG = require("mechasaac_scripts.items.atgMissileLauncher")
local ExplosiveCell = require("mechasaac_scripts.items.explosiveCell")
local DecrepitMech = require("mechasaac_scripts.npcs.decrepitMech")
local DavidB = require("mechasaac_scripts.characters.davidb")


function EntityTakeDmg:init(mod)
    mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, EntityTakeDmg.main)
    mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, EntityTakeDmg.mainPlayer, EntityType.ENTITY_PLAYER)
    mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, EntityTakeDmg.mainFamiliar, EntityType.ENTITY_FAMILIAR)
    mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, EntityTakeDmg.mainDecrepitMech, MechUtil.EntityTypes.DECREPIT_MECH)
    mod:AddPriorityCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, CallbackPriority.IMPORTANT, EntityTakeDmg.mainPlayerEarly, EntityType.ENTITY_PLAYER)
end


function EntityTakeDmg:main(entity, amount, damageFlags, source, countdownframes)
    local retVal = MechRubble:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    retVal = MechMissile:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = MediaPlayer:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = Mechasaac:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = StratagemSphere:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = EAT17:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = ATG:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = ExplosiveCell:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = DavidB:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function EntityTakeDmg:mainPlayer(entity, amount, damageFlags, source, countdownframes)
    local retVal = Mechasaac:EntityTakeDmgPlayer(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    local retVal = DavidB:EntityTakeDmgPlayer(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function EntityTakeDmg:mainFamiliar(entity, amount, damageFlags, source, countdownframes)
    local retVal = MechaDefenseDrone:EntityTakeDmgFamiliar(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = CustomMini:EntityTakeDmgFamiliar(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end

    retVal = ExplosiveCell:EntityTakeDmgFamiliar(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function EntityTakeDmg:mainDecrepitMech(entity, amount, damageFlags, source, countdownframes)
    local retVal = DecrepitMech:EntityTakeDmgDecrepitMech(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function EntityTakeDmg:mainPlayerEarly(entity, amount, damageFlags, source, countdownframes)    
    local retVal = PowerCore:EntityTakeDmgPlayerEarly(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    retVal = Mechasaac:EntityTakeDmgPlayerEarly(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

return EntityTakeDmg