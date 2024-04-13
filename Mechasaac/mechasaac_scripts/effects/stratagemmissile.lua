local MechUtil = require("mechasaac_scripts.common")
local StratagemMissile = {}


--Callback Funcs--
function StratagemMissile:PostEffectInitStratMissile(effect)
end

function StratagemMissile:PostEffectUpdateStratMissile(effect)
    StratagemMissile:ExplodeOnEnd(effect)
end
--Effect Funcs--
function StratagemMissile:ExplodeOnEnd(effect)
    if effect:GetSprite():IsFinished("Falling") then
        local bomb = Isaac.Spawn(EntityType.ENTITY_BOMB, BombVariant.BOMB_GIGA, 0, effect.Position, Vector(0,0), effect.SpawnerEntity)
        bomb.Visible = false
        bomb:ToBomb():SetExplosionCountdown(0)
        effect:Remove()
    end
end

return StratagemMissile