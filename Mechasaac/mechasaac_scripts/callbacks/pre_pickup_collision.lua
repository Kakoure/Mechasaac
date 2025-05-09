local PrePickupCollision = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")
local EATSupplyChest = require("mechasaac_scripts.pickups.eatsupplychest")
local OuterChild = require("mechasaac_scripts.items.outerChild")
local WorkSuit = require("mechasaac_scripts.items.worksuit")
local LethalDropshipChest = require("mechasaac_scripts.pickups.lethalDropshipChest")

function PrePickupCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.main)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainHeart, PickupVariant.PICKUP_HEART)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainTrinket, PickupVariant.PICKUP_TRINKET)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainRubble, MechUtil.PickupVariants.MECHA_RUBBLE)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainStratChest, MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainEATChest, MechUtil.PickupVariants.EAT_SUPPLY_CHEST)
    mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainLethalDropshipChest, MechUtil.PickupVariants.LETHAL_DROPSHIP_CHEST)

    --FiendFolio
    if FiendFolio then
        mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainImmoralHeart, FiendFolio.PICKUP.VARIANT.IMMORAL_HEART)
        mod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, PrePickupCollision.mainImmoralHeart, FiendFolio.PICKUP.VARIANT.HALF_IMMORAL_HEART)
    end
end


function PrePickupCollision:main(pickup, collider, low)
    local retVal = MechUtil.CallBackFuncs:PrePickupCollision(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
    retVal = Mechasaac:PrePickupCollision(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
    retVal = OuterChild:PrePickupCollision(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainHeart(pickup, collider, low)
    local retVal = Mechasaac:PrePickupCollisionHeart(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainTrinket(pickup, collider, low)
    local retVal = WorkSuit:PrePickupCollisionTrinket(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainImmoralHeart(pickup, collider, low)
    local retVal = Mechasaac:PrePickupCollisionImmoralHeart(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainRubble(pickup, collider, low)
    local retVal = MechRubble:PrePickupCollisionRubble(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainStratChest(pickup, collider, low)
    local retVal = StratagemResupplyChest:PrePickupCollisionStratChest(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainEATChest(pickup, collider, low)
    local retVal = EATSupplyChest:PrePickupCollisionEATChest(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PrePickupCollision:mainLethalDropshipChest(pickup, collider, low)
    local retVal = LethalDropshipChest:PrePickupCollisionLethalDropshipChest(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

return PrePickupCollision