local MechUtil = require("mechasaac_scripts.common")
local Item = {}


local spawnedDimRiftFx = {}
local ambushCheck = {}

local tripleTapDir = {}
local tripleTapTimer = {}
local tripleTapCount = {}

local warpStarted = false
local warper = nil
local warpDir = nil
local targetPos = nil
local rift = nil
local warpFinished = false

--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()


--Callback Funcs--
function Item:PostPlayerUpdate(player, playerDataId)
    if not player:HasCollectible(MechUtil.Items.WARPCAP) then
        return
    end
    Item:CheckTripleTap(player, playerDataId)
    Item:WarpStart(player)
end

function Item:PostNewRoom()
    spawnedDimRiftFx = {}
    ambushCheck = {}
    
    Item:ResetVars()
    Item:WarpFinish()
end

--Item Funcs--

function Item:ResetVars()
    tripleTapDir = {}
    tripleTapTimer = {}
    tripleTapCount = {}
    warpStarted = false
    targetPos = nil
    if not warpFinished then
        warpDir = nil
    end
    if warper and warper.ControlsEnabled == false then
        warper.ControlsEnabled = true
    end
    warper = nil
end

function Item:CheckTripleTap(player, playerDataId)
    if player:IsDead() then
        return
    end

    if warpStarted or MechUtil.Funcs:CurrentlyInCombat() then
        return
    end
    --Check if valid triple tap
    if not tripleTapTimer[playerDataId] then
        tripleTapTimer[playerDataId] = 0
    end

    if not tripleTapCount[playerDataId] then
        tripleTapCount[playerDataId] = 0
    end

    tripleTapTimer[playerDataId] = tripleTapTimer[playerDataId] - 1

    --Get tapped info
    local tappedDir = MechUtil.Funcs:TappedMove(player.ControllerIndex)
    if tappedDir then
        if tappedDir == tripleTapDir[playerDataId] and tripleTapTimer[playerDataId] > 0 then
            tripleTapCount[playerDataId] = tripleTapCount[playerDataId] + 1
            if tripleTapCount[playerDataId] >= 3 then
                warpStarted = true
            end
        else
            tripleTapDir[playerDataId] = tappedDir
            tripleTapTimer[playerDataId] = 30
            tripleTapCount[playerDataId] = 1
        end
    end



    if warpStarted then
        player.Velocity = Vector.Zero
        warper = player
        warpDir = tappedDir
        local hitThing, hitPos = Game():GetRoom():CheckLine(player.Position,
            player.Position + (MechUtil.Funcs:DirectionToVector(tripleTapDir[playerDataId] * 40)), 0)
        targetPos = hitPos
        rift = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.DIMESNIONAL_RIFT, 0, targetPos, Vector.Zero, player)
        rift:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
        rift:GetSprite():Play("Appear", true)
        rift.DepthOffset = -1000
        rift.SpriteOffset = Vector(0, -3)
        player:PlayExtraAnimation("Trapdoor")
        player.ControlsEnabled = false

        Game():SpawnParticles(rift.Position, EffectVariant.EMBER_PARTICLE, rng:RandomInt(10, 20), 2,  Color(1, 1, 1, 1, .8, 0, 1), 100000, 0)

        SFXManager():Play(SoundEffect.SOUND_PORTAL_SPAWN)

    end
end

function Item:WarpStart(player)
    if warpStarted and not warpFinished and GetPtrHash(warper) == GetPtrHash(player) then
        player.Position = MechUtil.Funcs:Lerpv(player.Position, targetPos, .1)


        if not player:GetSprite():IsPlaying("Trapdoor") then
            player.Visible = false

            local nextRoom, wrapped = MechUtil.Funcs:GetNextRoomWrapped(MechUtil.Funcs:GetTrueCurrentRoomIndex(player.Position), warpDir)

            local nextDir = Direction.NO_DIRECTION
            if not wrapped then
             --nextDir = warpDir
            end
            
            --SFXManager():Play(SoundEffect.SOUND_HELL_PORTAL2)
            Game():StartRoomTransition(nextRoom, nextDir, RoomTransitionAnim.WALK)
            warpFinished = true
            
        end
    end
end

function Item:WarpFinish()
    if warpFinished then
        local room = Game():GetRoom()
        local doorPos = room:GetDoorSlotPosition(Game():GetLevel().EnterDoor)

        local riftInitPos  = room:GetClampedPosition((doorPos + MechUtil.Funcs:DirectionToVector(warpDir) * -1000), 20)
        local riftPos = doorPos
        local stepVect = MechUtil.Funcs:DirectionToVector(warpDir) * 40
        for i = 0, 20, 1 do
            local testIndex = room:GetGridIndex(riftInitPos + (i * stepVect))

            if room:GetGridCollision(testIndex) == GridCollisionClass.COLLISION_NONE and not room:CanSpawnObstacleAtPosition(testIndex,false) then
                riftPos = room:GetGridPosition(testIndex)
                break
            end
        end
       

        local playerList = MechUtil.Funcs:GetPlayerList()
       
        SFXManager():Play(SoundEffect.SOUND_PORTAL_SPAWN, 1, 0, false, 1.5)
        rift = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.DIMESNIONAL_RIFT, 0, riftPos, Vector.Zero, nil)
        rift:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
        rift:GetSprite():Play("Disappear", true)
        rift.DepthOffset = -1000
        rift.SpriteOffset = Vector(0, -3)
        warpFinished = false
        warpDir = nil
        Game():SpawnParticles(rift.Position, EffectVariant.EMBER_PARTICLE, rng:RandomInt(10, 20), 2,  Color(1, 1, 1, 1, .8, 0, 1), 100000, 0)

        for i = 0, #playerList do
            local player = playerList[i]
            local color = Color(.6, .57, 1)
            color:SetColorize(.6, .57, 1, 1)
            player:SetColor(color, 15, 1, true, false)
            player:PlayExtraAnimation("Jump")
            player.Position = rift.Position
            player:SetMinDamageCooldown(30)
        end
    end
end

return Item
