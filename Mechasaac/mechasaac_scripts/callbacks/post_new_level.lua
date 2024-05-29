local PostNewLevel = {}
local MechUtil = require("mechasaac_scripts.common")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")



function PostNewLevel:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, PostNewLevel.main)
end


function PostNewLevel:main()
   CustomMini:PostNewLevel()
end


return PostNewLevel