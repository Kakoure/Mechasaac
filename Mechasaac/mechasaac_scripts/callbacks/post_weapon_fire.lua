local PostWeaponFire = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PostWeaponFire:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_WEAPON_FIRE, PostWeaponFire.main)
end


function PostWeaponFire:main(wep, fireDir, isShooting, isInterpolated)
    Mechasaac:PostWeaponFire(wep, fireDir, isShooting, isInterpolated)
end


return PostWeaponFire