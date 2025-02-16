local PostEffectInit = {}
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
local DimRift = require("mechasaac_scripts.effects.dimRift")
local SnowDrop = require("mechasaac_scripts.effects.snowdrop")
local Lightning = require("mechasaac_scripts.effects.lightning")
local MedicalHarpoon = require("mechasaac_scripts.projectiles.medicalHarpoon")
local BreachBombPlaced = require("mechasaac_scripts.effects.breachBombPlaced")
local ModNotif = require("mechasaac_scripts.effects.moduleNotif")
local BulletCasing = require("mechasaac_scripts.effects.bulletCasing")

function PostEffectInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMechHarpoon, MechUtil.EntityVariants.MECHA_HARPOON)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMechMissileGTrail, MechUtil.EffectVarants.MECHA_MISSILE_GTRAIL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMechMissileGExp, MechUtil.EffectVarants.MECHA_MISSILE_GEXP)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainStratMissile, MechUtil.EntityVariants.STRATAGEM_MISSILE)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainStratLid, MechUtil.EffectVarants.STRATAGEM_LID)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainStratResupply, MechUtil.EffectVarants.STRATAGEM_RESUPPLY)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainEATSupply, MechUtil.EffectVarants.EAT_SUPPLY)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainRecruitSupply, MechUtil.EffectVarants.RECRUIT_SUPPLY)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainVoidPip, MechUtil.EffectVarants.VOID_PIP)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMiniSwing, MechUtil.EffectVarants.MINI_SWING)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainDimRift, MechUtil.EffectVarants.DIM_RIFT)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainSnowDrop, MechUtil.EffectVarants.SNOWDROP)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainLightning, MechUtil.EffectVarants.CLIMATELIGHTNING)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMedicalHarpoon, MechUtil.EntityVariants.MEDICAL_HARPOON)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainBreachBombPlaced, MechUtil.EffectVarants.BREACHBOMBPLANTED)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainModNotif, MechUtil.EffectVarants.MODNOTIF)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainBulletCasing, MechUtil.EffectVarants.BULLETCASING)
end


function PostEffectInit:main(effect)
end

function PostEffectInit:mainMechHarpoon(effect)
    MechHarpoon:PostEffectInitHarpoon(effect)
end

function PostEffectInit:mainMechMissileGTrail(effect)
    MechMissileGlitchParticle:PostEffectInitGTrail(effect)
end

function PostEffectInit:mainMechMissileGExp(effect)
    MechMissileGlitchExplosion:PostEffectInitGExp(effect)
end

function PostEffectInit:mainStratagemBall(effect)
    StratagemBall:PostEffectInitStratagemBall(effect)
end

function PostEffectInit:mainStratMissile(effect)
    StratagemMissle:PostEffectInitStratMissile(effect)
end

function PostEffectInit:mainStratLid(effect)
    StratagemLid:PostEffectInitStratLid(effect)
end

function PostEffectInit:mainStratResupply(effect)
    StratagemResupply:PostEffectInitStratResupply(effect)
end

function PostEffectInit:mainEATSupply(effect)
    EATSupply:PostEffectInitEATSupply(effect)
end

function PostEffectInit:mainRecruitSupply(effect)
    RecruitSupply:PostEffectInitRecruitSupply(effect)
end

function PostEffectInit:mainVoidPip(effect)
    VoidPip:PostEffectInitVoidPip(effect)
end

function PostEffectInit:mainMiniSwing(effect)
    MiniSwing:PostEffectInitSwing(effect)
end

function PostEffectInit:mainDimRift(effect)
    DimRift:PostEffectInitDimRift(effect)
end

function PostEffectInit:mainSnowDrop(effect)
    SnowDrop:PostEffectInitSnowDrop(effect)
end

function PostEffectInit:mainLightning(effect)
    Lightning:PostEffectInitLightning(effect)
end

function PostEffectInit:mainMedicalHarpoon(effect)
    MedicalHarpoon:PostEffectInitHarpoon(effect)
end

function PostEffectInit:mainBreachBombPlaced(effect)
    BreachBombPlaced:PostEffectInitBreachBomb(effect)
end

function PostEffectInit:mainModNotif(effect)
    ModNotif:PostEffectInitModNotif(effect)
end

function PostEffectInit:mainBulletCasing(effect)
    BulletCasing:PostEffectInitBulletCasing(effect)
end

return PostEffectInit