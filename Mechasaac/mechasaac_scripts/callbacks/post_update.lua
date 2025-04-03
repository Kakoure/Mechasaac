local PostUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")
local BreachingBombs = require("mechasaac_scripts.items.breachingBombs")
local WorkSuit = require("mechasaac_scripts.items.worksuit")
local MechChainsaw = require("mechasaac_scripts.effects.mechChainsaw")

function PostUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_UPDATE, PostUpdate.main)
end


function PostUpdate:main()
    MechUtil.CallBackFuncs:PostUpdate()
    Mechasaac:PostUpdate()
    PolarizedPlanet:PostUpdate()
    BreachingBombs:PostUpdate()
    WorkSuit:PostUpdate()
    MechChainsaw:PostUpdate()
end


return PostUpdate