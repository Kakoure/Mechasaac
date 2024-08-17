local PostEffectRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local StratagemLid = require("mechasaac_scripts.effects.stratagemlid")
local MiniSwing = require("mechasaac_scripts.effects.miniswing")
local DimRift = require("mechasaac_scripts.effects.dimRift")

function PostEffectRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratLid, MechUtil.EffectVarants.STRATAGEM_LID)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainMiniSwing, MechUtil.EffectVarants.MINI_SWING)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainDimRift, MechUtil.EffectVarants.DIM_RIFT)
end


function PostEffectRender:main(effect)
end

function PostEffectRender:mainStratagemBall(effect)
    StratagemBall:PostEffectRenderStratagemBall(effect)
end

function PostEffectRender:mainStratLid(effect)
    StratagemLid:PostEffectRenderStratLid(effect)
end

function PostEffectRender:mainMiniSwing(effect)
    MiniSwing:PostEffectRenderSwing(effect)
end

function PostEffectRender:mainDimRift(effect)
    DimRift:PostEffectRenderDimRift(effect)
end

return PostEffectRender