local MechUtil = require("mechasaac_scripts.common")
local Rubble = require("mechasaac_scripts.pickups.mechrubble")
local DecrepitMech = {}

local CHAIN_LIGHTNING_RANGE = 120

--Callback Funcs--
function DecrepitMech:PostNewRoom()
    local entities = Isaac.FindByType(MechUtil.EntityTypes.DECREPIT_MECH)

    for index, value in ipairs(entities) do
        if value:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then
            value.Position = Isaac.GetPlayer(0).Position
        end
    end

end

function DecrepitMech:NPCUpdate(npc)
    local data = npc:GetData()

    if not data.LastLightning or Game():GetFrameCount() - data.LastLightning > 10 then
        DecrepitMech:ShockNearbyEnemies(npc)
    end
    
   
    local sprite = npc:GetSprite()
    local target = npc:GetPlayerTarget()

    sprite:SetOverlayFrame("Head",0)



    local targetpos = target.Position
    if target:ToPlayer() == nil and npc:HasEntityFlags(EntityFlag.FLAG_CHARM) then
        --Only chase NPCs when friendly
        if npc:HasEntityFlags(EntityFlag.FLAG_FEAR) then
            local targetvelocity = (targetpos - npc.Position):Resized(-5)
            npc.Velocity = MechUtil.Funcs:Lerpv(npc.Velocity, targetvelocity, 0.25)
        elseif Game():GetRoom():CheckLine(npc.Position,targetpos,0,1,false,false) then
            local length = (targetpos - npc.Position):Length()
            local targetvelocity = (targetpos - npc.Position):Resized(5)
            if length < 5 then
                targetvelocity = targetvelocity:Resized(length)
            end
            npc.Velocity = MechUtil.Funcs:Lerpv(npc.Velocity, targetvelocity, 0.25)
        else
            npc.Pathfinder:FindGridPath(targetpos, 0.7, 1, true)
        end
    else
        npc.Velocity = MechUtil.Funcs:Lerpv(npc.Velocity, Vector.Zero, 0.25)
    end
   

    if npc.Velocity:Length() > 1 then
        npc:AnimWalkFrame("WalkHori","WalkVert",0)
    else
        sprite:SetFrame("WalkVert", 0)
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
end

--NPC Funcs--

function DecrepitMech:InitDecMech(npc)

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
            local laser = EntityLaser.ShootAngle(LaserVariant.ELECTRIC, hitTargetSequence[i].Position, dirVect:GetAngleDegrees(), 30, Vector.Zero, npc)
            laser.MaxDistance = dirVect:Length() + 1
            if laser.MaxDistance <= 1 then
                laser.MaxDistance = 20
            end
            laser.CollisionDamage = lightningDamage
            laser.OneHit = true
            laser.DisableFollowParent = true
            laser:SetTimeout(5)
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