local PreEntitySpawn = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PreEntitySpawn:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_ENTITY_SPAWN, PreEntitySpawn.main)
end


function PreEntitySpawn:main(type, variant, subType, position, velocity, spawner, seed)
end


return PreEntitySpawn