local UseItem = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local PowerCore = require("mechasaac_scripts.items.powercore")
local StratagemSphere = require("mechasaac_scripts.items.stratagemsphere")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local OuterChild = require("mechasaac_scripts.items.outerChild")

function UseItem:init(mod)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.main)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainConverter, CollectibleType.COLLECTIBLE_CONVERTER)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainCallMech, MechUtil.Items.CALLMECH)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainPowerCore, MechUtil.Items.POWERCORE)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainPowerCore, MechUtil.Items.POWERCORE1)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainPowerCore, MechUtil.Items.POWERCORE2)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainPowerCore, MechUtil.Items.POWERCORE3)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainPowerCore, MechUtil.Items.POWERCORE4)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainPowerCore, MechUtil.Items.POWERCORE5)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainPowerCoreItem, MechUtil.Items.POWERCOREITEM)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainStratagemSphere, MechUtil.Items.STRATAGEMSPHERE)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainYumHeart, CollectibleType.COLLECTIBLE_YUM_HEART)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainDeadChild, MechUtil.Items.DEADCHILD)
    mod:AddCallback(ModCallbacks.MC_USE_ITEM, UseItem.mainBookOfTheDead, CollectibleType.COLLECTIBLE_BOOK_OF_THE_DEAD)
end


function UseItem:main(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Mechasaac:UseItem(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

function UseItem:mainConverter(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Mechasaac:UseItemConverter(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

function UseItem:mainYumHeart(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = CustomMini:UseItemYumHeart(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

function UseItem:mainCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Mechasaac:UseItemCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

function UseItem:mainPowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal =  Mechasaac:UseItemPowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

function UseItem:mainPowerCoreItem(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal =  PowerCore:UseItemPowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

function UseItem:mainStratagemSphere(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal =  StratagemSphere:UseItemStratagem(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

function UseItem:mainDeadChild(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal =  OuterChild:UseItemDeadChild(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

function UseItem:mainBookOfTheDead(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = OuterChild:UseItemBookOfTheDead(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end

return UseItem