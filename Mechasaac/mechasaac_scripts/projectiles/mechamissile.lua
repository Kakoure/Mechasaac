local MechUtil = require("mechasaac_scripts.common")
local Missile = {}


--Callback Funcs--
function Missile:PostBombInitMechMissile(bomb)
    Missile:SetupBombParams(bomb)
end

function Missile:PostBombUpdateMechMissile(bomb)

   Missile:SetupFirstFrameParams(bomb)
   Missile:ValidateTarget(bomb)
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

function Missile:ValidateTarget(bomb)
    local target = bomb:GetData().Mechasaac_MechaMissileTarget
    if  bomb:GetData().Mechasaac_MechaMissileNoTargets then
        return
    end

    if target == nil or target:IsDead() or target:HasMortalDamage() or not target:Exists() or not target:IsVulnerableEnemy() then
        --see if can target next nearest enemy
        local nearbyEnemies = Isaac.FindInRadius(bomb.Position, 10000, EntityPartition.ENEMY)
        local hitTarget = nil
        local closestLen = nil
        for k, v in pairs(nearbyEnemies) do 
            if not v:Exists() or v:IsDead() or v:HasMortalDamage() or not v:IsVulnerableEnemy() or v.Type == EntityType.ENTITY_FIREPLACE or (v.SpawnerEntity ~= nil and v.SpawnerEntity:ToPlayer() ~= nil) or v:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then
                --not valid target
                print("invalid")
            else
                if not closestLen or (v.Position - bomb.Position):LengthSquared() < closestLen then
                    closestLen = (v.Position - bomb.Position):LengthSquared()
                    hitTarget = v
                end
            end
        end
        if hitTarget == nil then
            --Don't try to find targets if none left
            bomb:GetData().Mechasaac_MechaMissileNoTargets = true
        end
        bomb:GetData().Mechasaac_MechaMissileTarget = hitTarget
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
        local cloud = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DARK_BALL_SMOKE_PARTICLE, -1, bomb.Position + Vector(0, -10), Vector.Zero, bomb):ToEffect()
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
    --bomb:SetExplosionCountdown(0)
    targetPos = targetPos or bomb.Position
    Game():BombExplosionEffects(targetPos, bomb.ExplosionDamage, bomb.Flags, Color.Default, bomb.SpawnerEntity, bomb.RadiusMultiplier, true, false, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_CLONES)
    bomb:Remove()
end

function Missile:InitPlayerLvl(bomb, player, level)
    local sprite = bomb:GetSprite()
    local missileAnmPath = MechUtil.AnmPaths.MECHA_MISSILEBASE .. level .. ".anm2"
    sprite:Load(missileAnmPath, true)
    if(level < 2) then
        SFXManager():Play(SoundEffect.SOUND_ROCKET_LAUNCH_TINY)
    else
        SFXManager():Play(SoundEffect.SOUND_ROCKET_LAUNCH_SHORT)
    end

    if level <= -1 then
        bomb.RadiusMultiplier = .2
        bomb.ExplosionDamage = player.Damage * 1.5
    elseif level <= 0 then
        bomb.RadiusMultiplier = .3
        bomb.ExplosionDamage = player.Damage * 3
    elseif level == 1 then
        bomb.RadiusMultiplier = .5
        bomb.ExplosionDamage = player.Damage * 5
    elseif level == 2 then
        bomb.RadiusMultiplier = .7
        bomb.ExplosionDamage = player.Damage * 7
    elseif level >= 3 then
        bomb.RadiusMultiplier = 1
        bomb.ExplosionDamage = player.Damage * 10
    end
    bomb.Flags = player:GetBombFlags()
end

return Missile