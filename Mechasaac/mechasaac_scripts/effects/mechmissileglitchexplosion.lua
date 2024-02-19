local MechUtil = require("mechasaac_scripts.common")
local MissileGExp = {}


--Callback Funcs--
function MissileGExp:PostEffectInitGExp(effect)
    MissileGExp:InitAnimation(effect)
end

function MissileGExp:PostEffectUpdateGExp(effect)
    MissileGExp:RemoveOnEnd(effect)
end
--Effect Funcs--
function MissileGExp:InitAnimation(effect)
    effect:GetSprite():Play("Explode", true)
    effect.DepthOffset = 1000
end

function MissileGExp:RemoveOnEnd(effect)
    if effect:GetSprite():IsFinished("Explode") then
        effect:Remove()
    end
end

return MissileGExp