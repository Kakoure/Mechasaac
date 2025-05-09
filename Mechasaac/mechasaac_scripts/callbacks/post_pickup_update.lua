local PostPickupUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")
local EATSupplyChest = require("mechasaac_scripts.pickups.eatsupplychest")
local EAT17 = require("mechasaac_scripts.pickups.eat17")
local LethalDropshipChest = require("mechasaac_scripts.pickups.lethalDropshipChest")

function PostPickupUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.main, PickupVariant.PICKUP_COLLECTIBLE)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.mainRubble, MechUtil.PickupVariants.MECHA_RUBBLE)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.mainStratChest, MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.mainEATChest, MechUtil.PickupVariants.EAT_SUPPLY_CHEST)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.mainEAT17, MechUtil.PickupVariants.EAT_17)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, PostPickupUpdate.mainLethalDropshipChest, MechUtil.PickupVariants.LETHAL_DROPSHIP_CHEST)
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

function PostPickupUpdate:mainEATChest(pickup)
    EATSupplyChest:PostPickupUpdateEATChest(pickup)
end

function PostPickupUpdate:mainEAT17(pickup)
    EAT17:PostPickupUpdateEAT17(pickup)
end

function PostPickupUpdate:mainLethalDropshipChest(pickup)
    LethalDropshipChest:PostPickupUpdateLethalDropshipChest(pickup)
end


return PostPickupUpdate