local PostPickupSelection = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")
local EATSupplyChest = require("mechasaac_scripts.pickups.eatsupplychest")

function PostPickupSelection:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_SELECTION, PostPickupSelection.main)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_SELECTION, PostPickupSelection.mainRubble, MechUtil.PickupVariants.MECHA_RUBBLE)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_SELECTION, PostPickupSelection.mainStratChest, MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST)
    mod:AddCallback(ModCallbacks.MC_POST_PICKUP_SELECTION, PostPickupSelection.mainEATChest, MechUtil.PickupVariants.EAT_SUPPLY_CHEST)
end


function PostPickupSelection:main(pickup, variant, subtype)

end

function PostPickupSelection:mainRubble(pickup, variant, subtype)
    MechRubble:PostPickupSelectionRubble(pickup, variant, subtype)
end

function PostPickupSelection:mainStratChest(pickup, variant, subtype)
    StratagemResupplyChest:PostPickupSelectionStratChest(pickup, variant, subtype)
end

function PostPickupSelection:mainEATChest(pickup, variant, subtype)
    EATSupplyChest:PostPickupSelectionEATChest(pickup, variant, subtype)
end


return PostPickupSelection