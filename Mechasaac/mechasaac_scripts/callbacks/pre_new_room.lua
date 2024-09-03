local PreNewRoom = {}
local MechUtil = require("mechasaac_scripts.common")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")


function PreNewRoom:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_NEW_ROOM, PreNewRoom.main)
end


function PreNewRoom:main(room, descriptor)
   PolarizedPlanet:PreNewRoom(room, descriptor)
end


return PreNewRoom