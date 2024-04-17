local PreNPCUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")

function PreNPCUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_NPC_UPDATE, PreNPCUpdate.main)
    --mod:AddCallback(ModCallbacks.MC_PRE_NPC_UPDATE, PreNPCUpdate.mainRubble, MechUtil.EntityTypes.MECHA_RUBBLE)
    mod:AddCallback(ModCallbacks.MC_PRE_NPC_UPDATE, PreNPCUpdate.mainSucker, EntityType.ENTITY_SUCKER)
end


function PreNPCUpdate:main(npc)

end

function PreNPCUpdate:mainRubble(npc)

end

function PreNPCUpdate:mainSucker(npc)
    local retVal = Mechasaac:PreNPCUpdateSucker(npc)
    if retVal ~= nil then
        return retVal
    end
end

return PreNPCUpdate