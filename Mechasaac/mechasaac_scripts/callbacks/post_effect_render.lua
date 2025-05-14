local PostEffectRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local StratagemLid = require("mechasaac_scripts.effects.stratagemlid")
local MiniSwing = require("mechasaac_scripts.effects.miniswing")
local DimRift = require("mechasaac_scripts.effects.dimRift")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")
local ModNotif = require("mechasaac_scripts.effects.moduleNotif")
local DavidB = require("mechasaac_scripts.characters.davidb")

function PostEffectRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratagemBall, MechUtil.EntityVariants.STRATAGEM_BALL)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainStratLid, MechUtil.EffectVariants.STRATAGEM_LID)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainMiniSwing, MechUtil.EffectVariants.MINI_SWING)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainDimRift, MechUtil.EffectVariants.DIM_RIFT)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainCreepRed, EffectVariant.PLAYER_CREEP_RED)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainModNotif, MechUtil.EffectVariants.MODNOTIF)
    mod:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, PostEffectRender.mainTrail, EffectVariant.SPRITE_TRAIL)
end


function PostEffectRender:main(effect, renderOffset)
end

function PostEffectRender:mainStratagemBall(effect, renderOffset)
    StratagemBall:PostEffectRenderStratagemBall(effect)
end

function PostEffectRender:mainStratLid(effect, renderOffset)
    StratagemLid:PostEffectRenderStratLid(effect)
end

function PostEffectRender:mainMiniSwing(effect, renderOffset)
    MiniSwing:PostEffectRenderSwing(effect)
end

function PostEffectRender:mainDimRift(effect, renderOffset)
    DimRift:PostEffectRenderDimRift(effect)
end

function PostEffectRender:mainCreepRed(effect, renderOffset)
    PolarizedPlanet:PostEffectRenderCreepRed(effect)
end

function PostEffectRender:mainModNotif(effect, renderOffset)
    ModNotif:PostEffectRenderModNotif(effect)
end

function PostEffectRender:mainTrail(effect, renderOffset)
    DavidB:PostEffectRenderTrail(effect)
end

return PostEffectRender