local PostEffectInit = {}
local MechUtil = require("mechasaac_scripts.common")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")
local MechMissileGlitchParticle = require("mechasaac_scripts.effects.mechmissileglitchparticle")
local MechMissileGlitchExplosion = require("mechasaac_scripts.effects.mechmissileglitchexplosion")

function PostEffectInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMechHarpoon, MechUtil.EntityVariants.MECHA_HARPOON)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMechMissileGTrail, MechUtil.EffectVarants.MECHA_MISSILE_GTRAIL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMechMissileGExp, MechUtil.EffectVarants.MECHA_MISSILE_GEXP)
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

return PostEffectInit