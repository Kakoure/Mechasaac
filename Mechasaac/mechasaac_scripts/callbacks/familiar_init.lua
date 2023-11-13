local FamiliarInit = {}
local MechUtil = require("mechasaac_scripts.common")
local Robobaby3test = require("mechasaac_scripts.items.robobaby3test")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")

function FamiliarInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.main)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainRobobaby3, MechUtil.FamiliarVariants.ROBOBABY3TEST)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainMechaDrone, MechUtil.FamiliarVariants.MECHA_DRONE)
end


function FamiliarInit:main(baby)

end

function FamiliarInit:mainRobobaby3(baby)
    Robobaby3test:FamiliarInitRobobaby3(baby)
end

function FamiliarInit:mainMechaDrone(baby)
    MechaDrone:FamiliarInitDrone(baby)
end

return FamiliarInit