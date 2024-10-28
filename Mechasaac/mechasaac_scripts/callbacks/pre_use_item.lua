local PreUseItem = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PreUseItem:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_USE_ITEM, PreUseItem.main)
end


function PreUseItem:main(collectibleType, rng, player, useFlags, slot)
    local retVal = Mechasaac:PreUseItem(collectibleType, rng, player, useFlags, slot)
    if retVal ~= nil then
        return retVal
    end
end


return PreUseItem