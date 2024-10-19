local PostEntityKill = {}
local MechUtil = require("mechasaac_scripts.common")
local MedicalHarpoon = require("mechasaac_scripts.projectiles.medicalHarpoon")

function PostEntityKill:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_ENTITY_KILL, PostEntityKill.main)
end


function PostEntityKill:main(entity)
    MedicalHarpoon:PostEntityKill(entity)
end


return PostEntityKill