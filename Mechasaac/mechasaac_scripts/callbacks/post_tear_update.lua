local PostTearUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local SentryTears = require("mechasaac_scripts.tears.sentrytears")

function PostTearUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, PostTearUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, PostTearUpdate.mainSentryTear, MechUtil.TearVariants.SENTRY_TEAR)
end


function PostTearUpdate:main(Tear)
    Mechasaac:PostTearUpdate(Tear)
end

function PostTearUpdate:mainSentryTear(Tear)
    SentryTears:PostTearUpdate(Tear)
end


return PostTearUpdate