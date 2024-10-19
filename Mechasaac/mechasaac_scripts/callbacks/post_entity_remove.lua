local PostEntityRemove = {}
local MechUtil = require("mechasaac_scripts.common")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")
local MedicalHarpoon = require("mechasaac_scripts.projectiles.medicalHarpoon")

function PostEntityRemove:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_ENTITY_REMOVE, PostEntityRemove.main)
    mod:AddCallback(ModCallbacks.MC_POST_ENTITY_REMOVE, PostEntityRemove.mainEffect, EntityType.ENTITY_EFFECT)
end


function PostEntityRemove:main(entity)
end

function PostEntityRemove:mainEffect(entity)
    MechHarpoon:PostEntityRemoveHarpoon(entity)
    MedicalHarpoon:PostEntityRemoveHarpoon(entity)
end

return PostEntityRemove