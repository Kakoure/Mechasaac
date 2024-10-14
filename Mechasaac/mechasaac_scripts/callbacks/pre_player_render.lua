local PrePlayerRender = {}
local MechUtil = require("mechasaac_scripts.common")
local BreachingBombs = require("mechasaac_scripts.items.breachingBombs")

function PrePlayerRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYER_RENDER, PrePlayerRender.main)

end


function PrePlayerRender:main(player, offset)
    local retVal = BreachingBombs:PrePlayerRender(player, offset)
    if retVal ~= nil then
        return retVal
    end
end



return PrePlayerRender