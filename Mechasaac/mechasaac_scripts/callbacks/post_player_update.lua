local PostPlayerUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local StratagemSphere = require("mechasaac_scripts.items.stratagemsphere")
local EAT17 = require("mechasaac_scripts.pickups.eat17")
local DimRift = require("mechasaac_scripts.items.dimensionalrift")
local ATG = require("mechasaac_scripts.items.atgMissileLauncher")

function PostPlayerUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, PostPlayerUpdate.main)
end


function PostPlayerUpdate:main(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Mechasaac:PostPlayerUpdate(player, playerDataId)
    StratagemSphere:PostPlayerUpdate(player, playerDataId)
    EAT17:PostPlayerUpdate(player, playerDataId)
    DimRift:PostPlayerUpdate(player, playerDataId)
    ATG:PostPlayerUpdate(player, playerDataId)
end



return PostPlayerUpdate