local PostEffectUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")
local MechMissileGlitchParticle = require("mechasaac_scripts.effects.mechmissileglitchparticle")
local MechMissileGlitchExplosion = require("mechasaac_scripts.effects.mechmissileglitchexplosion")

function PostEffectUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechHarpoon, MechUtil.EntityVariants.MECHA_HARPOON)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechMissileGTrail, MechUtil.EffectVarants.MECHA_MISSILE_GTRAIL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechMissileGExp, MechUtil.EffectVarants.MECHA_MISSILE_GEXP)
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

return PostEffectUpdate