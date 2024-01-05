local PostFireLaser = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostFireLaser:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FIRE_TECH_LASER, PostFireLaser.main)
end


function PostFireLaser:main(Laser)
    Mechasaac:PostFireTechLaser(Laser)
end


return PostFireLaser