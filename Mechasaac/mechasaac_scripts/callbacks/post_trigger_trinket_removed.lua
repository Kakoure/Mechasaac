local PostTriggerTrinketRemoved = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")


function PostTriggerTrinketRemoved:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TRIGGER_TRINKET_REMOVED, PostTriggerTrinketRemoved.main)

end


function PostTriggerTrinketRemoved:main(player, trinket)
    StratagemResupplyChest:RegnerateMechChests()
end



return PostTriggerTrinketRemoved