local TriggerPlayerDeathPostRevive = {}
local MechUtil = require("mechasaac_scripts.common")
local OuterChild = require("mechasaac_scripts.items.outerChild")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function TriggerPlayerDeathPostRevive:init(mod)
    mod:AddCallback(ModCallbacks.MC_TRIGGER_PLAYER_DEATH_POST_CHECK_REVIVES, TriggerPlayerDeathPostRevive.main)
end


function TriggerPlayerDeathPostRevive:main(player)
     local retVal = Mechasaac:TriggerPlayerDeathPostRevive(player)
     if retVal ~= nil then
          return retVal
     end

     retVal = OuterChild:TriggerPlayerDeathPostRevive(player)
     if retVal ~= nil then
          return retVal
     end
end


return TriggerPlayerDeathPostRevive