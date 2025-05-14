local PreEffectRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local MechChainsaw = require("mechasaac_scripts.effects.mechChainsaw")
local Sling = require("mechasaac_scripts.effects.sling")

function PreEffectRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_EFFECT_RENDER, PreEffectRender.main)
    mod:AddCallback(ModCallbacks.MC_PRE_EFFECT_RENDER, PreEffectRender.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
    mod:AddCallback(ModCallbacks.MC_PRE_EFFECT_RENDER, PreEffectRender.mainMechaChainsaw, MechUtil.EffectVariants.MECHA_CHAINSAW)
    mod:AddCallback(ModCallbacks.MC_PRE_EFFECT_RENDER, PreEffectRender.mainSling, MechUtil.EffectVariants.SLING)
end


function PreEffectRender:main(effect, offset)
end

function PreEffectRender:mainStratagemBall(effect, offset)
    StratagemBall:PreEffectRenderStratagemBall(effect, offset)
end

function PreEffectRender:mainMechaChainsaw(effect, offset)
    local retVal = MechChainsaw:PreEffectRenderMechChainsaw(effect, offset)
    if retVal ~= nil then
        return retVal
    end
end

function PreEffectRender:mainSling(effect, offset)
    local retVal = Sling:PreEffectRenderSling(effect, offset)
    if retVal ~= nil then
        return retVal
    end
end

return PreEffectRender