local MechUtil = require("mechasaac_scripts.common")
local BreachBombPlaced = {}


--Callback Funcs--
function BreachBombPlaced:PostEffectInitBreachBomb(effect)
end

function BreachBombPlaced:PostEffectUpdateBreachBomb(effect)
    BreachBombPlaced:AnimationTransition(effect)
end
--Effect Funcs--
function BreachBombPlaced:AnimationTransition(effect)
    local sprite = effect:GetSprite()
    if sprite:IsFinished("PlaceGolden") then
        sprite:Play("IdleGolden")
    end
    if sprite:IsFinished("PlaceGiga") then
        sprite:Play("IdleGiga")
    end
end

return BreachBombPlaced