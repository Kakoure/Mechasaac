local FFCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = Mechasaac

function FFCompat:init()
    if not FiendFolio then
        return
    end

    FFCompat:AddModuleTransforms()
    FFCompat:AddFuzzyRefs()
    FFCompat:AddStackableItems()
    FFCompat:AddGenericObjectCharges()
end


function FFCompat:AddModuleTransforms()
    if not FiendFolio.ITEM.COLLECTIBLE then
        return
    end

    --Durability Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.DURABILITYMODULE, FiendFolio.ITEM.COLLECTIBLE.X10BADUMP)

    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.DURABILITYMODULE, FiendFolio.ITEM.COLLECTIBLE.FIENDS_THIRD_LEG)

    --Defense Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.DEFENSEMODULE, FiendFolio.ITEM.COLLECTIBLE.SLIPPYS_HEART)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.DEFENSEMODULE, FiendFolio.ITEM.COLLECTIBLE.CHIRUMIRU)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.DEFENSEMODULE, FiendFolio.ITEM.COLLECTIBLE.MIME_DEGREE)

    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.DEFENSEMODULE, FiendFolio.ITEM.COLLECTIBLE.FIENDS_THIRD_LEG)

    --Missile Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.MISSILEMODULE, FiendFolio.ITEM.COLLECTIBLE.MUSCA)

    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.MISSILEMODULE, FiendFolio.ITEM.COLLECTIBLE.FIENDS_THIRD_LEG)

    --Drone Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.DRONEMODULE, FiendFolio.ITEM.COLLECTIBLE.PAGE_OF_VIRTUES)

    --Harpoon Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.HARPOONMODULE, FiendFolio.ITEM.COLLECTIBLE.PYROMANCY)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.HARPOONMODULE, FiendFolio.ITEM.COLLECTIBLE.LIL_MINX)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.HARPOONMODULE, FiendFolio.ITEM.COLLECTIBLE.SMALL_PIPE)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.HARPOONMODULE, FiendFolio.ITEM.COLLECTIBLE.INFINITY_VOLT)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.HARPOONMODULE, FiendFolio.ITEM.COLLECTIBLE.PET_PEEVE)

    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.HARPOONMODULE, FiendFolio.ITEM.COLLECTIBLE.FIENDS_THIRD_LEG)

    --Greed Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.DADS_WALLET)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.SECRET_STASH)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.PENNY_ROLL)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.EVIL_STICKER)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.DICE_GOBLIN)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.SPINDLE)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.SACK_OF_SPICY)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.CRAZY_JACKPOT)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.GOLDEN_POPSICLE)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.BRICK_FIGURE)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.TOKEN_BAG)

    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, FiendFolio.ITEM.COLLECTIBLE.FIENDS_THIRD_LEG)

    --SD Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.SELFDESTRUCTMODULE, FiendFolio.ITEM.COLLECTIBLE.SPARE_RIBS)
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.SELFDESTRUCTMODULE, FiendFolio.ITEM.COLLECTIBLE.CETUS)

    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.SELFDESTRUCTMODULE, FiendFolio.ITEM.COLLECTIBLE.FIENDS_THIRD_LEG)
end



function FFCompat:AddFuzzyRefs()
    if not FiendFolio.ReferenceItems then
        return
    end

    if FiendFolio.ReferenceItems.Passives then
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.MEDIAPLAYER,               Reference = "DVD Screensavers"})
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.BREACHINGBOMBS,            Reference = "Door Kickers", Partial = true})
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.ATGMISSILES,               Reference = "Risk of Rain"})
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.WARPCAP,                   Reference = "Library of Ruina"})
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.WORKSUIT,                  Reference = "Lethal Company"})
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.CHARACTERSHEET,            Reference = "Dungeons and Dragons"})
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.MEDICALDRONE,              Reference = "Limbus Company", Partial = true})
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.OLDDATA,                   Reference = "Inscryption"})
        table.insert(FiendFolio.ReferenceItems.Passives, {ID = MechUtil.Items.CLIMATECHANGE,             Reference = "Science"})
    end

    if FiendFolio.ReferenceItems.Actives then
        table.insert(FiendFolio.ReferenceItems.Actives, {ID = MechUtil.Items.STRATAGEMSPHERE,           Reference = "HELLDIVERS"})
    end
end

function FFCompat:AddStackableItems()
    FiendFolio:AddStackableItems({
        MechUtil.Items.ATGMISSILES,
        MechUtil.Items.CHARACTERSHEET,
        MechUtil.Items.MEDICALDRONE,
        MechUtil.Items.MEDIAPLAYER,
    })

end

function FFCompat:AddGenericObjectCharges()
    FiendFolio.PocketObjectMimicCharges[MechUtil.CardObjects.EAT_17] = 3
end



return FFCompat