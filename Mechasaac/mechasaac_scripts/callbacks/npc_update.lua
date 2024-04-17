local NPCUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")

function NPCUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, NPCUpdate.main)
    --mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, NPCUpdate.mainRubble, MechUtil.EntityTypes.MECHA_RUBBLE)
end


function NPCUpdate:main(npc)

end

function NPCUpdate:mainRubble(npc)

end


return NPCUpdate