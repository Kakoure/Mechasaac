local PostPlayerUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local StratagemSphere = require("mechasaac_scripts.items.stratagemsphere")
local EAT17 = require("mechasaac_scripts.pickups.eat17")
local DimRift = require("mechasaac_scripts.items.dimensionalrift")
local ATG = require("mechasaac_scripts.items.atgMissileLauncher")
local BreachingBombs = require("mechasaac_scripts.items.breachingBombs")
local LightningBugs = require("mechasaac_scripts.items.lightningbugs")
local MechChainsaw = require("mechasaac_scripts.effects.mechChainsaw")
local Sling = require("mechasaac_scripts.effects.sling")

function PostPlayerUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, PostPlayerUpdate.main)
end


function PostPlayerUpdate:main(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Mechasaac:PostPlayerUpdate(player, playerDataId)
    MechChainsaw:PostPlayerUpdate(player, playerDataId)
    Sling:PostPlayerUpdate(player, playerDataId)
    StratagemSphere:PostPlayerUpdate(player, playerDataId)
    EAT17:PostPlayerUpdate(player, playerDataId)
    DimRift:PostPlayerUpdate(player, playerDataId)
    ATG:PostPlayerUpdate(player, playerDataId)
    BreachingBombs:PostPlayerUpdate(player)
    LightningBugs:PostPlayerUpdate(player, playerDataId)
end



return PostPlayerUpdate