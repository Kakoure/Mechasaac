local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local Rubble = {}

local implosionBlackHole = {}
local RUBBLEDMGCOOLDOWN = 5

--Callback Funcs--
function Rubble:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    local retVal = Rubble:DmgImmunityDuringExplodeAnim(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function Rubble:PrePickupCollisionRubble(pickup, collider, low, variant)
    local retVal = Rubble:DmgOnCollision(pickup, collider, low, variant)
    return retVal
end

function Rubble:PostPickupInitRubble(rubble)
    Rubble:SetVars(rubble)
end

function Rubble:PostPickupSelectionRubble(pickup, variant, subtype)
    Rubble:HideRubbleRoll(pickup, variant, subtype)
end

function Rubble:PostPickupUpdateRubble(rubble)
    Rubble:AdjustSize(rubble)
    Rubble:CheckForDmg(rubble)
    Rubble:HandleAnimationEvents(rubble)
    Rubble:CheckRubbleDeath(rubble)
end
--Entity Funcs--
function Rubble:HideRubbleRoll(pickup, variant, subtype)
    return {Variant=PickupVariant.PICKUP_LIL_BATTERY, Subtype=BatterySubType.BATTERY_MICRO}
end

function Rubble:CheckForDmg(rubble)
    local data = rubble:GetData()
    local nearby = Isaac.FindInRadius(rubble.Position, rubble.Size)
    for k, v in pairs(nearby) do
        if v.CollisionDamage > 0 and not rubble:GetSprite():IsPlaying("MechaDeath") and (data.Mechasaac_RubbleLastDmg == nil or Game():GetFrameCount() - data.Mechasaac_RubbleLastDmg >= RUBBLEDMGCOOLDOWN) then
            rubble.HitPoints = rubble.HitPoints - 1
            rubble:SetColor(Color(1, 0, 0, 1, 255, 0, 0), 1, 1, false, false)
            data.Mechasaac_RubbleLastDmg = Game():GetFrameCount()
            local player = v:ToPlayer()
            if player == nil and v.SpawnerEntity ~= nil then
                player = v.SpawnerEntity:ToPlayer()
            end
            if player ~= nil then
                Mechasaac:MiniDidDmg(player)
            end

        end

        if v.GridCollisionClass == EntityGridCollisionClass.GRIDCOLL_BULLET then
            if v:ToTear() ~= nil or v:ToProjectile() ~= nil then
                v:Die()
            end
        end
    end
end

function Rubble:DmgOnCollision(pickup, collider, low, variant)
    local data = pickup:GetData()
    if data.Mechasaac_RubbleLastDmg == nil or Game():GetFrameCount() - data.Mechasaac_RubbleLastDmg >= RUBBLEDMGCOOLDOWN then
        --Check for dmg
        if collider.CollisionDamage > 0 then
            pickup:TakeDamage(1, 0, EntityRef(collider), 10)
            data.Mechasaac_RubbleLastDmg = Game():GetFrameCount()
            if collider:ToTear() ~= nil or collider:ToProjectile() ~= nil then
                collider:Die()
            end
        end
    end
end

function Rubble:SetVars(rubble)
    local data = rubble:GetData()
    data.Mechasaac_RubbleSounded = false
    rubble.SplatColor = Color(0, 0, 0, 1)
    rubble:AddEntityFlags(EntityFlag.FLAG_NO_SPIKE_DAMAGE)
    rubble:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
end

function Rubble:AdjustSize(rubble)
    local data = rubble:GetData()
    if data.Mechasaac_RubbleSize ~= nil and data.Mechasaac_RubbleSize ~= rubble.SpriteScale then
        local playerSize = data.Mechasaac_RubbleSize
        rubble:SetSize(rubble.Size, playerSize, 24)
        rubble.SpriteScale = playerSize
    end
end

function Rubble:DmgImmunityDuringExplodeAnim(entity, amount, damageFlags, source, countdownframes)
    if entity.Type == MechUtil.EntityTypes.MECHA_RUBBLE and entity.Variant == MechUtil.EntityVariants.MECHA_RUBBLE then
        local sprite = entity:GetSprite()
        if not sprite:IsPlaying("Idle") then
            return false
        end
    end
end

function Rubble:HandleAnimationEvents(rubble)
    local data = rubble:GetData()
    if rubble.Type == MechUtil.EntityTypes.MECHA_RUBBLE and rubble.Variant == MechUtil.EntityVariants.MECHA_RUBBLE then
        local sprite = rubble:GetSprite()
        if sprite:IsPlaying("MechaDeath") and not data.Mechasaac_RubbleSounded then
            data.Mechasaac_RubbleSounded = true
            SFXManager():Play(SoundEffect.SOUND_WAR_BOMB_TICK, 1.5)
        end

        if sprite:IsFinished("MechaDeath") then
            Rubble:BlowUp(rubble)
            sprite:Play("Blew", true)
        end

        if sprite:IsFinished("Blew") then
            sprite:Play("Idle", true)
            rubble.MaxHitPoints = 10
            rubble.HitPoints = 10
        end

        if sprite:IsPlaying("Idle") and data.Mechasaac_FirstSpawn then
            data.Mechasaac_FirstSpawn = nil
            if data.Mechasaac_NoExplodeAnim ~= nil and data.Mechasaac_NoExplodeAnim == true then
                sprite:Play("Blew", true)
            else
                sprite:Play("MechaDeath", true)
            end
            if rubble.SpawnerEntity ~= nil and rubble.SpawnerEntity:ToPlayer() ~= nil and rubble.SpawnerEntity:ToPlayer():GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) >= 2 then
                rubble:AddMagnetized(EntityRef(rubble.SpawnerEntity), 60)
            end
        end

    end
end

function Rubble:BlowUp(rubble)
    local player = rubble.SpawnerEntity:ToPlayer()
    if player ~= nil then
        local destructSizeMult = math.max(1, player.SpriteScale:Length())
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        if player:GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) <= 0 then
            Game():BombExplosionEffects(rubble.Position, 50, TearFlags.TEAR_NORMAL, nil, player, .9 * destructSizeMult, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
        elseif player:GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) <= 2 then
            Game():BombExplosionEffects(rubble.Position, 100, player:GetBombFlags(), nil, player, 1 * destructSizeMult, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
        elseif player:GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) == 3 then
            Game():BombExplosionEffects(rubble.Position, 150, player:GetBombFlags(), nil, player, 1.2 * destructSizeMult, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
        elseif player:GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) >= 4 then
            Game():BombExplosionEffects(rubble.Position, 150, player:GetBombFlags(), nil, player, 1.2 * destructSizeMult, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
            Game():GetRoom():MamaMegaExplosion(rubble.Position)
        end
        Isaac.RunCallback(MechUtil.Callbacks.POST_MECH_SELF_DESTRUCT, player)

        
        if player:GetCollectibleNum(MechUtil.Items.IMPLOSIONMODULE) >= 1 then
            implosionBlackHole[playerDataId] = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLACK_HOLE, 0, rubble.Position, Vector.Zero, player)
            if player:GetCollectibleNum(MechUtil.Items.IMPLOSIONMODULE) == 1 then
                --End black hole early
                Isaac.CreateTimer(function() 
                        if implosionBlackHole[playerDataId]:Exists() then
                            implosionBlackHole[playerDataId]:ToEffect():SetTimeout(30)
                        end
                     end, 90, 1, false)
            else 
                --Tried to make it last longer not sure if its working tho
                Isaac.CreateTimer(function() 
                    if implosionBlackHole[playerDataId]:Exists() then
                        implosionBlackHole[playerDataId]:ToEffect():SetTimeout(120)
                    end
                 end, 120, 1, false)
            end 
        end
    else
        Game():BombExplosionEffects(rubble.Position, 50, TearFlags.TEAR_NORMAL, nil, rubble, .8, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
    end

end

function Rubble:CheckRubbleDeath(rubble)
    if rubble.HitPoints <= 0 then
        Mechasaac:CheckRubbleDeath(rubble)
        local rng = rubble:GetDropRNG()
        for i=0,3 do 
            local offset = rng:RandomVector()
            local offsetLen = rng:RandomFloat() * 3
            local velocity = rng:RandomVector()
            local velocityMag = rng:RandomFloat() * 2
            local rubbleDeathFX = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOP_PARTICLE, 0, rubble.Position + (offset * offsetLen), velocity * velocityMag, rubble)
            rubbleDeathFX:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.MECHRUBBLEGIBS, true)
        end
        SFXManager():Play(SoundEffect.SOUND_ROCK_CRUMBLE) 
        rubble:Remove()
    end
   
end

return Rubble