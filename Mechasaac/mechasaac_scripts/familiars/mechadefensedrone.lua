local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local DefenseDrone = {}

local MINATTACKLOOPTIME = 15
local DRONE_CENTER_OFFSET = Vector(0, -18)
local DRONE_CENTER_OFFSET_REFLECTION = Vector(-23, -20)
local DAMAGE_COOLDOWN = 30
local DEALDMG_COOLDOWN = 30
local MAXSPEED = 20
local DEATHKBMULT = 3

--Callback Funcs--

function DefenseDrone:EntityTakeDmgFamiliar(entity, amount, damageFlags, source, countdownframes)
    local retVal = DefenseDrone:IgnoreCertainDamageTypes(entity, amount, damageFlags, source, countdownframes)
    return retVal
end

function DefenseDrone:FamiliarInitDrone(drone)
    DefenseDrone:GetDrone(drone)
end

function DefenseDrone:FamiliarUpdateDrone(drone)
    DefenseDrone:HandleLevelChange(drone)
    DefenseDrone:UpdateDronePos(drone)
    DefenseDrone:FindNearbyThreats(drone)
    DefenseDrone:HitThreats(drone)
    DefenseDrone:WarningBeep(drone)
    DefenseDrone:UpdateDroneAnim(drone)
end

function DefenseDrone:FamiliarRenderDrone(drone, renderOffset)
    DefenseDrone:RenderBody(drone)
    DefenseDrone:RenderEye(drone, renderOffset)
end

function DefenseDrone:PostMechSelfDestruct(player)

end

function DefenseDrone:PostCallMech(player)
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        if GetPtrHash(familiar.Player) == GetPtrHash(player) then
            --DefenseDrone:BlowUp(familiar, player)
        end
    end
end

--Drone Funcs--
function DefenseDrone:GetDrone(drone)
    local data = drone:GetData()
    local sprite = drone:GetSprite()
    sprite:Play("Idle", true)
    drone.SplatColor = Color(1, 1, 1, 1)
    drone:AddEntityFlags(EntityFlag.FLAG_NO_SPIKE_DAMAGE)
    --drone eye stuff
    data.Mechasaac_DroneEye = Sprite()
    data.Mechasaac_DroneEye:Load(MechUtil.AnmPaths.MECHA_DRONE_EYE, true)
    data.Mechasaac_DroneEye:Play("Idle", true)
end

function DefenseDrone:UpdateDronePos(drone)
    if Game():IsPaused() then
        return
    end
    local data = drone:GetData()
    if drone.OrbitLayer == MechUtil.DefenseDroneOrbits.NONE then
        return
    end
    local player = drone.Player
    local targetVelocity = Vector.Zero
    local targetPosition = drone.Position

    if drone.SubType ~= MechUtil.DefenseDroneTypes.DRONE and drone.SubType ~= MechUtil.DefenseDroneTypes.DRONESTRONG then

    

        drone.OrbitDistance = Vector(50, 50)
        drone.DepthOffset = -1

        if data.Mechasaac_DroneDecrepitMech and not data.Mechasaac_DroneDecrepitMech:Exists() then
            drone:Die()
            return
        end

        if data.Mechasaac_DroneDecrepitMech and data.Mechasaac_DroneDecrepitMech:Exists() then
            targetVelocity = drone:GetOrbitPosition(data.Mechasaac_DroneDecrepitMech.Position + data.Mechasaac_DroneDecrepitMech.Velocity) - drone.Position
        else
            targetVelocity = drone:GetOrbitPosition(player.Position + player.Velocity) - drone.Position
        end

       
        --targetPosition = drone:GetOrbitPosition(player.Position + player.Velocity)
    else
        --orbit drone if type 0 or 11(special type for lvl 4 supp drone)
        if data.Mechasaac_DroneOrbiting == nil or not data.Mechasaac_DroneOrbiting:Exists() then
            data.Mechasaac_DroneOrbiting = Mechasaac:GetSupportDrone(player)
            if data.Mechasaac_DroneOrbiting == nil then
                drone:Die()
                return
            end
        end

        drone.OrbitDistance = Vector(25, 25)
        drone.DepthOffset = -1
        targetVelocity = drone:GetOrbitPosition(data.Mechasaac_DroneOrbiting.Position + data.Mechasaac_DroneOrbiting.Velocity) - drone.Position
        --targetPosition = drone:GetOrbitPosition(data.Mechasaac_DroneOrbiting.Position + data.Mechasaac_DroneOrbiting.Velocity)
    end
   
    if targetVelocity:Length() > MAXSPEED then
        targetVelocity = targetVelocity:Resized(MAXSPEED)
    end
    drone.Velocity = targetVelocity
    --drone.Position = MechUtil.Funcs:Lerpv(targetPosition, drone.Position, .5)
end

function DefenseDrone:FindNearbyThreats(drone)
    local data = drone:GetData()
    local radius = 30
    --radius based on drone lvl
    if drone.SubType <= 0 or drone.SubType == MechUtil.DefenseDroneTypes.DRONE then
        radius = 15
    elseif drone.SubType == 1 or drone.SubType == MechUtil.DefenseDroneTypes.DRONESTRONG then
        radius = 30
    elseif drone.SubType >= 2 then
        radius = 45
    end
    local nearbyEnemies = Isaac.FindInRadius(drone.Position, radius, EntityPartition.ENEMY)
    local nearbyProjectiles = Isaac.FindInRadius(drone.Position, radius, EntityPartition.BULLET)

    for k, v in pairs(nearbyEnemies) do 
        if v.Type == EntityType.ENTITY_FIREPLACE or (v.SpawnerEntity ~= nil and v.SpawnerEntity:ToPlayer() ~= nil) or v:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) or (not v:IsVulnerableEnemy() and (v:HasEntityFlags(EntityFlag.FLAG_NO_KNOCKBACK) or v:HasEntityFlags(EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK))) then
            nearbyEnemies[k] = nil
        end
    end

    for k, v in pairs(nearbyProjectiles) do 
        if (v.SpawnerEntity ~= nil and v.SpawnerEntity:ToPlayer() ~= nil) then
            nearbyProjectiles[k] = nil
        end
    end

    
    data.Mechasaac_DefDroneNearbyEnemies = nearbyEnemies
    data.Mechasaac_DefDroneNearbyProjectiles = nearbyProjectiles

    
end

function DefenseDrone:UpdateDroneAnim(drone)
    local data = drone:GetData()
    local eye = data.Mechasaac_DroneEye
    local sprite = drone:GetSprite()
    if sprite:IsFinished("Attack Start") then
        sprite:Play("Attack Loop")
        data.Mechasaac_AttackLoopStart = Game():GetFrameCount()
        return
    end
    if sprite:IsFinished("Attack End") then
        sprite:Play("Idle")
        eye:Play("Idle")
        return
    end
    --Check if enemies nearby
    local nearbyEnemies = data.Mechasaac_DefDroneNearbyEnemies
    local nearbyProjectiles = data.Mechasaac_DefDroneNearbyProjectiles

    if #nearbyEnemies == 0 and #nearbyProjectiles == 0 then
        if sprite:IsPlaying("Attack Loop") and Game():GetFrameCount() - data.Mechasaac_AttackLoopStart > MINATTACKLOOPTIME then
            sprite:Play("Attack End", true)
        end
    else
        if sprite:IsPlaying("Idle") then
            sprite:Play("Attack Start", true)
            eye:Play("Angry")
        end
    end
end

function DefenseDrone:HandleLevelChange(drone)
    local data = drone:GetData()
    local level = drone.SubType
    if level == nil then
        return
    end
    if not data.Mechasaac_DroneLvl or data.Mechasaac_DroneLvl ~= level then
        data.Mechasaac_DroneLvl = level

        local droneType = MechUtil.Funcs:Clamp(level, 0, 2)
        if drone.SubType == MechUtil.DefenseDroneTypes.DRONESTRONG then --subtype 11 is special type for lvl 4 support drone, equivalent to lvl 1 but knwos to orbit drone instead
            droneType = MechUtil.DefenseDroneTypes.NORMAL
        end

        if drone.SubType == MechUtil.DefenseDroneTypes.DRONE then --subtype 10 is special type for lvl 3- support drone, equivalent to lvl 0 but knwos to orbit drone instead
            droneType = MechUtil.DefenseDroneTypes.WEAK
        end

        local droneAnimPath = MechUtil.AnmPaths.MECHA_DEFENSE_DRONEBASE .. droneType .. ".anm2"
        drone:GetSprite():Load(droneAnimPath, true)
        drone:GetSprite():Play("Idle", true)


        local droneEyeAnimPath = MechUtil.AnmPaths.MECHA_DEFENSE_DRONE_EYEBASE .. droneType .. ".anm2"
        data.Mechasaac_DroneEye:Load(droneEyeAnimPath, true)
        data.Mechasaac_DroneEye:Play("Idle", true)

        if drone.OrbitLayer ~= MechUtil.DefenseDroneOrbits.NONE then
            drone:RecalculateOrbitOffset(drone.OrbitLayer, true)
        end

        if droneType <= MechUtil.DefenseDroneTypes.WEAK then
            drone.MaxHitPoints = 3
            drone.HitPoints = 3
            if drone.SubType == MechUtil.DefenseDroneTypes.DRONE then
                drone:AddToOrbit(MechUtil.DefenseDroneOrbits.DRONE)
            else
                drone:AddToOrbit(MechUtil.DefenseDroneOrbits.PLAYER)
            end
        elseif droneType == MechUtil.DefenseDroneTypes.NORMAL then
            drone.MaxHitPoints = 4
            drone.HitPoints = 4
            if drone.SubType == MechUtil.DefenseDroneTypes.DRONESTRONG  then
                drone:AddToOrbit(MechUtil.DefenseDroneOrbits.DRONE)
            else
                drone:AddToOrbit(MechUtil.DefenseDroneOrbits.PLAYER)
            end
        elseif droneType >= MechUtil.DefenseDroneTypes.STRONG then
            drone.MaxHitPoints = 6
            drone.HitPoints = 6
            drone:AddToOrbit(MechUtil.DefenseDroneOrbits.PLAYER)
        end

        if data.Mechasaac_DroneDecrepitMech then
            drone:AddToOrbit(MechUtil.DefenseDroneOrbits.DECREPIT)
        end
       
        drone:RecalculateOrbitOffset(drone.OrbitLayer, true)
    end

    local bffs = drone.Player:GetCollectibleNum(CollectibleType.COLLECTIBLE_BFFS) > 0
    if (not data.Mechasaac_DroneBFF or data.Mechasaac_DroneBFF == false) and bffs == true then
        data.Mechasaac_DroneBFF = true
        data.Mechasaac_DroneEye.Scale = Vector(1.25, 1.25)
    elseif data.Mechasaac_DroneBFF == true and bffs == false then
        data.Mechasaac_DroneBFF = false
        data.Mechasaac_DroneEye.Scale = Vector(1, 1)
    end
end

function DefenseDrone:RenderBody(drone)

end

function DefenseDrone:RenderEye(drone, renderOffset)
    local data = drone:GetData()
    local eye = data.Mechasaac_DroneEye
    local finalPos = (drone.Position + DRONE_CENTER_OFFSET)

    if eye then
        eye:Update()
        --Render correctly for water reflection
        if Game():GetRoom():GetRenderMode() == RenderMode.RENDER_WATER_REFLECT then
            finalPos = drone.Position + Vector(DRONE_CENTER_OFFSET.X, -DRONE_CENTER_OFFSET.Y)
            eye:Render(Isaac.WorldToRenderPosition(finalPos) + renderOffset)
        else
            eye:Render(Isaac.WorldToScreen(finalPos))
        end
    end
   
end

function DefenseDrone:WarningBeep(drone)
    if drone.HitPoints <= 1 and Game():GetFrameCount() % 15 == 0 then
        drone:SetColor(Color(1, .6, .05, 1), 15, 1, true, false)
    end
end

function DefenseDrone:PlayDeflectSound(drone)
    -- play deflect sound
    local pitch = (drone.Player:GetCollectibleRNG(MechUtil.Items.DEFENSEMODULE):RandomFloat() * .2) + 1.1
    SFXManager():Play(SoundEffect.SOUND_BEEP, 1 , 4, false, pitch)
end

function DefenseDrone:HitThreats(drone)
    local data = drone:GetData()
    local nearbyEnemies = data.Mechasaac_DefDroneNearbyEnemies
    local nearbyProjectiles = data.Mechasaac_DefDroneNearbyProjectiles
    for _, v in pairs(nearbyProjectiles) do
        local projectile = v:ToProjectile()
        if projectile and not projectile:HasProjectileFlags(ProjectileFlags.CANT_HIT_PLAYER) then
            DefenseDrone:PlayDeflectSound(drone)
            drone:TakeDamage(.5, 0, EntityRef(v), DAMAGE_COOLDOWN)

            projectile:AddProjectileFlags(ProjectileFlags.CANT_HIT_PLAYER | ProjectileFlags.HIT_ENEMIES)
            if projectile.SpawnerEntity then
                local dirVect = (projectile.SpawnerEntity.Position - projectile.Position):Normalized()
                projectile.Velocity = dirVect * projectile.Velocity:Length()
            else
                projectile.Velocity = projectile.Velocity * -1
            end
        end
    end

    for _, v in pairs(nearbyEnemies) do

        DefenseDrone:PlayDeflectSound(drone)

        local dmg = 3
        if drone.SubType == MechUtil.DefenseDroneTypes.WEAK or drone.SubType == MechUtil.DefenseDroneTypes.DRONE then
            dmg = 1.5
        elseif drone.SubType == MechUtil.DefenseDroneTypes.NORMAL or drone.SubType == MechUtil.DefenseDroneTypes.DRONESTRONG then
            dmg = 3.5
        elseif drone.SubType == MechUtil.DefenseDroneTypes.STRONG then
            dmg = 6
        end
        if data.Mechasaac_DroneBFF then
            dmg = dmg * 2
        end
        local dirFromPlayer = v.Position - drone.Player.Position
        local kbValue = 1

        if data.Mechasaac_DefDroneHitEnemies == nil then
            data.Mechasaac_DefDroneHitEnemies = {}
        end

        --dmg has cd
        if data.Mechasaac_DefDroneHitEnemies[GetPtrHash(v)] == nil or Game():GetFrameCount() - data.Mechasaac_DefDroneHitEnemies[GetPtrHash(v)] > DEALDMG_COOLDOWN then
            v:TakeDamage(dmg, 0, EntityRef(drone), 30)
            data.Mechasaac_DefDroneHitEnemies[GetPtrHash(v)] = Game():GetFrameCount()
            kbValue = 3
        else

        end

        if v.CollisionDamage > 0 then
            drone:TakeDamage(1, 0, EntityRef(v), DAMAGE_COOLDOWN)
        end

        if drone:HasMortalDamage() then
            kbValue = kbValue * DEATHKBMULT
        end

        if v.Friction > 0 then
            v.Velocity = v.Velocity + (dirFromPlayer:Normalized() * kbValue / v.Friction)
        end
    end

    --HandleDeath
    if drone:HasMortalDamage() then
        drone:RecalculateOrbitOffset(drone.OrbitLayer, false)
        drone:RemoveFromOrbit()
        local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.TEAR_POOF_A, 22, drone.Position, Vector.Zero, drone)
    end
end

function DefenseDrone:IgnoreCertainDamageTypes(entity, amount, damageFlags, source, countdownframes)
    local drone = entity:ToFamiliar()
    if drone == nil or entity.Variant ~= MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE then
        return nil
    end

    if amount == 0 then
        return
    end
    local data = drone:GetData()
    if data.Mechasaac_DefDroneLastDmg == nil then
        data.Mechasaac_DefDroneLastDmg = 0
    end 
    local entity = source.Entity
    if  entity == nil or Game():GetFrameCount() - data.Mechasaac_DefDroneLastDmg < DAMAGE_COOLDOWN then
        return false
    end
    --Only take dmg from enemies and projectiles
    local projectile = entity:ToProjectile()
    local enemy = entity:ToNPC()
    if projectile == nil and enemy == nil then
        return nil
    end
    data.Mechasaac_DefDroneLastDmg = Game():GetFrameCount()
    if projectile then

        
    elseif enemy then
        if enemy.Type == EntityType.ENTITY_FIREPLACE then
            return nil
        end
    end

end

function DefenseDrone:BlowUp(drone, player)
    drone:RecalculateOrbitOffset(drone.OrbitLayer, false)
    drone:RemoveFromOrbit()
    local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.TEAR_POOF_A, 22, drone.Position, Vector.Zero, drone)
    Game():BombExplosionEffects(drone.Position, 10, TearFlags.TEAR_NORMAL, nil, drone, .2, true, false, DamageFlag.DAMAGE_EXPLOSION)
    drone:Die()
end

return DefenseDrone