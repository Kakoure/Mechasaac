local PrePlayerCollision = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PrePlayerCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYER_COLLISION, PrePlayerCollision.main)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYER_COLLISION, PrePlayerCollision.mainPlayer, PlayerVariant.PLAYER)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYER_COLLISION, PrePlayerCollision.mainCoopBaby, PlayerVariant.CO_OP_BABY)
end


function PrePlayerCollision:main(player, collider, low)

end

function PrePlayerCollision:mainPlayer(player, collider, low)
    local retVal = Mechasaac:PrePlayerCollision(player, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PrePlayerCollision:mainCoopBaby(player, collider, low)

end

return PrePlayerCollision