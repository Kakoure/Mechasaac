local MechUtil = require("mechasaac_scripts.common")
local SnowDrop = {}

local const NUMVARIANTS = 12
local const WIDTH = 16

--Callback Funcs--
function SnowDrop:PostEffectInitSnowDrop(effect)
    effect.DepthOffset = -1000

    --Select random variant
    local offset = math.random(0, NUMVARIANTS - 1) * WIDTH
    effect:GetSprite():GetLayer(0):SetCropOffset(Vector(offset, 0))
end

function SnowDrop:PostEffectUpdateSnowDrop(effect)
   if effect:GetSprite():IsFinished() then
        effect:Remove()
   end
end

--Effect Funcs--


return SnowDrop