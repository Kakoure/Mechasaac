local PostMechSelfDestruct = {}
local MechUtil = require("mechasaac_scripts.common")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MechaDefenseDrone = require("mechasaac_scripts.familiars.mechadefensedrone")

function PostMechSelfDestruct:init(mod)
    mod:AddCallback(MechUtil.Callbacks.POST_MECH_SELF_DESTRUCT, PostMechSelfDestruct.main)
end


function PostMechSelfDestruct:main(player)
    MechaDrone:PostMechSelfDestruct(player)
    MechaDefenseDrone:PostMechSelfDestruct(player)
end


return PostMechSelfDestruct