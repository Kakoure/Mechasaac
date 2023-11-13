local FamiliarRender = {}
local MechUtil = require("mechasaac_scripts.common")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")

function FamiliarRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.mainDrone, MechUtil.FamiliarVariants.MECHA_DRONE)
end


function FamiliarRender:main(baby)

end


function FamiliarRender:mainDrone(baby)
    MechaDrone:FamiliarRenderDrone(baby)
end



return FamiliarRender