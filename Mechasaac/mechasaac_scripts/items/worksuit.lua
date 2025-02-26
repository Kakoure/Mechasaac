local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local DOORGRIDPOS = 122
local DOORGRABRADIUS = 80

local DOORPLACEMENTOFFSET = Vector(0, -40)

local BELLOFFSET = Vector(40, -35)
local BELLRADIUS = 15

local spawnedDoor = false

local doorEffect
local doorPos
local aggro
local warningOneTriggered

--Callback Funcs--
function Item:PostAddCollectibleWorkSuit(type, charge, firstTime, slot, varData, player)
    Item:ResetFlags()
    Item:SpawnDoorClosed(type, charge, firstTime, slot, varData, player)
end

function Item:PostNewRoom()
    Item:ResetFlags()
    spawnedDoor = false
    Item:SpawnDoorNormal()
end

function Item:PostEffectUpdateBellDinger(effect)
    Item:HandleBellDing(effect)
end

function Item:PostEffectUpdateLethalDoor(effect)
    Item:CheckAttack(effect)
end

function Item:PostUpdate()
    if aggro == nil then
        aggro = 0
    end

    if aggro > 0 then 
        aggro = aggro - .25
    end

    if aggro < 20 then
        warningOneTriggered = false
    end
end


--Item Funcs--
function Item:ResetFlags()
    warningOneTriggered = false
    aggro = 0
end

function Item:SpawnDoorClosed(type, charge, firstTime, slot, varData, player)
    if Game():GetLevel():GetStartingRoomIndex() == Game():GetLevel():GetCurrentRoomIndex() and not spawnedDoor then
        local spawnPos = Game():GetRoom():GetGridPosition(DOORGRIDPOS)
        
        local door = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.LETHAL_DOOR, 0, spawnPos, Vector.Zero, nil)
        door:GetSprite().Rotation = 180
        doorPos = door.Position
        doorEffect = door
        local bell = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.BELL_DINGER, 0, spawnPos + BELLOFFSET, Vector.Zero, nil)

        door:GetSprite():Play("Spawn", true)
        door.SortingLayer = SortingLayer.SORTING_DOOR
        bell.SortingLayer = SortingLayer.SORTING_BACKGROUND
    end
end

function Item:SpawnDoorNormal()
    if PlayerManager.AnyoneHasCollectible(MechUtil.Items.WORKSUIT) then

        if  Game():GetLevel():GetStartingRoomIndex() == Game():GetLevel():GetCurrentRoomIndex() and not spawnedDoor then
            --Sell trinkets
            local spawnPos = Game():GetRoom():GetGridPosition(DOORGRIDPOS)
            local door = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.LETHAL_DOOR, 0, spawnPos, Vector.Zero, nil)
            door:GetSprite().Rotation = 180
            doorPos = door.Position
            doorEffect = door
            door.SortingLayer = SortingLayer.SORTING_DOOR
            

            local bell = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.BELL_DINGER, 0, spawnPos + BELLOFFSET, Vector.Zero, nil)
            bell.SortingLayer = SortingLayer.SORTING_BACKGROUND
            local trinketsToSell = Isaac.FindByType(EntityType.ENTITY_PICKUP, -1, -1, false, false)
            local soldAny = false
            local rng = Isaac.GetPlayer():GetCollectibleRNG(MechUtil.Items.WORKSUIT)
            for index, entity in ipairs(trinketsToSell) do
                if (entity.Position - door.Position):Length() < DOORGRABRADIUS then
                    local pickup = entity:ToPickup()
                    if not pickup then
                        return
                    end
                    local money
                    if pickup.Variant == PickupVariant.PICKUP_TRINKET then
                        if pickup.SubType & TrinketType.TRINKET_GOLDEN_FLAG ~= 0 then     
                            money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_GOLDEN, pickup.Position, door:GetDropRNG():RandomVector() * .5, nil):ToPickup()
                            money:AppearFast()
                        else
                            local payment = door:GetDropRNG():RandomInt(2, 3)
                            for i = 1, payment, 1 do
                                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_PENNY, pickup.Position, door:GetDropRNG():RandomVector() * .5, nil):ToPickup()
                                money:AppearFast()
                            end
    
                        end
                        pickup:Remove()
                        soldAny = true
                    elseif pickup.Variant == PickupVariant.PICKUP_PILL or (pickup.Variant == PickupVariant.PICKUP_BOMB and pickup.SubType ~= BombSubType.BOMB_TROLL and pickup.SubType ~= BombSubType.BOMB_SUPERTROLL and pickup.SubType ~= BombSubType.BOMB_SUPERTROLL) or pickup.Variant == PickupVariant.PICKUP_KEY or pickup.Variant == PickupVariant.PICKUP_HEART or pickup.Variant == PickupVariant.PICKUP_TAROTCARD or pickup.Variant == PickupVariant.PICKUP_HEART or pickup.Variant == PickupVariant.PICKUP_LIL_BATTERY then

                        if pickup.Variant == PickupVariant.PICKUP_PILL and pickup.SubType == PillColor.PILL_GOLD or pickup.SubType == PillColor.PILL_GOLD + PillColor.PILL_GIANT_FLAG then
                            local payment = 1
                            if pickup.SubType & PillColor.PILL_GIANT_FLAG ~= 0 then
                                payment = 2
                            end
                            for i = 1, payment, 1 do
                                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_GOLDEN, pickup.Position, door:GetDropRNG():RandomVector() * .5, nil):ToPickup()
                                money:AppearFast()
                            end
                        elseif (pickup.Variant == PickupVariant.PICKUP_BOMB and pickup.SubType == BombSubType.BOMB_GOLDEN) or (pickup.Variant == PickupVariant.PICKUP_KEY and pickup.SubType == KeySubType.KEY_GOLDEN) or (pickup.Variant == PickupVariant.PICKUP_HEART and pickup.SubType == HeartSubType.HEART_GOLDEN) or (pickup.Variant == PickupVariant.PICKUP_LIL_BATTERY and pickup.SubType == BatterySubType.BATTERY_GOLDEN) then
                            local payment = 1
                            for i = 1, payment, 1 do
                                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_GOLDEN, pickup.Position, door:GetDropRNG():RandomVector() * .5, nil):ToPickup()
                                money:AppearFast()
                            end
                        elseif (pickup.Variant == PickupVariant.PICKUP_BOMB and pickup.SubType == BombSubType.BOMB_DOUBLEPACK) or (pickup.Variant == PickupVariant.PICKUP_KEY and pickup.SubType == KeySubType.KEY_DOUBLEPACK) or (pickup.Variant == PickupVariant.PICKUP_HEART and pickup.SubType == HeartSubType.HEART_DOUBLEPACK) then
                            local payment = 1
                            for i = 1, payment, 1 do
                                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_DOUBLEPACK, pickup.Position, door:GetDropRNG():RandomVector() * .5, nil):ToPickup()
                                money:AppearFast()
                            end
                        else
                            local payment = door:GetDropRNG():RandomInt(1, 2)
                            if pickup.SubType & PillColor.PILL_GIANT_FLAG ~= 0 then
                                for i = 1, payment, 1 do
                                    money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_DOUBLEPACK, pickup.Position, door:GetDropRNG():RandomVector() * .5, nil):ToPickup()
                                    money:AppearFast()
                                end
                            else
                                for i = 1, payment, 1 do
                                    money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_PENNY, pickup.Position, door:GetDropRNG():RandomVector() * .5, nil):ToPickup()
                                    money:AppearFast()
                                end
                            end
                        end

                       
                        pickup:Remove()
                        soldAny = true
                    end
                    
                    
                end
            end
            if soldAny then
                door:GetSprite():Play("Closing", true)
                SFXManager():Play(SoundEffect.SOUND_DOOR_HEAVY_CLOSE, .8, 10, false, 1.2)
            end
        else
            local room =  Game():GetRoom()
                if room:IsFirstVisit() then
                    --Find Trinkets
                local rng = Isaac.GetPlayer():GetCollectibleRNG(MechUtil.Items.WORKSUIT)

                local outcome = rng:RandomFloat()
                local trinketsToSpawn = 0
                if outcome < .05 then
                    trinketsToSpawn = 2
                elseif outcome < .2 then
                    trinketsToSpawn = 1
                end

                for i = 1, trinketsToSpawn, 1 do
                    local spawnPos = room:FindFreeTilePosition(room:GetRandomPosition(40), 1000)
                    local counter = 0
                    while not room:IsPositionInRoom(spawnPos, 80) and counter < 10 do
                        spawnPos = room:FindFreeTilePosition(room:GetRandomPosition(40), 1000)
                        counter = counter + 1
                    end

                    local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, 0, spawnPos, Vector.Zero, nil):ToPickup()
                    trinket:GetSprite():Stop()
                end
            end
        end
    end
end

function Item:HandleBellDing(effect)
    local sprite = effect:GetSprite()
    local playerList = MechUtil.Funcs:GetPlayerList()
    if sprite:GetAnimation() == "Idle" then
        for i = 0, #playerList do
            local player = playerList[i]
            if (player.Position - effect.Position):Length() < BELLRADIUS then
                sprite:Play("Ding", true)
                SFXManager():Play(MechUtil.SFX.BELLDING, 1, 1)

                player:DropTrinket(effect.Position - BELLOFFSET + DOORPLACEMENTOFFSET, false)
                player:DropPocketItem(0, effect.Position - BELLOFFSET + DOORPLACEMENTOFFSET)
                aggro = aggro + 10
                if aggro > 30 and not warningOneTriggered then
                    Item:WarningOne()
                end
                if aggro > 50 then
                    Item:SpawnRetaliation()
                end
            end
        end

    elseif sprite:GetAnimation() == "Ding" then
        local canStop = true
        for i = 0, #playerList do
            local player = playerList[i]
            if (player.Position - effect.Position):Length() < BELLRADIUS then
                canStop = false
            end
        end
        if canStop then
            sprite:Play("Idle", true)
        end
    end
end

function Item:WarningOne()
    if not warningOneTriggered then
        SFXManager():Play(SoundEffect.SOUND_MONSTER_ROAR_1, 1.5, 0, false, .8)
        Game():ShakeScreen(25)
    end
    
    warningOneTriggered = true
end

function Item:SpawnRetaliation()
    if doorEffect and doorEffect:Exists() then
        SFXManager():Play(MechUtil.SFX.LETHALROAR, 1.5)
        doorEffect:GetSprite():Play("Attack", true)
    end
    aggro = - 40
end

function Item:CheckAttack(effect)
    local s = effect:GetSprite()
    if s:IsEventTriggered("Attack") then
        local checkedEntities = {}
        for i = 1, 2 do
            local capsule = effect:GetNullCapsule("Hitbox" .. i)
            --Hit Enemies
            local potentialHits = Isaac.FindInCapsule(capsule, EntityPartition.ENEMY)
            for _, entity in ipairs(potentialHits) do
                if not checkedEntities[GetPtrHash(entity)] then
                    entity:TakeDamage(50, 0, EntityRef(effect), 0)
                    local dirVect = (entity.Position - effect.Position):Normalized()
                    entity.Velocity = entity.Velocity + (dirVect * 10)
                    checkedEntities[GetPtrHash(entity)] = true
                elseif not checkedEntities[GetPtrHash(entity)] then
                    checkedEntities[GetPtrHash(entity)] = true
                end
            end

            --Hit Players
            local potentialHits = Isaac.FindInCapsule(capsule, EntityPartition.PLAYER)
            for _, entity in ipairs(potentialHits) do
                if not checkedEntities[GetPtrHash(entity)] then
                    entity:TakeDamage(2, 0, EntityRef(effect), 30)
                    local dirVect = (entity.Position - effect.Position):Normalized()
                    entity.Velocity = entity.Velocity + (dirVect * 10)
                    checkedEntities[GetPtrHash(entity)] = true
                elseif not checkedEntities[GetPtrHash(entity)] then
                    checkedEntities[GetPtrHash(entity)] = true
                end
            end
        end
        
    end
end


return Item