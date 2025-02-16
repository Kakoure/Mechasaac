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
    if collider.Type == MechUtil.EntityTypes.MECHA_RUBBLE and collider.Variant == MechUtil.EntityVariants.MECHA_RUBBLE then
        print("hit rubble")
    end
end

return PostLaserCollision