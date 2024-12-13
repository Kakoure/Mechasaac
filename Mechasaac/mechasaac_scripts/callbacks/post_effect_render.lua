local PostEffectRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local StratagemLid = require("mechasaac_scripts.effects.stratagemlid")
local MiniSwing = require("mechasaac_scripts.effects.miniswing")
local DimRift = require("mechasaac_scripts.effects.dimRift")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")
local ModNotif = require("mechasaac_scripts.effects.moduleNotif")

function PostEffectRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratLid, MechUtil.EffectVarants.STRATAGEM_LID)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainMiniSwing, MechUtil.EffectVarants.MINI_SWING)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainDimRift, MechUtil.EffectVarants.DIM_RIFT)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainCreepRed, EffectVariant.PLAYER_CREEP_RED)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainModNotif, MechUtil.EffectVarants.MODNOTIF)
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

function PostEffectRender:mainCreepRed(effect)
    PolarizedPlanet:PostEffectRenderCreepRed(effect)
end

function PostEffectRender:mainModNotif(effect)
    ModNotif:PostEffectRenderModNotif(effect)
end


return PostEffectRender