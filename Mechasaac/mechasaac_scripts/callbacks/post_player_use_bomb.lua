local PostUseBomb = {}
local MechUtil = require("mechasaac_scripts.common")
local BreachingBombs = require("mechasaac_scripts.items.breachingBombs")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostUseBomb:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_USE_BOMB, PostUseBomb.main)
end


function PostUseBomb:main(player, bomb)
    --BreachingBombs:PostPlayerUseBomb(player, bomb)
    Mechasaac:PostPlayerUseBomb(player, bomb)
end


return PostUseBomb