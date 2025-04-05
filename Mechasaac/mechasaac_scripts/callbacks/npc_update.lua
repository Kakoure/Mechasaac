local NPCUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local DecrepitMech = require("mechasaac_scripts.npcs.decrepitMech")
local MechChainsaw = require("mechasaac_scripts.effects.mechChainsaw")

function NPCUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, NPCUpdate.main)
    --mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, NPCUpdate.mainRubble, MechUtil.EntityTypes.MECHA_RUBBLE)
    mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, NPCUpdate.mainDecrepit, MechUtil.EntityTypes.DECREPIT_MECH)
end


function NPCUpdate:main(npc)

end

function NPCUpdate:mainRubble(npc)

end

function NPCUpdate:mainDecrepit(npc)
    DecrepitMech:NPCUpdate(npc)
    MechChainsaw:NPCUpdateDecrepitMech(npc)
end


return NPCUpdate