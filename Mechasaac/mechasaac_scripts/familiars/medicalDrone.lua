local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local MedicalDrone = {}


local VELOCITY_TILT_MULTIPLIER = 1
local DRONE_CENTER_OFFSET = Vector(0, -21)
local DRONE_CENTER_BFF_OFFSET = Vector(0, -5)
local DRONE_LOOK_OFFSET = Vector(6, 6)

local DRONE_MAX_CHASE_SPEED = 20
local DRONE_HARPOON_CD = 30
local DRONE_TARGET_FREQ = 200




--Callback Funcs--
function MedicalDrone:FamiliarInitDrone(drone)
    MedicalDrone:GetDrone(drone)
    MedicalDrone:ApplyMovementLean(drone)
end

function MedicalDrone:FamiliarUpdateDrone(drone)
    MedicalDrone:HandleBFFS(drone)
    MedicalDrone:IdentifyTarget(drone)
    MedicalDrone:UpdateDronePos(drone)
end

function MedicalDrone:FamiliarRenderDrone(drone, renderOffset)
    MedicalDrone:RenderBody(drone)
    MedicalDrone:RenderEye(drone, renderOffset)
    MedicalDrone:ApplyMovementLean(drone)
end

function MedicalDrone:EvaluateCache(player, cacheFlag)
    MedicalDrone:DroneModuleCache(player, cacheFlag)
end

function MedicalDrone:PostNewRoom()
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MEDICAL_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        MedicalDrone:ResetActiveHarpoons(familiar)
        MedicalDrone:ResetRoomFlags(familiar)
    end
   
end


--Drone Funcs--
function MedicalDrone:GetDrone(drone)
    local data = drone:GetData()
    local sprite = drone:GetSprite()
    sprite:Play("Idle", true)
    drone:AddToFollowers()
    drone.IsFollower = true
    data.Mechasaac_ActiveHarpoons = 0
    --drone eye stuff
    data.Mechasaac_DroneEye = Sprite()
    data.Mechasaac_DroneEye:Load(MechUtil.AnmPaths.MEDICAL_DRONE_EYE, true)
    data.Mechasaac_DroneEye:Play("Idle", true)
end

function MedicalDrone:RenderBody(drone)
    local sprite = drone:GetSprite()
    local data = drone:GetData()
    if sprite:IsFinished() then
        if data.Mechasaac_DroneTarget and not data.Mechasaac_DroneHealing then
            sprite:Play("Attack", false)
        else
            sprite:Play("Idle", false)
        end
    end

end

function MedicalDrone:RenderEye(drone, renderOffset)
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
    if (not data.Mechasaac_DroneTarget or not data.Mechasaac_DroneTarget:Exists()) then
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
    end

    if data.Mechasaac_DroneBFF and data.Mechasaac_DroneBFF == true then
        lookOffset = lookOffset * 1.1
    end


    finalPos = eyeCenter + lookOffset
    
    data.Mechasaac_DroneEye_LastLook = lookOffset
    data.Mechasaac_DroneEye_Position = finalPos
    eye:Update()


    if eye:IsFinished() then
        if data.Mechasaac_DroneTarget and not data.Mechasaac_DroneHealing then
            eye:Play("Attack", false)
        else
            eye:Play("Idle", false)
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

function MedicalDrone:UpdateDronePos(drone)
    local data = drone:GetData()
    local sprite = drone:GetSprite()

    
    if (not data.Mechasaac_DroneTarget or not data.Mechasaac_DroneTarget:Exists()) then
        --follow player if no target
        if not drone.IsFollower then
            drone:AddToFollowers()
            drone.IsFollower = true
        end
        drone:FollowParent()
       
    elseif data.Mechasaac_DroneTarget then
        --get close to target
        if drone.IsFollower then
            drone:RemoveFromFollowers()
            drone.IsFollower = false
        end
        local dirToEnemy = (drone.Position - data.Mechasaac_DroneTarget.Position):Normalized()
        local droneTargetPos = data.Mechasaac_DroneTarget.Position + (dirToEnemy * (data.Mechasaac_DroneTarget.Size + drone.Size) * 2) + (dirToEnemy * 40)
        --If mech dying go ontop of target if can self destruct
        
        drone.Velocity = MechUtil.Funcs:Lerpv(drone.Velocity, (droneTargetPos - drone.Position) * .5, .2)

        if drone.Velocity:Length() > DRONE_MAX_CHASE_SPEED then
            drone.Velocity = drone.Velocity:Resized(DRONE_MAX_CHASE_SPEED)
        end
    end
    
end

function MedicalDrone:ApplyMovementLean(drone)
    local xVel = drone.Velocity.X
    local sprite = drone:GetSprite()

    local lean = MechUtil.Funcs:Clamp(xVel * VELOCITY_TILT_MULTIPLIER, -90, 90)

    sprite.Rotation = MechUtil.Funcs:Lerpf(sprite.Rotation, lean, .2)

end

function MedicalDrone:IdentifyTarget(drone)
    local data = drone:GetData()
    if not data.Mechasaac_DroneCombatFrames then
        data.Mechasaac_DroneCombatFrames = 0
    end

    if data.Mechasaac_DroneTarget and not data.Mechasaac_DroneTarget:Exists() then
        data.Mechasaac_DroneTarget = nil
        data.Mechasaac_DroneCombatFrames = 0
        data.Mechasaac_DroneAttacked = false
    end

    if (MechUtil.Funcs:CurrentlyInCombat()) then
        data.Mechasaac_DroneCombatFrames = data.Mechasaac_DroneCombatFrames + 1
    end

    if data.Mechasaac_ActiveHarpoons <= 0 and data.Mechasaac_DroneTarget then
        if not data.Mechasaac_DroneHarpoonCD then
            data.Mechasaac_DroneHarpoonCD = 1
        else
            data.Mechasaac_DroneHarpoonCD = data.Mechasaac_DroneHarpoonCD + 1
        end
    else
        data.Mechasaac_DroneHarpoonCD = 0
    end

    
    local floorData = SaveManager.GetFloorSave(drone.Player)
    if not floorData then
        floorData = {}
    end

    --Search Player Healing targets
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        
        local hearts = player:GetHearts() + player:GetSoulHearts()
        if (not floorData.medicalDroneHealed or floorData.medicalDroneHealed == false) and not data.Mechasaac_DroneHealing and hearts <= 2 then

            if player:GetHealthType() ~= HealthType.LOST or (player:GetEffects():GetNullEffectNum(NullItemID.ID_HOLY_CARD) <= 0 and player:GetEffects():GetCollectibleEffectNum(CollectibleType.COLLECTIBLE_HOLY_MANTLE) <= 0) then
                 --Yank out if needed
                if data.Mechasaac_DroneTarget then
                    local harpoons = Isaac.FindByType(MechUtil.EntityTypes.MEDICAL_HARPOON, MechUtil.EntityVariants.MEDICAL_HARPOON)
                    for key, value in pairs(harpoons) do
                        if GetPtrHash(value.SpawnerEntity) == GetPtrHash(drone) then
                            value:GetData().MechasaacHarpoonYanked = true;
                        end
                    end
                end
                data.Mechasaac_DroneTarget = player
                data.Mechasaac_DroneHealing = true
            end
        end
    end

    --Search buff or enemy targets
    local droneActionCd = DRONE_TARGET_FREQ
    if drone.Player and drone.Player:HasTrinket(TrinketType.TRINKET_FORGOTTEN_LULLABY) then
        droneActionCd = droneActionCd // 2
    end

    if(not data.Mechasaac_DroneTarget and data.Mechasaac_DroneCombatFrames > droneActionCd) then

        if drone:GetDropRNG():RandomFloat() < .5 then
            --Enemy Selected
            local potentialTargets = Isaac.FindInRadius(drone.Player.Position, 1000, EntityPartition.ENEMY)
            local highestHealth
            for _, entity in ipairs(potentialTargets) do
                if entity:IsVulnerableEnemy() and not entity:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) and entity.Type ~= MechUtil.EntityTypes.MECHA_RUBBLE then
                    local health = entity.MaxHitPoints
                    if not data.Mechasaac_DroneTarget then
                        data.Mechasaac_DroneTarget = entity
                        highestHealth = health
                    elseif health > highestHealth then
                        data.Mechasaac_DroneTarget = entity
                        highestHealth = health
                    end
                end
            end
        else
            --Friendly Selected
            local randomPlayer = drone:GetDropRNG():RandomInt(0, #playerList)
            local player = playerList[randomPlayer]
            data.Mechasaac_DroneTarget = player
        end


    end

    if data.Mechasaac_DroneTarget and data.Mechasaac_DroneHarpoonCD > DRONE_HARPOON_CD then
        MedicalDrone:FireHarpoon(drone)
    end

    if not data.Mechasaac_DroneTarget then
        data.Mechasaac_DroneAttacked = false
    end

end

function MedicalDrone:DroneModuleCache(player, cacheFlag)
    if cacheFlag == CacheFlag.CACHE_FAMILIARS then
        player:CheckFamiliar(MechUtil.FamiliarVariants.MEDICAL_DRONE, player:GetCollectibleNum(MechUtil.Items.MEDICALDRONE) + player:GetEffects():GetCollectibleEffectNum(MechUtil.Items.MEDICALDRONE), RNG(), Isaac.GetItemConfig():GetCollectible(MechUtil.Items.MEDICALDRONE))
    end

end

function MedicalDrone:HandleBFFS(drone)
    local data = drone:GetData()
    local bffs = drone.Player:GetCollectibleNum(CollectibleType.COLLECTIBLE_BFFS) > 0
    if (not data.Mechasaac_DroneBFF or data.Mechasaac_DroneBFF == false) and bffs == true then
        data.Mechasaac_DroneBFF = true
        data.Mechasaac_DroneEye.Scale = Vector(1.25, 1.25)
    elseif data.Mechasaac_DroneBFF == true and bffs == false then
        data.Mechasaac_DroneBFF = false
        data.Mechasaac_DroneEye.Scale = Vector(1, 1)
    end
end

function MedicalDrone:ResetRoomFlags(drone)
    local data = drone:GetData()
    data.Mechasaac_DroneTarget = nil
    if data.Mechasaac_DroneAttacked then
        data.Mechasaac_DroneCombatFrames = 0
    end
    data.Mechasaac_DroneHealing = false
end


function MedicalDrone:FireHarpoon(drone)
    local data = drone:GetData()
    if data.Mechasaac_ActiveHarpoons >= 1 or not data.Mechasaac_DroneTarget then
        return nil
    end
    
    if not data.Mechasaac_DroneTarget:ToPlayer() and not data.Mechasaac_DroneTarget:IsVulnerableEnemy() then
        return nil
    end

    local aimDir = (data.Mechasaac_DroneTarget.Position - drone.Position):Normalized()

    local harpoon = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MEDICAL_HARPOON, 0, drone.Position, aimDir * 30, drone)
    local harpoonData = harpoon:GetData()
    data.Mechasaac_ActiveHarpoons = data.Mechasaac_ActiveHarpoons + 1
    harpoonData.MechasaacHarpoonAimTarget = data.Mechasaac_DroneTarget
    harpoonData.MechasaacHarpoonBFF = data.Mechasaac_DroneBFF
    harpoonData.MechasaacHarpoonParent = drone
    if data.Mechasaac_DroneHealing then
        harpoonData.MechasaacHarpoonHealing = true
    end
    data.Mechasaac_DroneAttacked = true
    drone:AddKnockback(EntityRef(drone), aimDir:Normalized() * -5 * 1.5, 2, false)

end


function MedicalDrone:ResetActiveHarpoons(drone)
    local droneData = drone:GetData()
    if not droneData.Mechasaac_ActiveHarpoons then
        --If missing trigger cache eval to be safe
        droneData.Mechasaac_ActiveHarpoons = 1
    end
    if  droneData.Mechasaac_ActiveHarpoons > 0 then
        --Make sure to clear active medical harpoon buffs
        local playerList = MechUtil.Funcs:GetPlayerList()

        for i = 0, #playerList do
            local playerCheck = playerList[i]
            playerCheck:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
            playerCheck:EvaluateItems()
        end
    end
    droneData.Mechasaac_ActiveHarpoons = 0
end


return MedicalDrone