local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local Item = {}

local doingBreachTransition = false
local lastPlayerPos = Vector.Zero
local breachExplosionReady = false
local breachExplosionDoor = nil
local breachExplosionDirection = Direction.NO_DIRECTION
local lastBombPlacedFrame = 0

local BREACH_PLACEMENT_RANGE = 50

local const BREACHBOMBTYPES = {
    DEFAULT = 0,
    GOLDEN = 1,
    GIGA = 2,
}

--Callback Funcs--
function Item:PrePlayerUseBomb(player)
    if not player:HasCollectible(MechUtil.Items.BREACHINGBOMBS) then
        return
    end
    if player:GetNumBombs() >= 1 or player:HasGoldenBomb() or player:HasCollectible(CollectibleType.COLLECTIBLE_BLOOD_BOMBS) then
        return Item:PlaceBreachCharge(player);
    end
end

function Item:PostNewRoom()
    Item:ActivateBreachEntry()
    Item:ReloadBreachCharges()
end

function Item:PostPlayerUpdate(player)
    Item:UpdateBreachPreview(player)
end

function Item:PostUpdate()
    Item:TriggerBreachExplosion()
    Item:CheckBreachDoorTransition()
end

function Item:PrePlayerRender(player, offset)

    if breachExplosionReady then
        return false
    end

end

--Item Funcs--
function Item:UpdateBreachPreview(player)
    local hasItem = player:HasCollectible(MechUtil.Items.BREACHINGBOMBS)
    local canPlace = player:GetNumBombs() >= 1 or player:HasGoldenBomb()
    local validIndex = Game():GetLevel():GetCurrentRoomIndex() > 0
    local data = player:GetData()

    if not hasItem or not canPlace or not validIndex then
        if data.Mechasaac_BreachBombPreview and data.Mechasaac_BreachBombPreview:Exists() and data.Mechasaac_BreachBombPreview:IsVisible() then
            data.Mechasaac_BreachBombPreview.Visible = false
        end
        return
    end

    local breachSavedRoom = Item:GetCurrentBreachSavedRoom()
    local minDist = BREACH_PLACEMENT_RANGE
    local closestDoor = nil

    for i = 0, DoorSlot.NUM_DOOR_SLOTS - 1, 1 do
        local door = Game():GetRoom():GetDoor(i)
        if door and door.TargetRoomIndex >= 0 and not breachSavedRoom.SlotData[Item:GetSlotString(door.Slot)] and (door.Position - Isaac.GetPlayer().Position):Length() < minDist then
            closestDoor = door
            minDist = (door.Position - Isaac.GetPlayer().Position):Length()
        end
    end

    if not breachExplosionReady and closestDoor and closestDoor:GetSprite():GetLayer("Frame") then
        if not data.Mechasaac_BreachBombPreview or not data.Mechasaac_BreachBombPreview:Exists() then
            data.Mechasaac_BreachBombPreview = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.BREACHBOMBPLANTED, 0, closestDoor.Position, Vector.Zero, player)
            data.Mechasaac_BreachBombPreview:GetSprite():Play("Preview", true)
            data.Mechasaac_BreachBombPreview:GetSprite().Rotation = closestDoor:GetSprite().Rotation
        else
            if not data.Mechasaac_BreachBombPreview:IsVisible() then
                data.Mechasaac_BreachBombPreview.Visible = true
                data.Mechasaac_BreachBombPreview:GetSprite().Rotation = closestDoor:GetSprite().Rotation
                data.Mechasaac_BreachBombPreview.Position = closestDoor.Position
            end

            if data.Mechasaac_BreachBombPreview:GetSprite():GetAnimation() == "Preview" and player:GetNumGigaBombs() > 0 then
                data.Mechasaac_BreachBombPreview:GetSprite():Play("PreviewGiga", true)
            elseif data.Mechasaac_BreachBombPreview:GetSprite():GetAnimation() == "PreviewGiga" and player:GetNumGigaBombs() <= 0 then
                data.Mechasaac_BreachBombPreview:GetSprite():Play("Preview", true)
            end
       end
    else
        if data.Mechasaac_BreachBombPreview and data.Mechasaac_BreachBombPreview:Exists() and data.Mechasaac_BreachBombPreview:IsVisible() then
            data.Mechasaac_BreachBombPreview.Visible = false
        end
    end

end


function Item:CheckBreachDoorTransition()
    if Game():GetFrameCount() - lastBombPlacedFrame < 5 or Game():GetRoom():GetFrameCount() < 30 then
        return
    end
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        local touchedGrid = Game():GetRoom():GetGridEntityFromPos(player.Position)

        if touchedGrid and touchedGrid:ToDoor() then
            local door = touchedGrid:ToDoor()

            local floorData = SaveManager.GetFloorSave()
            if not floorData then
                return
            end
            if not floorData.breachingBombRooms then
                return
            end
        
            local breachSavedRoom = nil
        
            for key, value in pairs(floorData.breachingBombRooms) do
                if value.RoomIndex == Game():GetLevel():GetCurrentRoomDesc().GridIndex then
                    breachSavedRoom = value
                end
            end
        
            if not breachSavedRoom then
                return
            end

            local breachData = breachSavedRoom.SlotData[Item:GetSlotString(door.Slot)]

            if not breachData then
                return
            end
            
            doingBreachTransition = true
            player.Visible = false
            
            
            player.Position = door.Position

        end

    end
end

function Item:GetCurrentBreachSavedRoom()
    local floorData = SaveManager.GetFloorSave()
    if not floorData then
        floorData = {}
    end
    if not floorData.breachingBombRooms then
        floorData.breachingBombRooms = {}
    end

    local breachSavedRoom = nil

    for key, value in pairs(floorData.breachingBombRooms) do
        if value.RoomIndex == Game():GetLevel():GetCurrentRoomDesc().GridIndex then
            breachSavedRoom = value
        end
    end

    if not breachSavedRoom then
        breachSavedRoom = {}
        breachSavedRoom.RoomIndex = Game():GetLevel():GetCurrentRoomDesc().GridIndex
        breachSavedRoom.SlotData = {}

        table.insert(floorData.breachingBombRooms, breachSavedRoom)
    end

    return breachSavedRoom

end

function Item:PlaceBreachCharge(player)
    if Game():GetLevel():GetCurrentRoomIndex() < 0 then
        return
    end

    local breachSavedRoom = Item:GetCurrentBreachSavedRoom()
    local minDist = BREACH_PLACEMENT_RANGE
    local closestDoor = nil
    for i = 0, DoorSlot.NUM_DOOR_SLOTS - 1, 1 do
        local door = Game():GetRoom():GetDoor(i)
        if door and door.TargetRoomIndex >= 0 and not breachSavedRoom.SlotData[Item:GetSlotString(door.Slot)] and (door.Position - Isaac.GetPlayer().Position):Length() < minDist then
            closestDoor = door
            minDist = (door.Position - Isaac.GetPlayer().Position):Length()
        end
    end
    if closestDoor and (closestDoor:GetSprite():GetLayer("Frame") or closestDoor:GetVariant() == DoorVariant.DOOR_HIDDEN or closestDoor.State == DoorState.STATE_CLOSED) then
        if closestDoor:IsOpen() then
            
            if closestDoor:GetSprite():GetLayer("Frame") then
                closestDoor.OpenAnimation = "Closed"
                closestDoor:GetSprite():Play("Close", true)
            else
                
            end
        else
            closestDoor:Open()
            if closestDoor:GetSprite():GetLayer("Frame") then
                closestDoor:GetSprite():Play("Closed", true)
                closestDoor.OpenAnimation = "Closed"
            else
               
            end
        end
        closestDoor.State = DoorState.STATE_OPEN

        if not closestDoor:GetSprite():GetLayer("Frame") then
            closestDoor:GetSprite():Play("Close", true)
            closestDoor:GetSprite():SetLastFrame()
        end

        local plantedBomb = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.BREACHBOMBPLANTED, 0, closestDoor.Position, Vector.Zero, player)
        plantedBomb:GetSprite().Rotation = closestDoor:GetSprite().Rotation
        

        lastBombPlacedFrame = Game():GetFrameCount()

        local placedBreachData = {}
        placedBreachData.Player = player
        placedBreachData.Type = BREACHBOMBTYPES.DEFAULT
        
        if player:GetNumGigaBombs() > 0 then
            placedBreachData.Type = BREACHBOMBTYPES.GIGA
            player:AddGigaBombs(-1)
            plantedBomb:GetSprite():Play("PlaceGiga", true)
        elseif player:HasGoldenBomb() then
            placedBreachData.Type = BREACHBOMBTYPES.GOLDEN
            plantedBomb:GetSprite():Play("PlaceGolden", true)
        else
            plantedBomb:GetSprite():Play("Place", true)
        end


        if not player:HasGoldenBomb() then
            player:AddBombs(-1)
        end

        breachSavedRoom.SlotData[Item:GetSlotString(closestDoor.Slot)] = placedBreachData
        return false
    end

end

function Item:ReloadBreachCharges()
    local floorData = SaveManager.GetFloorSave()
    if not floorData then
        return
    end
    if not floorData.breachingBombRooms then
        return
    end

    local breachSavedRoom = nil

    for key, value in pairs(floorData.breachingBombRooms) do
        if value.RoomIndex == Game():GetLevel():GetCurrentRoomDesc().GridIndex then
            breachSavedRoom = value
        end
    end

    if not breachSavedRoom then
        return
    end

    for i = 0, DoorSlot.NUM_DOOR_SLOTS - 1, 1 do
        local door = Game():GetRoom():GetDoor(i)
        local currItem = nil
        if door then
            currItem = breachSavedRoom.SlotData[Item:GetSlotString(door.Slot)]
        end
       

        if door and not door:GetSprite():GetLayer("Frame") and door:GetSprite():GetAnimation() ~= "Hidden" then 
            breachSavedRoom.SlotData[Item:GetSlotString(door.Slot)] = nil
            currItem = nil
        end


        if door and currItem ~= nil then
            local player = currItem.Player
                if not door:IsOpen() then
                    door:Open()
                end
                door.State = DoorState.STATE_OPEN
            
                if door:GetSprite():GetLayer("Frame") then
                    door.OpenAnimation = "Closed"
                    door:GetSprite():Play("Closed", true)
                end
                
                local plantedBomb = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.BREACHBOMBPLANTED, 0, door.Position, Vector.Zero, player)
                plantedBomb:GetSprite().Rotation = door:GetSprite().Rotation

                if currItem.Type == BREACHBOMBTYPES.GIGA then
                    plantedBomb:GetSprite():Play("IdleGiga", true)
                elseif currItem.Type == BREACHBOMBTYPES.GOLDEN then
                    plantedBomb:GetSprite():Play("IdleGolden", true)
                else
                    plantedBomb:GetSprite():Play("Idle", true)
                end

                

        end
    end

end

function Item:ActivateBreachEntry()

    doingBreachTransition = false

    local floorData = SaveManager.GetFloorSave()
    if not floorData then
        return
    end
    if not floorData.breachingBombRooms then
        return
    end

    local breachPrevRoom = nil
    local breachCurrentRoom = nil

    for key, value in pairs(floorData.breachingBombRooms) do
        if value.RoomIndex == Game():GetLevel():GetLastRoomDesc().GridIndex then
            breachPrevRoom = value
        end
        if value.RoomIndex == Game():GetLevel():GetCurrentRoomDesc().GridIndex then
            breachCurrentRoom = value
        end
    end

    if not breachPrevRoom and not breachCurrentRoom then
        return
    end

    local currItem = nil
    local prevItem = nil

    local doorData = MechUtil.Funcs:GetRoomTransitionDoorSlots()
    local doorCurrent = Game():GetRoom():GetDoor(doorData.DoorSlotCurrent);
    local doorPrev = Game():GetRoom():GetDoor(doorData.DoorSlotPrevious);

    if doorData.DoorSlotCurrent ~= -1 and doorData.DoorSlotPrevious ~= -1 then
        if breachPrevRoom then
            prevItem = breachPrevRoom.SlotData[Item:GetSlotString(doorData.DoorSlotPrevious)]
        end
        if breachCurrentRoom then
            currItem = breachCurrentRoom.SlotData[Item:GetSlotString(doorData.DoorSlotCurrent)]
        end
        
    end

    if (currItem or prevItem) then
        local playerWhoTriggered = prevItem
        if not playerWhoTriggered then
            playerWhoTriggered = currItem
        end
        local playerList = MechUtil.Funcs:GetPlayerList()
        for i = 0, #playerList do
            local player = playerList[i]
            player.ControlsEnabled = false
            player.Visible = false
        end

        breachExplosionDoor = doorCurrent
        breachExplosionDirection = MechUtil.Funcs:GetEntranceDirFromDoorSlot(doorData.DoorSlotCurrent)

        if breachExplosionDoor then
            if breachExplosionDoor:GetSprite():GetLayer("Frame") then
                breachExplosionDoor:GetSprite():Play("Closed", true)
                breachExplosionDoor:GetSprite():SetLastFrame()
            end
           

            if not breachExplosionDoor:GetSprite():GetLayer("Frame") then
                breachExplosionDoor:GetSprite():Play("Close", true)
                breachExplosionDoor:GetSprite():SetLastFrame()
            end
            breachExplosionDoor.State = DoorState.STATE_CLOSED
            

        end
        

        breachExplosionReady = true

    end
        
end

function Item:TriggerBreachExplosion()
    local room = Game():GetRoom()
    local level = Game():GetLevel()
    if breachExplosionReady and room:GetFrameCount() >= 10 then
        breachExplosionReady = false

        local floorData = SaveManager.GetFloorSave()
        if not floorData then
            return
        end
        if not floorData.breachingBombRooms then
            return
        end
    
        local breachPrevRoom = nil
        local breachCurrentRoom = nil
    
        for key, value in pairs(floorData.breachingBombRooms) do
            if value.RoomIndex == level:GetLastRoomDesc().GridIndex then
                breachPrevRoom = value
            end
            if value.RoomIndex == level:GetCurrentRoomDesc().GridIndex  then
                breachCurrentRoom = value
            end
        end
    
        if not breachPrevRoom and not breachCurrentRoom then
            return
        end

        local doorData = MechUtil.Funcs:GetRoomTransitionDoorSlots()
        local doorCurrent = room:GetDoor(doorData.DoorSlotCurrent);
        local doorPrev = room:GetDoor(doorData.DoorSlotPrevious);

        local currItem = nil
        local prevItem = nil

        if doorData.DoorSlotCurrent ~= -1 and doorData.DoorSlotPrevious ~= -1 then
            if breachPrevRoom then
                prevItem = breachPrevRoom.SlotData[Item:GetSlotString(doorData.DoorSlotPrevious)]
                --breachPrevRoom.SlotData[Item:GetSlotString(doorData.DoorSlotPrevious)] = nil
            end
            if breachCurrentRoom then
                currItem = breachCurrentRoom.SlotData[Item:GetSlotString(doorData.DoorSlotCurrent)]
                --breachCurrentRoom.SlotData[Item:GetSlotString(doorData.DoorSlotCurrent)] = nil
            end
            
        end

        if (currItem or prevItem) then
            local isGiga = false
            local playerWhoTriggered = nil
           
            if prevItem and prevItem.Player then
                playerWhoTriggered = prevItem.Player
                if prevItem.Type then
                    isGiga = prevItem.Type == BREACHBOMBTYPES.GIGA
                end
            end

            if not playerWhoTriggered then
                if currItem and currItem.Player then
                    playerWhoTriggered = currItem.Player
                    if currItem.Type then
                        isGiga = currItem.Type == BREACHBOMBTYPES.GIGA
                    end
                end
            end

            if playerWhoTriggered == nil then
                return
            end

            local doorPos;
            if doorCurrent then
                doorPos = doorCurrent.Position
            else
                doorPos = room:GetCenterPos()
            end

            local expPos = doorPos + (MechUtil.Funcs:DirectionToVector(breachExplosionDirection) * 40)
            local expDir = MechUtil.Funcs:DirectionToVector(breachExplosionDirection):GetAngleDegrees()

            --Game():BombExplosionEffects(expPos, 100, TearFlags.TEAR_NORMAL, Color.Default, playerWhoTriggered, 3, true, false)

            --Game():BombDamage(expPos, 100, 150, true, playerWhoTriggered, playerWhoTriggered:GetBombFlags())
            --Game():BombExplosionEffects(expPos, 100, playerWhoTriggered:GetBombFlags(), Color.Default, playerWhoTriggered, 1.5, true, false)
            -- Game():BombTearflagEffects(expPos, 150, playerWhoTriggered:GetBombFlags(), playerWhoTriggered, 1)
            -- Game():SpawnBombCrater(expPos, 1.5)
            local bomb = Isaac.Spawn(EntityType.ENTITY_BOMB, BombVariant.BOMB_NORMAL, BombSubType.BOMB_NORMAL, expPos, Vector.Zero, playerWhoTriggered):ToBomb()
            bomb:SetExplosionCountdown(1)
            bomb.ExplosionDamage = 100
            bomb.RadiusMultiplier = 1.5
            bomb.Flags = playerWhoTriggered:GetBombFlags()
            if playerWhoTriggered:HasCollectible(MechUtil.Items.EXPLOSIVECELL) then
                bomb:GetData().Mechasaac_ExplosiveCell = true
            end

            bomb:Update()


            Game():ShakeScreen(20)
            SFXManager():Play(SoundEffect.SOUND_EXPLOSION_STRONG)
            local expEffect = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.BREACHEXPLOSION, 0, expPos, Vector.Zero, playerWhoTriggered)
            expEffect.SpriteScale = Vector(3, 3)
            expEffect.SpriteRotation = expDir

            if isGiga then
                room:MamaMegaExplosion(expPos)
            end

            local potentialTargets = Isaac.FindInRadius(expPos, 250, EntityPartition.ENEMY)
            local hitTarget = nil
            local closestLen = nil
            local rng = playerWhoTriggered:GetCollectibleRNG(MechUtil.Items.BREACHINGBOMBS)
            for _, entity in ipairs(potentialTargets) do
                entity:AddConfusion(EntityRef(playerWhoTriggered), 60, false)
                entity:AddKnockback(EntityRef(playerWhoTriggered), (entity.Position - doorPos) / 25, 5, true)
            end

            for i = expDir - 60, expDir + 60, 20 do
                local tear = Isaac.Spawn(EntityType.ENTITY_TEAR, TearVariant.ROCK, 0, doorPos, (Vector(1,0):Rotated(i + (-10 + rng:RandomFloat() * 20)) * 20), playerWhoTriggered):ToTear()
                if tear == nil then
                    return
                end
                
                tear.FallingSpeed = (1 + rng:RandomFloat() * 2) * -8
                tear.FallingAcceleration = 1
                tear.CollisionDamage = 5
                tear:AddTearFlags(TearFlags.TEAR_ROCK)
                
            end

            if playerWhoTriggered:HasCollectible(CollectibleType.COLLECTIBLE_SCATTER_BOMBS) then
                for i = expDir - 20, expDir + 20, 20 do
                    local bomb = Isaac.Spawn(EntityType.ENTITY_BOMB, BombVariant.BOMB_SMALL, 0, expPos, (Vector(1,0):Rotated(i + (-10 + rng:RandomFloat() * 20)) * 20), playerWhoTriggered):ToBomb()
                    if bomb == nil then
                        return
                    end
                    bomb:SetExplosionCountdown(15)
                end
            end


   
        end

        if breachPrevRoom then
            breachPrevRoom.SlotData[Item:GetSlotString(doorData.DoorSlotPrevious)] = nil
        end
        if breachCurrentRoom then
            breachCurrentRoom.SlotData[Item:GetSlotString(doorData.DoorSlotCurrent)] = nil
        end

        if breachExplosionDoor then

            if breachExplosionDoor:GetSprite():GetLayer("Frame") and not breachExplosionDoor:CanBlowOpen() then
                breachExplosionDoor:Open()
                breachExplosionDoor:GetSprite():Play("BrokenOpen", true)
            end
            breachExplosionDoor.Busted = true
        end
        


        local playerList = MechUtil.Funcs:GetPlayerList()
        for i = 0, #playerList do
            local player = playerList[i]
            player.ControlsEnabled = true
            player.Visible = true
            player.Velocity = Vector(10, 10) * MechUtil.Funcs:DirectionToVector(breachExplosionDirection)
        end
    elseif breachExplosionReady then
        local playerList = MechUtil.Funcs:GetPlayerList()
        for i = 0, #playerList do
            local player = playerList[i]
            player.ControlsEnabled = false
            player.Visible = false
            player:SetMinDamageCooldown(60)
            player:SetShadowSize(0)
        end

        if breachExplosionDoor and breachExplosionDoor:GetSprite():IsPlaying("Close") then
            breachExplosionDoor:GetSprite():SetLastFrame()
        elseif breachExplosionDoor and (breachExplosionDoor:GetSprite():GetAnimation() == "Open" or breachExplosionDoor:GetSprite():GetAnimation() == "Opened") then
            if breachExplosionDoor:GetSprite():GetLayer("Frame") then
                breachExplosionDoor.OpenAnimation = "Closed"
                breachExplosionDoor:GetSprite():Play("Closed", true)
            end
            
            if not breachExplosionDoor:GetSprite():GetLayer("Frame") then
                breachExplosionDoor:GetSprite():Play("Close", true)
                breachExplosionDoor:GetSprite():SetLastFrame()
            end
            breachExplosionDoor.State = DoorState.STATE_CLOSED
        end
    end

   
end

function Item:GetSlotString(doorSlot)
    return "Slot" .. doorSlot
end

return Item