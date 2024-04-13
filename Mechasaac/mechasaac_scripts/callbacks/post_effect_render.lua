local PostEffectRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")

function PostEffectRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
end


function PostEffectRender:main(effect)
end

function PostEffectRender:mainStratagemBall(effect)
    StratagemBall:PostEffectRenderStratagemBall(effect)
end

return PostEffectRender