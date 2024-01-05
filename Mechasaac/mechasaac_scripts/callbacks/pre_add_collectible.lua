local PreAddCollectible = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PreAddCollectible:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_ADD_COLLECTIBLE, PreAddCollectible.main)
end


function PreAddCollectible:main(type, charge, firstTime, slot, varData, player)
    Mechasaac:PreAddCollectible(type, charge, firstTime, slot, varData, player)
end


return PreAddCollectible