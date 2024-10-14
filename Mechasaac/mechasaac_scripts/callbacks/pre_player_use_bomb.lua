local PreUseBomb = {}
local MechUtil = require("mechasaac_scripts.common")

function PreUseBomb:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYER_USE_BOMB, PreUseBomb.main)
end


function PreUseBomb:main(player)
   
end


return PreUseBomb