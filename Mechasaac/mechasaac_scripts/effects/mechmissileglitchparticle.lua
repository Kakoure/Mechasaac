local MechUtil = require("mechasaac_scripts.common")
local MissileParticle = {}


--Callback Funcs--
function MissileParticle:PostEffectInitGTrail(effect)
    MissileParticle:InitAnimation(effect)
end

function MissileParticle:PostEffectUpdateGTrail(effect)
    MissileParticle:UpdateSpriteAnim(effect)
    MissileParticle:RemoveOnCompletion(effect)
end
--Effect Funcs--
function MissileParticle:InitAnimation(effect)
    effect:GetSprite():Play("Init", true)
    effect.DepthOffset = 1000
end

function MissileParticle:UpdateSpriteAnim(effect)
    local sprite = effect:GetSprite()
    if effect.Timeout <= 5 and not sprite:IsPlaying("Fade") and not sprite:IsFinished("Fade") then
        sprite:Play("Fade", true)
    end

    if sprite:IsPlaying("Init") and sprite:GetFrame() == 3 then
        sprite:Play("Idle", true)
    end
end

function MissileParticle:RemoveOnCompletion(effect)
    local sprite = effect:GetSprite()
    if sprite:IsFinished("Fade") then
        effect:Remove()
    end
end


return MissileParticle