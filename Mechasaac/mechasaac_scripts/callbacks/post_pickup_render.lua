local PostPickupRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")

function PostPickupRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_RENDER, PostPickupRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_RENDER, PostPickupRender.mainStratChest, MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST)
end


function PostPickupRender:main(pickup, offset)
end


function PostPickupRender:mainStratChest(pickup, offset)
    StratagemResupplyChest:PostPickupRenderStratChest(pickup, offset)
end

return PostPickupRender