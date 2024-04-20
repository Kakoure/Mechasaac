local PreBombCollision = {}
local MechUtil = require("mechasaac_scripts.common")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")
local EATMissile = require("mechasaac_scripts.projectiles.eatmissile")


function PreBombCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_BOMB_COLLISION, PreBombCollision.main)
    mod:AddCallback(ModCallbacks.MC_PRE_BOMB_COLLISION, PreBombCollision.mainMechMissile, MechUtil.BombVariants.MECHA_MISSILE)
    mod:AddCallback(ModCallbacks.MC_PRE_BOMB_COLLISION, PreBombCollision.mainEATMissile, MechUtil.BombVariants.EAT_MISSILE)
end


function PreBombCollision:main(bomb, collider, low)

end

function PreBombCollision:mainMechMissile(bomb, collider, low)
    local retVal = MechMissile:PreBombCollisionMechMissile(bomb, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function PreBombCollision:mainEATMissile(bomb, collider, low)
    local retVal = EATMissile:PreBombCollisionEATMissile(bomb, collider, low)
    if retVal ~= nil then
        return retVal
    end
end


return PreBombCollision