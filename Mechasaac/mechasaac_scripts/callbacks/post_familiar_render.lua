local FamiliarRender = {}
local MechUtil = require("mechasaac_scripts.common")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MechaDefenseDrone = require("mechasaac_scripts.familiars.mechadefensedrone")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local MiniWisp = require("mechasaac_scripts.familiars.miniWisp")
local MedicalDrone = require("mechasaac_scripts.familiars.medicalDrone")
local MechChainsaw = require("mechasaac_scripts.effects.mechChainsaw")


function FamiliarRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.mainDrone, MechUtil.FamiliarVariants.MECHA_DRONE)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.mainDefenseDrone, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.mainCustomMini, MechUtil.FamiliarVariants.CUSTOM_MINISAAC)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.mainWisp, FamiliarVariant.WISP)
    mod:AddCallback(ModCallbacks.MC_POST_FAMILIAR_RENDER, FamiliarRender.mainMedicalDrone, MechUtil.FamiliarVariants.MEDICAL_DRONE)
end


function FamiliarRender:main(baby, renderOffset)

end


function FamiliarRender:mainDrone(baby, renderOffset)
    MechaDrone:FamiliarRenderDrone(baby, renderOffset)
    MechChainsaw:FamiliarRenderDrone(baby, renderOffset)
end

function FamiliarRender:mainDefenseDrone(baby, renderOffset)
    MechaDefenseDrone:FamiliarRenderDrone(baby, renderOffset)
end

function FamiliarRender:mainCustomMini(baby, renderOffset)
    CustomMini:FamiliarRenderCustomMini(baby, renderOffset)
end

function FamiliarRender:mainWisp(baby, renderOffset)
    MiniWisp:FamiliarRenderMiniWisp(baby, renderOffset)
end

function FamiliarRender:mainMedicalDrone(baby, renderOffset)
    MedicalDrone:FamiliarRenderDrone(baby, renderOffset)
end


return FamiliarRender