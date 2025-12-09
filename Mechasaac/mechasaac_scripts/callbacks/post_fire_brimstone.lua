local PostFireBrimstone = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local TearConcentrate = require("mechasaac_scripts.trinkets.tearConcentrate")

function PostFireBrimstone:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FIRE_BRIMSTONE, PostFireBrimstone.main)
end


function PostFireBrimstone:main(Laser)
    Mechasaac:PostFireBrimstone(Laser)
    TearConcentrate:PostFireBrimstone(Laser)
end


return PostFireBrimstone