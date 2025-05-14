local PostPlayerInit = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local DavidB = require("mechasaac_scripts.characters.davidb")

function PostPlayerInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_INIT, PostPlayerInit.main)
end


function PostPlayerInit:main(player)
    Mechasaac:PostPlayerInit(player)
    DavidB:PostPlayerInit(player)
end

return PostPlayerInit