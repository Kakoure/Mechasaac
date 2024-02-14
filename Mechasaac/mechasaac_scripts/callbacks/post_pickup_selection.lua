local PostPickupSelection = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechRubble = require("mechasaac_scripts.npcs.mechrubble")

function PostPickupSelection:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_SELECTION, PostPickupSelection.main)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_SELECTION, PostPickupSelection.mainRubble, MechUtil.EntityVariants.MECHA_RUBBLE)
end


function PostPickupSelection:main(pickup, variant, subtype)

end

function PostPickupSelection:mainRubble(pickup, variant, subtype)
    MechRubble:PostPickupSelectionRubble(pickup, variant, subtype)
end



return PostPickupSelection