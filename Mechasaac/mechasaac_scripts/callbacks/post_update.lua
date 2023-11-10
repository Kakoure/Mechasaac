local PostUpdate = {}
local MechUtil = require("mechasaac_scripts.common")

function PostUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_UPDATE, PostUpdate.main)
end


function PostUpdate:main()
end


return PostUpdate