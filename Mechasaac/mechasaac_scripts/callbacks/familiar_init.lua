local FamiliarInit = {}
local MechUtil = require("mechasaac_scripts.common")
local Robobaby3test = require("mechasaac_scripts.items.robobaby3test")

function FamiliarInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.main)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainRobobaby3, MechUtil.FamiliarVariants.ROBOBABY3TEST)
end


function FamiliarInit:main(baby)

end

function FamiliarInit:mainRobobaby3(baby)
    Robobaby3test:FamiliarInitRobobaby3(baby)
end

return FamiliarInit