local PostAddCollectible = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")

function PostAddCollectible:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, PostAddCollectible.main)
end


function PostAddCollectible:main(type, charge, firstTime, slot, varData, player)
    Mechasaac:PostAddCollectible(type, charge, firstTime, slot, varData, player)
    StratagemResupplyChest:RegnerateMechChests()
end


return PostAddCollectible