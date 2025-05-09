local MechUtil = require("mechasaac_scripts.common")
local ModuleNotif = {}



--Callback Funcs--
function ModuleNotif:PostEffectInitModNotif(effect)
    if effect.SubType == MechUtil.ModNotifTypes.ERROR then
        effect:GetSprite():Play("ErrorNotif", true)
    elseif effect.SubType == MechUtil.ModNotifTypes.FLOPPY then
        effect:GetSprite():Play("FloppySwap", true)
    elseif effect.SubType == MechUtil.ModNotifTypes.TELE then
        effect:GetSprite():Play("TeleportUp", true)
    else
        effect:GetSprite():Play("FloppySwap", true)
    end
end

function ModuleNotif:PostEffectUpdateModNotif(effect)
    if effect:GetSprite():IsFinished() then
        effect:Remove()
    end

    local effectData = effect:GetData()
    if effect.FrameCount == 1 and effect.Parent ~= nil then
        effectData.MechParentOffset = effect.Position - effect.Parent.Position
    end


    if effectData.MechParentOffset then
        effect.Velocity = (effect.Parent.Position + effectData.MechParentOffset) - effect.Position
    end
end

function ModuleNotif:PostEffectRenderModNotif(effect, offset)
    
end

--Effect Funcs--


return ModuleNotif