local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local CHARGEONHIT = -3

--Callback Funcs--
function Item:EntityTakeDmgPlayerEarly(entity, amount, damageFlags, source, countdownframes)
    local retVal = Item:CoreDmgIntercept(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function Item:UseItemPowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    return {
        Discharge = false,
        Remove = false,
        ShowAnim = false,
    }
end

--Item Funcs--
function Item:CoreDmgIntercept(entity, amount, damageFlags, source, countdownframes)
    local player = entity:ToPlayer()
    if not player then
        return nil
    end
    local coreSlot = nil
    if player:GetActiveItem(ActiveSlot.SLOT_PRIMARY) == MechUtil.Items.POWERCOREITEM then
        coreSlot = ActiveSlot.SLOT_PRIMARY
    elseif player:GetActiveItem(ActiveSlot.SLOT_SECONDARY) == MechUtil.Items.POWERCOREITEM then
        coreSlot = ActiveSlot.SLOT_SECONDARY
    elseif player:GetActiveItem(ActiveSlot.SLOT_POCKET) == MechUtil.Items.POWERCOREITEM then
        coreSlot = ActiveSlot.SLOT_POCKET
    end
    
    if coreSlot ~= nil and damageFlags ~= MechUtil.MasoDoorFlags then
        if (player:GetTotalActiveCharge(coreSlot) + CHARGEONHIT >= 0 and damageFlags & DamageFlag.DAMAGE_RED_HEARTS ~=  DamageFlag.DAMAGE_RED_HEARTS and damageFlags & DamageFlag.DAMAGE_FAKE ~=  DamageFlag.DAMAGE_FAKE and not(Game():GetRoom():GetType() == RoomType.ROOM_SACRIFICE  and damageFlags & DamageFlag.DAMAGE_SPIKES == DamageFlag.DAMAGE_SPIKES)) then
            
            local volume = 1
            local pitch = 1
            local dmgCooldown = 45

            --Show charge drain icons
            Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 3, Vector(player.Position.X, player.Position.Y - 75), Vector.Zero, player)


            --Do the charge drain, set last core charge as this is internal charge change
            player:AddActiveCharge(CHARGEONHIT, coreSlot, true, false, true)
            player:SetMinDamageCooldown(dmgCooldown)
            player:PlayExtraAnimation("Hit")

           

            SFXManager():Play(SoundEffect.SOUND_BATTERYDISCHARGE, volume , 0, false, pitch)
            SFXManager():Play(SoundEffect.SOUND_BISHOP_HIT, 1)

            if player:HasCollectible(CollectibleType.COLLECTIBLE_BOOK_OF_VIRTUES) then
                local wisp = player:AddWisp(MechUtil.Items.POWERCOREITEM, player.Position, true, false)
                wisp:SetInvincible(true)
                Isaac.CreateTimer(function() wisp:SetInvincible(false) end, 10, 1, true)
            end
            return false
        end
    end
end


return Item