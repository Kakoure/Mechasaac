local PostPlayerUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostPlayerUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, PostPlayerUpdate.main)
end


function PostPlayerUpdate:main(player)
    local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()
    Mechasaac:PostPlayerUpdate(player, playerDataId)
end


return PostPlayerUpdate