local PreBombRender = {}
local MechUtil = require("mechasaac_scripts.common")
local PhotonBombs = require("mechasaac_scripts.items.photonBombs")


function PreBombRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_BOMB_RENDER, PreBombRender.main)
end


function PreBombRender:main(bomb, renderOffset)
    local retVal = PhotonBombs:PreBombRender(bomb, renderOffset)
    if retVal ~= nil then
        return retVal
    end
end



return PreBombRender