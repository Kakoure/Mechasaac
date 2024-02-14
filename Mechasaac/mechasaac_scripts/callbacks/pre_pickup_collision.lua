local PrePickupCollision = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechRubble = require("mechasaac_scripts.npcs.mechrubble")

function PrePickupCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.main)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainHeart, PickupVariant.PICKUP_HEART)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainRubble, MechUtil.EntityVariants.MECHA_RUBBLE)
end


function PrePickupCollision:main(pickup, collider, low, variant)
    local retVal = Mechasaac:PrePickupCollision(pickup, collider, low, variant)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainHeart(pickup, collider, low, variant)
    local retVal = Mechasaac:PrePickupCollisionHeart(pickup, collider, low, variant)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainRubble(pickup, collider, low, variant)
    local retVal = MechRubble:PrePickupCollisionRubble(pickup, collider, low, variant)
    if retVal ~= nil then
        return retVal
    end
end

return PrePickupCollision