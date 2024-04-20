local PostCallMech = {}
local MechUtil = require("mechasaac_scripts.common")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MechaDefenseDrone = require("mechasaac_scripts.familiars.mechadefensedrone")

function PostCallMech:init(mod)
    mod:AddCallback(MechUtil.Callbacks.POST_CALL_MECH, PostCallMech.main)
end


function PostCallMech:main(player)
    MechaDefenseDrone:PostCallMech(player)
end


return PostCallMech