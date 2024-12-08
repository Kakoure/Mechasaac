local PreUseBomb = {}
local MechUtil = require("mechasaac_scripts.common")
local BreachingBombs = require("mechasaac_scripts.items.breachingBombs")

function PreUseBomb:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYER_USE_BOMB, PreUseBomb.main)
end


function PreUseBomb:main(player)
    local retVal = BreachingBombs:PrePlayerUseBomb(player)
    if retVal ~= nil then
        return retVal
    end
end


return PreUseBomb