local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local Item = {}

local TRINKETCHANCE = .2
local DOUBLETRINKETCHANCE = .02

local DOORGRIDPOS = 122

local DOORPLACEMENTOFFSET = Vector(10, -40)

local BELLOFFSET = Vector(40, -35)
local BELLRADIUS = 15

local DROPSHIP_TIMEOUT_DUR = 600
local dropShipStartFrame = 0

local spawnedDoor = false

local doorEffect
local doorPos
local aggro
local warningOneTriggered
local payoutTable

--Callback Funcs--
function Item:PostAddCollectibleWorkSuit(type, charge, firstTime, slot, varData, player)
    Item:ResetFlags()
    Item:SpawnDoorClosed(type, charge, firstTime, slot, varData, player)
end

function Item:PostNewRoom()
    Item:ResetFlags()
    spawnedDoor = false
    Item:SpawnDoorNormal()

    if Game():GetFrameCount() - dropShipStartFrame > DROPSHIP_TIMEOUT_DUR then
        local chests = Isaac.FindByType(EntityType.ENTITY_PICKUP, MechUtil.PickupVariants.LETHAL_DROPSHIP_CHEST)
        for key, value in pairs(chests) do
            value:Remove()
        end
    end
end

function Item:PostEffectUpdateBellDinger(effect)
    Item:HandleBellDing(effect)
end

function Item:PostEffectUpdateLethalDoor(effect)
    Item:DoorFirstUpdate(effect)
    Item:CheckAttack(effect)
    Item:CheckShouldGrab(effect)
    Item:CheckSell(effect)
    Item:CheckPay(effect)
    Item:FinishAnimationTransistions(effect)
    Item:SpawnDropship()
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

function Item:PrePickupCollisionTrinket(pickup, collider, low)
    local player = collider:ToPlayer()
    if player and PlayerManager.AnyoneHasCollectible(MechUtil.Items.WORKSUIT) and not Item:IsValidRoom() then
        local trinketLimit = player:GetMaxTrinkets()
        local trinketsFull = true
        for i = 1, trinketLimit, 1 do
            if player:GetTrinket(i - 1) == 0 then
                trinketsFull = false
            end
        end

        if trinketsFull then
            local trinketShipped = Item:AddQueuedTrinket(pickup.SubType)
            if trinketShipped then
                local notif = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MODNOTIF, MechUtil.ModNotifTypes.TELE, pickup.Position, Vector.Zero, nil)
                notif:GetSprite():ReplaceSpritesheet(0, Isaac.GetItemConfig():GetTrinket(pickup.SubType).GfxFileName, true)
                pickup:Remove()
                SFXManager():Play(SoundEffect.SOUND_HELL_PORTAL2)
                return false
            end
        end
    end
end


--Item Funcs--
function Item:ResetFlags()
    warningOneTriggered = false
    aggro = 0
end

function Item:SpawnDoorClosed(type, charge, firstTime, slot, varData, player)
    if Item:IsValidRoom() and not spawnedDoor then
        local spawnPos = Item:GetSpawnPosFromRoomShape(Game():GetRoom():GetRoomShape())
        
        local door = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.LETHAL_DOOR, 0, spawnPos, Vector.Zero, nil)
        door:GetSprite().Rotation = 180
        doorPos = door.Position
        doorEffect = door
        local bell = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.BELL_DINGER, 0, spawnPos + BELLOFFSET, Vector.Zero, nil)

        door:GetSprite():Play("Spawn", true)
        door.SortingLayer = SortingLayer.SORTING_DOOR
        bell.SortingLayer = SortingLayer.SORTING_BACKGROUND
    end
end

function Item:SpawnDoorNormal()
    if PlayerManager.AnyoneHasCollectible(MechUtil.Items.WORKSUIT) then

        if  Item:IsValidRoom() and not spawnedDoor then
            local spawnPos = Item:GetSpawnPosFromRoomShape(Game():GetRoom():GetRoomShape())
            local door = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.LETHAL_DOOR, 0, spawnPos, Vector.Zero, nil)
            door:GetSprite().Rotation = 180
            doorPos = door.Position
            doorEffect = door
            door.SortingLayer = SortingLayer.SORTING_DOOR
            

            local bell = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.BELL_DINGER, 0, spawnPos + BELLOFFSET, Vector.Zero, nil)
            bell.SortingLayer = SortingLayer.SORTING_BACKGROUND
        else
            local room =  Game():GetRoom()
                if room:IsFirstVisit() then
                    --Find Trinkets
                local rng = Isaac.GetPlayer():GetCollectibleRNG(MechUtil.Items.WORKSUIT)

                local outcome = rng:RandomFloat()
                local trinketsToSpawn = 0
                if outcome < DOUBLETRINKETCHANCE then
                    trinketsToSpawn = 2
                elseif outcome < TRINKETCHANCE then
                    trinketsToSpawn = 1
                end
                local roomType = Game():GetRoom():GetType()
                if roomType == RoomType.ROOM_TREASURE or roomType == RoomType.ROOM_CHEST or roomType == RoomType.ROOM_ARCADE then
                    trinketsToSpawn = trinketsToSpawn + 1
                end

                for i = 1, trinketsToSpawn, 1 do
                    local spawnPos = room:FindFreeTilePosition(room:GetRandomPosition(40), 1000)
                    local counter = 0
                    while not room:IsPositionInRoom(spawnPos, 80) and counter < 10 do
                        spawnPos = room:FindFreeTilePosition(room:GetRandomPosition(40), 1000)
                        counter = counter + 1
                    end

                    local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, 0, spawnPos, Vector.Zero, nil)
                    trinket:GetSprite():Stop()
                end
            end
        end
    end
end

function Item:SpawnDropship()

    
    local room = Game():GetRoom()
    
    if  room:GetFrameCount() == 90 and Item:IsValidRoom() then
        local chests = Isaac.FindByType(EntityType.ENTITY_PICKUP, MechUtil.PickupVariants.LETHAL_DROPSHIP_CHEST)
        if #chests >= 1 then
            dropShipStartFrame = Game():GetFrameCount()
            return
        end

        local runData = SaveManager.GetRunSave()
        if not runData then
            return false
        end
        if not runData.WorksuitSavedTrinkets then
            runData.WorksuitSavedTrinkets = {}
        end
        if #runData.WorksuitSavedTrinkets >= 1 then
            Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.LETHAL_DROPSHIP, MechUtil.LethalDropshipTypes.FALLING, room:FindFreePickupSpawnPosition(room:GetCenterPos()), Vector.Zero, nil)
            dropShipStartFrame = Game():GetFrameCount()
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


                if not MechUtil.Funcs:CurrentlyInCombat() then
                    player:DropTrinket(effect.Position - BELLOFFSET + DOORPLACEMENTOFFSET, false)
                    player:DropPocketItem(0, effect.Position - BELLOFFSET + DOORPLACEMENTOFFSET)
                end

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
        Game():ShakeScreen(40)
    end
    aggro = - 40
end

function Item:DoorFirstUpdate(effect)
    if effect.FrameCount ~= 1 then
        return
    end

    if payoutTable ~= nil then
        effect:GetSprite():Play("Grab", true)
        effect:GetSprite():SetFrame(20)
    elseif Item:GetPotentialSells(effect.Position) > 0 then
        effect:GetSprite():Play("Grab", true)
        effect:GetSprite():SetFrame(5)
    end
end

function Item:FinishAnimationTransistions(effect)
    if effect:GetSprite():IsFinished("Opening") then
        effect:GetSprite():Play("Open")
    end
    if effect:GetSprite():IsFinished("Closing") then
        effect:GetSprite():Play("Closed")
    end
    if effect:GetSprite():IsFinished("Grab") then
        effect:GetSprite():Play("Closed")
    end
    if effect:GetSprite():IsFinished("Spawn") then
        effect:GetSprite():Play("Closed")
    end
    if effect:GetSprite():IsFinished("Attack") then
        effect:GetSprite():Play("Closed")
    end
end

function Item:CheckAttack(effect)
    local s = effect:GetSprite()
    if s:IsEventTriggered("Attack") then
        local checkedEntities = {}
        local hitSomething = false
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
                    hitSomething = true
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
                    hitSomething = true
                elseif not checkedEntities[GetPtrHash(entity)] then
                    checkedEntities[GetPtrHash(entity)] = true
                end
            end
        end
        if hitSomething then
            SFXManager():Play(SoundEffect.SOUND_MEATY_DEATHS)
        end
    end
end

function Item:CheckShouldGrab(effect)
    if effect.FrameCount % 30 == 0 then
        local data = effect:GetData()
        if data.Mechasaac_JudgementMod == nil then
            data.Mechasaac_JudgementMod = 0
        end
        if effect:GetDropRNG():RandomFloat() < .2  + data.Mechasaac_JudgementMod and not MechUtil.Funcs:CurrentlyInCombat() then
            local players = Isaac.FindInRadius(effect.Position, 80, EntityPartition.PLAYER)
            if #players == 0 then
                if Item:GetPotentialSells(effect.Position) > 0 then
                    if effect:GetSprite():IsPlaying("Closed") then
                        effect:GetSprite():Play("Opening", true)
                        SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
                        data.Mechasaac_OpenFrame = Game():GetFrameCount()
                        data.Mechasaac_JudgementMod = 0
                    elseif effect:GetSprite():GetAnimation() == "Open" and (not data.Mechasaac_OpenFrame or Game():GetFrameCount() - data.Mechasaac_OpenFrame > 60) then
                        effect:GetSprite():Play("Grab", true)
                        data.Mechasaac_JudgementMod = 0
                    end
                    
                elseif effect:GetSprite():IsPlaying("Open") then
                    effect:GetSprite():Play("Closing", true)
                    SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
                end
            elseif effect:GetSprite():IsPlaying("Open") then
                effect:GetSprite():Play("Closing", true)
                SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
            end
        else
            data.Mechasaac_JudgementMod = data.Mechasaac_JudgementMod + .1
        end
    end

end

function Item:CheckSell(effect)
    local s = effect:GetSprite()
    if s:IsEventTriggered("Grab") then
        SFXManager():Play(SoundEffect.SOUND_SHELLGAME)
        local capsule = effect:GetNullCapsule("Hitbox1")
        local potentialHits = Isaac.FindInCapsule(capsule, EntityPartition.PICKUP)
        payoutTable = {}
        payoutTable.Cents = 0
        payoutTable.Gold = 0
        payoutTable.Lucky = 0
        for _, entity in ipairs(potentialHits) do
            local pickup = entity:ToPickup()
            if not pickup then
                return
            end
            Item:SellPickup(effect, pickup)
           
            if Item:IsValidPickupType(pickup) then
                pickup:Remove()
            end
        end

    end

end

function Item:IsValidPickupType(pickup)
    return pickup.Variant == PickupVariant.PICKUP_TRINKET or pickup.Variant == PickupVariant.PICKUP_PILL or (pickup.Variant == PickupVariant.PICKUP_BOMB and pickup.SubType ~= BombSubType.BOMB_TROLL and pickup.SubType ~= BombSubType.BOMB_SUPERTROLL and pickup.SubType ~= BombSubType.BOMB_SUPERTROLL) or pickup.Variant == PickupVariant.PICKUP_KEY or pickup.Variant == PickupVariant.PICKUP_HEART or pickup.Variant == PickupVariant.PICKUP_TAROTCARD or pickup.Variant == PickupVariant.PICKUP_HEART or pickup.Variant == PickupVariant.PICKUP_LIL_BATTERY
end

function Item:GetPotentialSells(position)
    local potentialSells = Isaac.FindInRadius(position, 60, EntityPartition.PICKUP)
    local actualSells = 0
    for _, entity in ipairs(potentialSells) do
        local pickup = entity:ToPickup()
        if pickup and Item:IsValidPickupType(pickup) then
            actualSells = actualSells + 1
        end
       
    end

    return actualSells
end

function Item:CheckPay(effect)
    local s = effect:GetSprite()
    if s:IsEventTriggered("Payout") and payoutTable ~= nil then
        local payedOut = false
        for i = 1, payoutTable.Gold, 1 do
            local randomPlacement = effect.Position + DOORPLACEMENTOFFSET + effect:GetDropRNG():RandomVector() * 20
            local dirVect = (randomPlacement - effect.Position):Normalized()
            money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_GOLDEN, randomPlacement, dirVect * effect:GetDropRNG():RandomFloat() * 2, nil):ToPickup()
            money:AppearFast()
            payedOut = true
        end

        for i = 1, payoutTable.Lucky, 1 do
            local randomPlacement = effect.Position + DOORPLACEMENTOFFSET + effect:GetDropRNG():RandomVector() * 20
            local dirVect = (randomPlacement - effect.Position):Normalized()
            money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_LUCKYPENNY, randomPlacement, dirVect * effect:GetDropRNG():RandomFloat() * 2, nil):ToPickup()
            money:AppearFast()
            payedOut = true
        end

        while payoutTable.Cents > 0 do
            local randomPlacement = effect.Position + DOORPLACEMENTOFFSET + effect:GetDropRNG():RandomVector() * 20
            local dirVect = (randomPlacement - effect.Position):Normalized()
            if payoutTable.Cents >= 99 then
                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, CollectibleType.COLLECTIBLE_DOLLAR, Game():GetRoom():FindFreeTilePosition(effect.Position + DOORPLACEMENTOFFSET, 200), Vector.Zero, nil)
                payoutTable.Cents = payoutTable.Cents - 100
                payedOut = true
            elseif payoutTable.Cents >= 25 then
                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, CollectibleType.COLLECTIBLE_QUARTER, Game():GetRoom():FindFreeTilePosition(effect.Position + DOORPLACEMENTOFFSET, 200), Vector.Zero, nil)
                payoutTable.Cents = payoutTable.Cents - 25
                payedOut = true
            elseif payoutTable.Cents >= 10 then
                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_DIME, randomPlacement, dirVect * effect:GetDropRNG():RandomFloat() * 2, nil):ToPickup()
                money:AppearFast()
                payoutTable.Cents = payoutTable.Cents - 10
                payedOut = true
            elseif payoutTable.Cents >= 5 then
                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_NICKEL, randomPlacement, dirVect * effect:GetDropRNG():RandomFloat() * 2, nil):ToPickup()
                money:AppearFast()
                payoutTable.Cents = payoutTable.Cents - 5
                payedOut = true
            else
                money = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_PENNY, randomPlacement, dirVect * effect:GetDropRNG():RandomFloat() * 2, nil):ToPickup()
                money:AppearFast()
                payoutTable.Cents = payoutTable.Cents - 1
                payedOut = true
            end
        end
        payoutTable = nil
        if payedOut then
            aggro = math.min(aggro, 0)
            SFXManager():Play(SoundEffect.SOUND_CHEST_OPEN)
            Isaac.CreateTimer(function ()
                SFXManager():Play(MechUtil.SFX.LETHALREWARD, 2)
            end, 20, 1, false)

            Isaac.CreateTimer(function ()
                SFXManager():Play(MechUtil.SFX.LETHALMIC, 1.5)
            end, 60, 1, false)
        end
    end

end

function Item:SellPickup(door, pickup)
    if pickup.Variant == PickupVariant.PICKUP_TRINKET then
        if pickup.SubType & TrinketType.TRINKET_GOLDEN_FLAG ~= 0 then
            payoutTable.Gold = payoutTable.Gold + 1
        else
            local payment = door:GetDropRNG():RandomInt(2, 4)
            payoutTable.Cents = payoutTable.Cents + payment
        end
    elseif Item:IsValidPickupType(pickup) then

        if pickup.Variant == PickupVariant.PICKUP_PILL and pickup.SubType == PillColor.PILL_GOLD or pickup.SubType == PillColor.PILL_GOLD + PillColor.PILL_GIANT_FLAG then
            local payment = 1
            if pickup.SubType & PillColor.PILL_GIANT_FLAG ~= 0 then
                payment = 2
            end
            payoutTable.Gold = payoutTable.Gold + payment
        elseif (pickup.Variant == PickupVariant.PICKUP_BOMB and pickup.SubType == BombSubType.BOMB_GOLDEN) or (pickup.Variant == PickupVariant.PICKUP_KEY and pickup.SubType == KeySubType.KEY_GOLDEN) or (pickup.Variant == PickupVariant.PICKUP_HEART and pickup.SubType == HeartSubType.HEART_GOLDEN) or (pickup.Variant == PickupVariant.PICKUP_LIL_BATTERY and pickup.SubType == BatterySubType.BATTERY_GOLDEN) then
            local payment = 1
            for i = 1, payment, 1 do
                payoutTable.Gold = payoutTable.Gold + payment
            end
        elseif (pickup.Variant == PickupVariant.PICKUP_BOMB and pickup.SubType == BombSubType.BOMB_DOUBLEPACK) or (pickup.Variant == PickupVariant.PICKUP_KEY and pickup.SubType == KeySubType.KEY_DOUBLEPACK) or (pickup.Variant == PickupVariant.PICKUP_HEART and pickup.SubType == HeartSubType.HEART_DOUBLEPACK) then
            local payment = 1
            payoutTable.Cents = payoutTable.Cents + payment
        else
            local payment = door:GetDropRNG():RandomInt(1, 3)
            if pickup.SubType & PillColor.PILL_GIANT_FLAG ~= 0 then
                payoutTable.Cents = payoutTable.Cents + (payment * 2)
            else
                payoutTable.Cents = payoutTable.Cents + payment
            end
        end
    end
end

--Gets the gridIndex of the bottom left corner wall where the door should spawn
function Item:GetSpawnPosFromRoomShape(roomShape)
    local gridIndex = 0
    if roomShape == RoomShape.ROOMSHAPE_1x1 then
        gridIndex = 122
    end

    if roomShape == RoomShape.ROOMSHAPE_IH then
        gridIndex = 92
    end

    if roomShape == RoomShape.ROOMSHAPE_2x2 or roomShape == RoomShape.ROOMSHAPE_LTL or roomShape == RoomShape.ROOMSHAPE_LTR or roomShape == RoomShape.ROOMSHAPE_LBR then
        gridIndex = 422
    end

    if roomShape == RoomShape.ROOMSHAPE_LBL or roomShape == RoomShape.ROOMSHAPE_2x1 then
        gridIndex = 226
    end

    if roomShape == RoomShape.ROOMSHAPE_IIH then
        gridIndex = 170
    end

    if roomShape == RoomShape.ROOMSHAPE_IIV then
        gridIndex = 230
    end

    if roomShape == RoomShape.ROOMSHAPE_IV then
        gridIndex = 125
    end

    if roomShape == RoomShape.ROOMSHAPE_1x2 then
        gridIndex = 227
    end

    return Game():GetRoom():GetGridPosition(gridIndex)
end

function Item:IsValidRoom()
    if Game():GetLevel():GetStartingRoomIndex() == Game():GetLevel():GetCurrentRoomIndex() then
        return true
    end
    -- local roomType = Game():GetRoom():GetType()
    -- if roomType == RoomType.ROOM_BOSS or roomType == RoomType.ROOM_TREASURE or roomType == RoomType.ROOM_SHOP then
    --     return true
    -- end


    if Game():GetLevel():GetCurrentRoomDesc().SafeGridIndex == Game():GetLevel():GetStartingRoomIndex() then
        return true
    end

end

function Item:AddQueuedTrinket(id)
    local runData = SaveManager.GetRunSave()
    if not runData then
        return false
    end
    if not runData.WorksuitSavedTrinkets then
        runData.WorksuitSavedTrinkets = {}
    end
    table.insert(runData.WorksuitSavedTrinkets, id)
    return true
end

return Item