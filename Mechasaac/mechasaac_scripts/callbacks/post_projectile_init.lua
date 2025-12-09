local PostProjectileInit = {}
local MechUtil = require("mechasaac_scripts.common")

function PostProjectileInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PROJECTILE_INIT, PostProjectileInit.main)
end


function PostProjectileInit:main(projectile)
    
end

return PostProjectileInit