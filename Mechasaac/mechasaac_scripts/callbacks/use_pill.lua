local UsePill = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function UsePill:init(mod)
    mod:AddCallback(ModCallbacks.MC_USE_CARD, UsePill.main)
end


function UsePill:main(pillEffect, player, useFlags)
    Mechasaac:UsePill(pillEffect, player, useFlags)
end


return UsePill