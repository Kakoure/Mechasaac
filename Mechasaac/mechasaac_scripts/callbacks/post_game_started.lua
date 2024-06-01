local PostGameStarted = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local CharacterSheet = require("mechasaac_scripts.items.charactersheet")

function PostGameStarted:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, PostGameStarted.main)
end


function PostGameStarted:main(isContinued)
   Mechasaac:PostGameStarted(isContinued)
   CharacterSheet:PostGameStarted(isContinued)
end


return PostGameStarted