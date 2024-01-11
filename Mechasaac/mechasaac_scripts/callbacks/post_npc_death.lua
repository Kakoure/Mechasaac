local PostNPCDeath = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostNPCDeath:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_NPC_DEATH, PostNPCDeath.main)
end


function PostNPCDeath:main(npc)
    Mechasaac:PostNPCDeath(npc)
end


return PostNPCDeath