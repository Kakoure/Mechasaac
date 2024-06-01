local MechUtil = require("mechasaac_scripts.common")
local MiniDeadBird = {}

local FOLLOWSPEED = 2
local AGGRO_RADIUS = 200
local FOLLOW_OWNER_DIST = 40

--Callback Funcs--

function MiniDeadBird:FamiliarInitMiniDeadBird(familiar)
    familiar:GetSprite():Play("Flying")
end

function MiniDeadBird:FamiliarUpdateMiniDeadBird(familiar)
    MiniDeadBird:CheckTarget(familiar)
    MiniDeadBird:FlyTowardsTarget(familiar)
    MiniDeadBird:FaceRightDirection(familiar)
    MiniDeadBird:RemoveOnOwnerDeath(familiar)
end

function MiniDeadBird:PostNewRoom()
    local birds = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC_DEADBIRD, -1, false, false)
    for key, bird in pairs(birds) do
        bird:Remove()
    end
end

--Familiar Funcs--

function MiniDeadBird:CheckTarget(familiar)
    local data = familiar:GetData()

    if data.MiniDeadBird_Target and (data.MiniDeadBird_Target:IsDead() or not data.MiniDeadBird_Target:Exists()) then
        data.MiniDeadBird_Target = nil
    end
    
    if not data.MiniDeadBird_Target or data.MiniDeadBird_Target:IsDead() or not data.MiniDeadBird_Target:Exists() then
        
        local potentialTargets = Isaac.FindInRadius(familiar.Position, AGGRO_RADIUS, EntityPartition.ENEMY)
        local chosenTarget = nil
        local closestLen = nil
        for _, entity in ipairs(potentialTargets) do
            if entity:IsVulnerableEnemy() then
                if not closestLen or (entity.Position - familiar.Position):LengthSquared() < closestLen then
                    closestLen = (entity.Position - familiar.Position):LengthSquared()
                    chosenTarget = entity
                end
            end
        end

        if chosenTarget then
            data.MiniDeadBird_Target = chosenTarget
        else
            data.MiniDeadBird_Target = nil
        end

    end

end

function MiniDeadBird:FlyTowardsTarget(familiar)
    local data = familiar:GetData()
    if data.MiniDeadBird_Target ~= nil then
        --local distfromTarget = (data.MiniDeadBird_Target.Position - familiar.Position):LengthSquared()
        local dirToTarget = (data.MiniDeadBird_Target.Position - familiar.Position)


        familiar.Velocity = (familiar.Velocity * .9) + dirToTarget:Resized(FOLLOWSPEED)
        return
    else
        if familiar.SpawnerEntity then
            local distfromTarget = (familiar.SpawnerEntity.Position - familiar.Position):Length()
            if distfromTarget > FOLLOW_OWNER_DIST then
                local dirToTarget = (familiar.SpawnerEntity.Position - familiar.Position)
        
                familiar.Velocity = (familiar.Velocity * .95) + dirToTarget:Resized(FOLLOWSPEED)
            else
                familiar.Velocity = familiar.Velocity * .9
            end
            return
        elseif not familiar.SpawnerEntity or (familiar.SpawnerEntity.HitPoints <= 0) then
            familiar.Velocity = familiar.Velocity * .9
        end

    end
    
end

function MiniDeadBird:RemoveOnOwnerDeath(familiar)
    if not familiar.SpawnerEntity or (not familiar.SpawnerEntity:Exists() or familiar.SpawnerEntity:IsDead()) then
        familiar:Remove()
    end
end

function MiniDeadBird:FaceRightDirection(familiar)
    if familiar.Velocity.X > 0 then
        familiar.SpriteScale = Vector(-1, 1)
    else
        familiar.SpriteScale = Vector(1, 1)
    end
end

return MiniDeadBird