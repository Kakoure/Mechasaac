local EpiphanyCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = MechasaacMod

function EpiphanyCompat:init()
    if not Epiphany then
        return
    end

    EpiphanyCompat:AddModuleTransforms()
end


function EpiphanyCompat:AddModuleTransforms()
   
    --Durability Module

    --Defense Module

    --Missile Module

    --Drone Module

    --Harpoon Module

    --Greed Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, Isaac.GetItemIdByName("Golden Cobweb"))
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, Isaac.GetItemIdByName("Stock Fluctuation"))
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, Isaac.GetItemIdByName("Bad Company"))
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, Isaac.GetItemIdByName("Coin Case"))
    

    --SD Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.SELFDESTRUCTMODULE, Isaac.GetItemIdByName("Retribution"))
    
end

return EpiphanyCompat