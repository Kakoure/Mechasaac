local PostTriggerTrinketAdded = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")
local EATSupplyChest = require("mechasaac_scripts.pickups.eatsupplychest")


function PostTriggerTrinketAdded:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TRIGGER_TRINKET_ADDED, PostTriggerTrinketAdded.main)

end


function PostTriggerTrinketAdded:main(player, trinket, firstTime)
    StratagemResupplyChest:RegnerateMechChests()
    EATSupplyChest:RegnerateMechChests()
end



return PostTriggerTrinketAdded