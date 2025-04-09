local MechUtil = require("mechasaac_scripts.common")
local Rubble = require("mechasaac_scripts.pickups.mechrubble")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")
local SupportDrone = require("mechasaac_scripts.familiars.mechasupportdrone")

local DecrepitMech = {}

local CHAIN_LIGHTNING_RANGE = 120

local STRAFE_DISTANCE = 100
local STRAFE_DEADZONE = 20

local LASER_DAMAGE = 3
local LASER_STAGE_DAMAGE = .5
local LASER_COOLDOWN = 90
local LASER_LVL_COOLDOWN_BONUS = -20
local LASER_OFFSET = Vector(0, -10)

local DEFENSE_DRONE_THRESHOLD = 8
local DEFENSE_LVL_THRESHOLD_BONUS = -1

local DURABILITY_BONUS_HEALTH = 10

local MISSILE_COOLDOWN = 150
local MISSILE_LVL_DMG_BONUS = 1

local HARPOON_COOLDOWN = 60
local HARPOON_YANK_DELAY = 60

local GREED_DROP_CHANCE = .2

--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()

--Callback Funcs--
function DecrepitMech:EntityTakeDmgDecrepitMech(entity, amount, damageFlags, source, countdownframes)
    local sourceEntity = source.Entity
    if source.Type == EntityType.ENTITY_PLAYER then
        return false
    end

    if source.SpawerType == EntityType.ENTITY_PLAYER then
        return false
    end

    if source.isFriendly or source.isCharmed then
        return false
    end

    if sourceEntity and sourceEntity.Type == EntityType.ENTITY_EFFECT and sourceEntity.Variant == EffectVariant.RIFT then
        return false
    end

    local data = entity:GetData()
    if not data.Mechasaac_DecrepitDmg then
        data.Mechasaac_DecrepitDmg = amount
    else
        data.Mechasaac_DecrepitDmg = data.Mechasaac_DecrepitDmg + amount
    end

    if not data.Mechasaac_DecrepitDefenseLvl then
        DecrepitMech:GetDecMechModLevels(entity:ToNPC())
    end

    local defLevel = data.Mechasaac_DecrepitDefenseLvl

    while data.Mechasaac_DecrepitDmg >= DEFENSE_DRONE_THRESHOLD + (DEFENSE_LVL_THRESHOLD_BONUS * defLevel) do
        if defLevel > 0 then
            local drone = nil
            if defLevel >= 4 then
                drone = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE, MechUtil.DefenseDroneTypes.STRONG, entity.Position, Vector.Zero, entity):ToFamiliar()
            else
                drone = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE, MechUtil.DefenseDroneTypes.NORMAL, entity.Position, Vector.Zero, entity):ToFamiliar()
            end
            if drone then
                local droneData = drone:GetData()
                droneData.Mechasaac_DroneDecrepitMech = entity
            end
        end

        data.Mechasaac_DecrepitDmg = data.Mechasaac_DecrepitDmg - (DEFENSE_DRONE_THRESHOLD + (DEFENSE_LVL_THRESHOLD_BONUS * defLevel))
    end
end

function DecrepitMech:PostNewRoom()
    local entities = Isaac.FindByType(MechUtil.EntityTypes.DECREPIT_MECH)

    for index, value in ipairs(entities) do
        if value:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then
            value.Position = Isaac.GetPlayer(0).Position
        end
    end

end

function DecrepitMech:PostNPCInitDecrepitMech(npc)
    local data = npc:GetData()
    if not data.Mechasaac_DecrepitDurabilityLvl then
        DecrepitMech:GetDecMechModLevels(npc)
    end

    npc.MaxHitPoints = npc.MaxHitPoints + (DURABILITY_BONUS_HEALTH * data.Mechasaac_DecrepitDurabilityLvl)
    npc.HitPoints = npc.MaxHitPoints
end

function DecrepitMech:NPCUpdate(npc)
    local data = npc:GetData()
    local playerList = MechUtil.Funcs:GetPlayerList()
    if not npc.SpawnerEntity then
        local playerList = MechUtil.Funcs:GetPlayerList()

        for i = 0, #playerList do
            local player = playerList[i]
            if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DECREPITMODULE) >= 0 then
               npc.SpawnerEntity = player
            end
        end
    end

    if not npc.SpawnerEntity or not npc.SpawnerEntity:ToPlayer() or npc.SpawnerEntity:ToPlayer():GetPlayerType() == MechUtil.Players.MECHA then
        local sprite = npc:GetSprite()
        if sprite:GetAnimation() ~= "Disappear" then
            sprite:Play("Disappear", true)
        end
        sprite:SetOverlayFrame("Hidden",0)
    else
        -- if not data.LastLightning or Game():GetFrameCount() - data.LastLightning > 10 then
        --     DecrepitMech:ShockNearbyEnemies(npc)
        -- end
        DecrepitMech:MoveTowardsTarget(npc)
        DecrepitMech:ShootLaser(npc)
        DecrepitMech:ShootMissiles(npc)
        DecrepitMech:ShootHarpoon(npc)
        DecrepitMech:YankHarpoons(npc)
    end

    if npc:GetSprite():IsFinished("Disappear") then
        npc:Remove()
        return
    end
end

function DecrepitMech:PostNPCDeathDecrepitMech(npc)
    Rubble:CheckRubbleDrops(npc)
    Rubble:RubbleDeathFX(npc)
    local explosionDmg = 25
    local expolosionRadius = .75
    if npc:IsChampion() then
        explosionDmg = 50
        expolosionRadius = 1
    end
    Game():BombExplosionEffects(npc.Position, explosionDmg, TearFlags.TEAR_NORMAL, nil, npc, expolosionRadius, true, false, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
    DecrepitMech:GreedDrop(npc)
end

--NPC Funcs--

function DecrepitMech:GetDecMechModLevels(npc)
    local playerList = MechUtil.Funcs:GetPlayerList()
    local data = npc:GetData()

    --Record highest module levels of all module owners
    local highestLaserLvl = 0
    local highestDefLvl = 0
    local highestDurLvl = 0
    local highestMissileLvl = 0
    local highestHarpoonLvl = 0
    local highestGreedLvl = 0
    local highestChainsawLvl = 0
    local laserFlags = 0
    local laserColor = Color.Default
    

    local player = npc.SpawnerEntity
    
    if player then
        player = player:ToPlayer()
    end
    if player and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DECREPITMODULE) >= 1 then
        highestLaserLvl = math.max(highestLaserLvl, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.LASERMODULE))
        highestDurLvl = math.max(highestDurLvl, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DURABILITYMODULE))
        highestDefLvl = math.max(highestDefLvl, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE))
        highestMissileLvl = math.max(highestMissileLvl, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MISSILEMODULE))
        highestHarpoonLvl = math.max(highestHarpoonLvl, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.HARPOONMODULE))
        highestGreedLvl = math.max(highestGreedLvl, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.GREEDMODULE))
        highestChainsawLvl = math.max(highestChainsawLvl, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.CHAINSAWMODULE))
        laserFlags = laserFlags | player.TearFlags

        player:GetData().Mechasaac_DecrepitMech = npc
    end

    data.Mechasaac_DecrepitDurabilityLvl = highestDurLvl
    data.Mechasaac_DecrepitMissleLevel = highestMissileLvl
    data.Mechasaac_DecrepitHarpoonLevel = highestHarpoonLvl
    data.Mechasaac_DecrepitLaserLvl = highestLaserLvl
    data.Mechasaac_DecrepitDefenseLvl = highestDefLvl
    data.Mechasaac_DecrepitGreedLvl = highestGreedLvl
    data.Mechasaac_DecrepitChainsawLvl = highestChainsawLvl
    data.Mechasaac_DecrepitLaserColor = laserColor
end

function DecrepitMech:GreedDrop(npc)
    local data = npc:GetData()
    if not data.Mechasaac_DecrepitGreedLvl then
        DecrepitMech:GetDecMechModLevels(npc)
    end

    local chance = GREED_DROP_CHANCE * data.Mechasaac_DecrepitGreedLvl
    local outcome = npc:GetDropRNG():RandomFloat()
    if outcome < chance then
        local battery = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_LIL_BATTERY, BatterySubType.BATTERY_MICRO, npc.Position, rng:RandomVector() * 1.5, npc)
    end
end

function DecrepitMech:ShootLaser(npc)
    local data = npc:GetData()
    local target = npc:GetPlayerTarget()
    if not data.Mechasaac_DecrepitLaserLvl then
        DecrepitMech:GetDecMechModLevels(npc)
    end
    local cooldown = LASER_COOLDOWN + (LASER_LVL_COOLDOWN_BONUS * data.Mechasaac_DecrepitLaserLvl)
    if target and not target:ToPlayer() and npc.FrameCount % cooldown == 0 then
        local fromPos = npc.Position + LASER_OFFSET
        local toPos = target.Position
        local dirToTarget = (toPos - (fromPos))
        local lineCheck = DecrepitMech:LaserLineCheck(npc, target)
        local laserDist = (fromPos - lineCheck[2]):Length() + 10

        local gridColAtPos = Game():GetRoom():GetGridCollisionAtPos(fromPos)
        if gridColAtPos == GridCollisionClass.COLLISION_OBJECT or gridColAtPos == GridCollisionClass.COLLISION_SOLID or gridColAtPos == GridCollisionClass.COLLISION_WALL then
            laserDist = 10
        end

        local laser = EntityLaser.ShootAngle(LaserVariant.THIN_RED, npc.Position, dirToTarget:GetAngleDegrees(), 5, LASER_OFFSET, npc)
        laser:SetOneHit(true)
        laser.CollisionDamage = LASER_DAMAGE + Game():GetLevel():GetAbsoluteStage() * LASER_STAGE_DAMAGE
        laser:SetMaxDistance(laserDist)
        laser.Color = data.Mechasaac_DecrepitLaserColor
        laser.DisableFollowParent = true
        laser.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_BULLET

        for key, value in pairs(Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, true)) do
            local drone = value:ToFamiliar()
            if drone then
                local player = npc.SpawnerEntity
                if player then
                    player = npc.SpawnerEntity:ToPlayer()
                end
                if GetPtrHash(player) == GetPtrHash(drone.Player) then
                    SupportDrone:DecrepitLaser(drone, laser.CollisionDamage)
                end
            end
        end
    end
end

function DecrepitMech:ShootHarpoon(npc)
    local data = npc:GetData()
    local target = npc:GetPlayerTarget()
    if not data.Mechasaac_DecrepitHarpoonLevel then
        DecrepitMech:GetDecMechModLevels(npc)
    end
    if not data.Mechasaac_ActiveHarpoons then
        data.Mechasaac_ActiveHarpoons = 0
    end

    if not data.Mechasaac_HarpoonAtkFrame then
        data.Mechasaac_HarpoonAtkFrame = 0
    end

    local cooldown = HARPOON_COOLDOWN
    if target and not target:ToPlayer() and data.Mechasaac_ActiveHarpoons <= 0 and data.Mechasaac_DecrepitHarpoonLevel >= 1 and Game():GetFrameCount() - data.Mechasaac_HarpoonAtkFrame > cooldown then
        local fromPos = npc.Position
        local toPos = target.Position
        local dirToTarget = (toPos - (fromPos)):Normalized()

        local harpoon = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, 0, npc.Position, dirToTarget * 30, npc)
        data.Mechasaac_ActiveHarpoons = data.Mechasaac_ActiveHarpoons + 1
        local harpoonData = harpoon:GetData()
        harpoonData.MechasaacHarpoonLvl = data.Mechasaac_DecrepitHarpoonLevel
        data.Mechasaac_HarpoonAtkFrame = Game():GetFrameCount()
        data.Mechasaac_Harpoon = harpoon

        for key, value in pairs(Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, true)) do
            local drone = value:ToFamiliar()
            if drone then
                local player = npc.SpawnerEntity
                if player then
                    player = npc.SpawnerEntity:ToPlayer()
                end
                if GetPtrHash(player) == GetPtrHash(drone.Player) then
                    SupportDrone:DecrepitHarpon(drone)
                end
            end
        end
    end
end

function DecrepitMech:YankHarpoons(npc)
    local data = npc:GetData()
    local cooldown = HARPOON_YANK_DELAY
    if data.Mechasaac_ActiveHarpoons and data.Mechasaac_ActiveHarpoons >= 1 and data.Mechasaac_DecrepitHarpoonLevel and data.Mechasaac_DecrepitHarpoonLevel >= 2 and data.Mechasaac_HarpoonAtkFrame and Game():GetFrameCount() - data.Mechasaac_HarpoonAtkFrame > cooldown then
        if  data.Mechasaac_Harpoon then
            MechHarpoon:YankOut(data.Mechasaac_Harpoon)
            data.Mechasaac_HarpoonAtkFrame = Game():GetFrameCount()

            for key, harpoon in pairs(Isaac.FindByType(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, -1, true)) do
                if harpoon.SpawnerEntity then
                    local drone = harpoon.SpawnerEntity:ToFamiliar()
                    if drone then
                        local player = npc.SpawnerEntity
                        if player then
                            player = npc.SpawnerEntity:ToPlayer()
                        end
                        if GetPtrHash(player) == GetPtrHash(drone.Player) then
                            MechHarpoon:YankOut(harpoon)
                        end
                    end
                end
            end
        end
    end
end

function DecrepitMech:ShootMissiles(npc)
    local data = npc:GetData()
    local target = npc:GetPlayerTarget()
    if not data.Mechasaac_DecrepitMissleLevel then
        DecrepitMech:GetDecMechModLevels(npc)
    end

    local cooldown = MISSILE_COOLDOWN
    if target and not target:ToPlayer() and data.Mechasaac_DecrepitMissleLevel > 0 and npc.FrameCount % cooldown == 0 then
        
        Isaac.CreateTimer(function ()
            if not target:Exists() then
                target = npc:GetPlayerTarget()
                if not target:Exists() or not target:ToPlayer() then
                    return
                end
            end
            local fromPos = npc.Position
            local toPos = target.Position
            local dirToTarget = (toPos - (fromPos))

            local missile = Isaac.Spawn(EntityType.ENTITY_BOMB, MechUtil.EntityVariants.MECHA_MISSILE, BombSubType.BOMB_NORMAL, npc.Position, Vector.Zero, npc)
            local bomb = missile:ToBomb()
            local missileLvl = data.Mechasaac_DecrepitMissleLevel - 1
            local missileData = missile:GetData()
            missileData.Mechasaac_MechMissileLevel = missileLvl

            --Shoot min lvl missile
            MechMissile:InitPlayerLvl(bomb, nil, missileLvl, LASER_DAMAGE + Game():GetLevel():GetAbsoluteStage() * LASER_STAGE_DAMAGE + MISSILE_LVL_DMG_BONUS * data.Mechasaac_DecrepitMissleLevel)
            bomb.RadiusMultiplier = .5
        
            missileData.Mechasaac_MechaMissileTarget = target
            local missileToEntityVect = dirToTarget:Normalized()
            missileToEntityVect = missileToEntityVect:Rotated((rng:RandomFloat() * 90) + 135)
            missile.Velocity = missileToEntityVect * 15

            for key, value in pairs(Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, true)) do
                local drone = value:ToFamiliar()
                if drone then
                        local player = npc.SpawnerEntity
                    if player then
                        player = npc.SpawnerEntity:ToPlayer()
                    end
                    if GetPtrHash(player) == GetPtrHash(drone.Player) then
                        SupportDrone:DecrepitMissile(drone, LASER_DAMAGE + Game():GetLevel():GetAbsoluteStage() * LASER_STAGE_DAMAGE)
                    end
                end
            end

        end, 20, data.Mechasaac_DecrepitMissleLevel, false)
    end
end

function DecrepitMech:LaserLineCheck(npc, target)
    local fromPos = npc.Position + LASER_OFFSET
    local toPos = target.Position
    local dirToTarget = (toPos - (fromPos))
    local lineCheck = {Game():GetRoom():CheckLine(fromPos, fromPos + dirToTarget:Resized(800), 3, 0, false, false)}
    return lineCheck
end

function DecrepitMech:MoveTowardsTarget(npc)
    local sprite = npc:GetSprite()
    local target = npc:GetPlayerTarget()
    local data = npc:GetData()

    sprite:SetOverlayFrame("Head",0)
    local targetpos = target.Position
    if target:ToPlayer() == nil and npc:HasEntityFlags(EntityFlag.FLAG_CHARM) and npc.Pathfinder:HasPathToPos(targetpos) then
        local distFromTarget = (targetpos - npc.Position):Length()
        local lineCheck = DecrepitMech:LaserLineCheck(npc, target)
        local laserDist = (npc.Position + LASER_OFFSET - lineCheck[2]):Length()
        local followDistance = STRAFE_DISTANCE + target.Size
        local deadZoneMult = 1
        if laserDist < STRAFE_DISTANCE + target.Size + STRAFE_DEADZONE then
            followDistance = followDistance - laserDist
        end

        if data.Mechasaac_DecrepitChainsawLvl and data.Mechasaac_DecrepitChainsawLvl > 0 then
            followDistance = 20 + target.Size
            deadZoneMult = .1
        end


        --Only chase NPCs when friendly
        if npc:HasEntityFlags(EntityFlag.FLAG_FEAR) or distFromTarget < followDistance - (STRAFE_DEADZONE * deadZoneMult) then
            local targetvelocity = (targetpos - npc.Position):Resized(-5)
            npc.Velocity = MechUtil.Funcs:Lerpv(npc.Velocity, targetvelocity, 0.25)
        elseif Game():GetRoom():CheckLine(npc.Position,targetpos,0,1,false,false) and distFromTarget > followDistance + (STRAFE_DEADZONE * deadZoneMult)  then
            local length = (targetpos - npc.Position):Length()
            local targetvelocity = (targetpos - npc.Position):Resized(5)
            if length < 5 then
                targetvelocity = targetvelocity:Resized(length)
            end
            npc.Velocity = MechUtil.Funcs:Lerpv(npc.Velocity, targetvelocity, 0.25)
        elseif distFromTarget > followDistance + (STRAFE_DEADZONE * deadZoneMult) then
            npc.Pathfinder:FindGridPath(targetpos, 0.7, 1, true)
        else
            npc.Velocity = MechUtil.Funcs:Lerpv(npc.Velocity, Vector.Zero, 0.25)
        end
    else
        if npc.SpawnerEntity then
            local distFromPlayer = (npc.SpawnerEntity.Position - npc.Position):Length()
            if distFromPlayer > STRAFE_DISTANCE then
                npc.Pathfinder:FindGridPath(targetpos, 0.7, 1, true)
            else
                npc.Velocity = MechUtil.Funcs:Lerpv(npc.Velocity, Vector.Zero, 0.25)
            end
        else
            npc.Velocity = MechUtil.Funcs:Lerpv(npc.Velocity, Vector.Zero, 0.25)
        end
    end
   

    if npc.Velocity:Length() > 1 then
        npc:AnimWalkFrame("WalkHori","WalkVert",0)
    else
        sprite:SetFrame("WalkVert", 0)
    end
end

function DecrepitMech:ShockNearbyEnemies(npc)
    if npc.Type ~= MechUtil.EntityTypes.DECREPIT_MECH then
        return
    end

    local lightningDamage = npc.MaxHitPoints * .15
    local hitTargetList = {}
    local hitTargetSequence = {}
    hitTargetList[GetPtrHash(npc)] = true
    table.insert(hitTargetSequence, npc)
    for i = 1, 3, 1 do
        local origin = hitTargetSequence[#hitTargetSequence]
        local potentialTargets = Isaac.FindInRadius(origin.Position, CHAIN_LIGHTNING_RANGE, EntityPartition.ENEMY)
        if #potentialTargets <= 0 then
            break
        end
        local closestTarget = nil
        local closestLen = nil
        for _, value in ipairs(potentialTargets) do
            if not value or not (value:IsVulnerableEnemy() and value:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) then
                
            else
                if not hitTargetList[GetPtrHash(value)] then
                    if closestTarget == nil then
                        closestTarget = value
                        closestLen = (origin.Position - value.Position):LengthSquared()
                    else
                        local curLen = (origin.Position - value.Position):LengthSquared()
                        if curLen < closestLen then
                            closestTarget = value
                            closestLen = curLen
                        end
                    end
                end
            end

            

            
        end

        if closestTarget then
            table.insert(hitTargetSequence, closestTarget)
            hitTargetList[GetPtrHash(closestTarget)] = true
        end
    end

    if #hitTargetSequence >= 2 then
        for i = 1, #hitTargetSequence - 1, 1 do
            local dirVect = hitTargetSequence[i+1].Position - hitTargetSequence[i].Position
            local laser = EntityLaser.ShootAngle(LaserVariant.ELECTRIC, hitTargetSequence[i].Position, dirVect:GetAngleDegrees(), 5, Vector.Zero, npc)
            laser.MaxDistance = dirVect:Length() + 1
            if laser.MaxDistance <= 1 then
                laser.MaxDistance = 20
            end
            laser.CollisionDamage = lightningDamage
            laser.OneHit = true
            laser.DisableFollowParent = true
            laser:Update()
        end
    else
        -- local dirVect = npc:GetDropRNG():RandomVector()
        -- local laser = EntityLaser.ShootAngle(LaserVariant.ELECTRIC, npc.Position, dirVect:GetAngleDegrees(), 30, Vector.Zero, npc)
        -- laser.MaxDistance = 80
        -- laser.CollisionDamage = lightningDamage
        -- laser.OneHit = true
        -- laser:Update()
    end

    npc:GetData().LastLightning = Game():GetFrameCount()
end

return DecrepitMech