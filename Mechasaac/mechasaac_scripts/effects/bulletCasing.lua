local MechUtil = require("mechasaac_scripts.common")
local BulletCasing = {}
--Lot of the logic derived from sheriff bullet gibs, thx catinsurance

--Callback Funcs--
function BulletCasing:PostEffectInitBulletCasing(effect)

end

function BulletCasing:PostEffectUpdateBulletCasing(effect)
    BulletCasing:Fall(effect)
    BulletCasing:Fade(effect)
end
--Effect Funcs--
function BulletCasing:Fade(effect)
    if effect.Timeout >= 0 then

        local alpha = math.max(math.min(effect.Timeout/10, 1), 0)
        effect.Color = Color(1, 1, 1, alpha)

        if effect.Timeout == 0 then
            effect:Remove()
        end

        return
    end

end


function BulletCasing:Fall(effect)
    local nextFallingSpeed = effect.FallingSpeed + effect.FallingAcceleration
    local nextPosition = effect.PositionOffset.Y + effect.FallingSpeed

    if nextPosition >= 0 and effect.FallingSpeed ~= 0 then
        local rng = RNG()
        rng:SetSeed(effect.InitSeed, MechUtil.RECOMMENDED_SHIFT_IDX)

        if rng:RandomFloat() < 0.3 or effect:GetSprite():GetAnimation() == "Cigarette" then
            --Permanent
            effect:AddEntityFlags(EntityFlag.FLAG_RENDER_FLOOR)
            return
        end

        effect:SetTimeout(20 + rng:RandomInt(40))
        effect.SortingLayer = SortingLayer.SORTING_BACKGROUND
        effect.PositionOffset = Vector(effect.PositionOffset.X, 0)
        effect.FallingSpeed = 0
        effect.FallingAcceleration = 0
        effect.Velocity = Vector.Zero
    else
        effect.FallingSpeed = nextFallingSpeed
        effect.PositionOffset = Vector(effect.PositionOffset.X, nextPosition)
    end


end


return BulletCasing