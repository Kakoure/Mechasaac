local PrePickupGetLootList = {}
local MechUtil = require("mechasaac_scripts.common")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")
local EATSupplyChest = require("mechasaac_scripts.pickups.eatsupplychest")

function PrePickupGetLootList:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_GET_LOOT_LIST, PrePickupGetLootList.main)
end


function PrePickupGetLootList:main(pickup, shouldAdvance)
    local retVal = StratagemResupplyChest:PrePickupGetLootList(pickup)
    if retVal ~= nil then
        return retVal
    end
end

return PrePickupGetLootList