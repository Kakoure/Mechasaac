local NPCUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechRubble = require("mechasaac_scripts.npcs.mechrubble")

function NPCUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, NPCUpdate.main)
    mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, NPCUpdate.mainRubble, MechUtil.EntityTypes.MECHA_RUBBLE)
end


function NPCUpdate:main(npc)

end

function NPCUpdate:mainRubble(npc)
    local retVal = MechRubble:NPCUpdateRubble(npc)
    if retVal ~= nil then
        return retVal
    end
end


return NPCUpdate