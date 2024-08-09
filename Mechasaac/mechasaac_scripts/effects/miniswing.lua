local MechUtil = require("mechasaac_scripts.common")
local MiniSwing = {}


--Callback Funcs--
function MiniSwing:PostEffectInitSwing(effect)
end

function MiniSwing:PostEffectUpdateSwing(effect)
    MiniSwing:HitThings(effect)
    MiniSwing:RemoveOnCompletion(effect)
end

function MiniSwing:PostEffectRenderSwing(effect)
    MiniSwing:ParentPosition(effect)
end
--Effect Funcs--
function MiniSwing:HitThings(effect)
    local data = effect:GetData()
    local s = effect:GetSprite()
    local potentialTargets = Isaac.FindInRadius(effect.Position, 16, EntityPartition.ENEMY)
    local frame = s:GetFrame()

    if frame < 2 or frame > 7 then
        return
    end

    if not data.MiniSwingHitTable then
        data.MiniSwingHitTable = {}
    end

    for _, entity in ipairs(potentialTargets) do
        if entity:IsVulnerableEnemy() and not data.MiniSwingHitTable[GetPtrHash(entity)] then
            data.MiniSwingHitTable[GetPtrHash(entity)] = true

            entity:AddKnockback(EntityRef(effect), Vector(1, 0):Rotated(effect:GetSprite().Rotation) * 10, 1, false)
            if effect.Parent then
                effect.Parent:AddKnockback(EntityRef(effect), Vector(-1, 0):Rotated(effect:GetSprite().Rotation) * 5, 1, false)
            end
            
            entity:TakeDamage(data.MiniSwingDamage,  0, EntityRef(effect), 10)
            SFXManager():Play(SoundEffect.SOUND_MEATY_DEATHS, .8, 10, false, 1.2)
        end
    end
end

function MiniSwing:RemoveOnCompletion(effect)
    local sprite = effect:GetSprite()
    if sprite:IsFinished() then
        effect:Remove()
    end
end

function MiniSwing:ParentPosition(effect)
    if effect.Parent then
        effect.Position = effect.Parent.Position + effect.ParentOffset
    end
end

return MiniSwing