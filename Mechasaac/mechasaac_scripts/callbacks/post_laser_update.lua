local PostLaserUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")

function PostLaserUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_LASER_UPDATE, PostLaserUpdate.main)
end


function PostLaserUpdate:main(laser)
    CustomMini:PostLaserUpdate(laser)
end


return PostLaserUpdate