local PrePlayerAddHearts = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PrePlayerAddHearts:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYER_ADD_HEARTS, PrePlayerAddHearts.main)
end


function PrePlayerAddHearts:main(player, amount, addhealthType, optionalArg)
    local amount = amount
    local retVal = Mechasaac:PrePlayerAddHearts(player, amount, addhealthType, optionalArg)
    if retVal ~= nil then
        amount = retVal
    end
    return amount
end


return PrePlayerAddHearts