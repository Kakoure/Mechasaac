local PostFireBomb = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local ExplosiveCell = require("mechasaac_scripts.items.explosiveCell")

function PostFireBomb:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FIRE_BOMB, PostFireBomb.main)
end


function PostFireBomb:main(bomb)
    Mechasaac:PostFireBomb(bomb)
    ExplosiveCell:PostFireBomb(bomb)
end


return PostFireBomb