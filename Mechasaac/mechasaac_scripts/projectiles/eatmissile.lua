local MechUtil = require("mechasaac_scripts.common")
local EATMissile = {}


--Callback Funcs--
function EATMissile:PostBombInitEATMissile(bomb)
    EATMissile:SetupBombParams(bomb)
end

function EATMissile:PostBombUpdateEATMissile(bomb)

   EATMissile:SetupFirstFrameParams(bomb)
   EATMissile:RotateTowardsDir(bomb)
   EATMissile:ExhaustFX(bomb)
   EATMissile:ExplodeOnWalls(bomb)
end

function EATMissile:PreBombCollisionEATMissile(bomb, collider, low)
    local retVal = EATMissile:HandleCollision(bomb, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function EATMissile:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    
end

function EATMissile:PostNewRoom()
    EATMissile:RemoveMissiles()
end

--Item Funcs--
function EATMissile:SetupBombParams(bomb)
    bomb:SetExplosionCountdown(120)
    bomb.SpriteOffset = Vector(0, -10)
    bomb.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_NOPITS
end

function EATMissile:ExplodeOldMissiles(bomb)
    if bomb.FrameCount < 120 then
        return nil
    end
    EATMissile:ExplodeMissile(bomb)
end

function EATMissile:SetupFirstFrameParams(bomb)
    if bomb.FrameCount > 1 then
        return nil
    end
end

function EATMissile:RemoveMissiles()
    local bombs = Isaac.FindByType(EntityType.ENTITY_BOMB, MechUtil.BombVariants.EAT_MISSILE)
    for index, value in ipairs(bombs) do
        value:Remove()
    end
end

function EATMissile:RotateTowardsDir(bomb) 
    local dir = bomb.Velocity:GetAngleDegrees()
    bomb:GetSprite().Rotation = dir
end

function EATMissile:ExhaustFX(bomb)
    if(bomb.FrameCount >= 10 and math.fmod(bomb.FrameCount, 2) == 0) then
        local glitched = bomb:GetData().Mechasaac_MechaMissileGlitched
        local rng = bomb:GetDropRNG()
        if glitched then
            local cloud = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MECHA_MISSILE_GTRAIL, 0, bomb.Position + Vector(rng:RandomFloat() * 5, rng:RandomFloat() * 5), -bomb.Velocity:Normalized() + Vector(rng:RandomFloat() * 2, rng:RandomFloat() * 2), nil):ToEffect()
            cloud:SetTimeout(15)
            local size = rng:RandomFloat() * .5 + .25
            cloud.SpriteScale = Vector(size, size)
        else
            local cloud = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DARK_BALL_SMOKE_PARTICLE, -1, bomb.Position + Vector(0, -10), Vector.Zero, bomb):ToEffect()
            cloud.Timeout = 30
        end
    end
end

function EATMissile:ExplodeOnWalls(bomb) 
    if bomb:CollidesWithGrid() then
        EATMissile:ExplodeMissile(bomb)
    end
end

function EATMissile:HandleCollision(bomb, collider, low)
    --ignore non enemy colisions
    if not collider:IsVulnerableEnemy() then
        return true
    else
        --explode on contact
        EATMissile:ExplodeMissile(bomb)
    end

end

function EATMissile:ExplodeMissile(bomb, targetPos) 
    --bomb:SetExplosionCountdown(0)
    targetPos = targetPos or bomb.Position

    --Game():BombExplosionEffects(targetPos, bomb.ExplosionDamage, bomb.Flags, Color.Default, bomb.SpawnerEntity, bomb.RadiusMultiplier, true, false, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_CLONES)
    Game():BombExplosionEffects(bomb.Position, bomb.ExplosionDamage, bomb.Flags, Color.Default, bomb.SpawnerEntity, bomb.RadiusMultiplier, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)


    --ghost bomb synergy
    if bomb.Flags & TearFlags.TEAR_GHOST_BOMB == TearFlags.TEAR_GHOST_BOMB then
        local ghost = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.PURGATORY, 1, bomb.Position, Vector.Zero, bomb.SpawnerEntity)
    end

    --Scatter synergy
    if bomb.Flags & TearFlags.TEAR_SCATTER_BOMB == TearFlags.TEAR_SCATTER_BOMB then
        local player = nil
        if bomb.SpawnerEntity ~= nil then
            player = bomb.SpawnerEntity:ToPlayer()
        end       
        if player == nil and bomb.SpawnerEntity ~= nil and bomb.SpawnerEntity.SpawnerEntity ~= nil then
            player = bomb.SpawnerEntity.SpawnerEntity:ToPlayer()
        end
        if player ~= nil then
            --scatter missiles
            local numScatter = bomb:GetDropRNG():RandomInt(2, 4)

            for i=1,numScatter do
                local missile = Isaac.Spawn(EntityType.ENTITY_BOMB, BombVariant.BOMB_SMALL, BombSubType.BOMB_NORMAL, bomb.Position, Vector.Zero, bomb.SpawnerEntity)
                local newBomb = missile:ToBomb()
                local missileToEntityVect = (targetPos - missile.Position):Normalized()
                missileToEntityVect = missileToEntityVect:Rotated((bomb:GetDropRNG():RandomFloat() * 90) + 135)
                missile.Velocity = missileToEntityVect * 15
                missile.Position = missile.Position + missileToEntityVect * 5
                missile:GetData().Mechasaac_MechaMissileTarget = bomb:GetData().Mechasaac_MechaMissileTarget
                bomb.Flags = bomb.Flags & ~TearFlags.TEAR_SCATTER_BOMB
                bomb.RadiusMultiplier = bomb.RadiusMultiplier / 2
                bomb.ExplosionDamage = bomb.ExplosionDamage / 10
            end
            
        end
            
    end

    bomb:Remove()
 
end

function EATMissile:GlitchExplosionEffect(bomb, expPos)
    expPos = expPos or bomb.Position
    --Convert nearby non boss enemies into cards, do dmg to bosses
    local nearbyEntities = Isaac.FindInRadius(expPos, bomb.RadiusMultiplier * 1.5 * MechUtil.GRID_TILE_SIZE, EntityPartition.ENEMY)
    for _, e in pairs(nearbyEntities) do
        local enemy = e:ToNPC()
        if enemy == nil or not enemy:Exists() or not enemy:IsActiveEnemy() then
            
        elseif enemy:IsBoss() then
            enemy:TakeDamage(bomb.ExplosionDamage * 3, DamageFlag.DAMAGE_SPAWN_CARD, EntityRef(bomb), 30)
        else
            local cardType = Game():GetItemPool():GetCard(enemy:GetDropRNG():Next(), true, false, false)
            local card = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TAROTCARD, cardType, enemy.Position, Vector.Zero, bomb)
            card:ToPickup():AppearFast()
            enemy:Remove()
        end


    end

end

function EATMissile:InitFromPlayer(bomb, player)
    EATMissile:RotateTowardsDir(bomb)
    bomb.Flags = player:GetBombFlags()

    bomb.RadiusMultiplier = 1
    bomb.ExplosionDamage = 200


    if player:HasCollectible(CollectibleType.COLLECTIBLE_MR_MEGA) then
        bomb.RadiusMultiplier = bomb.RadiusMultiplier * 1.5
        bomb.ExplosionDamage = bomb.ExplosionDamage * 1.5
    end
    
end


return EATMissile