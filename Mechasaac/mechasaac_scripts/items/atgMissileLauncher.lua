local MechUtil = require("mechasaac_scripts.common")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")
local Item = {}


local checkMissileThisFrame = {}
local lastMissileFiredFrame = {} 

--Callback Funcs--
function Item:PostPlayerUpdate(player, playerDataId)
    Item:ResetVars(playerDataId)
end


function Item:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    Item:CheckSpawnMissileOnDmg(entity, amount, damageFlags, source, countdownframes)
end

function Item:PostLaserCollision(laser, collider)
    Item:CheckSpawnMissileFromLaser(laser, collider)
end

--Item Funcs--
function Item:ResetVars(playerDataId)
    checkMissileThisFrame[playerDataId] = nil
end

function Item:CheckSpawnMissileOnDmg(entity, amount, damageFlags, source, countdownframes)
    --Checks if homing missile should spawn on hit
    if not entity:IsVulnerableEnemy() or source == nil or source.Entity == nil or source.Entity:ToFamiliar() ~= nil or damageFlags & DamageFlag.DAMAGE_CLONES == DamageFlag.DAMAGE_CLONES then
        return nil
    end
    local player = source.Entity:ToPlayer()
    if player == nil then
        local sourceEntity = source.Entity.SpawnerEntity
        if sourceEntity ~= nil then
            player = sourceEntity:ToPlayer()
            if player == nil then
                return nil
            end
        else
            return nil
        end
       

    end

    --bombs cant spawn more bombs
    if source.Entity:ToBomb() ~= nil or (source.Entity.SpawnerEntity ~= nil and source.Entity.SpawnerEntity:ToBomb() ~= nil) then
        return nil
    end

    --Try to make is so only big lasers directly from player trigger bombs
    if damageFlags & DamageFlag.DAMAGE_LASER == DamageFlag.DAMAGE_LASER then
        return nil
    end

    Item:MissileSpawnCheck(player, entity, amount)
end

--Make sure only lasers directly from player spawn lasers to prevent brimstone bomb/other shenanegains
function Item:CheckSpawnMissileFromLaser(laser, collider)
    if not collider:IsVulnerableEnemy() then
        return nil
    end

    if not laser.SpawnerEntity then
        return nil
    end

    local player = laser.SpawnerEntity:ToPlayer()
    if not player or not player:HasCollectible(MechUtil.Items.ATGMISSILES) then
        return nil
    end

    if laser.Parent == nil or GetPtrHash(laser.Parent) ~= GetPtrHash(player) then
        return nil
    end

    Item:MissileSpawnCheck(player, collider, laser.CollisionDamage)
end

function Item:MissileSpawnCheck(player, entity, dmg)
    if player == nil or not player:HasCollectible(MechUtil.Items.ATGMISSILES)  then
        return nil
    end

    local playerDataId = MechUtil.Funcs:GetPlayerID(player)

    if checkMissileThisFrame[playerDataId] == true then
        return nil
    end
    
    --Had to add this flag or sad bombs/bomber boy boms/bomb items in general wouldnt stop spawning missiles
    checkMissileThisFrame[MechUtil.Funcs:GetPlayerID(player)] = true
   
    --Spawn the missile
    if player:GetCollectibleRNG(MechUtil.Items.ATGMISSILES):RandomFloat() <= Item:GetMissileChance(player) then
        local missile = Isaac.Spawn(EntityType.ENTITY_BOMB, MechUtil.EntityVariants.MECHA_MISSILE, BombSubType.BOMB_NORMAL, player.Position, Vector.Zero, player)
       
        local missileType = 1
        local bomb = missile:ToBomb()
        --Set some missile data
        lastMissileFiredFrame[playerDataId] = Game():GetFrameCount()
        
        local missileData = missile:GetData()
        missileData.Mechasaac_MechMissileLevel = missileType
        missileData.Mechasaac_MechaMissileTarget = entity
        local missileToEntityVect = (entity.Position - missile.Position):Normalized()
        missileToEntityVect = missileToEntityVect:Rotated((player:GetCollectibleRNG(MechUtil.Items.ATGMISSILES):RandomFloat() * 90) + 135)
        missile.Velocity = missileToEntityVect * 15

        MechMissile:InitPlayerLvl(bomb, player, missileType, dmg * 3)

    end
end

function Item:GetMissileChance(player)
    local baseChance = 0

    local denom = 10 - (math.min(player.Luck, 20) / 3)
    if denom <= 0 then
        baseChance = 1
    else
        baseChance = player:GetCollectibleNum(MechUtil.Items.ATGMISSILES) / denom
    end

    --Chance decays immediately after firing missile
    local DECAY_DURATION = 30
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if lastMissileFiredFrame[playerDataId] == nil then
        lastMissileFiredFrame[playerDataId] = Game():GetFrameCount()
    end

    local timeSinceFire = Game():GetFrameCount() - lastMissileFiredFrame[playerDataId]
    local decayMult = MechUtil.Funcs:Clamp((timeSinceFire / DECAY_DURATION), 0, 1)

    local finalChance = baseChance * decayMult
    return finalChance
end

return Item
