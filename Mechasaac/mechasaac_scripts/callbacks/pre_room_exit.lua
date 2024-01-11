local PreRoomExit = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PreRoomExit:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_ROOM_EXIT, PreRoomExit.main)
end


function PreRoomExit:main(player, newLevel)
    Mechasaac:PreRoomExit(player, newLevel)
end

return PreRoomExit