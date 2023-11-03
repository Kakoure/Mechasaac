local MechUtil = require("mechasaac_scripts.common")
local Missile = {}


--Callback Funcs--
function Missile:PostBombInitMechMissile(bomb)
    Missile:SetupBombParams(bomb)
end

function Missile:PostBombUpdateMechMissile(bomb)

   Missile:SetupFirstFrameParams(bomb)
   Missile:RotateTowardsDir(bomb)
   Missile:AccelerateTowardsTarget(bomb)
   Missile:ExhaustFX(bomb)
   Missile:ExplodeOnWalls(bomb)
end

function Missile:PreBombCollisionMechMissile(bomb, collider, low)
    local retVal = Missile:HandleCollision(bomb, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function Missile:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    
end

function Missile:PostNewRoom()
   
end

--Item Funcs--
function Missile:SetupBombParams(bomb)
    bomb:SetExplosionCountdown(120)
    bomb.SpriteOffset = Vector(0, -10)
    bomb.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
end

function Missile:ExplodeOldMissiles(bomb)
    if bomb.FrameCount < 120 then
        return nil
    end
    Missile:ExplodeMissile(bomb)
end

function Missile:SetupFirstFrameParams(bomb)
    if bomb.FrameCount > 1 then
        return nil
    end
    --cleanup bombs on room change
    if(bomb:GetData().Mechasaac_MechaMissileTarget == nil) then
        bomb:Remove()
    end
end

function Missile:RotateTowardsDir(bomb) 
    local dir = bomb.Velocity:GetAngleDegrees()
    bomb:GetSprite().Rotation = dir
end

function Missile:AccelerateTowardsTarget(bomb)
    local target = bomb:GetData().Mechasaac_MechaMissileTarget
    local toTargetVect
    if target ~= nil and target:Exists() == true and target:IsVulnerableEnemy() then
        toTargetVect = (target.Position - bomb.Position):Normalized()
        bomb:GetData().Mechasaac_MechaMissileLastSeenPos = target.Position
        bomb:GetData().Mechasaac_MechaMissileReachedTarget = false
    elseif bomb:GetData().Mechasaac_MechaMissileReachedTarget == false then
        local toTargetVectRaw = (bomb:GetData().Mechasaac_MechaMissileLastSeenPos - bomb.Position)
        toTargetVect = (toTargetVectRaw):Normalized()
        if(toTargetVectRaw:LengthSquared() < 500) then
            bomb:GetData().Mechasaac_MechaMissileReachedTarget = true
        end
    else
        toTargetVect = bomb.Velocity:Normalized()
    end
    bomb.Velocity = bomb.Velocity + (toTargetVect * 2)
end

function Missile:ExhaustFX(bomb)
    if(bomb.FrameCount >= 10 and math.fmod(bomb.FrameCount, 2) == 0) then
        local cloud = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DARK_BALL_SMOKE_PARTICLE, -1, bomb.Position + Vector(0, -10), Vector(0, 0), bomb):ToEffect()
        cloud.Timeout = 30
    end
end

function Missile:ExplodeOnWalls(bomb) 
    if  bomb.FrameCount <= 15 or bomb:GetData().Mechasaac_MechaMissileReachedTarget == false then
        return nil
    end
    if bomb:CollidesWithGrid() then
        Missile:ExplodeMissile(bomb)
    end
end

function Missile:HandleCollision(bomb, collider, low)
    --ignore non enemy colisions
    if not collider:IsVulnerableEnemy() then
        return true
    else
        --explode on contact
        Missile:ExplodeMissile(bomb)
    end

end

function Missile:ExplodeMissile(bomb, targetPos) 
    bomb:SetExplosionCountdown(0)
    --targetPos = targetPos or bomb.Position
    --Game():BombExplosionEffects(targetPos, bomb.ExplosionDamage, bomb.Flags, Color.Default, bomb.SpawnerEntity, bomb.RadiusMultiplier, true, false, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_CLONES)
    --bomb:Remove()
end


return Missile