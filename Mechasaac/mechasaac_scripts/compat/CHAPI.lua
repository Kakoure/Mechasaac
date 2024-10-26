local CHAPICompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = MechasaacMod

function CHAPICompat:init()
    if not CustomHealthAPI then
        return
    end

    CustomHealthAPI.Library.UnregisterCallbacks("Mechasaac")
end



return CHAPICompat