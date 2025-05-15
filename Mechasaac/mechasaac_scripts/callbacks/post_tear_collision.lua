local PostTearCollision = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local DavidB = require("mechasaac_scripts.characters.davidb")

function PostTearCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_COLLISION, PostTearCollision.main)
end


function PostTearCollision:main(tear, collider, low)
    
end


return PostTearCollision