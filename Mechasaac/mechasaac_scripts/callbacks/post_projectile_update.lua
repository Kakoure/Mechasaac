local PostProjectileInit = {}
local MechUtil = require("mechasaac_scripts.common")
local SmallWorld = require("mechasaac_scripts.challenges.smallWorld")

function PostProjectileInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PROJECTILE_UPDATE, PostProjectileInit.main)
end


function PostProjectileInit:main(projectile)
    SmallWorld:PostProjectileInit(projectile)
end

return PostProjectileInit