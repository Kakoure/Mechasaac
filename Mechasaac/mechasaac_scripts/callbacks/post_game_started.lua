local PostGameStarted = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local CharacterSheet = require("mechasaac_scripts.items.charactersheet")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")

function PostGameStarted:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, PostGameStarted.main)
end


function PostGameStarted:main(isContinued)
    MechUtil.CallBackFuncs:PostGameStarted(isContinued)
    Mechasaac:PostGameStarted(isContinued)
   CharacterSheet:PostGameStarted(isContinued)
   PolarizedPlanet:PostGameStarted(isContinued)
end


return PostGameStarted