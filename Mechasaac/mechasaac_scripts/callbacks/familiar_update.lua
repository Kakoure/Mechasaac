local FamiliarUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Robobaby3test = require("mechasaac_scripts.items.robobaby3test")

function FamiliarUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.main)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarUpdate.mainRobobaby3, MechUtil.FamiliarVariants.ROBOBABY3TEST)
end


function FamiliarUpdate:main(baby)

end

function FamiliarUpdate:mainRobobaby3(baby)
    Robobaby3test:FamiliarUpdateRobobaby3(baby)
end


return FamiliarUpdate