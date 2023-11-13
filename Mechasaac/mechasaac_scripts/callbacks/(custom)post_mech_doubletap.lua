local PostMechDoubleTap = {}
local MechUtil = require("mechasaac_scripts.common")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MechHarpoon = require("mechasaac_scripts.projectiles.mechharpoon")

function PostMechDoubleTap:init(mod)
    mod:AddCallback(MechUtil.Callbacks.POST_MECH_DOUBLETAP, PostMechDoubleTap.main)
end

function PostMechDoubleTap:main(player, dir)
    MechHarpoon:PostMechDoubleTap(player, dir)
    MechaDrone:PostMechDoubleTap(player, dir)
end


return PostMechDoubleTap