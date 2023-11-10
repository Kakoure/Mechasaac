local PostEffectUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")

function PostEffectUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, PostEffectUpdate.mainMechHarpoon, MechUtil.EntityVariants.MECHA_HARPOON)
end


function PostEffectUpdate:main(effect)
end

function PostEffectUpdate:mainMechHarpoon(effect)
    MechHarpoon:PostEffectUpdateHarpoon(effect)
end

return PostEffectUpdate