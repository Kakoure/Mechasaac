local PostEffectUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")
local MechMissileGlitchParticle = require("mechasaac_scripts.effects.mechmissileglitchparticle")
local MechMissileGlitchExplosion = require("mechasaac_scripts.effects.mechmissileglitchexplosion")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local StratagemMissle = require("mechasaac_scripts.effects.stratagemmissile")

function PostEffectUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechHarpoon, MechUtil.EntityVariants.MECHA_HARPOON)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechMissileGTrail, MechUtil.EffectVarants.MECHA_MISSILE_GTRAIL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechMissileGExp, MechUtil.EffectVarants.MECHA_MISSILE_GEXP)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainStratMissile, MechUtil.EntityVariants.STRATAGEM_MISSILE)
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

return PostEffectUpdate