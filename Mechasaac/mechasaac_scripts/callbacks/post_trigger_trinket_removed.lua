local PostTriggerTrinketRemoved = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")
local EATSupplyChest = require("mechasaac_scripts.pickups.eatsupplychest")


function PostTriggerTrinketRemoved:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TRIGGER_TRINKET_REMOVED, PostTriggerTrinketRemoved.main)

end


function PostTriggerTrinketRemoved:main(player, trinket)
    StratagemResupplyChest:RegnerateMechChests()
    EATSupplyChest:RegnerateMechChests()
end



return PostTriggerTrinketRemoved