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

   if bomb:GetExplosionCountdown() <= 1 then
    Missile:ExplodeMissile(bomb, bomb.Position)
   end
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
    bomb.EntityCollisionClass = EntityCollisionClass.ENTCOLL_ENEMIES
    if bomb.SpawnerEntity and bomb.SpawnerEntity:ToPlayer() then
        local player = bomb.SpawnerEntity:ToPlayer()
        if player:HasCollectible(MechUtil.Items.EXPLOSIVECELL) then
            local chance = .15 + .05 * player.Luck
            local outcome = player:GetCollectibleRNG(MechUtil.Items.EXPLOSIVECELL):RandomFloat()
            if outcome <= chance then
                bomb:GetData().Mechasaac_ExplosiveCell = true
            end
           
        end
    end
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
    local data = bomb:GetData()
    --cleanup bombs on room change
    if(data.Mechasaac_MechaMissileTarget == nil) then
        bomb:Remove()
    end
    local glitched = data.Mechasaac_MechaMissileGlitched
    if glitched then
        bomb.SpriteScale = Vector(.5, .5)
    end
    
end

function Missile:ValidateTarget(bomb)
    local data = bomb:GetData()
    local target = data.Mechasaac_MechaMissileTarget
    if data.Mechasaac_MechaMissileNoTargets then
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
            else
                if not closestLen or (v.Position - bomb.Position):LengthSquared() < closestLen then
                    closestLen = (v.Position - bomb.Position):LengthSquared()
                    hitTarget = v
                end
            end
        end
        if hitTarget == nil then
            --Don't try to find targets if none left
            data.Mechasaac_MechaMissileNoTargets = true
        end
        data.Mechasaac_MechaMissileTarget = hitTarget
    end
end

function Missile:RotateTowardsDir(bomb) 
    if not bomb:GetData().Mechasaac_MechaMissileGlitched then
        local dir = bomb.Velocity:GetAngleDegrees()
        bomb:GetSprite().Rotation = dir
    end
end

function Missile:AccelerateTowardsTarget(bomb)
    local data = bomb:GetData()
    local target = data.Mechasaac_MechaMissileTarget
    local toTargetVect
    if target ~= nil and target:Exists() == true and target:IsVulnerableEnemy() then
        toTargetVect = (target.Position - bomb.Position):Normalized()
        data.Mechasaac_MechaMissileLastSeenPos = target.Position
        data.Mechasaac_MechaMissileReachedTarget = false
    elseif data.Mechasaac_MechaMissileReachedTarget == false then
        local toTargetVectRaw = (data.Mechasaac_MechaMissileLastSeenPos - bomb.Position)
        toTargetVect = (toTargetVectRaw):Normalized()
        if(toTargetVectRaw:LengthSquared() < 500) then
            data.Mechasaac_MechaMissileReachedTarget = true
        end
    else
        toTargetVect = bomb.Velocity:Normalized()
    end
    local homeMult = 2
    if bomb.Flags & TearFlags.TEAR_HOMING == TearFlags.TEAR_HOMING then
        homeMult = 4
    end
    bomb.Velocity = bomb.Velocity + (toTargetVect * homeMult)
    if target == nil and bomb.Velocity:LengthSquared() < 64 then
        if bomb.Velocity:LengthSquared() < 1 then
            bomb.Velocity = bomb.Velocity:Resized(1)
        end
        bomb.Velocity = bomb.Velocity * 1.2
    end
end

function Missile:ExhaustFX(bomb)
    if(bomb.FrameCount >= 10 and math.fmod(bomb.FrameCount, 2) == 0) then
        local bombData = bomb:GetData()
        local glitched = bombData.Mechasaac_MechaMissileGlitched
        local implosion = bombData.Mechasaac_MechaMissileImplosionLvl and bombData.Mechasaac_MechaMissileImplosionLvl > 0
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

        if implosion then
            Game():SpawnParticles(bomb.Position + Vector(0, -20), EffectVariant.EMBER_PARTICLE, rng:RandomInt(1, 5), rng:RandomFloat() * 5,  Color(1, 1, 1, 1, 0, 1, 1), 100000, 0)
        end
    end
end

function Missile:ExplodeOnWalls(bomb) 
    if  bomb.FrameCount <= 15 or bomb:GetData().Mechasaac_MechaMissileReachedTarget == false then
        return nil
    end
    if bomb:CollidesWithGrid() and bomb.FrameCount > 5 then
        Missile:ExplodeMissile(bomb)
    end
end

function Missile:HandleCollision(bomb, collider, low)
    --ignore non enemy colisions
    if not collider:IsVulnerableEnemy() or collider:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY == EntityFlag.FLAG_FRIENDLY then
        return true
    else
        --explode on contact
        if bomb.FrameCount > 5 then
            Missile:ExplodeMissile(bomb, collider.Position)
        end
    end

end

function Missile:ExplodeMissile(bomb, targetPos) 
    --bomb:SetExplosionCountdown(0)
    targetPos = targetPos or bomb.Position
    local data = bomb:GetData()
    local glitched = data.Mechasaac_MechaMissileGlitched
    local player = nil
    if bomb.SpawnerEntity ~= nil then
        player = bomb.SpawnerEntity:ToPlayer()
    end
    if player == nil and bomb.SpawnerEntity and bomb.SpawnerEntity:ToFamiliar()  then
        player = bomb.SpawnerEntity:ToFamiliar().Player
    end
    if glitched then
        local missleExp = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MECHA_MISSILE_GEXP, 0, targetPos, Vector.Zero, bomb)
        SFXManager():Play(MechUtil.SFX.INSCRYPTGLITCH, 3)
        missleExp.SpriteScale = Vector.One * bomb.RadiusMultiplier * 2
        Missile:GlitchExplosionEffect(bomb, targetPos)
        bomb:Remove()
    else
        --Don't harm players
        local playerList = MechUtil.Funcs:GetPlayerList()
        for i = 0, #playerList do
            local player = playerList[i]
            local dist = (player.Position - bomb.Position):Length()
            if dist < 100 * bomb.RadiusMultiplier and player:GetDamageCooldown() <= 0 then
                player:SetMinDamageCooldown(1)
            end
        end

        --Game():BombExplosionEffects(targetPos, bomb.ExplosionDamage, bomb.Flags, Color.Default, bomb.SpawnerEntity, bomb.RadiusMultiplier, true, false, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_CLONES)
        Game():BombExplosionEffects(bomb.Position, bomb.ExplosionDamage, bomb.Flags, Color.Default, player, bomb.RadiusMultiplier, true, false, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_CLONES)

        --ghost bomb synergy
        if bomb.Flags & TearFlags.TEAR_GHOST_BOMB == TearFlags.TEAR_GHOST_BOMB then
            local ghost = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.PURGATORY, 1, bomb.Position, Vector.Zero, player)
        end

        --Scatter synergy
        if bomb.Flags & TearFlags.TEAR_SCATTER_BOMB == TearFlags.TEAR_SCATTER_BOMB then
            if player == nil and bomb.SpawnerEntity ~= nil and bomb.SpawnerEntity.SpawnerEntity ~= nil then
                player = bomb.SpawnerEntity.SpawnerEntity:ToPlayer()
            end
            if player ~= nil then
                --scatter missiles
                local numScatter = bomb:GetDropRNG():RandomInt(2, 4)

                for i=1,numScatter do
                    local missile = Isaac.Spawn(EntityType.ENTITY_BOMB, MechUtil.EntityVariants.MECHA_MISSILE, BombSubType.BOMB_NORMAL, bomb.Position, Vector.Zero, player)
                    local newBomb = missile:ToBomb()
                    Missile:InitScatterMissile(newBomb, bomb)  
                    local missileToEntityVect = (targetPos - missile.Position):Normalized()
                    missileToEntityVect = missileToEntityVect:Rotated((bomb:GetDropRNG():RandomFloat() * 90) + 135)
                    missile.Velocity = missileToEntityVect * 15
                    missile.Position = missile.Position + missileToEntityVect * 5
                    missile:GetData().Mechasaac_MechaMissileTarget = data.Mechasaac_MechaMissileTarget
                end
               
            end
            
        end

        bomb:Remove()
    end

    if data.Mechasaac_MechaMissileImplosionLvl and data.Mechasaac_MechaMissileImplosionLvl >=1 then
        --Check for nearby black holes
        local timeOutBonus = 15
        if data.Mechasaac_MechaMissileLvl then
            timeOutBonus = timeOutBonus + data.Mechasaac_MechaMissileLvl * 15
        end
        local blackHoles = Isaac.FindByType(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.IMPLOSION_BLACK_HOLE)
        local nearbyHole = nil
        if blackHoles then
            for key, value in pairs(blackHoles) do
                if (value.Position - targetPos):Length() < 120 and value:GetSprite():GetAnimation() ~= "Fading" then
                    nearbyHole = value:ToEffect()
                    break
                end
            end
        end
        if nearbyHole then
            nearbyHole.Timeout = nearbyHole.Timeout + timeOutBonus
            if data.Mechasaac_MechaMissileImplosionLvl >= 2 then
                local holeData = nearbyHole:GetData()
                holeData.Mechasaac_ImplosionDmg = holeData.Mechasaac_ImplosionDmg + (bomb.ExplosionDamage * .1)
                holeData.Mechasaac_ImplosionAbsorbed = holeData.Mechasaac_ImplosionAbsorbed + 1
            end
        else
            local blackHole = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.IMPLOSION_BLACK_HOLE, 0, bomb.Position, Vector.Zero, player):ToEffect()
            blackHole.Timeout = blackHole.Timeout + timeOutBonus
        end
    end
 
end

function Missile:GlitchExplosionEffect(bomb, expPos)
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

function Missile:InitPlayerLvl(bomb, player, level, dmgOverride, dmgMult)
    dmgMult = dmgMult or 1
    local bombData = bomb:GetData()
    local sprite = bomb:GetSprite()
    local missileAnmPath = MechUtil.AnmPaths.MECHA_MISSILEBASE .. level .. ".anm2"
    local glitched = bombData.Mechasaac_MechaMissileGlitched
    local implosionLvl = bombData.Mechasaac_MechaMissileImplosionLvl
    bombData.Mechasaac_MechaMissileLvl = level
    if glitched then
        missileAnmPath = MechUtil.AnmPaths.MECHA_MISSILEBASE .. "Glitched" .. ".anm2"
        sprite:Load(missileAnmPath, true)
        SFXManager():Play(MechUtil.SFX.INSCRYPTGLITCHFIRE, 2)
    else
        sprite:Load(missileAnmPath, true)
        if(level < 2) then
            SFXManager():Play(SoundEffect.SOUND_ROCKET_LAUNCH_TINY)
        else
            SFXManager():Play(SoundEffect.SOUND_ROCKET_LAUNCH_SHORT)
        end
        if implosionLvl and implosionLvl >= 1 then
            sprite:ReplaceSpritesheet(0, MechUtil.ImagePaths.MISSILEIMPLOSIONSKIN)
            sprite:ReplaceSpritesheet(1, MechUtil.ImagePaths.MISSILEIMPLOSIONSKIN_EXHAUST, true)
        end
    end

    if player then
        bomb.Flags = player:GetBombFlags()

        if level <= -1 then
            bomb.RadiusMultiplier = .2
            bomb.ExplosionDamage = player.Damage * .5
        elseif level <= 0 then
            bomb.RadiusMultiplier = .3
            bomb.ExplosionDamage = player.Damage * 1
        elseif level == 1 then
            bomb.RadiusMultiplier = .5
            bomb.ExplosionDamage = player.Damage * 1.5
        elseif level == 2 then
            bomb.RadiusMultiplier = .7
            bomb.ExplosionDamage = player.Damage * 2
        elseif level >= 3 then
            bomb.RadiusMultiplier = 1
            bomb.ExplosionDamage = player.Damage * 3
        end
    end

    if dmgOverride then
        bomb.ExplosionDamage = dmgOverride
    end

    if player and player:HasCollectible(CollectibleType.COLLECTIBLE_MR_MEGA) then
        bomb.RadiusMultiplier = bomb.RadiusMultiplier * 1.5
        bomb.ExplosionDamage = bomb.ExplosionDamage * 1.5
    end
    
    bomb.ExplosionDamage =  bomb.ExplosionDamage * dmgMult

end

function Missile:InitScatterMissile(bomb, spawnerBomb)
    local sprite = bomb:GetSprite()
    local missileAnmPath = MechUtil.AnmPaths.MECHA_MISSILEBASE .. -1 .. ".anm2"
    local bombData = bomb:GetData()
    bombData.Mechasaac_MechaMissileGlitched = spawnerBomb:GetData().Mechasaac_MechaMissileGlitched
    local glitched = bombData.Mechasaac_MechaMissileGlitched
    if glitched then
        missileAnmPath = MechUtil.AnmPaths.MECHA_MISSILEBASE .. "Glitched" .. ".anm2"
        sprite:Load(missileAnmPath, true)
        --SFXManager():Play(MechUtil.SFX.INSCRYPTGLITCHFIRE, 2)
    else
        sprite:Load(missileAnmPath, true)
        --SFXManager():Play(SoundEffect.SOUND_ROCKET_LAUNCH_TINY)
    end

    bomb.Flags = spawnerBomb.Flags & ~TearFlags.TEAR_SCATTER_BOMB

    bomb.RadiusMultiplier = spawnerBomb.RadiusMultiplier / 2
    bomb.ExplosionDamage = spawnerBomb.ExplosionDamage / 4

end

return Missile