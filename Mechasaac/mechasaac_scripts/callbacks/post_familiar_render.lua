local FamiliarRender = {}
local MechUtil = require("mechasaac_scripts.common")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MechaDefenseDrone = require("mechasaac_scripts.familiars.mechadefensedrone")

function FamiliarRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.mainDrone, MechUtil.FamiliarVariants.MECHA_DRONE)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.mainDefenseDrone, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE)
end


function FamiliarRender:main(baby, renderOffset)

end


function FamiliarRender:mainDrone(baby, renderOffset)
    MechaDrone:FamiliarRenderDrone(baby, renderOffset)
end

function FamiliarRender:mainDefenseDrone(baby, renderOffset)
    MechaDefenseDrone:FamiliarRenderDrone(baby, renderOffset)
end



return FamiliarRender