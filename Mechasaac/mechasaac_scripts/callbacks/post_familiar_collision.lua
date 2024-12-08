local PostFamiliarCollision = {}
local MechUtil = require("mechasaac_scripts.common")
local LightningBugs = require("mechasaac_scripts.items.lightningbugs")


function PostFamiliarCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_COLLISION, PostFamiliarCollision.main)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_COLLISION, PostFamiliarCollision.mainBlueFly, FamiliarVariant.BLUE_FLY)
end


function PostFamiliarCollision:main(familiar, collider, low)

end

function PostFamiliarCollision:mainBlueFly(familiar, collider, low)
    LightningBugs:PostFamiliarCollisionBlueFly(familiar, collider)
end


return PostFamiliarCollision