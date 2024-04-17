local PostPickupInit = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")

function PostPickupInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_INIT, PostPickupInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_INIT, PostPickupInit.mainCollectible, PickupVariant.PICKUP_COLLECTIBLE)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_INIT, PostPickupInit.mainRubble, MechUtil.PickupVariants.MECHA_RUBBLE)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_INIT, PostPickupInit.mainStratChest, MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST)
end


function PostPickupInit:main(pickup)
    Mechasaac:PostPickupInit(pickup)
end

function PostPickupInit:mainCollectible(pickup)
    
end

function PostPickupInit:mainRubble(pickup)
    MechRubble:PostPickupInitRubble(pickup)
end

function PostPickupInit:mainStratChest(pickup)
    StratagemResupplyChest:PostPickupInitStratChest(pickup)
end

return PostPickupInit