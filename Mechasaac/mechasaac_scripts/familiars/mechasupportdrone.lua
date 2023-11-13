local MechUtil = require("mechasaac_scripts.common")
local SupportDrone = {}


local VELOCITY_TILT_MULTIPLIER = 1
local DRONE_CENTER_OFFSET = Vector(0, -21)
local DRONE_LOOK_OFFSET = Vector(6, 6)

local DRONE_MAX_CHASE_SPEED = 20

--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()
rng:SetSeed(startSeed, MechUtil.RECOMMENDED_SHIFT_IDX)

--Callback Funcs--
function SupportDrone:FamiliarInitDrone(drone)
    SupportDrone:InitRNG()
    SupportDrone:GetDrone(drone)
end

function SupportDrone:FamiliarUpdateDrone(drone)
    SupportDrone:IdentifyTarget(drone)
    SupportDrone:UpdateDronePos(drone)
    SupportDrone:ApplyMovementLean(drone)
end

function SupportDrone:FamiliarRenderDrone(drone)
    SupportDrone:RenderEye(drone)
end

function SupportDrone:EvaluateCache(player, cacheFlag)
    SupportDrone:DroneModuleCache(player, cacheFlag)
end

function SupportDrone:PostMechLaser(player, laser)
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        if familiar.Variant == MechUtil.FamiliarVariants.MECHA_DRONE and GetPtrHash(familiar.Player) == GetPtrHash(player) then
            --Run callback for each drone
            SupportDrone:FireLaser(familiar, player, laser)
        end
    end

end

function SupportDrone:PostMechMissile(player, missile)
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        if familiar.Variant == MechUtil.FamiliarVariants.MECHA_DRONE and GetPtrHash(familiar.Player) == GetPtrHash(player) then
            --Run callback for each drone
            SupportDrone:FireMissile(familiar, player, missile)
        end
    end

end

function SupportDrone:PostMechDoubleTap(player, dir)
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        if GetPtrHash(familiar.Player) == GetPtrHash(player) then
            SupportDrone:FireHarpoon(familiar, player)
        end
    end

end

function SupportDrone:PostNewRoom()
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        SupportDrone:ResetActiveHarpoons(familiar)
    end
   
end


--Drone Funcs--
function SupportDrone:GetDrone(drone)
    local data = drone:GetData()
    local sprite = drone:GetSprite()
    sprite:Play("Idle", true)
    drone:AddToFollowers()
    drone.IsFollower = true
    data.Mechasaac_ActiveHarpoons = 0
    --drone eye stuff
    data.Mechasaac_DroneEye = Sprite()
    data.Mechasaac_DroneEye:Load(MechUtil.AnmPaths.MECHA_DRONE_EYE, true)
    data.Mechasaac_DroneEye:Play("Idle", true)
end

function SupportDrone:InitRNG()
    local seeds = Game():GetSeeds()
    local startSeed = seeds:GetStartSeed()
    rng = RNG()
    rng:SetSeed(startSeed, MechUtil.RECOMMENDED_SHIFT_IDX)
end

function SupportDrone:RenderEye(drone)
    local data = drone:GetData()
    local eye = data.Mechasaac_DroneEye
    local eyeCenter = drone.Position + DRONE_CENTER_OFFSET
    local finalPos

    local lookOffset = Vector.Zero


    --If no target, look towards move dir
    if not data.Mechasaac_DroneTarget or not data.Mechasaac_DroneTarget:Exists() then
        if drone.Velocity:LengthSquared() > 10 then
            lookOffset = DRONE_LOOK_OFFSET * drone.Velocity:Normalized()
        end
    
        if data.Mechasaac_DroneEye_LastLook ~= nil then
            lookOffset = MechUtil.Funcs:Lerpv(data.Mechasaac_DroneEye_LastLook, lookOffset, .2)
        end
    else
        --look at target
        local dirVect = (data.Mechasaac_DroneTarget.Position - drone.Position):Normalized()
        lookOffset = DRONE_LOOK_OFFSET * dirVect

        if data.Mechasaac_DroneEye_LastLook ~= nil then
            lookOffset = MechUtil.Funcs:Lerpv(data.Mechasaac_DroneEye_LastLook, lookOffset, .2)
        end

    end
    
    
    finalPos = eyeCenter + lookOffset

    data.Mechasaac_DroneEye_LastLook = lookOffset
    eye:Update()


    if eye:IsFinished() then
        if drone.Player:GetPlayerType() == MechUtil.Players.MECHA then
            eye:Play("Idle", false)
        else
            eye:Play("IdleDead", false)
        end

    end


    

    eye:Render(Isaac.WorldToScreen(finalPos))
end

function SupportDrone:UpdateDronePos(drone)
    local data = drone:GetData()
    local sprite = drone:GetSprite()

    
    if not data.Mechasaac_DroneTarget or not data.Mechasaac_DroneTarget:Exists() then
        --follow player if no target
        if not drone.IsFollower then
            drone:AddToFollowers()
            drone.IsFollower = true
        end
        drone:FollowParent()
    else 
        --get between player and target
        if drone.IsFollower then
            drone:RemoveFromFollowers()
            drone.IsFollower = false
        end
        local dirEnemyToPlayer = (drone.Player.Position - data.Mechasaac_DroneTarget.Position):Normalized()
        local droneTargetPos = data.Mechasaac_DroneTarget.Position + (dirEnemyToPlayer * (data.Mechasaac_DroneTarget.Size + drone.Size) * 2)
        drone.Velocity = MechUtil.Funcs:Lerpv(drone.Velocity, (droneTargetPos - drone.Position) * .5, .2)

        if drone.Velocity:Length() > DRONE_MAX_CHASE_SPEED then
            drone.Velocity = drone.Velocity:Resized(DRONE_MAX_CHASE_SPEED)
        end
    end



    
end

function SupportDrone:ApplyMovementLean(drone)
    local xVel = drone.Velocity.X
    local sprite = drone:GetSprite()

    local lean = MechUtil.Funcs:Clamp(xVel * VELOCITY_TILT_MULTIPLIER, -90, 90)

    sprite.Rotation = MechUtil.Funcs:Lerpf(sprite.Rotation, lean, .2)

end

function SupportDrone:IdentifyTarget(drone)
    local data = drone:GetData()

    if drone.Player:GetPlayerType() ~= MechUtil.Players.MECHA then
        data.Mechasaac_DroneTarget = nil
        return
    end

    if(data.Mechasaac_DroneTarget == nil or not data.Mechasaac_DroneTarget:Exists() or Input.IsActionPressed(ButtonAction.ACTION_DROP, drone.Player.ControllerIndex)) then
        data.Mechasaac_DroneTarget = nil
        local potentialTargets = Isaac.FindInRadius(drone.Player.Position, 1000, EntityPartition.ENEMY)
        local closestDist
        for _, entity in ipairs(potentialTargets) do
            if entity:IsVulnerableEnemy() then
                local dist = (entity.Position - drone.Player.Position):LengthSquared()
                if not data.Mechasaac_DroneTarget then
                    data.Mechasaac_DroneTarget = entity
                    closestDist = dist
                elseif dist < closestDist then
                    data.Mechasaac_DroneTarget = entity
                    closestDist = dist
                end
            end
        end
    end
    

end

function SupportDrone:DroneModuleCache(player, cacheFlag)
    if cacheFlag == CacheFlag.CACHE_FAMILIARS then
        player:CheckFamiliar(MechUtil.FamiliarVariants.MECHA_DRONE, math.min(player:GetCollectibleNum(MechUtil.Items.DRONEMODULE), 1), RNG())
    end

end

function SupportDrone:FireLaser(drone, player, laser)
    local data = drone:GetData()
    local dirToTarget
    if data.Mechasaac_DroneTarget and data.Mechasaac_DroneTarget:Exists() then
        dirToTarget = (data.Mechasaac_DroneTarget.Position - drone.Position)
        local droneLaser = player:FireTechLaser(drone.Position, LaserOffset.LASER_SHOOP_OFFSET, dirToTarget, true, true, drone, .5)
        droneLaser.TearFlags = laser.TearFlags
        data.Mechasaac_DroneEye:Play("Fire", true)
    end
    
end

function SupportDrone:FireMissile(drone, player, missile)
    local data = drone:GetData()
    if data.Mechasaac_DroneTarget and data.Mechasaac_DroneTarget:Exists() then
        local missile = Isaac.Spawn(EntityType.ENTITY_BOMB, MechUtil.EntityVariants.MECHA_MISSILE, BombSubType.BOMB_NORMAL, drone.Position, Vector(0,0), drone)
       
        --Shoot min lvl missile
        local sprite = missile:GetSprite()
        local missileAnmPath = MechUtil.AnmPaths.MECHA_MISSILEBASE .. -1 .. ".anm2"
        sprite:Load(missileAnmPath, true)
        SFXManager():Play(SoundEffect.SOUND_ROCKET_LAUNCH_TINY)
        --Set some missile data
        local bomb = missile:ToBomb()
        bomb.RadiusMultiplier = .2
        bomb.ExplosionDamage = player.Damage * 1.5
        
        bomb.Flags = player:GetBombFlags()
        missile:GetData().Mechasaac_MechMissileLevel = -1
        missile:GetData().Mechasaac_MechaMissileTarget = data.Mechasaac_DroneTarget
        local missileToEntityVect = (data.Mechasaac_DroneTarget.Position - missile.Position):Normalized()
        missileToEntityVect = missileToEntityVect:Rotated((rng:RandomFloat() * 90) + 135)
        missile.Velocity = missileToEntityVect * 15
    end
   


end

function SupportDrone:FireHarpoon(drone, player)
    local data = drone:GetData()
    if data.Mechasaac_ActiveHarpoons >= 1 or not data.Mechasaac_DroneTarget then
        return nil
    end

    local aimDir = (data.Mechasaac_DroneTarget.Position - drone.Position):Normalized()

    local harpoon = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, 0, drone.Position, aimDir * 30 * player.ShotSpeed, drone)
    harpoon:GetData().MechasaacHarpoonLvl = 0
    data.Mechasaac_ActiveHarpoons = data.Mechasaac_ActiveHarpoons + 1

end


function SupportDrone:ResetActiveHarpoons(drone)
    drone:GetData().Mechasaac_ActiveHarpoons = 0
end

return SupportDrone