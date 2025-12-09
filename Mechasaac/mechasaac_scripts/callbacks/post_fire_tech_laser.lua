local PostFireLaser = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local TearConcentrate = require("mechasaac_scripts.trinkets.tearConcentrate")

function PostFireLaser:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FIRE_TECH_LASER, PostFireLaser.main)
end


function PostFireLaser:main(Laser)
    Mechasaac:PostFireTechLaser(Laser)
    TearConcentrate:PostFireTechLaser(Laser)
end


return PostFireLaser