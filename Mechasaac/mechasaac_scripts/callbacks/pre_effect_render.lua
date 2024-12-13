local PreEffectRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")


function PreEffectRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_EFFECT_RENDER, PreEffectRender.main)
    mod:AddCallback(ModCallbacks.MC_PRE_EFFECT_RENDER, PreEffectRender.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
end


function PreEffectRender:main(effect, offset)
end

function PreEffectRender:mainStratagemBall(effect, offset)
    StratagemBall:PreEffectRenderStratagemBall(effect, offset)
end

return PreEffectRender