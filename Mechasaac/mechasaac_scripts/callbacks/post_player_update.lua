local PostPlayerUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local StratagemSphere = require("mechasaac_scripts.items.stratagemsphere")

function PostPlayerUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, PostPlayerUpdate.main)
end


function PostPlayerUpdate:main(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Mechasaac:PostPlayerUpdate(player, playerDataId)
    StratagemSphere:PostPlayerUpdate(player, playerDataId)
end


return PostPlayerUpdate