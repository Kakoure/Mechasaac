local PreFamiliarRender = {}
local MechUtil = require("mechasaac_scripts.common")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")


function PreFamiliarRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_FAMILIAR_RENDER, PreFamiliarRender.main)
    mod:AddCallback(ModCallbacks.MC_PRE_FAMILIAR_RENDER, PreFamiliarRender.mainCustomMini, MechUtil.FamiliarVariants.CUSTOM_MINISAAC)
end


function PreFamiliarRender:main(familiar, renderOffset)

end

function PreFamiliarRender:mainCustomMini(familiar, renderOffset)
    local retVal = CustomMini:PreFamiliarRenderCustomMini(familiar, renderOffset)
    if retVal ~= nil then
        return retVal
    end
end


return PreFamiliarRender