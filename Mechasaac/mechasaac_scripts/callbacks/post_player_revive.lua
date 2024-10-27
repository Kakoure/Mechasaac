local PostPlayerRevive = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostPlayerRevive:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_REVIVE, PostPlayerRevive.main)
end


function PostPlayerRevive:main(player, offset)
    Mechasaac:PostPlayerRevive(player)
end

return PostPlayerRevive