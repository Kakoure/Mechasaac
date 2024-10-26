local SheriffCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = MechasaacMod

function SheriffCompat:init()
    if not Sheriff then
        return
    end

    SheriffCompat:AddModuleTransforms()
end


function SheriffCompat:AddModuleTransforms()
   
    --Durability Module

    --Defense Module

    --Missile Module

    --Drone Module

    --Harpoon Module

    --Greed Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, Sheriff.Items.BanditsBandana.ID)

    --SD Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.SELFDESTRUCTMODULE, Sheriff.Items.TenGallonHat.ID)

end

return SheriffCompat