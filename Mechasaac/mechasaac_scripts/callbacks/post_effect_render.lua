local PostEffectRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local StratagemLid = require("mechasaac_scripts.effects.stratagemlid")

function PostEffectRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratLid, MechUtil.EffectVarants.STRATAGEM_LID)
end


function PostEffectRender:main(effect)
end

function PostEffectRender:mainStratagemBall(effect)
    StratagemBall:PostEffectRenderStratagemBall(effect)
end

function PostEffectRender:mainStratLid(effect)
    StratagemLid:PostEffectRenderStratLid(effect)
end

return PostEffectRender