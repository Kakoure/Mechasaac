local PreDevilApplyItems = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")


function PreDevilApplyItems:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_DEVIL_APPLY_ITEMS, PreDevilApplyItems.main)
end


function PreDevilApplyItems:main(chance)
    local retVal = Mechasaac:PreDevilApplyItems(chance)
    if retVal ~= nil then
        return retVal
    end
end


return PreDevilApplyItems