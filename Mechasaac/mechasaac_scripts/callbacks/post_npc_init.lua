local PostNPCInit = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local DecrepitMech = require("mechasaac_scripts.npcs.decrepitMech")
local SmallWorld = require("mechasaac_scripts.challenges.smallWorld")

function PostNPCInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, PostNPCInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, PostNPCInit.mainDecrepitMech, MechUtil.EntityTypes.DECREPIT_MECH)
end


function PostNPCInit:main(npc)
    SmallWorld:PostNPCInit(npc)
end

function PostNPCInit:mainDecrepitMech(npc)
    DecrepitMech:PostNPCInitDecrepitMech(npc)
end


return PostNPCInit