local MechUtil = require("mechasaac_scripts.common")
local MiniSwing = {}

local SWING_RADIUS = 20
--Callback Funcs--
function MiniSwing:PostEffectInitSwing(effect)
end

function MiniSwing:PostEffectUpdateSwing(effect)
    MiniSwing:HitThings(effect)
    MiniSwing:RemoveOnCompletion(effect)
end

function MiniSwing:PostEffectRenderSwing(effect)
end
--Effect Funcs--
function MiniSwing:HitThings(effect)
    local data = effect:GetData()
    local s = effect:GetSprite()
    local potentialTargets = Isaac.FindInRadius(effect.Position, SWING_RADIUS * effect.SpriteScale.X, EntityPartition.ENEMY)
    local frame = s:GetFrame()

    if frame > 7 then
        return
    end

    if not data.MiniSwingHitTable then
        data.MiniSwingHitTable = {}
    end

    for _, entity in ipairs(potentialTargets) do
        if ((entity:IsVulnerableEnemy() and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) or entity.Type == EntityType.ENTITY_FIREPLACE) and not data.MiniSwingHitTable[GetPtrHash(entity)] then
            data.MiniSwingHitTable[GetPtrHash(entity)] = true

            entity.Velocity = entity.Velocity + Vector(1, 0):Rotated(effect:GetSprite().Rotation) * 10
           
            
            entity:TakeDamage(data.MiniSwingDamage,  0, EntityRef(effect), 10)
            if entity.Type ~= EntityType.ENTITY_FIREPLACE then
                SFXManager():Play(SoundEffect.SOUND_MEATY_DEATHS, .8, 10, false, 1.5)
                if effect.Parent then
                    effect.Parent.Velocity = effect.Parent.Velocity + Vector(-1, 0):Rotated(effect:GetSprite().Rotation) * 5
                end
            end
        end
    end


    if frame == 4 then
        --Hit grids
        local grids = MechUtil.Funcs:GetAllGridEntities(Game():GetRoom())
        for key, value in pairs(grids) do
            if value:ToPoop() and value.State < 1000 then
                if (value.Position - effect.Position):Length() < SWING_RADIUS * effect.SpriteScale.X + (MechUtil.GRID_TILE_SIZE / 2) then
                    value:Hurt(1)
                end
            end
        end
    end
end

function MiniSwing:RemoveOnCompletion(effect)
    local sprite = effect:GetSprite()
    if sprite:IsFinished() then
        effect:Remove()
    end
end


return MiniSwing