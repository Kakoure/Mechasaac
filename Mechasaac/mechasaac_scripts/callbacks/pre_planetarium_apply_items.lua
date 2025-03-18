local PrePlanetariumApplyItems = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")


function PrePlanetariumApplyItems:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PLANETARIUM_APPLY_ITEMS, PrePlanetariumApplyItems.main)
end


function PrePlanetariumApplyItems:main(chance)
    local retVal = Mechasaac:PrePlanetariumApplyItems(chance)
    if retVal ~= nil then
        return retVal
    end
end


return PrePlanetariumApplyItems