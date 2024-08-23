local PostBombInit = {}
local MechUtil = require("mechasaac_scripts.common")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")
local EATMissile = require("mechasaac_scripts.projectiles.eatmissile")
local PhotonBombs = require("mechasaac_scripts.items.photonBombs")

function PostBombInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_INIT, PostBombInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_INIT, PostBombInit.mainMechMissile, MechUtil.BombVariants.MECHA_MISSILE)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_INIT, PostBombInit.mainEATMissile, MechUtil.BombVariants.EAT_MISSILE)
end


function PostBombInit:main(bomb)
   PhotonBombs:PostBombInit(bomb)
end

function PostBombInit:mainMechMissile(bomb)
    MechMissile:PostBombInitMechMissile(bomb)
end

function PostBombInit:mainEATMissile(bomb)
    EATMissile:PostBombInitEATMissile(bomb)
end

return PostBombInit