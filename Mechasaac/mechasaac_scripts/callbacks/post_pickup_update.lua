local PostPickupUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")

function PostPickupUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.main, PickupVariant.PICKUP_COLLECTIBLE)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.mainRubble, MechUtil.PickupVariants.MECHA_RUBBLE)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.mainStratChest, MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST)
end


function PostPickupUpdate:main(pickup)

end

function PostPickupUpdate:mainCollectible(pickup)
    
end

function PostPickupUpdate:mainRubble(pickup)
    MechRubble:PostPickupUpdateRubble(pickup)
end

function PostPickupUpdate:mainStratChest(pickup)
    StratagemResupplyChest:PostPickupUpdateStratChest(pickup)
end



return PostPickupUpdate