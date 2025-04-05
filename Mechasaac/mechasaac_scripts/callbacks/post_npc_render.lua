local PostNPCRender = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechChainsaw = require("mechasaac_scripts.effects.mechChainsaw")

function PostNPCRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_NPC_RENDER, PostNPCRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_NPC_RENDER, PostNPCRender.mainDecrepitMech, MechUtil.EntityTypes.DECREPIT_MECH)
end


function PostNPCRender:main(npc, offset)

end

function PostNPCRender:mainDecrepitMech(npc, offset)
    MechChainsaw:PostNPCRenderDecrepitMech(npc)
end


return PostNPCRender