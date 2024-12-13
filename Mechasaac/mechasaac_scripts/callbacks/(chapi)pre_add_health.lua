local PreAddHealth = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PreAddHealth:init(mod)
    if not CustomHealthAPI then
        return
    end


    CustomHealthAPI.Library.AddCallback("Mechasaac", CustomHealthAPI.Enums.Callbacks.PRE_ADD_HEALTH, 0, PreAddHealth.main )
end


function PreAddHealth.main(player, key, hp)
    local retValA, retValB = Mechasaac:PreAddHeartsCHAPI(player, key, hp)
    if retValA ~= nil and retValB ~= nil then
        return retValA, retValB
    end
end


return PreAddHealth