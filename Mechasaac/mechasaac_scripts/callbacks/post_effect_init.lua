local PostEffectInit = {}
local MechUtil = require("mechasaac_scripts.common")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")

function PostEffectInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_INIT, PostEffectInit.mainMechHarpoon, MechUtil.EntityVariants.MECHA_HARPOON)
end


function PostEffectInit:main(effect)
end

function PostEffectInit:mainMechHarpoon(effect)
    MechHarpoon:PostEffectInitHarpoon(effect)
end

return PostEffectInit