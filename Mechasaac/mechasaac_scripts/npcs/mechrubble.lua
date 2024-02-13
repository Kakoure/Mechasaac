local MechUtil = require("mechasaac_scripts.common")
local Rubble = {}

local implosionBlackHole = {}

--Callback Funcs--
function Rubble:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    local retVal = Rubble:DmgImmunityDuringExplodeAnim(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function Rubble:PreNPCUpdateRubble(npc)
    Rubble:HandleAnimationEvents(npc)
end

function Rubble:NPCUpdateRubble(npc)
    Rubble:AdjustSize(npc)
end
--Entity Funcs--
function Rubble:DmgImmunityDuringExplodeAnim(entity, amount, damageFlags, source, countdownframes)
    if entity.Type == MechUtil.EntityTypes.MECHA_RUBBLE and entity.Variant == MechUtil.EntityVariants.MECHA_RUBBLE then
        local sprite = entity:GetSprite()
        if not sprite:IsPlaying("Idle") then
            return false
        end
    end
end

function Rubble:AdjustSize(npc)
    local data = npc:GetData()
    if data.Mechasaac_RubbleSize ~= nil then
        if data.Mechasaac_RubbleSize ~=  npc.SpriteScale then
            --print(npc:GetSprite().Scale)
            --print(npc.SpriteScale)
            npc.SpriteScale = data.Mechasaac_RubbleSize
            --npc:SetSize(data.Mechasaac_RubbleSize.X, Vector(1, 1), 24)
            npc:GetSprite().Scale = data.Mechasaac_RubbleSize
           
        end 
    end

end

function Rubble:HandleAnimationEvents(npc)
    if npc.Type == MechUtil.EntityTypes.MECHA_RUBBLE and npc.Variant == MechUtil.EntityVariants.MECHA_RUBBLE then
        local sprite = npc:GetSprite()
        if sprite:IsEventTriggered("DeathTicking") then
            SFXManager():Play(SoundEffect.SOUND_WAR_BOMB_TICK, 1.5)
        end

        if sprite:IsFinished("MechaDeath") then
            Rubble:BlowUp(npc)
            sprite:Play("Blew", true)
        end

        if sprite:IsFinished("Blew") then
            sprite:Play("Idle", true)
            npc.MaxHitPoints = 25
            npc.HitPoints = 25
        end

    end
end

function Rubble:BlowUp(npc)
    local player = npc.SpawnerEntity:ToPlayer()
    if player ~= nil then
        local destructSizeMult = math.max(1, player.SpriteScale:Length())
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        if player:GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) <= 0 then
            Game():BombExplosionEffects(npc.Position, 50, TearFlags.TEAR_NORMAL, nil, player, .8 * destructSizeMult, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
        elseif player:GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) <= 2 then
            Game():BombExplosionEffects(npc.Position, 100, player.TearFlags, nil, player, 1 * destructSizeMult, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
        elseif player:GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) == 3 then
            Game():BombExplosionEffects(npc.Position, 150, player.TearFlags, nil, player, 1.5 * destructSizeMult, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
        elseif player:GetCollectibleNum(MechUtil.Items.SELFDESTRUCTMODULE) >= 4 then
            Game():BombExplosionEffects(npc.Position, 150, player.TearFlags, nil, player, 1.5 * destructSizeMult, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
            Game():GetRoom():MamaMegaExplosion(player.Position)
        end
        Isaac.RunCallback(MechUtil.Callbacks.POST_MECH_SELF_DESTRUCT, player)

        
        if player:GetCollectibleNum(MechUtil.Items.IMPLOSIONMODULE) >= 1 then
            implosionBlackHole[playerDataId] = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLACK_HOLE, 0, player.Position, Vector.Zero, player)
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
        Game():BombExplosionEffects(npc.Position, 50, TearFlags.TEAR_NORMAL, nil, npc, .8, true, true, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
    end


end

return Rubble