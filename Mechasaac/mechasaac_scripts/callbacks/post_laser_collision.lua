local PostLaserCollision = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local ATG = require("mechasaac_scripts.items.atgMissileLauncher")

function PostLaserCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_LASER_COLLISION, PostLaserCollision.main)
end


function PostLaserCollision:main(laser, collider)
    Mechasaac:PostLaserCollision(laser, collider)
    ATG:PostLaserCollision(laser, collider)
end

return PostLaserCollision