local PostPickupInit = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostPickupInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_INIT, PostPickupInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_INIT, PostPickupInit.main, PickupVariant.PICKUP_COLLECTIBLE)
end


function PostPickupInit:main(pickup)
    Mechasaac:PostPickupInit(pickup)
end

function PostPickupInit:mainCollectible(pickup)
    
end


return PostPickupInit