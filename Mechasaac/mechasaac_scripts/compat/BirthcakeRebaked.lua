local BirthcakeCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = Mechasaac

local BIRTHCAKE_SPRITE_INFO_MECHA = {SpritePath = "gfx/mechasaac_items/trinkets/mechasaac_birthcake.png"}
local BIRTHCAKE_DESC_MECHA = "Missing Module Package"
local BIRTHCAKE_ACC_DESC_MECHA = "Lvl 0 effect for unowned standard modules"
local BIRTHCAKE_EID_MECHA = {
    en_us = {"Provides a weaker effect of all unowned standard modules: {{Collectible"..MechUtil.Items.DEFENSEMODULE.."}}{{Collectible"..MechUtil.Items.MISSILEMODULE.."}}{{Collectible"..MechUtil.Items.DRONEMODULE.."}}{{Collectible"..MechUtil.Items.HARPOONMODULE.."}}{{Collectible"..MechUtil.Items.GREEDMODULE.."}}{{Collectible"..MechUtil.Items.CHAINSAWMODULE.."}}"}
}

function BirthcakeCompat:init() --Runs during the ModCallbacks.MC_POST_MODS_LOADED callback
    if not BirthcakeRebaked then
        return
    end

    BirthcakeRebaked.API:AddBirthcakeSprite(MechUtil.Players.MECHA, BIRTHCAKE_SPRITE_INFO_MECHA)
    BirthcakeRebaked.API:AddBirthcakeSprite(MechUtil.Players.MINISAAC, BIRTHCAKE_SPRITE_INFO_MECHA)

    BirthcakeRebaked.API:AddBirthcakePickupText(MechUtil.Players.MECHA, BIRTHCAKE_DESC_MECHA)
    BirthcakeRebaked.API:AddBirthcakePickupText(MechUtil.Players.MINISAAC, BIRTHCAKE_DESC_MECHA)

    BirthcakeRebaked.API:AddEIDDescription(MechUtil.Players.MECHA, BIRTHCAKE_EID_MECHA)
    BirthcakeRebaked.API:ShareEIDDescription(MechUtil.Players.MINISAAC, MechUtil.Players.MECHA)

    BirthcakeRebaked.API:AddAccurateBlurbcake(MechUtil.Players.MECHA, BIRTHCAKE_ACC_DESC_MECHA)
    BirthcakeRebaked.API:AddAccurateBlurbcake(MechUtil.Players.MINISAAC, BIRTHCAKE_ACC_DESC_MECHA)
end



return BirthcakeCompat