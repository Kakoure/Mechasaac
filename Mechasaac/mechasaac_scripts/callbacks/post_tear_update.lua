local PostTearUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostTearUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, PostTearUpdate.main)
end


function PostTearUpdate:main(Tear)
    Mechasaac:PostTearUpdate(Tear)
end


return PostTearUpdate