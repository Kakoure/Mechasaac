local PostTearInit = {}
local MechUtil = require("mechasaac_scripts.common")
local SentryTears = require("mechasaac_scripts.tears.sentrytears")

function PostTearInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_INIT, PostTearInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_INIT, PostTearInit.mainSentryTear, MechUtil.TearVariants.SENTRY_TEAR)
end


function PostTearInit:main(Tear)
end

function PostTearInit:mainSentryTear(Tear)
    SentryTears:PostTearInit(Tear)
end


return PostTearInit