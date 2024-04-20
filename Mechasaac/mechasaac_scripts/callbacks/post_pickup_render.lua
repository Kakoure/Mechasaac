local PostPickupRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")
local EATSupplyChest = require("mechasaac_scripts.pickups.eatsupplychest")


function PostPickupRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_RENDER, PostPickupRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_RENDER, PostPickupRender.mainStratChest, MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_RENDER, PostPickupRender.mainEATChest, MechUtil.PickupVariants.EAT_SUPPLY_CHEST)
end


function PostPickupRender:main(pickup, offset)
end


function PostPickupRender:mainStratChest(pickup, offset)
    StratagemResupplyChest:PostPickupRenderStratChest(pickup, offset)
end

function PostPickupRender:mainEATChest(pickup, offset)
    EATSupplyChest:PostPickupRenderEATChest(pickup, offset)
end


return PostPickupRender