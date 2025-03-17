local PostLaserUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local SupportDrone = require("mechasaac_scripts.familiars.mechasupportdrone")

function PostLaserUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_LASER_UPDATE, PostLaserUpdate.main)
end


function PostLaserUpdate:main(laser)
    CustomMini:PostLaserUpdate(laser)
    Mechasaac:PostLaserUpdate(laser)
    SupportDrone:PostLaserUpdate(laser)
end


return PostLaserUpdate