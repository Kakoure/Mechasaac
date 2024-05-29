local PreSpawnCleanAward = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")

function PreSpawnCleanAward:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_SPAWN_CLEAN_AWARD, PreSpawnCleanAward.main)
end


function PreSpawnCleanAward:main(rng, spawnPos)
    Mechasaac:PreSpawnCleanAward(rng, spawnPos)
    CustomMini:PreSpawnCleanAward(rng, spawnPos)
end


return PreSpawnCleanAward