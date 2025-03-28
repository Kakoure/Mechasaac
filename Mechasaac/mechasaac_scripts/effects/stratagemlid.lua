local MechUtil = require("mechasaac_scripts.common")
local StratagemLid = {}

local const STARTHEIGHT = 20

--Callback Funcs--
function StratagemLid:PostEffectInitStratLid(effect)
    StratagemLid:InitLidParams(effect)
end

function StratagemLid:PostEffectRenderStratLid(effect)
    StratagemLid:Fall(effect)
end

function StratagemLid:PostEffectUpdateStratLid(effect)

end
--Effect Funcs--
function StratagemLid:InitLidParams(effect)
    effect.SpriteOffset = Vector(0, -STARTHEIGHT)
    effect.FallingSpeed = -2
    effect.FallingAcceleration = .3
    effect.SpriteRotation = effect:GetDropRNG():RandomFloat() * 60 - 30
end

function StratagemLid:Fall(effect)
    if Game():IsPaused() then
        return
    end
    if Game():GetRoom():GetRenderMode() ~= RenderMode.RENDER_NORMAL and Game():GetRoom():GetRenderMode() ~= RenderMode.RENDER_WATER_ABOVE then
        return
    end

    local gridCol = Game():GetRoom():GetGridCollisionAtPos(effect.Position)
    local floorLevel = -.001
    if gridCol == GridCollisionClass.COLLISION_OBJECT or gridCol == GridCollisionClass.COLLISION_SOLID then
        floorLevel = -10
    end
    local effectData = effect:GetData()
    if not effectData.StratBallHitFloor and effect.SpriteOffset.Y >= floorLevel then
        StratagemLid:HitFloor(effect)
    elseif not effectData.StratBallHitFloor then
        local newHeight = math.min(effect.SpriteOffset.Y + effect.FallingSpeed, 0)
        effect.SpriteOffset = Vector(0, newHeight)
        effect.FallingSpeed = effect.FallingSpeed + (effect.FallingAcceleration / 2)
    elseif effectData.StratBallHitFloor and effect.SpriteOffset.Y <= floorLevel then
        effectData.StratBallHitFloor = false
    end

end

function StratagemLid:HitFloor(effect)
    effect.Velocity = Vector(0, 0)
    effect:GetData().StratBallHitFloor = true
end

return StratagemLid