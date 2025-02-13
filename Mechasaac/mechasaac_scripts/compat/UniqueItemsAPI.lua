local UniqueItemsAPICompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = Mechasaac

function UniqueItemsAPICompat:init()
    if not UniqueItemsAPI then
        return
    end

    UniqueItemsAPI.RegisterCharacter("Mechasaac", false)
    UniqueItemsAPI.RegisterCharacter("Minisaac", false)
end



return UniqueItemsAPICompat