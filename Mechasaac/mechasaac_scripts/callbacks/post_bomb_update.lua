local PostBombUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")

function PostBombUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_UPDATE, PostBombUpdate.main)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_UPDATE, PostBombUpdate.mainMechMissile, MechUtil.EntityVariants.MECHA_MISSILE)
end


function PostBombUpdate:main(bomb)
end

function PostBombUpdate:mainMechMissile(bomb)
    MechMissile:PostBombUpdateMechMissile(bomb)
end

return PostBombUpdate