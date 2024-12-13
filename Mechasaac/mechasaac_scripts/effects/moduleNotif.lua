local MechUtil = require("mechasaac_scripts.common")
local ModuleNotif = {}



--Callback Funcs--
function ModuleNotif:PostEffectInitModNotif(effect)
    if effect.SubType == 1 then
        effect:GetSprite():Play("ErrorNotif", true)
    else
        effect:GetSprite():Play("FloppySwap", true)
    end
end

function ModuleNotif:PostEffectUpdateModNotif(effect)
    if effect:GetSprite():IsFinished() then
        effect:Remove()
    end


    if effect.FrameCount == 1 and effect.Parent ~= nil then
        effect:GetData().MechParentOffset = effect.Position - effect.Parent.Position
    end


    if effect:GetData().MechParentOffset then
        effect.Velocity = (effect.Parent.Position + effect:GetData().MechParentOffset) - effect.Position
    end
end

function ModuleNotif:PostEffectRenderModNotif(effect, offset)
    
end

--Effect Funcs--


return ModuleNotif