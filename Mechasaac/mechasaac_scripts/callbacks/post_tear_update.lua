local PostTearUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local SentryTears = require("mechasaac_scripts.tears.sentrytears")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local TearConcentrate = require("mechasaac_scripts.trinkets.tearConcentrate")

function PostTearUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, PostTearUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, PostTearUpdate.mainSentryTear, MechUtil.TearVariants.SENTRY_TEAR)
end


function PostTearUpdate:main(Tear)
    Mechasaac:PostTearUpdate(Tear)
    CustomMini:PostTearUpdateCustomMini(Tear)
    TearConcentrate:PostTearUpdate(Tear)
end

function PostTearUpdate:mainSentryTear(Tear)
    SentryTears:PostTearUpdate(Tear)
end


return PostTearUpdate