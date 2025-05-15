local PostEffectUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")
local MechMissileGlitchParticle = require("mechasaac_scripts.effects.mechmissileglitchparticle")
local MechMissileGlitchExplosion = require("mechasaac_scripts.effects.mechmissileglitchexplosion")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local StratagemMissle = require("mechasaac_scripts.effects.stratagemmissile")
local StratagemLid = require("mechasaac_scripts.effects.stratagemlid")
local StratagemResupply = require("mechasaac_scripts.effects.stratagemresupply")
local EATSupply = require("mechasaac_scripts.effects.eatsupply")
local RecruitSupply = require("mechasaac_scripts.effects.recruitsupply")
local VoidPip = require("mechasaac_scripts.effects.voidpip")
local MiniSwing = require("mechasaac_scripts.effects.miniswing")
local WorkSuit = require("mechasaac_scripts.items.worksuit")
local DimRift = require("mechasaac_scripts.effects.dimRift")
local SnowDrop = require("mechasaac_scripts.effects.snowdrop")
local Lightning = require("mechasaac_scripts.effects.lightning")
local MedicalHarpoon = require("mechasaac_scripts.projectiles.medicalHarpoon")
local BreachBombPlaced = require("mechasaac_scripts.effects.breachBombPlaced")
local ModNotif = require("mechasaac_scripts.effects.moduleNotif")
local BulletCasing = require("mechasaac_scripts.effects.bulletCasing")
local ImplosionBlackHole = require("mechasaac_scripts.effects.implosionBlackHole")
local LethalDropship = require("mechasaac_scripts.effects.lethalDropship")
local Sling = require("mechasaac_scripts.effects.sling")

function PostEffectUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechHarpoon, MechUtil.EntityVariants.MECHA_HARPOON)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechMissileGTrail, MechUtil.EffectVariants.MECHA_MISSILE_GTRAIL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechMissileGExp, MechUtil.EffectVariants.MECHA_MISSILE_GEXP)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainStratMissile, MechUtil.EntityVariants.STRATAGEM_MISSILE)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainStratLid, MechUtil.EffectVariants.STRATAGEM_LID)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainStratResupply, MechUtil.EffectVariants.STRATAGEM_RESUPPLY)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainEATSupply, MechUtil.EffectVariants.EAT_SUPPLY)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainRecruitSupply, MechUtil.EffectVariants.RECRUIT_SUPPLY)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainVoidPip, MechUtil.EffectVariants.VOID_PIP)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMiniSwing, MechUtil.EffectVariants.MINI_SWING)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainBellDinger, MechUtil.EffectVariants.BELL_DINGER)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainLethalDoor, MechUtil.EffectVariants.LETHAL_DOOR)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainDimRift, MechUtil.EffectVariants.DIM_RIFT)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainSnowDrop, MechUtil.EffectVariants.SNOWDROP)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainLightning, MechUtil.EffectVariants.CLIMATELIGHTNING)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMedicalHarpoon, MechUtil.EntityVariants.MEDICAL_HARPOON)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainBreachBombPlaced, MechUtil.EffectVariants.BREACHBOMBPLANTED)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainModNotif, MechUtil.EffectVariants.MODNOTIF)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainBulletCasing, MechUtil.EffectVariants.BULLETCASING)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainImplosionBlackHole, MechUtil.EffectVariants.IMPLOSION_BLACK_HOLE)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainLethalDropship, MechUtil.EffectVariants.LETHAL_DROPSHIP)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainSling, MechUtil.EffectVariants.SLING)
end


function PostEffectUpdate:main(effect)

end

function PostEffectUpdate:mainMechHarpoon(effect)
    MechHarpoon:PostEffectUpdateHarpoon(effect)
end

function PostEffectUpdate:mainMechMissileGTrail(effect)
    MechMissileGlitchParticle:PostEffectUpdateGTrail(effect)
end

function PostEffectUpdate:mainMechMissileGExp(effect)
    MechMissileGlitchExplosion:PostEffectUpdateGExp(effect)
end

function PostEffectUpdate:mainStratagemBall(effect)
    StratagemBall:PostEffectUpdateStratagemBall(effect)
end

function PostEffectUpdate:mainStratMissile(effect)
    StratagemMissle:PostEffectUpdateStratMissile(effect)
end

function PostEffectUpdate:mainStratLid(effect)
    StratagemLid:PostEffectUpdateStratLid(effect)
end

function PostEffectUpdate:mainStratResupply(effect)
    StratagemResupply:PostEffectUpdateStratResupply(effect)
end

function PostEffectUpdate:mainEATSupply(effect)
    EATSupply:PostEffectUpdateEATSupply(effect)
end

function PostEffectUpdate:mainRecruitSupply(effect)
    RecruitSupply:PostEffectUpdateRecruitSupply(effect)
end

function PostEffectUpdate:mainVoidPip(effect)
    VoidPip:PostEffectUpdateVoidPip(effect)
end

function PostEffectUpdate:mainMiniSwing(effect)
    MiniSwing:PostEffectUpdateSwing(effect)
end

function PostEffectUpdate:mainBellDinger(effect)
    WorkSuit:PostEffectUpdateBellDinger(effect)
end

function PostEffectUpdate:mainLethalDoor(effect)
    WorkSuit:PostEffectUpdateLethalDoor(effect)
end

function PostEffectUpdate:mainDimRift(effect)
    DimRift:PostEffectUpdateDimRift(effect)
end

function PostEffectUpdate:mainSnowDrop(effect)
    SnowDrop:PostEffectUpdateSnowDrop(effect)
end

function PostEffectUpdate:mainLightning(effect)
    Lightning:PostEffectUpdateLightning(effect)
end

function PostEffectUpdate:mainMedicalHarpoon(effect)
    MedicalHarpoon:PostEffectUpdateHarpoon(effect)
end

function PostEffectUpdate:mainBreachBombPlaced(effect)
    BreachBombPlaced:PostEffectUpdateBreachBomb(effect)
end

function PostEffectUpdate:mainModNotif(effect)
    ModNotif:PostEffectUpdateModNotif(effect)
end

function PostEffectUpdate:mainBulletCasing(effect)
    BulletCasing:PostEffectUpdateBulletCasing(effect)
end

function PostEffectUpdate:mainImplosionBlackHole(effect)
    ImplosionBlackHole:PostEffectUpdateImplosionBlackHole(effect)
end


function PostEffectUpdate:mainLethalDropship(effect)
    LethalDropship:PostEffectUpdateLethalDropship(effect)
end

function PostEffectUpdate:mainSling(effect)
    Sling:PostEffectUpdateSling(effect)
end

return PostEffectUpdate