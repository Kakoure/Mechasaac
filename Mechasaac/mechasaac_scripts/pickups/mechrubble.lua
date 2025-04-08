local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local Rubble = {}

local RUBBLEDMGCOOLDOWN = 5
local DEFAULTFRICTION = .5
local FALLFRICTION = 1

local DISABLEBLOCKINGDURATION = 15

--Callback Funcs--
function Rubble:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    local retVal = Rubble:DmgImmunityDuringExplodeAnim(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function Rubble:PrePickupCollisionRubble(pickup, collider, low)
    local retVal = Rubble:DmgOnCollision(pickup, collider, low)
    return retVal
end

function Rubble:PostPickupInitRubble(rubble)
    Rubble:SetVars(rubble)
end

function Rubble:PostPickupSelectionRubble(pickup, variant, subtype)
    Rubble:HideRubbleRoll(pickup, variant, subtype)
end

function Rubble:PreRoomExit()
    for key, rubble in pairs(Isaac.FindByType(MechUtil.EntityTypes.MECHA_RUBBLE, MechUtil.PickupVariants.MECHA_RUBBLE)) do
        if rubble:GetSprite():GetAnimation() == "Revive" then
            local player = rubble.SpawnerEntity
            if player then
                player = player:ToPlayer()
            end
            Rubble:SpawnDecrepit(rubble, player)
        end
    end
end

function Rubble:PostPickupUpdateRubble(rubble)
    Rubble:AdjustSize(rubble)
    Rubble:CheckForDmg(rubble)
    Rubble:CheckForLaserDmg(rubble)
    Rubble:FallInGravity(rubble)
    Rubble:HandleAnimationEvents(rubble)
    Rubble:CheckRubbleDeath(rubble)
end
--Entity Funcs--
function Rubble:HideRubbleRoll(pickup, variant, subtype)
    return {Variant=PickupVariant.PICKUP_LIL_BATTERY, Subtype=BatterySubType.BATTERY_MICRO}
end

function Rubble:FallInGravity(rubble)
    local gridAtPos = Game():GetRoom():GetGridEntityFromPos(rubble.Position)
    if gridAtPos == nil then
        return
    end
    local gridType = gridAtPos:GetType()
    if not rubble:CollidesWithGrid() and (gridType == GridEntityType.GRID_GRAVITY or gridType == GridEntityType.GRID_STAIRS) then
        rubble.Friction = FALLFRICTION
    else
        rubble.Friction = DEFAULTFRICTION
    end
end

function Rubble:CheckForLaserDmg(rubble)

    local data = rubble:GetData()
    local rubbleHitFrame = rubble:GetData().Mechasaac_RubbleExplodeFrame

    if rubbleHitFrame and Game():GetFrameCount() - rubbleHitFrame < DISABLEBLOCKINGDURATION then
        return
    end

    if rubble:GetSprite():IsPlaying("MechaDeath") or (data.Mechasaac_RubbleLastDmg ~= nil and Game():GetFrameCount() - data.Mechasaac_RubbleLastDmg < RUBBLEDMGCOOLDOWN) then
        return
    end

    for index, value in ipairs(Isaac.FindByType(EntityType.ENTITY_LASER)) do
        local laser = value:ToLaser()
        if laser and laser.CollisionDamage > 0 and (data.Mechasaac_RubbleLaserBlackList == nil or data.Mechasaac_RubbleLaserBlackList[GetPtrHash(laser)] == nil) then
            --Only check once per laser
            -- if not data.Mechasaac_RubbleLaserBlackList then
            --     data.Mechasaac_RubbleLaserBlackList = {}
            -- end
            -- data.Mechasaac_RubbleLaserBlackList[GetPtrHash(laser)] = true

            local laserPoints = laser:GetSamples()
            local totalSize = ((rubble.Size / 2) + laser.Size)
            if #laserPoints > 1 then
                if #laserPoints < 10 then
                    for i = 0,#laserPoints - 2 do
                        local pointA = laserPoints:Get(i)
                        local pointB = laserPoints:Get(i + 1)
        
                        local collides = MechUtil.Funcs:LineSegmentCircleIntersetctionCheck(pointA, pointB, rubble.Position, totalSize)
                        if collides then
                            rubble.HitPoints = rubble.HitPoints - 1
                            rubble:SetColor(Color(1, 0, 0, 1, 255, 0, 0), 1, 1, false, false)
                            data.Mechasaac_RubbleLastDmg = Game():GetFrameCount()
    
                            local player;
                            if laser.SpawnerEntity ~= nil then
                                player = laser.SpawnerEntity:ToPlayer()
                            end
                            if player ~= nil then
                                Mechasaac:MiniDidDmg(player)
                            end
                        end
                    end
                else
                    --Only check start and end points
                    local pointA = laserPoints:Get(0)
                    local pointB = laserPoints:Get(#laserPoints - 1)
    
                    local collides = MechUtil.Funcs:LineSegmentCircleIntersetctionCheck(pointA, pointB, rubble.Position, totalSize)
                    if collides then
                        rubble.HitPoints = rubble.HitPoints - 1
                        rubble:SetColor(Color(1, 0, 0, 1, 255, 0, 0), 1, 1, false, false)
                        data.Mechasaac_RubbleLastDmg = Game():GetFrameCount()

                        local player;
                        if laser.SpawnerEntity ~= nil then
                            player = laser.SpawnerEntity:ToPlayer()
                        end
                        if player ~= nil then
                            Mechasaac:MiniDidDmg(player)
                        end
                    end
                end
                
            end
        end
    end

end

function Rubble:CheckForDmg(rubble)
    local data = rubble:GetData()
    local nearby = Isaac.FindInRadius(rubble.Position, rubble.Size)
    for k, v in pairs(nearby) do
        if v.CollisionDamage > 0 and not rubble:GetSprite():IsPlaying("MechaDeath") and (data.Mechasaac_RubbleLastDmg == nil or Game():GetFrameCount() - data.Mechasaac_RubbleLastDmg >= RUBBLEDMGCOOLDOWN) then
            rubble.HitPoints = rubble.HitPoints - 1
            rubble:SetColor(Color(1, 0, 0, 1, 255, 0, 0), 1, 1, false, false)
            data.Mechasaac_RubbleLastDmg = Game():GetFrameCount()
            local player = v:ToPlayer()
            if player == nil and v.SpawnerEntity ~= nil then
                player = v.SpawnerEntity:ToPlayer()
            end
            if player ~= nil then
                Mechasaac:MiniDidDmg(player)
            end

        end

        if v.GridCollisionClass == EntityGridCollisionClass.GRIDCOLL_BULLET then
            if v:ToTear() ~= nil or v:ToProjectile() ~= nil then
                local rubbleHitFrame = rubble:GetData().Mechasaac_RubbleExplodeFrame
                if v:ToTear() ~= nil and rubbleHitFrame and Game():GetFrameCount() - rubbleHitFrame < DISABLEBLOCKINGDURATION then
                    --Dont block tears from sad bombs with the synergy
                else
                    if (data.Mechasaac_RubbleKbBlackList and data.Mechasaac_RubbleKbBlackList[GetPtrHash(v)]) then
                        
                    else
                        rubble.Velocity = rubble.Velocity + v.Velocity
                    end
                    
                    --Only kill non piercing tears
                    local tear = v:ToTear()
                    if tear and tear:HasTearFlags(TearFlags.TEAR_PIERCING) then
                        if not data.Mechasaac_RubbleKbBlackList then
                            data.Mechasaac_RubbleKbBlackList = {}
                        end
                        data.Mechasaac_RubbleKbBlackList[GetPtrHash(v)] = true
                    else
                        v:Die()
                    end
                   
                end
                
            end
        end
    end
end

function Rubble:DmgOnCollision(pickup, collider, low)
    local data = pickup:GetData()
    if data.Mechasaac_RubbleLastDmg == nil or Game():GetFrameCount() - data.Mechasaac_RubbleLastDmg >= RUBBLEDMGCOOLDOWN then
        --Check for dmg
        if collider.CollisionDamage > 0 then
            pickup:TakeDamage(1, 0, EntityRef(collider), 10)
            data.Mechasaac_RubbleLastDmg = Game():GetFrameCount()
            if collider:ToTear() ~= nil or collider:ToProjectile() ~= nil then
                collider:Die()
            end
        end
    end
end

function Rubble:SetVars(rubble)
    local data = rubble:GetData()
    data.Mechasaac_RubbleSounded = false
    rubble.SplatColor = Color(0, 0, 0, 1)
    rubble:AddEntityFlags(EntityFlag.FLAG_NO_SPIKE_DAMAGE)
    rubble:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
end

function Rubble:AdjustSize(rubble)
    local data = rubble:GetData()
    if data.Mechasaac_RubbleSize ~= nil and data.Mechasaac_RubbleSize ~= rubble.SpriteScale then
        local playerSize = data.Mechasaac_RubbleSize
        rubble:SetSize(rubble.Size, playerSize, 24)
        rubble.SpriteScale = playerSize
    end
end

function Rubble:DmgImmunityDuringExplodeAnim(entity, amount, damageFlags, source, countdownframes)
    if entity.Type == MechUtil.EntityTypes.MECHA_RUBBLE and entity.Variant == MechUtil.EntityVariants.MECHA_RUBBLE then
        local sprite = entity:GetSprite()
        if not sprite:IsPlaying("Idle") then
            return false
        end
    end
end

function Rubble:HandleAnimationEvents(rubble)
    local data = rubble:GetData()
    local player = rubble.SpawnerEntity
    if player then
        player = rubble.SpawnerEntity:ToPlayer()
    end
    if rubble.Type == MechUtil.EntityTypes.MECHA_RUBBLE and rubble.Variant == MechUtil.EntityVariants.MECHA_RUBBLE then
        local sprite = rubble:GetSprite()
        if sprite:IsPlaying("MechaDeath") and not data.Mechasaac_RubbleSounded then
            data.Mechasaac_RubbleSounded = true
            SFXManager():Play(SoundEffect.SOUND_WAR_BOMB_TICK, 1.5)
        end

        if sprite:IsFinished("MechaDeath") then
            Rubble:BlowUp(rubble)
            sprite:Play("Blew", true)
        end

        if sprite:IsFinished("Blew") then
            sprite:Play("Idle", true)
            rubble.MaxHitPoints = 10
            rubble.HitPoints = 10
        end

        if sprite:IsFinished("Revive") then
            Rubble:SpawnDecrepit(rubble, player)
        end

        if sprite:IsPlaying("Idle") and data.Mechasaac_FirstSpawn then
            data.Mechasaac_FirstSpawn = nil
            if data.Mechasaac_NoExplodeAnim ~= nil and data.Mechasaac_NoExplodeAnim == true then
                sprite:Play("Blew", true)
            else
                sprite:Play("MechaDeath", true)
            end
        elseif sprite:IsPlaying("Idle") then
            if player and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DECREPITMODULE) >= 1 then
                sprite:Play("Revive", true)
                rubble.MaxHitPoints = 50
                rubble.HitPoints = 50
            end
        end

    end
end

function Rubble:SpawnDecrepit(rubble, player)
    if player then
        local decrepitMech = Isaac.Spawn(MechUtil.EntityTypes.DECREPIT_MECH, 0, 0, rubble.Position, Vector.Zero, rubble.SpawnerEntity):ToNPC()
        decrepitMech:AddEntityFlags(EntityFlag.FLAG_CHARM | EntityFlag.FLAG_FRIENDLY | EntityFlag.FLAG_PERSISTENT | EntityFlag.FLAG_NO_SPIKE_DAMAGE)
        --decrepitMech:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
        SFXManager():Play(SoundEffect.SOUND_SUMMONSOUND)
        if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DECREPITMODULE) >= 2 then
            decrepitMech:MakeChampion(player:GetCollectibleRNG(MechUtil.Items.DECREPITMODULE):GetSeed(), -1, true)
            decrepitMech.HitPoints = decrepitMech.MaxHitPoints
            player:GetCollectibleRNG(MechUtil.Items.DECREPITMODULE):Next()
        end
    end

    rubble:Remove()
end

function Rubble:BlowUp(rubble)
    local player = rubble.SpawnerEntity:ToPlayer()
    if player ~= nil then
        Mechasaac:TriggerSelfDestruct(player, rubble.Position)
    else
        Game():BombExplosionEffects(rubble.Position, 50, TearFlags.TEAR_NORMAL, nil, rubble, .8, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
    end
    rubble:GetData().Mechasaac_RubbleExplodeFrame = Game():GetFrameCount()
end

function Rubble:CheckRubbleDeath(rubble)
    if rubble.HitPoints <= 0 then
        Rubble:CheckRubbleDrops(rubble)
        Rubble:RubbleDeathFX(rubble)
        rubble:Remove()
    end
   
end

function Rubble:RubbleDeathFX(rubble)
    local rng = rubble:GetDropRNG()
    for i=0,3 do 
        local offset = rng:RandomVector()
        local offsetLen = rng:RandomFloat() * 3
        local velocity = rng:RandomVector()
        local velocityMag = rng:RandomFloat() * 2
        local rubbleDeathFX = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOP_PARTICLE, 0, rubble.Position + (offset * offsetLen), velocity * velocityMag, rubble)
        rubbleDeathFX:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.MECHRUBBLEGIBS, true)
    end
    SFXManager():Play(SoundEffect.SOUND_ROCK_CRUMBLE)
end

function Rubble:CheckRubbleDrops(rubble)
           --Drop goodies
           local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.DECREPITMODULE)
           local wop = WeightedOutcomePicker()
           --No drop
           wop:AddOutcomeWeight(1, 500)
           --Micro battery
           wop:AddOutcomeWeight(2, 1)
           --AAA battery
           wop:AddOutcomeWeight(3, 1)
           --Cartridge
           wop:AddOutcomeWeight(4, 1)
           --Watch battery
           wop:AddOutcomeWeight(5, 1)
           --Dim Bulb
           wop:AddOutcomeWeight(6, 1)
           --Vibrant Bulb
           wop:AddOutcomeWeight(7, 1)
           --Extension Chord
           wop:AddOutcomeWeight(8, 1)
           --Duct Tape
           wop:AddOutcomeWeight(9, 1)
           --Hairpin
           wop:AddOutcomeWeight(10, 1)
           --Extension pack
           wop:AddOutcomeWeight(11, 1)
           --Old capacitor
           wop:AddOutcomeWeight(12, 1)
           --Lil Battery
           wop:AddOutcomeWeight(13, 1)
   
           local outcome = wop:PickOutcome(rng)
   
           if outcome == 1 then
               --No drop bozo
           elseif outcome == 2 then
               local battery = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_LIL_BATTERY, BatterySubType.BATTERY_MICRO, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = battery:ToPickup()
               pickup:AppearFast()
           elseif outcome == 3 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_AAA_BATTERY, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 4 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_CARTRIDGE, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 5 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_WATCH_BATTERY, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 6 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_DIM_BULB, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 7 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_VIBRANT_BULB, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 8 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_EXTENSION_CORD, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 9 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_DUCT_TAPE, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 10 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_HAIRPIN, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 11 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_EXPANSION_PACK, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 12 then
               local trinket = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_OLD_CAPACITOR, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = trinket:ToPickup()
               pickup:AppearFast()
           elseif outcome == 13 then
               local battery = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_LIL_BATTERY, BatterySubType.BATTERY_NORMAL, rubble.Position, rng:RandomVector() * 1.5, rubble)
               local pickup = battery:ToPickup()
               pickup:AppearFast()
           end
   
end

return Rubble