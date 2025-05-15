local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local Character = {}


local CHARGELENGTHMULT = 2.5 --Number of tears it would take to fire a stone
local MINCHARGETIME = 10 --Min time for slingshot charge, additional firespeed increases number of volleys
local STONEDMGMULT = 2 --Dmg multiplier for stones
local STONESPDADD = .5 --Shot speed addition for stones
local SHOTSPEEDCAP = 2 --Shot speed limit for stones
local SLING_RELEASE_BUFFER = 2 --How many frames in the past to pull aim dir from when shooting, for ease of diagonal shooting
local SLING_COOLDOWN = 10 --Cooldown before being able to charge again

local DAVID_STAT_CHANGES = {
    sizeChange = .5,
    tearSizeChange = .5,
    tearHeightChange = .25,
}

local slingChargeStartFrame = {}
local slingChargeReady = {}
local slingChargePercentage = {}
local slingChargeBarLoaded = {}
local slingChargeBarSprite = {}
local slingAimBuffer = {}
local slingMeleeLastFrame = {}
local slingShotLastFrame = {}
local lastMaxFireDelay = {}

--RNG obj--
local rng = RNG()

--Callback Functions--

function Character:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if not source or not source.Entity then
        return
    end
    local sourceData = source.Entity:GetData()
    local clonedDmg = damageFlags & DamageFlag.DAMAGE_CLONES == DamageFlag.DAMAGE_CLONES
    if sourceData.Mechasaac_SlingStone and clonedDmg == false then
        if entity.Type == EntityType.ENTITY_POOP then
            entity.HitPoints = entity.HitPoints - 1
        end
        if entity.Type == EntityType.ENTITY_FIREPLACE then
            entity:TakeDamage(amount, damageFlags | DamageFlag.DAMAGE_CLONES, source, countdownframes)
        end
    end
   
    if sourceData.Mechasaac_GiantSlayer and clonedDmg == false then
        local npc = entity:ToNPC()
        if npc then
            if npc:IsChampion() or npc:IsBoss() then
                sourceData.Mechasaac_HitObj = GetPtrHash(entity)
                npc:AddConfusion(source, 30, false)
                npc:TakeDamage(amount * .5, damageFlags | DamageFlag.DAMAGE_CLONES, source, countdownframes)
                SFXManager():Play(SoundEffect.SOUND_MEATY_DEATHS)
                local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.IMPACT, 0, source.Entity.Position, Vector.Zero, nil)
                poof.SpriteScale = source.Entity.SpriteScale * .5
            end
        end
    end
end

function Character:TearGridCollision(tear, gridIndex, gridEntity)
    local sourceData = tear:GetData()
    if sourceData.Mechasaac_SlingStone and gridEntity:ToPoop() then
        gridEntity:Hurt(1)
    end
end

function Character:EntityTakeDmgPlayer(entity, amount, damageFlags, source, countdownframes)
    local player = entity:ToPlayer()

    if not player then
        return
    end

    if player:GetPlayerType() ~= MechUtil.Players.DAVID then
        return
    end

    local playerDataId = MechUtil.Funcs:GetPlayerID(player)

    if player:HasCollectible(CollectibleType.COLLECTIBLE_CURSED_EYE) and slingChargePercentage[playerDataId] > 0 and slingChargePercentage[playerDataId] < 1 and damageFlags & DamageFlag.DAMAGE_NO_PENALTIES ~= DamageFlag.DAMAGE_NO_PENALTIES then
        player:AnimateTeleport(true)
        Isaac.CreateTimer(function ()
            player:UseActiveItem(CollectibleType.COLLECTIBLE_TELEPORT, UseFlag.USE_NOANIM & UseFlag.USE_MIMIC, -1, 0)
        end,1 ,1, false)
    end
end

function Character:EvaluateCache(player, cacheFlag)
    Character:DavidStats(player, cacheFlag)
end

function Character:PostEffectRenderTrail(trail)
    local stone = trail:GetData().Mechasaac_Stone
    if stone then
        trail:SetTimeout(10)
        trail.ParentOffset = stone.PositionOffset

        if stone.TearFlags & TearFlags.TEAR_CONTINUUM ~= 0 then
            -- check if position is out of the room, and stop the trail if it is

            -- it can be this far out of bounds before it stops
            local ROOM_OUT_OF_BOUNDS_LENIENCY = 60
            local room = Game():GetRoom()
            local pos = stone.Position + stone.PositionOffset
            local roomPos = room:GetTopLeftPos()

            local roomWidth = room:GetBottomRightPos().X - roomPos.X
            local roomHeight = room:GetBottomRightPos().Y - roomPos.Y

            local outsideLeft = pos.X < roomPos.X - ROOM_OUT_OF_BOUNDS_LENIENCY
            local outsideRight = pos.X > roomPos.X + roomWidth + ROOM_OUT_OF_BOUNDS_LENIENCY
            local outsideBottom = pos.Y < roomPos.Y - ROOM_OUT_OF_BOUNDS_LENIENCY
            local outsideTop = pos.Y > roomPos.Y + roomHeight + ROOM_OUT_OF_BOUNDS_LENIENCY
            if outsideLeft or outsideRight or outsideBottom or outsideTop then
                trail.MinRadius = 1
            else
                trail.MinRadius = 0.1
            end
        end
    end
end

function Character:PostPEffectUpdate(player, playerDataId)
    if player:GetPlayerType() ~= MechUtil.Players.DAVID then
        return
    end

    Character:HandleSlingShoot(player, playerDataId)

    if not slingAimBuffer[playerDataId] then
        slingAimBuffer[playerDataId] = {}
    end

    table.insert(slingAimBuffer[playerDataId], 1, MechUtil.Funcs:GetShootingDirection(player))

    if #slingAimBuffer[playerDataId] > SLING_RELEASE_BUFFER then
        table.remove(slingAimBuffer[playerDataId], #slingAimBuffer[playerDataId])
    end
end

function Character:PostPlayerInit(player)
    Character:InitLocals(player)
end

function Character:PostPlayerHUDRenderHearts(offset, heartSprite, position, unknown, player)
    Character:RenderSlingChargeBar(player)
end

--Character Functions--

function Character:InitLocals(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    slingChargeStartFrame[playerDataId] = nil
    slingChargePercentage[playerDataId] = 0
    slingChargeReady[playerDataId] = false
    slingAimBuffer[playerDataId] = {}
    slingMeleeLastFrame[playerDataId] = 0
    slingShotLastFrame[playerDataId] = 0

    local seeds = Game():GetSeeds()
    local startSeed = seeds:GetStartSeed()
    rng:SetSeed(startSeed, MechUtil.RECOMMENDED_SHIFT_IDX)
end

function Character:DavidStats(player, cacheFlag)
    if player:GetPlayerType() ~= MechUtil.Players.DAVID then
        return
    end
    
    if(cacheFlag & CacheFlag.CACHE_SIZE == CacheFlag.CACHE_SIZE) then
        player.SpriteScale = player.SpriteScale * DAVID_STAT_CHANGES.sizeChange
    end

    if(cacheFlag & CacheFlag.CACHE_RANGE == CacheFlag.CACHE_RANGE) then
        player.TearHeight = player.TearHeight * DAVID_STAT_CHANGES.tearHeightChange
    end

end

function Character:HandleSlingShoot(player, playerDataId)
    if player:GetPlayerType() ~= MechUtil.Players.DAVID then
        return
    end



    if not slingChargePercentage[playerDataId] then
        slingChargePercentage[playerDataId] = 0
    end

    if not slingShotLastFrame[playerDataId] then
        slingShotLastFrame[playerDataId] = 0
    end

    if not lastMaxFireDelay[playerDataId] then
        lastMaxFireDelay[playerDataId] = player.MaxFireDelay
    end

    local timeSinceLastShot = Game():GetFrameCount() - slingShotLastFrame[playerDataId]

    local isShooting = timeSinceLastShot > SLING_COOLDOWN and player:CanTurnHead() and  player:GetAimDirection():LengthSquared() > MechUtil.EPSILON

    if isShooting then
        if slingChargeStartFrame[playerDataId] == nil then
            slingChargeStartFrame[playerDataId] = Game():GetFrameCount()
        end

        if player.MaxFireDelay ~= lastMaxFireDelay[playerDataId] then
            Character:RetroactiveSlingChargeFix(player, playerDataId)
            slingChargeStartFrame[playerDataId] = slingChargeStartFrame[playerDataId] - 1
            lastMaxFireDelay[playerDataId] = player.MaxFireDelay
        end

        local maxCharge = math.max(MINCHARGETIME, player.MaxFireDelay * CHARGELENGTHMULT)
        slingChargePercentage[playerDataId] = (Game():GetFrameCount() - slingChargeStartFrame[playerDataId]) / maxCharge
        readyToFire = slingChargePercentage[playerDataId] >= 1
        if readyToFire and not slingChargeReady[playerDataId] then
            local effect = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF02, 1, player.Position, Vector.Zero, nil):ToEffect()
            effect.SpriteScale = Vector.One * 0.5 * player.SpriteScale
            SFXManager():Play(SoundEffect.SOUND_SUMMON_POOF)
            effect:FollowParent(player)
        end
        slingChargeReady[playerDataId] = readyToFire
    else
        slingChargeStartFrame[playerDataId] = nil
        if slingChargePercentage[playerDataId] >= 1 then
            Character:SlingStone(player, playerDataId)
        end
        slingChargePercentage[playerDataId] = 0
        slingChargeReady[playerDataId] = false
    end

   
end

--In cases where tears rate changes charge percent shouldnt change
function Character:RetroactiveSlingChargeFix(player, playerDataId)
    local maxCharge = math.max(MINCHARGETIME, player.MaxFireDelay * CHARGELENGTHMULT)
    slingChargeStartFrame[playerDataId] = -(slingChargePercentage[playerDataId] * maxCharge) + Game():GetFrameCount()
end

function Character:RenderSlingChargeBar(player)
    if player:GetPlayerType() ~= MechUtil.Players.DAVID then
        return
    end
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)

    if not slingChargeBarLoaded[playerDataId] then
        if not slingChargeBarSprite[playerDataId] then
            slingChargeBarSprite[playerDataId] = Sprite()
        end
        slingChargeBarSprite[playerDataId]:Load("gfx/mechasaac_ui/chargebar_Sling.anm2", true)
        slingChargeBarLoaded[playerDataId] = true
    end

    local pos = player.Position
    local offset = Vector(-20, 12)
    local scaleOffset = Vector(0, -24)
    local flightOffset = Vector(0, -6) * (player.CanFly and 1 or 0)
    if Game():GetRoom():IsMirrorWorld() then
        pos = MechUtil.Funcs:ScreenReflectX(Isaac.WorldToScreen(player.Position + flightOffset + (scaleOffset * player.SpriteScale))) + offset
    else
        pos = Isaac.WorldToScreen(player.Position + flightOffset + (scaleOffset * player.SpriteScale)) + offset
    end

   
    if slingChargeStartFrame[playerDataId] then
        local chargeProgress = slingChargePercentage[playerDataId] * 100
        MechUtil.Funcs:ChargeBarRender(chargeProgress, true, pos, slingChargeBarSprite[playerDataId])
    else
        MechUtil.Funcs:ChargeBarRender(0, false, pos, slingChargeBarSprite[playerDataId])
    end
end

function Character:GetSlingChargePercentage(playerDataId)
    return slingChargePercentage[playerDataId]
end

function Character:SlingStone(player, playerDataId)
    local aimDir = slingAimBuffer[playerDataId][#slingAimBuffer[playerDataId]]
    if not aimDir then
        aimDir = MechUtil.Funcs:GetShootingDirection(player)
    end
   
    local volleysToFire = 0
    local delayedVolleys = 0

    if player.MaxFireDelay * CHARGELENGTHMULT < MINCHARGETIME then
        volleysToFire = volleysToFire + MINCHARGETIME // (player.MaxFireDelay * CHARGELENGTHMULT) - 1
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_MONSTROS_LUNG) then
        volleysToFire = volleysToFire + 10
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_CURSED_EYE) then
        delayedVolleys = delayedVolleys + 3
    end

    Character:FireStoneVolley(player, aimDir)

    for i = 1, volleysToFire, 1 do
        local aimWithInaccuracy = aimDir:Rotated(rng:RandomFloat() * 10 - 5)
        Character:FireStoneVolley(player, aimWithInaccuracy, true)
    end

    if delayedVolleys > 0 then
        Isaac.CreateTimer(function ()
            Character:FireStoneVolley(player, aimDir)
        end, 2, delayedVolleys, false)

        for i = 1, volleysToFire, 1 do
            local aimWithInaccuracy = aimDir:Rotated(rng:RandomFloat() * 10 - 5)
            Character:FireStoneVolley(player, aimWithInaccuracy, true)
        end
    end
    
    local damage = player.Damage * (volleysToFire + 1)
    Character:SnapSling(player, aimDir, damage)
    slingShotLastFrame[playerDataId] = Game():GetFrameCount()
end

function Character:FireStoneVolley(player, aimDir, randomSpeed)
    local multiShotParams = player:GetMultiShotParams(WeaponType.WEAPON_TEARS)
    local rocksToFire = multiShotParams:GetNumTears()
    local movementInheritVect = player:GetTearMovementInheritance(player:GetAimDirection())
    local shotSpdFinal = math.min(SHOTSPEEDCAP, player.ShotSpeed + STONESPDADD)
    for i = 1,rocksToFire do
        local speedMod = 1
        if randomSpeed then
            speedMod = rng:RandomFloat() * .5 + .5
        end
        local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_TEARS, aimDir, shotSpdFinal, multiShotParams)
        local directionVect = multishotPosVel.Velocity
        local tear = player:FireTear(player.Position, (directionVect * shotSpdFinal * 10 + player:GetTearMovementInheritance(aimDir)) * speedMod, false, false, true, player, STONEDMGMULT)
        tear.Scale = tear.Scale * DAVID_STAT_CHANGES.tearSizeChange
        tear:ChangeVariant(TearVariant.ROCK)
        tear:GetData().Mechasaac_GiantSlayer = true
        tear:GetData().Mechasaac_SlingStone = true
        if randomSpeed then
            local fallSpeed = rng:RandomFloat() * -2
            tear.FallingSpeed = fallSpeed
        end

        local trail = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.SPRITE_TRAIL, 0,
        tear.Position + tear.PositionOffset, Vector.Zero, tear):ToEffect()
        trail.Color = tear.Color
        trail.Parent = tear
        trail:FollowParent(tear)
        trail:GetSprite().Scale = Vector(tear.Scale, tear.Scale)
        trail:GetData().Mechasaac_Stone = tear
        trail.Position = tear.Position
        trail:SetTimeout(10)
        trail:Update()
    end
    --Handle lokis horns and mom's eye and eye sore
    local sidewaysAngles = {}
    if multiShotParams:IsShootingBackwards() then
        table.insert(sidewaysAngles, 180)
    end
    if multiShotParams:IsShootingSideways() then
        table.insert(sidewaysAngles, 90)
        table.insert(sidewaysAngles, 270)
    end
    for i = 1, multiShotParams:GetNumRandomDirTears(), 1 do
        table.insert(sidewaysAngles, rng:RandomInt(0, 360))
    end
    for _, sidewaysAngle in pairs(sidewaysAngles) do
        local speedMod = 1
        if randomSpeed then
            speedMod = rng:RandomFloat() * .5 + .5
        end
        local sidewaysDir = aimDir:Rotated(sidewaysAngle)
        local sidewaysInher = movementInheritVect:Rotated(sidewaysAngle)
        
        local tear = player:FireTear(player.Position, (sidewaysDir *  shotSpdFinal * 10 + sidewaysInher) * speedMod, false, false, true, player, STONEDMGMULT)
        tear.SpriteScale = tear.SpriteScale * DAVID_STAT_CHANGES.tearSizeChange
        tear:ChangeVariant(TearVariant.ROCK)
        tear:GetData().Mechasaac_GiantSlayer = true
        tear:GetData().Mechasaac_SlingStone = true
        if randomSpeed then
            local fallSpeed = rng:RandomFloat() * -2
            tear.FallingSpeed = fallSpeed
        end

        local trail = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.SPRITE_TRAIL, 0,
        tear.Position + tear.PositionOffset, Vector.Zero, tear):ToEffect()
        trail.Color = tear.Color
        trail.Parent = tear
        trail:FollowParent(tear)
        trail:GetSprite().Scale = Vector(tear.Scale, tear.Scale)
        trail:GetData().Mechasaac_Stone = tear
        trail.Position = tear.Position
        trail:SetTimeout(10)
        trail:Update()
    end

    local lockTime = 16
    player:SetHeadDirection(MechUtil.Funcs:GetDirectionFromVector(aimDir),lockTime, false )
    player.HeadFrameDelay = lockTime

    SFXManager():Stop(SoundEffect.SOUND_TEARS_FIRE)
    SFXManager():Play(SoundEffect.SOUND_SHELLGAME)
end

function Character:SnapSling(player, dir, damage)
    local offset = (dir * 20)
    local swing = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MINI_SWING, 0, player.Position + offset, Vector.Zero, player):ToEffect()
    swing:GetData().MiniSwingDamage = damage
    swing:GetSprite().Rotation = dir:GetAngleDegrees()
    swing.Parent = player
    swing:FollowParent(player)
    swing.SpriteOffset = Vector(0, -4)
    swing.ParentOffset = offset
    swing:GetSprite().PlaybackSpeed = 2
end

function Character:HitNearbyObjects(player,playerDataId)
    local SWING_RADIUS = 45

    if not slingMeleeLastFrame[playerDataId] then
        slingMeleeLastFrame[playerDataId] = 0
    end
    if not slingChargePercentage[playerDataId] then
        slingChargePercentage[playerDataId] = 0
    end

    local timeSinceSwing = Game():GetFrameCount() - slingMeleeLastFrame[playerDataId]

    if slingChargePercentage[playerDataId] > 1 and timeSinceSwing >= 5  then

    else
        if slingChargePercentage[playerDataId] > 0 and timeSinceSwing >= 10  then
        else
            return
        end
    end

    local hitEnemy = false
    slingMeleeLastFrame[playerDataId] = Game():GetFrameCount()

    --Hit grids
    local grids = MechUtil.Funcs:GetAllGridEntities(Game():GetRoom())
    for key, value in pairs(grids) do
        if value:ToPoop() and value.State < 1000 then
            if (value.Position - player.Position):Length() < SWING_RADIUS + (MechUtil.GRID_TILE_SIZE / 2) then
                value:Hurt(1)
            end
        end
    end

    --Hit Enemies
    local potentialHits = Isaac.FindInRadius(player.Position, SWING_RADIUS, EntityPartition.ENEMY)
    for _, entity in ipairs(potentialHits) do
        entity:TakeDamage(1, 0, EntityRef(player), 0)
        local dirVect = (entity.Position - player.Position):Normalized()
        entity.Velocity = entity.Velocity + (dirVect * 10)
        hitEnemy = true
    end

    if hitEnemy then
        SFXManager():Play(SoundEffect.SOUND_MEATY_DEATHS)
    end
end

return Character