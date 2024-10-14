local PlayerGridCollision = {}
local MechUtil = require("mechasaac_scripts.common")


function PlayerGridCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYER_GRID_COLLISION, PlayerGridCollision.main)

end


function PlayerGridCollision:main(player, gridIndex, gridEntity)
end


return PlayerGridCollision