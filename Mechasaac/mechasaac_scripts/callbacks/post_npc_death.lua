local PostNPCDeath = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local DecrepitMech = require("mechasaac_scripts.npcs.decrepitMech")

function PostNPCDeath:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_NPC_DEATH, PostNPCDeath.main)
    mod:AddCallback(ModCallbacks.MC_POST_NPC_DEATH, PostNPCDeath.mainDecrepitMech, MechUtil.EntityTypes.DECREPIT_MECH)
end


function PostNPCDeath:main(npc)
    Mechasaac:PostNPCDeath(npc)
end

function PostNPCDeath:mainDecrepitMech(npc)
    DecrepitMech:PostNPCDeathDecrepitMech(npc)
end


return PostNPCDeath