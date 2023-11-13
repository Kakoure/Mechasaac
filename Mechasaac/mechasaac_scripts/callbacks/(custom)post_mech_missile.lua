local PostMechMissile = {}
local MechUtil = require("mechasaac_scripts.common")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")

function PostMechMissile:init(mod)
    mod:AddCallback(MechUtil.Callbacks.POST_MECH_MISSILE, PostMechMissile.main)
end


function PostMechMissile:main(player, missile)
    MechaDrone:PostMechMissile(player, missile)
end


return PostMechMissile