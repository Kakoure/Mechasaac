local PostTriggerCollectibleRemoved = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")


function PostTriggerCollectibleRemoved:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TRIGGER_COLLECTIBLE_REMOVED, PostTriggerCollectibleRemoved.main)

end


function PostTriggerCollectibleRemoved:main(player, collectible)
    StratagemResupplyChest:RegnerateMechChests()
end



return PostTriggerCollectibleRemoved