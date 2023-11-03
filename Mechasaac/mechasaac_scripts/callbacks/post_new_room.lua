local PostNewRoom = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostNewRoom:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, PostNewRoom.main)
end


function PostNewRoom:main()
   Mechasaac:PostNewRoom()
end


return PostNewRoom