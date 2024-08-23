local PostBombUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")
local EATMissile = require("mechasaac_scripts.projectiles.eatmissile")
local PhotonBombs = require("mechasaac_scripts.items.photonBombs")


function PostBombUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_UPDATE, PostBombUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_UPDATE, PostBombUpdate.mainMechMissile, MechUtil.BombVariants.MECHA_MISSILE)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_UPDATE, PostBombUpdate.mainEATMissile, MechUtil.BombVariants.EAT_MISSILE)
end


function PostBombUpdate:main(bomb)
    PhotonBombs:PostBombUpdate(bomb)
end

function PostBombUpdate:mainMechMissile(bomb)
    MechMissile:PostBombUpdateMechMissile(bomb)
end

function PostBombUpdate:mainEATMissile(bomb)
    EATMissile:PostBombUpdateEATMissile(bomb)
end


return PostBombUpdate