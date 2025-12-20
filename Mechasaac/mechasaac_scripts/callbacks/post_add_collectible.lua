local PostAddCollectible = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local StratagemResupplyChest = require("mechasaac_scripts.pickups.stratagemresupplychest")
local EATSupplyChest = require("mechasaac_scripts.pickups.eatsupplychest")
local CharacterSheet = require("mechasaac_scripts.items.charactersheet")
local WorkSuit = require("mechasaac_scripts.items.worksuit")
local OuterChild = require("mechasaac_scripts.items.outerChild")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")
local LightningBugs = require("mechasaac_scripts.items.lightningbugs")

function PostAddCollectible:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, PostAddCollectible.main)
    mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, PostAddCollectible.mainCharacterSheet, MechUtil.Items.CHARACTERSHEET)
    mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, PostAddCollectible.mainWorkSuit, MechUtil.Items.WORKSUIT)
    mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, PostAddCollectible.mainOuterChild, MechUtil.Items.OUTERCHILD)
    mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, PostAddCollectible.mainClimateChange, MechUtil.Items.WEATHERMACHINE)
    mod:AddCallback(ModCallbacks.MC_POST_ADD_COLLECTIBLE, PostAddCollectible.mainLightningBugs, MechUtil.Items.LIGHTNINGBUGS)
end


function PostAddCollectible:main(type, charge, firstTime, slot, varData, player)
    Mechasaac:PostAddCollectible(type, charge, firstTime, slot, varData, player)
    OuterChild:PostAddCollectible(type, charge, firstTime, slot, varData, player)
    LightningBugs:PostAddCollectible(type, charge, firstTime, slot, varData, player)
    StratagemResupplyChest:RegnerateMechChests()
    EATSupplyChest:RegnerateMechChests()
end

function PostAddCollectible:mainCharacterSheet(type, charge, firstTime, slot, varData, player)
    CharacterSheet:PostAddCollectibleCharacterSheet(type, charge, firstTime, slot, varData, player)
end

function PostAddCollectible:mainWorkSuit(type, charge, firstTime, slot, varData, player)
    WorkSuit:PostAddCollectibleWorkSuit(type, charge, firstTime, slot, varData, player)
end

function PostAddCollectible:mainOuterChild(type, charge, firstTime, slot, varData, player)
    OuterChild:PostAddCollectibleOuterChild(type, charge, firstTime, slot, varData, player)
end

function PostAddCollectible:mainClimateChange(type, charge, firstTime, slot, varData, player)
    PolarizedPlanet:PostAddCollectiblePolarizedPlanet(type, charge, firstTime, slot, varData, player)
end

function PostAddCollectible:mainLightningBugs(type, charge, firstTime, slot, varData, player)
    LightningBugs:PostAddCollectibleLightningBugs(type, charge, firstTime, slot, varData, player)
end

return PostAddCollectible