local PostNewLevel = {}
local MechUtil = require("mechasaac_scripts.common")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local OuterChild = require("mechasaac_scripts.items.outerChild")


function PostNewLevel:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, PostNewLevel.main)
end


function PostNewLevel:main()
   CustomMini:PostNewLevel()
   OuterChild:PostNewLevel()
end


return PostNewLevel