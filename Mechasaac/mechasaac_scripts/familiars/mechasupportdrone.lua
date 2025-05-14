local MechUtil = require("mechasaac_scripts.common")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local SupportDrone = {}


local VELOCITY_TILT_MULTIPLIER = 1
local DRONE_CENTER_OFFSET = Vector(0, -21)
local DRONE_CENTER_BFF_OFFSET = Vector(0, -5)
local DRONE_LOOK_OFFSET = Vector(6, 6)
local DRONE_RETICLE_ENEMY_OFFSET = Vector(0, -14)

local ANGLE_OFFSET_PER_DRONE = 15

local DRONE_ENEMY_COLOR = Color(.95, 1, .4)
local DRONE_POI_COLOR = Color(.75, .95, .75)

local DRONE_MAX_CHASE_SPEED = 12
local DRONE_STASISRAY_CD = 90
local DRONE_STASISRAY_COUNT = 5
local DRONE_STASISRAY_SHOOTCD = 3
local DRONE_LV4_STASISRAY_COUNT_BONUS = 3

local TEARMIRRORCOOLDOWN = 3

local droneUnstableStaticLaser = {}

--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()

--Callback Funcs--
function SupportDrone:FamiliarInitDrone(drone)
    SupportDrone:InitRNG()
    SupportDrone:GetDrone(drone)
    SupportDrone:ApplyMovementLean(drone)
end

function SupportDrone:FamiliarUpdateDrone(drone)
    SupportDrone:HandleLevelChange(drone)
    SupportDrone:IdentifyTarget(drone)
    SupportDrone:UpdateDronePos(drone)
    --SupportDrone:HandleTearMirror(drone)
    SupportDrone:HandleStasisSalvo(drone)
    SupportDrone:WarningBeep(drone)
    SupportDrone:UpdateReticleColor(drone)
end

function SupportDrone:FamiliarRenderDrone(drone, renderOffset)
    SupportDrone:RenderBody(drone)
    SupportDrone:RenderEye(drone, renderOffset)
    SupportDrone:ApplyMovementLean(drone)
    SupportDrone:RenderLaserImpact(drone)
end

function SupportDrone:EvaluateCache(player, cacheFlag)
    SupportDrone:DroneModuleCache(player, cacheFlag)
end

function SupportDrone:PostLaserUpdate(laser)
    SupportDrone:LaserStickToTarget(laser)
end

function SupportDrone:PostMechLaser(player, laser, multiShotParams, customTag)
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        if familiar.Variant == MechUtil.FamiliarVariants.MECHA_DRONE and GetPtrHash(familiar.Player) == GetPtrHash(player) then
            --Run callback for each drone
            SupportDrone:FireLaser(familiar, player, laser, multiShotParams, customTag)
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

function SupportDrone:PostMechSelfDestruct(player)

end

function SupportDrone:PostNewRoom()
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        SupportDrone:ResetActiveHarpoons(familiar)
        SupportDrone:ResetRoomFlags(familiar)
    end
   
end

function SupportDrone:PostRender()
    for index, value in ipairs(Isaac.FindByType(EntityType.ENTITY_FAMILIAR,MechUtil.FamiliarVariants.MECHA_DRONE)) do
        SupportDrone:RenderReticle(value)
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

    --Mirror mod drones
    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
        sprite.Color.A = sprite.Color.A / 2
        data.Mechasaac_DroneEye.Color.A = data.Mechasaac_DroneEye.Color.A / 2
        drone.DepthOffset = -10
    end
end

function SupportDrone:InitRNG()
    local seeds = Game():GetSeeds()
    local startSeed = seeds:GetStartSeed()
    rng = RNG()
    rng:SetSeed(startSeed, MechUtil.RECOMMENDED_SHIFT_IDX)
end


function SupportDrone:HandleLevelChange(drone)
    local data = drone:GetData()
    local level = MechUtil.Funcs:GetModuleLevelValue(drone.Player, MechUtil.Items.DRONEMODULE)
    if not data.Mechasaac_DroneLvl or data.Mechasaac_DroneLvl ~= level then
        data.Mechasaac_DroneLvl = level

        local droneType = MechUtil.Funcs:Clamp(level - 1, -1, 3)

        local droneAnimPath = MechUtil.AnmPaths.MECHA_DRONEBASE .. droneType .. ".anm2"
        drone:GetSprite():Load(droneAnimPath, true)
        drone:GetSprite():Play("Idle", true)


        local droneEyeAnimPath = MechUtil.AnmPaths.MECHA_DRONE_EYEBASE .. droneType .. ".anm2"
        data.Mechasaac_DroneEye:Load(droneEyeAnimPath, true)
        data.Mechasaac_DroneEye:Play("Idle", true)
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

function SupportDrone:RenderBody(drone)
    local sprite = drone:GetSprite()
    local data = drone:GetData()
    if sprite:IsFinished() then
        if drone.Player:GetPlayerType() == MechUtil.Players.MECHA then
            if data.Mechasaac_DronePOI ~= nil and data.Mechasaac_DroneTarget == nil then
                sprite:Play("IdleFound", false)
            else
                sprite:Play("Idle", false)
            end
        else
            sprite:Play("IdleDead", false)
        end
    end

end

function SupportDrone:RenderEye(drone, renderOffset)
    local data = drone:GetData()
    local eye = data.Mechasaac_DroneEye
    local eyeCenter = drone.Position + DRONE_CENTER_OFFSET
    if data.Mechasaac_DroneBFF and data.Mechasaac_DroneBFF == true then
        eyeCenter = eyeCenter + DRONE_CENTER_BFF_OFFSET
    end
    local finalPos

    local lookOffset = Vector.Zero
    if eye == nil then
        return nil
    end


    --If no target, look towards move dir
    if (not data.Mechasaac_DroneTarget or not data.Mechasaac_DroneTarget:Exists()) and not data.Mechasaac_DronePOI then
        if drone.Velocity:LengthSquared() > 10 then
            lookOffset = DRONE_LOOK_OFFSET * drone.Velocity:Normalized()
        end
    
        if data.Mechasaac_DroneEye_LastLook ~= nil then
            lookOffset = MechUtil.Funcs:Lerpv(data.Mechasaac_DroneEye_LastLook, lookOffset, .2)
        end
    elseif data.Mechasaac_DroneTarget then
        --look at target
        local dirVect = (data.Mechasaac_DroneTarget.Position - drone.Position):Normalized()
        lookOffset = DRONE_LOOK_OFFSET * dirVect

        if data.Mechasaac_DroneEye_LastLook ~= nil then
            lookOffset = MechUtil.Funcs:Lerpv(data.Mechasaac_DroneEye_LastLook, lookOffset, .2)
        end

    elseif data.Mechasaac_DronePOI then
         --look at POI
         local dirVect = (data.Mechasaac_DronePOI.Position - drone.Position):Normalized()
         lookOffset = DRONE_LOOK_OFFSET * dirVect
 
         if data.Mechasaac_DroneEye_LastLook ~= nil then
             lookOffset = MechUtil.Funcs:Lerpv(data.Mechasaac_DroneEye_LastLook, lookOffset, .2)
         end
    end

    if data.Mechasaac_DroneBFF and data.Mechasaac_DroneBFF == true then
        lookOffset = lookOffset * 1.1
    end


    finalPos = eyeCenter + lookOffset
    
    data.Mechasaac_DroneEye_LastLook = lookOffset
    data.Mechasaac_DroneEye_Position = finalPos
    eye:Update()


    if eye:IsFinished() then
        local playerData = drone.Player:GetData()
        if (drone.Player:GetPlayerType() == MechUtil.Players.MECHA or (playerData.Mechasaac_DecrepitMech and playerData.Mechasaac_DecrepitMech:Exists())) then
            if data.Mechasaac_DronePOI ~= nil and data.Mechasaac_DroneTarget == nil then
                eye:Play("IdleFound", false)
            else
                eye:Play("Idle", false)
            end
        else
            eye:Play("IdleDead", false)
        end
    end

    --Render correctly for water reflection
    if Game():GetRoom():GetRenderMode() == RenderMode.RENDER_WATER_REFLECT then
        local reflectionOffset = Vector(DRONE_CENTER_OFFSET.X, -DRONE_CENTER_OFFSET.Y)
        if data.Mechasaac_DroneBFF and data.Mechasaac_DroneBFF == true then
            reflectionOffset = reflectionOffset + Vector(DRONE_CENTER_BFF_OFFSET.X, -DRONE_CENTER_BFF_OFFSET.Y)
        end
        finalPos = drone.Position + reflectionOffset  + Vector(lookOffset.X, -lookOffset.Y)
        eye:Render(Isaac.WorldToRenderPosition(finalPos) + renderOffset)
    else
        eye:Render(Isaac.WorldToScreen(finalPos))
    end

   
end

function SupportDrone:UpdateReticleColor(drone)
    local data = drone:GetData()
    local reticle = data.Mechasaac_DroneReticle
    if reticle and data.Mechasaac_DroneTarget then

        if reticle:GetAnimation() ~= "Hidden" and (data.Mechasaac_DronePOI or data.Mechasaac_DroneTarget) then
            if drone.SpawnerEntity and drone.SpawnerEntity:ToPlayer() then
                local player = drone.SpawnerEntity:ToPlayer()
                if player:GetPlayerType() ~= MechUtil.Players.MECHA then
                    reticle.Color = Color.Default
                elseif player:HasCollectible(CollectibleType.COLLECTIBLE_PLAYDOUGH_COOKIE) then
                    local hueVal = (Game():GetFrameCount() % 60) / 60
                    reticle.Color = MechUtil.Funcs:HSV(hueVal, 1, 1)
                else
                    reticle.Color = player.LaserColor
                    if player:HasTrinket(TrinketType.TRINKET_BABY_BENDER) then
                        if  reticle.Color.R == Color.Default.R and  reticle.Color.G == Color.Default.G and  reticle.Color.B == Color.Default.B then
                            reticle.Color = Color(0.4, 0.15, 0.38,  reticle.Color.A, 0.27843, 0, 0.4549)
                        end
                    end
                end
            end
        end
    end

end

function SupportDrone:RenderReticle(drone)
    local data = drone:GetData()
    local reticle = data.Mechasaac_DroneReticle
    if reticle == nil then
        data.Mechasaac_DroneReticle = Sprite()
        data.Mechasaac_DroneReticle:Load(MechUtil.AnmPaths.DRONE_RETICLE, true)
        data.Mechasaac_DroneReticle:Play("Hidden", true)
        reticle = data.Mechasaac_DroneReticle
        reticle.Color = DRONE_ENEMY_COLOR
    end

    if reticle:GetAnimation() == "LostTarget" and reticle:IsFinished("LostTarget") then
        reticle:Play("Hidden", false)
    end

    if reticle:GetAnimation() == "NewTarget" and  reticle:IsFinished("NewTarget") then
        reticle:Play("Idle", false)
    end
    if data.Mechasaac_DronePOI == nil and data.Mechasaac_DroneTarget == nil or reticle:GetAnimation() == "LostTarget" then
        if reticle:GetAnimation() == "Idle" or reticle:GetAnimation() == "NewTarget" then
            reticle:Play("LostTarget", true)
            data.Mechasaac_DroneReticleLastTarget = nil
        end
        if data.Mechasaac_DroneReticleLastPos then
            local pos = data.Mechasaac_DroneReticleLastPos
            if Game():GetRoom():IsMirrorWorld() then
                pos = MechUtil.Funcs:ScreenReflectX(Isaac.WorldToScreen(pos))
            else
                pos = Isaac.WorldToScreen(pos)
            end
            reticle:Render(pos)
        end
    else
        local target
        local targetPos
        local targetOffset = Vector.Zero
        if data.Mechasaac_DronePOI then
            target = data.Mechasaac_DronePOI
            if target.SpriteOffset then
                targetOffset = target.SpriteOffset
            end
            targetPos = data.Mechasaac_DronePOI.Position + targetOffset
        elseif data.Mechasaac_DroneTarget then
            target = data.Mechasaac_DroneTarget
            if target.SpriteOffset then
                targetOffset = target.SpriteOffset
            end
            targetPos = data.Mechasaac_DroneTarget.Position + targetOffset + DRONE_RETICLE_ENEMY_OFFSET
        end

        if (data.Mechasaac_DroneReticleLastTarget ~= nil and reticle:GetAnimation() == "Idle") and GetPtrHash(target) ~= GetPtrHash(data.Mechasaac_DroneReticleLastTarget) then
            reticle:Play("LostTarget", true)
            local pos = targetPos
            if Game():GetRoom():IsMirrorWorld() then
                pos = MechUtil.Funcs:ScreenReflectX(Isaac.WorldToScreen(pos))
            else
                pos = Isaac.WorldToScreen(pos)
            end
            reticle:Render(pos)
            SFXManager():Play(SoundEffect.SOUND_CHARACTER_SELECT_RIGHT, .3, 0, false, 1.5)
        else
            if targetPos then
                if reticle:GetAnimation() == "Hidden" then
                    reticle:Play("NewTarget", true)
                    SFXManager():Play(SoundEffect.SOUND_CHARACTER_SELECT_LEFT, .3, 0, false, 1.5)
                end
                local pos = targetPos
                if Game():GetRoom():IsMirrorWorld() then
                    pos = MechUtil.Funcs:ScreenReflectX(Isaac.WorldToScreen(pos))
                else
                    pos = Isaac.WorldToScreen(pos)
                end
                reticle:Render(pos)
    
            end
            data.Mechasaac_DroneReticleLastPos = targetPos
            data.Mechasaac_DroneReticleLastTarget = target
        end
        

    end
    reticle:Update()
end

function SupportDrone:RenderLaserImpact(drone)
    local data = drone:GetData()
    if data.Mechasaac_DroneLaser ~= nil then
        local droneLaser = data.Mechasaac_DroneLaser
        if droneLaser.FrameCount == 1 then
            local laserImpact = droneLaser:GetLastChild()
            laserImpact.Color = Color(.8, .8, 1, 1, 0, 0, 0)
            local impactSprite = laserImpact:GetSprite()
            impactSprite:ReplaceSpritesheet(0, MechUtil.ImagePaths.DRONELASERIMPACT)
            impactSprite:LoadGraphics()
        end
    end

end

function SupportDrone:UpdateDronePos(drone)
    local data = drone:GetData()
    local sprite = drone:GetSprite()

    
    if (not data.Mechasaac_DroneTarget or not data.Mechasaac_DroneTarget:Exists()) and not data.Mechasaac_DronePOI then
        if data.Mechasaac_MechExploding then
            --dont go to player if gonna blow
            drone.Velocity = Vector.Zero
        else
            if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
                if not data.Mechasaac_PhysicalCopyDrone or data.Mechasaac_PhysicalCopyDrone:Exists() == false then
                    data.Mechasaac_PhysicalCopyDrone = SupportDrone:GetMirrorCopy(drone, data.Mechasaac_DroneIndex)
                end
                if data.Mechasaac_PhysicalCopyDrone then
                    if drone.IsFollower then
                        drone:RemoveFromFollowers()
                        drone.IsFollower = false
                    end
                    local droneTargetPos = data.Mechasaac_PhysicalCopyDrone.Position
                    drone.Velocity = MechUtil.Funcs:Lerpv(drone.Velocity, (droneTargetPos - drone.Position) * .5, .4)
                    if drone.Velocity:Length() > DRONE_MAX_CHASE_SPEED then
                        drone.Velocity = drone.Velocity:Resized(DRONE_MAX_CHASE_SPEED)
                    end
                else
                    --follow player if no target or POI
                    if not drone.IsFollower then
                        drone:AddToFollowers()
                        drone.IsFollower = true
                    end
                    drone:FollowParent()
                end
            else
                --follow player if no target or POI
                if not drone.IsFollower then
                    drone:AddToFollowers()
                    drone.IsFollower = true
                end
                drone:FollowParent()
            end
            
        end
       
    elseif data.Mechasaac_DroneTarget then
        --get between player and target
        if drone.IsFollower then
            drone:RemoveFromFollowers()
            drone.IsFollower = false
        end
        local dirEnemyToPlayer = (drone.Player.Position - data.Mechasaac_DroneTarget.Position):Normalized()
        if data.Mechasaac_DroneIndex and data.Mechasaac_DroneIndex >= 1 then
            local mult = 1
            if data.Mechasaac_DroneIndex % 2 == 1 then
                mult = -1
            end
            dirEnemyToPlayer = dirEnemyToPlayer:Rotated(ANGLE_OFFSET_PER_DRONE * ((data.Mechasaac_DroneIndex + 1) // 2) * mult)
        end

        if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
            dirEnemyToPlayer = dirEnemyToPlayer * -1
        end

        local followDist =  (data.Mechasaac_DroneTarget.Size + drone.Size) * 2
        if data.Mechasaac_DroneHasChainsaw then
            followDist =  (data.Mechasaac_DroneTarget.Size + drone.Size) + 10
        end

        local droneTargetPos = data.Mechasaac_DroneTarget.Position + (dirEnemyToPlayer * followDist)


        drone.Velocity = MechUtil.Funcs:Lerpv(drone.Velocity, (droneTargetPos - drone.Position) * .5, .2)

        if drone.Velocity:Length() > DRONE_MAX_CHASE_SPEED then
            drone.Velocity = drone.Velocity:Resized(DRONE_MAX_CHASE_SPEED)
        end

        if (drone.Position - droneTargetPos):Length() < 40 then
            data.Mechasaac_DroneNearTarget = true
        else
            data.Mechasaac_DroneNearTarget = false
        end

    elseif data.Mechasaac_DronePOI then
        --Get between player and POI
        if drone.IsFollower then
            drone:RemoveFromFollowers()
            drone.IsFollower = false
        end
        local dirPOIToPlayer = (drone.Player.Position - data.Mechasaac_DronePOI.Position):Normalized()
        local droneTargetPos = data.Mechasaac_DronePOI.Position + (dirPOIToPlayer * (MechUtil.GRID_TILE_SIZE + drone.Size) * 1.2)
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
    
    if not drone.Player then
        data.Mechasaac_DroneTarget = nil
        data.Mechasaac_DronePOI = nil
        return
    end

    local playerData = drone.Player:GetData()

    if (drone.Player:GetPlayerType() ~= MechUtil.Players.MECHA and (not playerData.Mechasaac_DecrepitMech or playerData.Mechasaac_DecrepitMech:Exists() == false)) and not data.Mechasaac_MechExploding then
        data.Mechasaac_DroneTarget = nil
        data.Mechasaac_DronePOI = nil
        return
    end

    if Input.IsActionPressed(ButtonAction.ACTION_DROP, drone.Player.ControllerIndex) then
        data.Mechasaac_DroneTarget = nil
        data.Mechasaac_DronePOI = nil
    end

    if(data.Mechasaac_DroneTarget == nil or (not data.Mechasaac_DroneTarget:Exists() or data.Mechasaac_DroneTarget:IsDead() or data.Mechasaac_DroneTarget:IsVulnerableEnemy() == false or data.Mechasaac_DroneTarget:HasEntityFlags(EntityFlag.FLAG_ICE_FROZEN)) or Input.IsActionPressed(ButtonAction.ACTION_DROP, drone.Player.ControllerIndex)) then
        data.Mechasaac_DroneTarget = nil
        local potentialTargets = Isaac.FindInRadius(drone.Player.Position, 1000, EntityPartition.ENEMY)
        local closestDist
        for _, entity in ipairs(potentialTargets) do
            if entity:IsVulnerableEnemy() and entity:IsActiveEnemy(false) and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY and entity.Type ~= MechUtil.EntityTypes.MECHA_RUBBLE then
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

    local level = Game():GetLevel()
    local room = Game():GetRoom()
    


    data.Mechasaac_DronePOI = nil
    --Find points of interest
    if(room:GetFrameCount() >= 1 and data.Mechasaac_DroneTarget == nil and data.Mechasaac_DronePOI == nil and data.Mechasaac_DroneLvl >= 2) then
        local potentialTargets = MechUtil.Funcs:GetAllGridEntities(room)
        local closestDist
        for _, entity in ipairs(potentialTargets) do
            local door = entity:ToDoor()
            if ((entity:GetType() == GridEntityType.GRID_ROCKT or entity:GetType() == GridEntityType.GRID_ROCK_SS) and entity.State ~= 2) or (door and door.TargetRoomType == RoomType.ROOM_SECRET and door:CanBlowOpen() and level:GetRoomByIdx(door.TargetRoomIndex, -1).DisplayFlags == 0) or (entity:GetGridIndex() == room:GetDungeonRockIdx() and entity:ToRock() ~= nil) then
                local dist = (entity.Position - drone.Player.Position):LengthSquared()
                if not data.Mechasaac_DronePOI then
                    data.Mechasaac_DronePOI = entity
                    closestDist = dist
                elseif dist < closestDist then
                    data.Mechasaac_DronePOI = entity
                    closestDist = dist
                end
            end
        end
    end
    

end

function SupportDrone:DroneModuleCache(player, cacheFlag)
    if cacheFlag == CacheFlag.CACHE_FAMILIARS then
        local birthcakeMod = 0
        if MechUtil.Funcs:HasBirthcake(player) then
            birthcakeMod = 1
        end

        local baseDroneAmount = math.min(MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DRONEMODULE) + MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MIRRORMODULE) + birthcakeMod, 1)
        local setDroneIndices = false
        if baseDroneAmount >= 1 then
            baseDroneAmount = baseDroneAmount + player:GetEffects():GetCollectibleEffectNum(MechUtil.Items.DRONEMODULE)
            if player:GetEffects():GetCollectibleEffectNum(MechUtil.Items.DRONEMODULE) > 0 then
                --So we don't have to find by type every time
                setDroneIndices = true
            end
        end

        local drones = player:CheckFamiliar(MechUtil.FamiliarVariants.MECHA_DRONE, baseDroneAmount, RNG(), nil, MechUtil.SupportDroneTypes.NORMAL)

        if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MIRRORMODULE) >= 1 then
            local mirrorDrones = player:CheckFamiliar(MechUtil.FamiliarVariants.MECHA_DRONE, baseDroneAmount, RNG(), nil, MechUtil.SupportDroneTypes.MIRROR)
        else
            local mirrorDrones = player:CheckFamiliar(MechUtil.FamiliarVariants.MECHA_DRONE, 0, RNG(), nil, MechUtil.SupportDroneTypes.MIRROR)
        end
        
        local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, false, false)
        
        
        if setDroneIndices then
            local droneCount = 0
            local mirrorDroneCount = 0
            for _, entity in ipairs(familiars) do
                local familiar = entity:ToFamiliar()
                if familiar.Variant == MechUtil.FamiliarVariants.MECHA_DRONE and GetPtrHash(familiar.Player) == GetPtrHash(player) then
                    if familiar.SubType == MechUtil.SupportDroneTypes.NORMAL then
                         --So drones of the same player don't overlap
                        familiar:GetData().Mechasaac_DroneIndex = droneCount
                        droneCount = droneCount + 1
                    elseif familiar.SubType == MechUtil.SupportDroneTypes.MIRROR then
                        --So drones of the same player don't overlap
                        familiar:GetData().Mechasaac_DroneIndex = mirrorDroneCount
                        mirrorDroneCount = mirrorDroneCount + 1
                    end
                   
                end
            end
        end
       
    end

end

function SupportDrone:ResetRoomFlags(drone)
    local data = drone:GetData()
    data.Mechasaac_DronePOI = nil
    data.Mechasaac_DroneTarget = nil
    data.Mechasaac_MechExploding = false
end

function SupportDrone:FireLaser(drone, player, laser, multiShotParams, customTag)
    local data = drone:GetData()
    local dirToTarget
    local tag = customTag
    if data.Mechasaac_DroneTarget and data.Mechasaac_DroneTarget:Exists() then
        local droneLaserTearFlags = laser.TearFlags
        local droneOffset = DRONE_CENTER_OFFSET
        local laserPos = drone.Position
        local laserColor = player.LaserColor
        if data.Mechasaac_DroneBFF then
            droneOffset = DRONE_CENTER_BFF_OFFSET
        end
        if data.Mechasaac_DroneEye_LastLook then
            droneOffset = droneOffset + data.Mechasaac_DroneEye_LastLook
        end
        if player:HasTrinket(TrinketType.TRINKET_BABY_BENDER) then
            droneLaserTearFlags = droneLaserTearFlags | TearFlags.TEAR_HOMING
            if laserColor.R == Color.Default.R and laserColor.G == Color.Default.G and laserColor.B == Color.Default.B then
                laserColor = Color(0.4, 0.15, 0.38, laserColor.A, 0.27843, 0, 0.4549)
            end
        end

        if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
            droneLaserTearFlags = droneLaserTearFlags | TearFlags.TEAR_SPECTRAL
        end

        dirToTarget = (data.Mechasaac_DroneTarget.Position - drone.Position)
        local damageMultiplier = 1
        local specialLaserLength = 8
        if data.Mechasaac_DroneLvl >= 4 then
            damageMultiplier = damageMultiplier * 2
        end
        if data.Mechasaac_DroneLvl < 3 then
            tag = nil
        end
        if data.Mechasaac_DroneBFF then
            damageMultiplier = damageMultiplier * 2
        end
        if data.Mechasaac_DroneLvl <= 0 then
            damageMultiplier = damageMultiplier * .5
        end
        if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
            local mirrorLvl = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MIRRORMODULE)
            if mirrorLvl <= 1 then
                damageMultiplier = damageMultiplier * .5
            end
        end
        if data.Mechasaac_DroneLvl >= 0 then
            local lasersToFire = multiShotParams:GetNumTears()
            droneUnstableStaticLaser[GetPtrHash(drone)] = {}
            for i = 1,lasersToFire do
                if tag == MechUtil.MechLaserCustomTags.ANGELIC then
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, dirToTarget, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.LIGHT_BEAM, laserPos + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player

                    local savedMultishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, Vector(1, 0), player.ShotSpeed, multiShotParams)
                    local savedDirectionVect = savedMultishotPosVel.Velocity
                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = savedDirectionVect:GetAngleDegrees()
                    droneLaser.Parent = drone

                    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
                        local sprite = droneLaser:GetSprite()
                        sprite.Color.A = sprite.Color.A / 2
                    end
                elseif tag == MechUtil.MechLaserCustomTags.DEMONIC then
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, dirToTarget, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.BRIM_TECH, laserPos + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player

                    local savedMultishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, Vector(1, 0), player.ShotSpeed, multiShotParams)
                    local savedDirectionVect = savedMultishotPosVel.Velocity
                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = savedDirectionVect:GetAngleDegrees()
                    droneLaser.Parent = drone

                    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
                        local sprite = droneLaser:GetSprite()
                        sprite.Color.A = sprite.Color.A / 2
                    end
                elseif tag == MechUtil.MechLaserCustomTags.DEMONICBIG then
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, dirToTarget, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.THICKER_BRIM_TECH, laserPos + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier * 2
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player

                    local savedMultishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, Vector(1, 0), player.ShotSpeed, multiShotParams)
                    local savedDirectionVect = savedMultishotPosVel.Velocity
                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = savedDirectionVect:GetAngleDegrees()
                    droneLaser.Parent = drone

                    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
                        local sprite = droneLaser:GetSprite()
                        sprite.Color.A = sprite.Color.A / 2
                    end
                elseif tag == MechUtil.MechLaserCustomTags.DOGMA then
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, dirToTarget, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.THICK_RED, laserPos + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength * 2, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player
                    droneUnstableStaticLaser[GetPtrHash(drone)][i] = droneLaser

                    local savedMultishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, Vector(1, 0), player.ShotSpeed, multiShotParams)
                    local savedDirectionVect = savedMultishotPosVel.Velocity
                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = savedDirectionVect:GetAngleDegrees()
                    droneLaser.Parent = drone

                    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
                        local sprite = droneLaser:GetSprite()
                        sprite.Color.A = sprite.Color.A / 2
                    end
                elseif tag == MechUtil.MechLaserCustomTags.DOGMABIG then
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, dirToTarget, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.THICKER_RED, laserPos + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength * 2, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier * 2
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player
                    droneUnstableStaticLaser[GetPtrHash(drone)][i] = droneLaser

                    local savedMultishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, Vector(1, 0), player.ShotSpeed, multiShotParams)
                    local savedDirectionVect = savedMultishotPosVel.Velocity
                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = savedDirectionVect:GetAngleDegrees()
                    droneLaser.Parent = drone

                    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
                        local sprite = droneLaser:GetSprite()
                        sprite.Color.A = sprite.Color.A / 2
                    end
                else
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_LASER, dirToTarget, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    local droneLaser = player:FireTechLaser(laserPos + multishotPosVel.Position, LaserOffset.LASER_MOMS_EYE_OFFSET, directionVect, true, true, drone, 1)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier
                    droneLaser.SpawnerEntity = player
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser:GetSprite().Color = laserColor
                    droneLaser:SetDisableFollowParent(true)
                    droneLaser:SetOneHit(true)
                    droneLaser.Position = laserPos

                    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
                        local sprite = droneLaser:GetSprite()
                        sprite.Color.A = sprite.Color.A / 2
                    end
                end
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
                local sidewaysDir = dirToTarget:Rotated(sidewaysAngle)
                if customTag == MechUtil.MechLaserCustomTags.ANGELIC then
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.LIGHT_BEAM, laserPos, sidewaysDir:GetAngleDegrees(), 15, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player

                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = sidewaysDir:GetAngleDegrees() - dirToTarget:GetAngleDegrees()
                    droneLaser.Parent = drone
                elseif customTag == MechUtil.MechLaserCustomTags.DEMONIC then
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.BRIM_TECH, laserPos, sidewaysDir:GetAngleDegrees(), 15, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player

                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = sidewaysDir:GetAngleDegrees() - dirToTarget:GetAngleDegrees()
                    droneLaser.Parent = drone
                elseif customTag == MechUtil.MechLaserCustomTags.DEMONICBIG then
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.THICKER_BRIM_TECH, laserPos, sidewaysDir:GetAngleDegrees(), 15, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier * 2
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player

                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = sidewaysDir:GetAngleDegrees() - dirToTarget:GetAngleDegrees()
                    droneLaser.Parent = drone
                elseif customTag == MechUtil.MechLaserCustomTags.DOGMA then
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.THICK_RED, laserPos, sidewaysDir:GetAngleDegrees(), 30, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player
                    droneUnstableStaticLaser[GetPtrHash(drone)][#droneUnstableStaticLaser[GetPtrHash(drone)] + 1] = droneLaser

                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = sidewaysDir:GetAngleDegrees() - dirToTarget:GetAngleDegrees()
                    droneLaser.Parent = drone
                elseif customTag == MechUtil.MechLaserCustomTags.DOGMABIG then
                    local droneLaser = EntityLaser.ShootAngle(LaserVariant.THICKER_RED, laserPos, sidewaysDir:GetAngleDegrees(), 30, droneOffset, drone)
                    droneLaser.CollisionDamage = laser.CollisionDamage * damageMultiplier * 2
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser.SpawnerEntity = player
                    droneUnstableStaticLaser[GetPtrHash(drone)][droneUnstableStaticLaser[GetPtrHash(drone)]] = droneLaser

                    droneLaser:GetData().Mechasaac_SavedDroneLaserDir = sidewaysDir:GetAngleDegrees() - dirToTarget:GetAngleDegrees()
                    droneLaser.Parent = drone
                else
                    local droneLaser = player:FireTechLaser(laserPos, LaserOffset.LASER_MOMS_EYE_OFFSET, sidewaysDir, true, true, drone, damageMultiplier)
                    droneLaser.TearFlags = droneLaserTearFlags
                    droneLaser:GetSprite().Color = laserColor
                    droneLaser:SetDisableFollowParent(true)
                    droneLaser:SetOneHit(true)
                    droneLaser.Position = laserPos
                end
            end
            
            if customTag == MechUtil.MechLaserCustomTags.DOGMA then
                Isaac.CreateTimer(function()
                    SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER_LARGER)
                    SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER)
                    SFXManager():Play(SoundEffect.SOUND_DOGMA_BRIMSTONE_SHOOT, .3)
                    for i = 1, #droneUnstableStaticLaser[GetPtrHash(drone)] do
                        droneUnstableStaticLaser[GetPtrHash(drone)][i]:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.STATICLASER)
                        local color = Color(1, 1, 1, 1)
                        color:SetColorize(10, 10, 10, 1)
                        droneUnstableStaticLaser[GetPtrHash(drone)][i]:GetSprite().Color = color
                        droneUnstableStaticLaser[GetPtrHash(drone)][i]:GetSprite():LoadGraphics()
                    end
                end, 1, 1, false)
            elseif customTag == MechUtil.MechLaserCustomTags.DOGMABIG  then
                Isaac.CreateTimer(function()
                    SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER_LARGER)
                    SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER)
                    SFXManager():Play(SoundEffect.SOUND_DOGMA_BRIMSTONE_SHOOT, .5, 20, false, .8)
                    for i = 1, #droneUnstableStaticLaser[GetPtrHash(drone)] do
                        droneUnstableStaticLaser[GetPtrHash(drone)][i]:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.STATICLASERLARGE)
                        local color = Color(1, 1, 1, 1)
                        color:SetColorize(10, 10, 10, 1)
                        droneUnstableStaticLaser[GetPtrHash(drone)][i]:GetSprite().Color = color
                        droneUnstableStaticLaser[GetPtrHash(drone)][i]:GetSprite():LoadGraphics()
                    end
                end, 1, 1, false)
            end
            

            data.Mechasaac_DroneEye:Play("Fire", true)
            drone:GetSprite():Play("Attack", true)


            drone:AddKnockback(EntityRef(drone), dirToTarget:Normalized() * -SupportDrone:GetRecoilMagnitude(drone), 2, false)
        end
    end
end

function SupportDrone:DecrepitLaser(drone, damage)
    local data = drone:GetData()
    if not data.Mechasaac_DroneTarget then
        return
    end
    local fromPos = data.Mechasaac_DroneEye_Position
    local toPos = data.Mechasaac_DroneTarget.Position
    local dirToTarget = (toPos - (fromPos))
    local lineCheck = SupportDrone:LaserLineCheck(drone, toPos)
    local laserDist = (fromPos - lineCheck[2]):Length() + 10

    local laserOffset = DRONE_CENTER_OFFSET
    if drone.Player and drone.Player:HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
        laserOffset = DRONE_CENTER_BFF_OFFSET
    end

    local gridColAtPos = Game():GetRoom():GetGridCollisionAtPos(fromPos)
    if gridColAtPos == GridCollisionClass.COLLISION_OBJECT or gridColAtPos == GridCollisionClass.COLLISION_SOLID or gridColAtPos == GridCollisionClass.COLLISION_WALL then
        laserDist = 10
    end

    local laser = EntityLaser.ShootAngle(LaserVariant.THIN_RED, drone.Position, dirToTarget:GetAngleDegrees(), 5, laserOffset, drone)
    laser:SetOneHit(true)
    laser.CollisionDamage = damage
    laser:SetMaxDistance(laserDist)
    laser.DisableFollowParent = true
    laser.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_BULLET

    data.Mechasaac_DroneEye:Play("Fire", true)
    drone:GetSprite():Play("Attack", true)


    drone:AddKnockback(EntityRef(drone), dirToTarget:Normalized() * -SupportDrone:GetRecoilMagnitude(drone), 2, false)
end

function SupportDrone:LaserLineCheck(drone, targetPos)
    local fromPos = drone.Position
    local toPos = targetPos
    local dirToTarget = (toPos - (fromPos))
    local lineCheck = {Game():GetRoom():CheckLine(fromPos, fromPos + dirToTarget:Resized(800), 3, 0, false, false)}
    return lineCheck
end

function SupportDrone:LaserStickToTarget(laser)
    if laser.Parent and laser.Parent:ToFamiliar() then
        
        local drone = laser.Parent:ToFamiliar()
        if drone.Variant ~= MechUtil.FamiliarVariants.MECHA_DRONE then
            return
        end

        if not laser:GetData().Mechasaac_SavedDroneLaserDir or not drone:GetData().Mechasaac_DroneTarget then
            return
        end


        local dirToTarget = (drone:GetData().Mechasaac_DroneTarget.Position - drone.Position)

        if laser:GetDisableFollowParent() == false then
            laser:RotateToAngle(laser:GetData().Mechasaac_SavedDroneLaserDir + dirToTarget:GetAngleDegrees())
        end
    end
end

function SupportDrone:FireMissile(drone, player, origMissile)
    local data = drone:GetData()
    if data.Mechasaac_DroneTarget and data.Mechasaac_DroneTarget:Exists() and data.Mechasaac_DroneLvl >= 2 and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MISSILEMODULE) >= 1 then
        local missile = Isaac.Spawn(EntityType.ENTITY_BOMB, MechUtil.EntityVariants.MECHA_MISSILE, BombSubType.BOMB_NORMAL, drone.Position, Vector.Zero, drone)
        local bomb = missile:ToBomb()
        local missileLvl = -1
        local missileData = missile:GetData()
        local origMissileData = origMissile:GetData()
        if data.Mechasaac_DroneLvl < 4 then
            missileLvl = -1
            missileData.Mechasaac_MechMissileLevel = missileLvl
        else
            missileLvl = 0
            missileData.Mechasaac_MechMissileLevel = missileLvl
        end

        if data.Mechasaac_DroneLvl >= 3 then
            if origMissileData.Mechasaac_MechaMissileGlitched then
                missileData.Mechasaac_MechaMissileGlitched = origMissileData.Mechasaac_MechaMissileGlitched
            end
    
            if origMissileData.Mechasaac_MechaMissileImplosionLvl and origMissileData.Mechasaac_MechaMissileImplosionLvl >= 1 then
                missileData.Mechasaac_MechaMissileImplosionLvl = 1
            end
            
        end

        --Shoot min lvl missile
        MechMissile:InitPlayerLvl(bomb, player, missileLvl)

        if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
            local bombSprite = missile:GetSprite()
            bombSprite.Color.A = bombSprite.Color.A / 2

            if bomb and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MIRRORMODULE) <= 1 then
                bomb.ExplosionDamage = bomb.ExplosionDamage / 2
            end
        end
        
        missileData.Mechasaac_MechaMissileTarget = data.Mechasaac_DroneTarget
        local missileToEntityVect = (data.Mechasaac_DroneTarget.Position - missile.Position):Normalized()
        missileToEntityVect = missileToEntityVect:Rotated((rng:RandomFloat() * 90) + 135)
        missile.Velocity = missileToEntityVect * 15


        drone:AddKnockback(EntityRef(drone), missileToEntityVect:Normalized() * -SupportDrone:GetRecoilMagnitude(drone) * .5, 2, false)
    end

end

function SupportDrone:DecrepitMissile(drone, damage)
    local data = drone:GetData()
    if data.Mechasaac_DroneTarget and data.Mechasaac_DroneTarget:Exists() and data.Mechasaac_DroneLvl >= 2 then
        
        local fromPos = drone.Position
        local toPos = data.Mechasaac_DroneTarget.Position
        local dirToTarget = (toPos - (fromPos))

        local missile = Isaac.Spawn(EntityType.ENTITY_BOMB, MechUtil.EntityVariants.MECHA_MISSILE, BombSubType.BOMB_NORMAL, drone.Position, Vector.Zero, drone)
        local bomb = missile:ToBomb()
        local missileData = missile:GetData()
        
        local missileLvl = -1
        if data.Mechasaac_DroneLvl < 4 then
            missileLvl = -1
            missileData.Mechasaac_MechMissileLevel = missileLvl
        else
            missileLvl = 0
            missileData.Mechasaac_MechMissileLevel = missileLvl
        end

        

        --Shoot min lvl missile
        MechMissile:InitPlayerLvl(bomb, nil, missileLvl, damage)
        bomb.RadiusMultiplier = .5

        missileData.Mechasaac_MechaMissileTarget = data.Mechasaac_DroneTarget
        local missileToEntityVect = dirToTarget:Normalized()
        missileToEntityVect = missileToEntityVect:Rotated((rng:RandomFloat() * 90) + 135)
        missile.Velocity = missileToEntityVect * 15

        drone:AddKnockback(EntityRef(drone), missileToEntityVect:Normalized() * -SupportDrone:GetRecoilMagnitude(drone) * .5, 2, false)
    end
end

function SupportDrone:FireHarpoon(drone, player)
    local data = drone:GetData()
    if data.Mechasaac_ActiveHarpoons >= 1 or not data.Mechasaac_DroneTarget then
        return nil
    end
    
    if data.Mechasaac_DroneLvl < 2 then
        return nil
    end

    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.HARPOONMODULE) <= 0 and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.ARCADEMODULE) <= 0 and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.LOCKEDMODULE) <= 0 then
        return nil
    end

    if data.Mechasaac_DroneLvl < 3 and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.HARPOONMODULE) <= 0 then
        return nil
    end

    local aimDir = (data.Mechasaac_DroneTarget.Position - drone.Position):Normalized()

    local harpoon = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, 0, drone.Position, aimDir * 30 * player.ShotSpeed, drone)
    local harpoonData = harpoon:GetData()
    if data.Mechasaac_DroneLvl < 4 then
        harpoonData.MechasaacHarpoonLvl = 0
    else
        harpoonData.MechasaacHarpoonLvl = 1
    end

    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
        harpoonData.MechasaacHarpoonIsMirror = true
        if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MIRRORMODULE) <= 1 then
            harpoonData.MechasaacHarpoonMirrorDmgMod = true
        end
    end

    if data.Mechasaac_DroneLvl >= 3 then
        local arcadeLvl = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.ARCADEMODULE)
        local lockedLvl = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.LOCKEDMODULE)
        harpoonData.MechasaacHarpoonArcadeLvl = arcadeLvl
        harpoonData.MechasaacHarpoonLockedLvl = lockedLvl
    end
    
    data.Mechasaac_ActiveHarpoons = data.Mechasaac_ActiveHarpoons + 1

    drone:AddKnockback(EntityRef(drone), aimDir:Normalized() * -SupportDrone:GetRecoilMagnitude(drone) * 1.5, 2, false)

end

function SupportDrone:DecrepitHarpon(drone, dmg)
    local data = drone:GetData()
    if data.Mechasaac_ActiveHarpoons >= 1 or not data.Mechasaac_DroneTarget then
        return nil
    end
    
    if data.Mechasaac_DroneLvl < 2 then
        return nil
    end

    local aimDir = (data.Mechasaac_DroneTarget.Position - drone.Position):Normalized()

    local harpoon = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, 0, drone.Position, aimDir * 30, drone)
    local harpoonData = harpoon:GetData()
    if data.Mechasaac_DroneLvl < 4 then
        harpoonData.MechasaacHarpoonLvl = 0
    else
        harpoonData.MechasaacHarpoonLvl = 1
    end

    harpoonData.Mechasaac_HarpoonDefaultDamage = true
    
    data.Mechasaac_ActiveHarpoons = data.Mechasaac_ActiveHarpoons + 1

    
    drone:AddKnockback(EntityRef(drone), aimDir:Normalized() * -SupportDrone:GetRecoilMagnitude(drone) * 1.5, 2, false)

end

function SupportDrone:WarningBeep(drone)
    --Flash if gonna blow
    local data = drone:GetData()
    if  data.Mechasaac_MechExploding and Game():GetFrameCount() % 10 == 0 then
        drone:SetColor(Color(1, .3, .05, 1), 5, 1, true, false)
    end
    

end

function SupportDrone:ResetActiveHarpoons(drone)
    drone:GetData().Mechasaac_ActiveHarpoons = 0
end

function SupportDrone:GetRecoilMagnitude(drone, damage)
    local dmgAmount = 3.5
    
    if not drone.Player then
        dmgAmount = 3.5
    end

    if drone.Player and not damage then
        dmgAmount = drone.Player.Damage
    end

    if dmgAmount < 10 then
        return dmgAmount
    elseif dmgAmount < 50 then
        return 10 + ((dmgAmount-10) / 2)
    else
        return 30 + ((dmgAmount - 50) / 4)
    end
end

function SupportDrone:HandleStasisSalvo(drone)
    local data = drone:GetData()
    if data.Mechasaac_DroneLvl <= 2 then
        return nil
    end

    if not drone.Player then
        return nil
    end

    local playerData = drone.Player:GetData()

    if (drone.Player:GetPlayerType() ~= MechUtil.Players.MECHA and (not playerData.Mechasaac_DecrepitMech or playerData.Mechasaac_DecrepitMech:Exists() == false)) then
        return nil
    end


    if data.Mechasaac_DroneStasisLastFrame == nil then
        data.Mechasaac_DroneStasisLastFrame = 0
    end
    if Game():GetFrameCount() % 10 == 0 and Game():GetFrameCount() - data.Mechasaac_DroneStasisLastFrame > DRONE_STASISRAY_CD then
        --Prepare salvo targets
            data.Mechasaac_DroneStasisTarget = SupportDrone:GetClosestValidProjectile(drone.Position)
            if data.Mechasaac_DroneStasisTarget ~= nil then
                data.Mechasaac_DroneStasisLastFrame = Game():GetFrameCount()
            end
    end
        
    local timeSinceSalvoStart = Game():GetFrameCount() -  data.Mechasaac_DroneStasisLastFrame

    if timeSinceSalvoStart < SupportDrone:GetStasisRayCount(drone) * DRONE_STASISRAY_SHOOTCD then
        if timeSinceSalvoStart % DRONE_STASISRAY_SHOOTCD ~= 0 then
            return nil
        end

        --Fire a laser this frame
        local target = SupportDrone:GetClosestValidProjectile(drone.Position)
        if target == nil or not target:Exists() then
            return nil
        end
        local dirToTarget = (target.Position - drone.Position)
        local droneLaser = EntityLaser.ShootAngle(2, data.Mechasaac_DroneEye_Position, dirToTarget:GetAngleDegrees(), 10, Vector.Zero, drone)
        droneLaser.MaxDistance = dirToTarget:Length()
        droneLaser.TearFlags = TearFlags.TEAR_SPECTRAL
        droneLaser.CollisionDamage = 0
        droneLaser.DisableFollowParent = true
        droneLaser:SetScale(.5)

        local laserSprite = droneLaser:GetSprite()
        laserSprite:ReplaceSpritesheet(0, MechUtil.ImagePaths.DRONELASER)
        laserSprite:LoadGraphics()
        droneLaser.Color = Color(.8, .8, 1, 1, 0, 0, 0)
        data.Mechasaac_DroneLaser = droneLaser
        
        if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
            laserSprite.Color.A = laserSprite.Color.A / 2
        end

        data.Mechasaac_DroneEye:Play("Fire", true)
        drone:GetSprite():Play("Attack", true)
        
        target.Velocity = Vector.Zero
        target:AddFallingAccel(2)
        target.Damage = 0
        target:GetData().Mechasaac_DroneProjTargeted = true


        drone:AddKnockback(EntityRef(drone), dirToTarget:Normalized() * -SupportDrone:GetRecoilMagnitude(drone), 2, false)

    end


end


function SupportDrone:GetClosestValidProjectile(point)
    local projectiles = Isaac.FindByType(EntityType.ENTITY_PROJECTILE, -1, -1, false, true)
    local closest = nil
    for _, entity in ipairs(projectiles) do
        local proj = entity:ToProjectile()
        if proj:GetData().Mechasaac_DroneProjTargeted ~= true then
            if closest == nil then
                closest = proj
            elseif (proj.Position - point):LengthSquared() < (closest.Position - point):LengthSquared()then
                closest = proj
            end
        end       
    end 

    return closest
end

function SupportDrone:GetStasisRayCount(drone)
    local data = drone:GetData()
    if data.Mechasaac_DroneLvl < 4 then
        return DRONE_STASISRAY_COUNT
    end
    return DRONE_STASISRAY_COUNT + DRONE_LV4_STASISRAY_COUNT_BONUS
end

function SupportDrone:HandleTearMirror(drone)
    local player = drone.Player
    local data = drone:GetData()
    if not MechUtil.Funcs:ShootActionPressed(player) then
        return
    end
    local wep = player:GetWeapon(1)
    if wep == nil then
        return
    end
    local target = data.Mechasaac_DroneTarget
    if target == nil or not target:Exists() then
        return nil
    end
   
    local mirrorCount = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MIRRORMODULE)
    if (player:GetPlayerType() == MechUtil.Players.MINISAAC and mirrorCount == 1) or mirrorCount >= 2 then
        if (data.Mechasaac_DroneTearFiredFrame == nil) then
            data.Mechasaac_DroneTearFiredFrame = Game():GetFrameCount()
        end
        local timeSinceFired = Game():GetFrameCount() - data.Mechasaac_DroneTearFiredFrame
        local tearTotalCooldown = (TEARMIRRORCOOLDOWN) * (player.MaxFireDelay + 1) - 1
        if timeSinceFired > tearTotalCooldown then
            data.Mechasaac_DroneTearFiredFrame = Game():GetFrameCount()

            local leftEye = true
            
            local randEye = rng:RandomInt(2)
            if randEye == 1 then
                leftEye = false
            end

            local dirToTarget = (target.Position - drone.Position)

            local multiShotParams = player:GetMultiShotParams()
            local tearToFire = multiShotParams:GetNumTears()

            for i = 1,tearToFire do
                local directionVect = player:GetMultiShotPositionVelocity(i, wep:GetWeaponType(), dirToTarget, player.ShotSpeed, multiShotParams).Velocity
                player:FireTear(drone.Position, directionVect:Normalized() * player.ShotSpeed * MechUtil.SHOTSPEEDVELMULT, leftEye, true, false, player, 1)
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
                local sidewaysDir = dirToTarget:Rotated(sidewaysAngle)
                player:FireTear(drone.Position, sidewaysDir:Normalized() * player.ShotSpeed * MechUtil.SHOTSPEEDVELMULT, leftEye, true, false, player, 1)
            end
            
            data.Mechasaac_DroneEye:Play("Fire", true)
            drone:GetSprite():Play("Attack", true)


            drone:AddKnockback(EntityRef(drone), dirToTarget:Normalized() * -SupportDrone:GetRecoilMagnitude(drone), 2, false)

        end

    end

end

function SupportDrone:GetMirrorCopy(drone, droneIndex)
    local targetType = MechUtil.SupportDroneTypes.NORMAL
    if drone.SubType == MechUtil.SupportDroneTypes.MIRROR then
        targetType = MechUtil.SupportDroneTypes.NORMAL
    elseif drone.SubType == MechUtil.SupportDroneTypes.NORMAL then
        targetType = MechUtil.SupportDroneTypes.MIRROR
    end

    local drones = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, targetType)
    for key, value in pairs(drones) do
        if value:GetData().Mechasaac_DroneIndex == droneIndex then
            return value
        end
    end
    return nil
end

return SupportDrone