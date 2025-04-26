local SheriffCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = Mechasaac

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
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, Sheriff.Items.GlassBullets)

    --Greed Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.GREEDMODULE, Sheriff.Items.BanditsBandana.ID)

    --SD Module
    MechUtil.Funcs:ModuleWhitelistItem(MechUtil.Items.CHAINSAWMODULE, Sheriff.Items.TenGallonHat.ID)

end

return SheriffCompat