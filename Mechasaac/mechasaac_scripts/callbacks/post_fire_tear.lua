local PostFireTear = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostFireTear:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FIRE_TEAR, PostFireTear.main)
end


function PostFireTear:main(tear)
    Mechasaac:PostFireTear(tear)
end


return PostFireTear