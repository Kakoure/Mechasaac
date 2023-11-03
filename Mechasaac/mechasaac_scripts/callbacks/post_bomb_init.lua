local PostBombInit = {}
local MechUtil = require("mechasaac_scripts.common")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")

function PostBombInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_INIT, PostBombInit.main)
    mod:AddCallback(ModCallbacks.MC_POST_BOMB_INIT, PostBombInit.mainMechMissile, MechUtil.EntityVariants.MECHA_MISSILE)
end


function PostBombInit:main(bomb)
   
end

function PostBombInit:mainMechMissile(bomb)
    MechMissile:PostBombInitMechMissile(bomb)
end

return PostBombInit