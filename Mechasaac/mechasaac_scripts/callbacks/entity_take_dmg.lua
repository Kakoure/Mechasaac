local EntityTakeDmg = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")


function EntityTakeDmg:init(mod)
    mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, EntityTakeDmg.main)
    mod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, EntityTakeDmg.mainPlayer, EntityType.ENTITY_PLAYER)
end


function EntityTakeDmg:main(entity, amount, damageFlags, source, countdownframes)

end

function EntityTakeDmg:mainPlayer(entity, amount, damageFlags, source, countdownframes)
    local retVal = Mechasaac:EntityTakeDmgPlayer(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

return EntityTakeDmg