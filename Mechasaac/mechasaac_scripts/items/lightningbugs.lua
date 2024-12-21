local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local CHAIN_LIGHTNING_RANGE = 160

local trackedCharge = {}

--Callback Funcs--
function Item:PostAddCollectibleLightningBugs(type, charge, firstTime, slot, varData, player)
    Item:SpawnBlueFliesOnPickup(player)
end

function Item:PostAddCollectible(type, charge, firstTime, slot, varData, player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Item:RecalibrateChargeTracking(player, playerDataId)
end

function Item:PostFamiliarCollisionBlueFly(entity, collider)
    Item:LightningOnKill(entity, collider)
end

function Item:PostPlayerUpdate(player, playerDataId)
    if not player:HasCollectible(MechUtil.Items.LIGHTNINGBUGS) then
        return
    end
    Item:CheckChargeDrain(player, playerDataId)
end

--Item Funcs--

function Item:RecalibrateChargeTracking(player, playerDataId)
    if not player:HasCollectible(MechUtil.Items.LIGHTNINGBUGS) then
        return
    end
    trackedCharge[playerDataId] = Item:ChargeToFlyConversion(player, ActiveSlot.SLOT_PRIMARY) + Item:ChargeToFlyConversion(player, ActiveSlot.SLOT_SECONDARY)
end

function Item:ChargeToFlyConversion(player, slot)
    local item = player:GetActiveItem(slot)
    local retVal = 0
    if item == CollectibleType.COLLECTIBLE_NULL then
        return 0
    end


    local itemConfig = Isaac.GetItemConfig():GetCollectible(item)
    --Normal charge items are one charge to one fly
    if itemConfig.ChargeType == 0 then
        retVal = player:GetTotalActiveCharge(slot)
    end
    --Timed charge items are one fly per full bar only in active rooms
    if itemConfig.ChargeType == 1 then
        if (not Game():GetRoom():IsClear() or Game():GetRoom():IsAmbushActive()) then
            retVal = math.floor(1 * player:GetTotalActiveCharge(slot) / itemConfig.MaxCharges)
        end
    end
    --Special charge items are 4 flies per full bar
    if itemConfig.ChargeType == 2 then
        retVal = math.floor(4 * player:GetTotalActiveCharge(slot) / itemConfig.MaxCharges)
    end
    --Cap at 12 flies
    return math.min(retVal, 12)
end

function Item:CheckChargeDrain(player, playerDataId)
    local currCharge = Item:ChargeToFlyConversion(player, ActiveSlot.SLOT_PRIMARY) + Item:ChargeToFlyConversion(player, ActiveSlot.SLOT_SECONDARY)
    if trackedCharge[playerDataId] == nil then
        trackedCharge[playerDataId] = currCharge
    end
    local drainDiff = math.floor(math.max(trackedCharge[playerDataId] - currCharge, 0))
    if drainDiff >= 1 then
        for i = 1, drainDiff, 1 do
            local fly = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, FamiliarVariant.BLUE_FLY, 0, player.Position, Vector.Zero, player)
        end
    end
    trackedCharge[playerDataId] = currCharge
end

function Item:SpawnBlueFliesOnPickup(player)
    for i = 1, 3, 1 do
        local fly = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, FamiliarVariant.BLUE_FLY, 0, player.Position, Vector.Zero, player)
    end
end

function Item:LightningOnKill(entity, collider)
    if entity.Type ~= EntityType.ENTITY_FAMILIAR or entity.Variant ~= FamiliarVariant.BLUE_FLY then
        return
    end

    if not collider or not (collider:IsVulnerableEnemy() and collider:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) then
        return
    end

    if not entity.SpawnerEntity or not entity.SpawnerEntity:ToPlayer() then
        return
    end
    local player = entity.SpawnerEntity:ToPlayer()

    local numItems = player:GetCollectibleNum(MechUtil.Items.LIGHTNINGBUGS)
    
    if numItems <= 0 then
        return
    end

    if entity:GetData().Mechasaac_LightningTriggered then
        return
    end

    local lightningDamage = entity.CollisionDamage * numItems
    local hitTargetList = {}
    local hitTargetSequence = {}
    hitTargetList[GetPtrHash(collider)] = true
    table.insert(hitTargetSequence, collider)
    for i = 1, numItems + 1, 1 do
        local origin = hitTargetSequence[#hitTargetSequence]
        local potentialTargets = Isaac.FindInRadius(origin.Position, CHAIN_LIGHTNING_RANGE, EntityPartition.ENEMY)
        if #potentialTargets <= 0 then
            break
        end
        local closestTarget = nil
        local closestLen = nil
        for _, value in ipairs(potentialTargets) do
            if not value or not (value:IsVulnerableEnemy() and value:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) then
                
            else
                if not hitTargetList[GetPtrHash(value)] then
                    if closestTarget == nil then
                        closestTarget = value
                        closestLen = (origin.Position - value.Position):LengthSquared()
                    else
                        local curLen = (origin.Position - value.Position):LengthSquared()
                        if curLen < closestLen then
                            closestTarget = value
                            closestLen = curLen
                        end
                    end
                end
            end

            

            
        end

        if closestTarget then
            table.insert(hitTargetSequence, closestTarget)
            hitTargetList[GetPtrHash(closestTarget)] = true
        end
    end

    if #hitTargetSequence >= 2 then
        for i = 1, #hitTargetSequence - 1, 1 do
            local dirVect = hitTargetSequence[i+1].Position - hitTargetSequence[i].Position
            local laser = EntityLaser.ShootAngle(LaserVariant.ELECTRIC, hitTargetSequence[i].Position, dirVect:GetAngleDegrees(), 30, Vector.Zero, entity)
            laser.MaxDistance = dirVect:Length() + 20
            laser.CollisionDamage = lightningDamage
            laser.OneHit = true
            laser:Update()
        end
    else
        local dirVect = entity:GetDropRNG():RandomVector()
        local laser = EntityLaser.ShootAngle(LaserVariant.ELECTRIC, collider.Position, dirVect:GetAngleDegrees(), 30, Vector.Zero, entity)
        laser.MaxDistance = 80
        laser.CollisionDamage = lightningDamage
        laser.OneHit = true
        laser:Update()
        collider:TakeDamage(lightningDamage / 2, DamageFlag.DAMAGE_LASER, EntityRef(entity), 0)
    end

    entity:GetData().Mechasaac_LightningTriggered = true
end

return Item