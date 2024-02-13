local PreNPCUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechRubble = require("mechasaac_scripts.npcs.mechrubble")

function PreNPCUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_NPC_UPDATE, PreNPCUpdate.main)
    mod:AddCallback(ModCallbacks.MC_PRE_NPC_UPDATE, PreNPCUpdate.mainRubble, MechUtil.EntityTypes.MECHA_RUBBLE)
end


function PreNPCUpdate:main(npc)

end

function PreNPCUpdate:mainRubble(npc)
    local retVal = MechRubble:PreNPCUpdateRubble(npc)
    if retVal ~= nil then
        return retVal
    end
end


return PreNPCUpdate