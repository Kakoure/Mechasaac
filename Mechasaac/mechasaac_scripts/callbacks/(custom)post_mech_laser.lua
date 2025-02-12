local PostMechLaser = {}
local MechUtil = require("mechasaac_scripts.common")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")

function PostMechLaser:init(mod)
    mod:AddCallback(MechUtil.Callbacks.POST_MECH_LASER, PostMechLaser.main)
end


function PostMechLaser:main(player, laser, multiShotParams)
    MechaDrone:PostMechLaser(player, laser, multiShotParams)
end


return PostMechLaser