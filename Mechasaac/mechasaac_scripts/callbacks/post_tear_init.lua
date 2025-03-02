local PostTearInit = {}
local MechUtil = require("mechasaac_scripts.common")
local SentryTears = require("mechasaac_scripts.tears.sentrytears")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local StratagemSphere = require("mechasaac_scripts.items.stratagemsphere")
local ExplosiveCell = require("mechasaac_scripts.items.explosiveCell")

function PostTearInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_INIT, PostTearInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_INIT, PostTearInit.mainSentryTear, MechUtil.TearVariants.SENTRY_TEAR)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_INIT, PostTearInit.mainEraser, TearVariant.ERASER)
end


function PostTearInit:main(tear)
    StratagemSphere:PostTearInit(tear)
    ExplosiveCell:PostTearInit(tear)
end

function PostTearInit:mainEraser(tear)
    Mechasaac:PostTearInitEraser(tear)
end

function PostTearInit:mainSentryTear(tear)
    SentryTears:PostTearInit(tear)
end


return PostTearInit