local PreBombRender = {}
local MechUtil = require("mechasaac_scripts.common")
local ExplosiveCell = require("mechasaac_scripts.items.explosiveCell")


function PreBombRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_BOMB_RENDER, PreBombRender.main)
end


function PreBombRender:main(bomb, renderOffset)
    local retVal = ExplosiveCell:PreBombRender(bomb, renderOffset)
    if retVal ~= nil then
        return retVal
    end
end



return PreBombRender