local PostPEffectUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local DavidB = require("mechasaac_scripts.characters.davidb")
local MechaChainsaw = require("mechasaac_scripts.effects.mechChainsaw")
local Sling = require("mechasaac_scripts.effects.sling")

function PostPEffectUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PEFFECT_UPDATE, PostPEffectUpdate.main)
end


function PostPEffectUpdate:main(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Mechasaac:PostPEffectUpdate(player, playerDataId)
    DavidB:PostPEffectUpdate(player, playerDataId)
    MechaChainsaw:PostPEffectUpdate(player, playerDataId)
    Sling:PostPEffectUpdate(player, playerDataId)
end


return PostPEffectUpdate