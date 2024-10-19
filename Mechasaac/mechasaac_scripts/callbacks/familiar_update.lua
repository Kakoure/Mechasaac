local FamiliarUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Robobaby3test = require("mechasaac_scripts.items.robobaby3test")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MechaDefenseDrone = require("mechasaac_scripts.familiars.mechadefensedrone")
local MechRubble = require("mechasaac_scripts.pickups.mechrubble")
local MediaPlayer = require("mechasaac_scripts.items.mediaplayer")
local StratagemSentry = require("mechasaac_scripts.familiars.stratagemsentry")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local MiniDeadBird = require("mechasaac_scripts.familiars.miniDeadBird")
local MiniIncubus = require("mechasaac_scripts.familiars.miniIncubus")
local MiniWisp = require("mechasaac_scripts.familiars.miniWisp")
local MedicalDrone = require("mechasaac_scripts.familiars.medicalDrone")

function FamiliarUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.main)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainRobobaby3, MechUtil.FamiliarVariants.ROBOBABY3TEST)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainMediaPlayer, MechUtil.FamiliarVariants.MEDIA_PLAYER)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainDrone, MechUtil.FamiliarVariants.MECHA_DRONE)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainDefenseDrone, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainStratagemSentry, MechUtil.FamiliarVariants.STRATAGEM_SENTRY)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainCustomMini, MechUtil.FamiliarVariants.CUSTOM_MINISAAC)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainMiniDeadBird, MechUtil.FamiliarVariants.CUSTOM_MINISAAC_DEADBIRD)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainMiniIncubus, MechUtil.FamiliarVariants.CUSTOM_MINISAAC_INCUBUS)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainWisp, FamiliarVariant.WISP)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainMedicalDrone, MechUtil.FamiliarVariants.MEDICAL_DRONE)
end


function FamiliarUpdate:main(baby)

end

function FamiliarUpdate:mainRobobaby3(baby)
    Robobaby3test:FamiliarUpdateRobobaby3(baby)
end

function FamiliarUpdate:mainDrone(baby)
    MechaDrone:FamiliarUpdateDrone(baby)
end

function FamiliarUpdate:mainDefenseDrone(baby)
    MechaDefenseDrone:FamiliarUpdateDrone(baby)
end

function FamiliarUpdate:mainMediaPlayer(familiar)
    MediaPlayer:FamiliarUpdateMediaPlayer(familiar)
end

function FamiliarUpdate:mainStratagemSentry(familiar)
    StratagemSentry:FamiliarUpdateStratagemSentry(familiar)
end

function FamiliarUpdate:mainCustomMini(familiar)
    CustomMini:FamiliarUpdateCustomMini(familiar)
end

function FamiliarUpdate:mainMiniDeadBird(familiar)
    MiniDeadBird:FamiliarUpdateMiniDeadBird(familiar)
end

function FamiliarUpdate:mainMiniIncubus(baby)
    MiniIncubus:FamiliarUpdateMiniIncubus(baby)
end

function FamiliarUpdate:mainWisp(baby)
    MiniWisp:FamiliarUpdateMiniWisp(baby)
end

function FamiliarUpdate:mainMedicalDrone(baby)
    MedicalDrone:FamiliarUpdateDrone(baby)
end


return FamiliarUpdate