local FamiliarInit = {}
local MechUtil = require("mechasaac_scripts.common")
local Robobaby3test = require("mechasaac_scripts.items.robobaby3test")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MechaDefenseDrone = require("mechasaac_scripts.familiars.mechadefensedrone")
local MediaPlayer = require("mechasaac_scripts.items.mediaplayer")
local StratagemSentry = require("mechasaac_scripts.familiars.stratagemsentry")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local MiniDeadBird = require("mechasaac_scripts.familiars.miniDeadBird")
local MiniIncubus = require("mechasaac_scripts.familiars.miniIncubus")
local MiniWisp = require("mechasaac_scripts.familiars.miniWisp")
local MedicalDrone = require("mechasaac_scripts.familiars.medicalDrone")

function FamiliarInit:init(mod)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.main)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainRobobaby3, MechUtil.FamiliarVariants.ROBOBABY3TEST)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainMediaPlayer, MechUtil.FamiliarVariants.MEDIA_PLAYER)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainMechaDrone, MechUtil.FamiliarVariants.MECHA_DRONE)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainMechaDefenseDrone, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainStratagemSentry, MechUtil.FamiliarVariants.STRATAGEM_SENTRY)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainCustomMini, MechUtil.FamiliarVariants.CUSTOM_MINISAAC)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainMiniDeadBird, MechUtil.FamiliarVariants.CUSTOM_MINISAAC_DEADBIRD)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainMiniIncubus, MechUtil.FamiliarVariants.CUSTOM_MINISAAC_INCUBUS)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainWisp, FamiliarVariant.WISP)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, FamiliarInit.mainMedicalDrone, MechUtil.FamiliarVariants.MEDICAL_DRONE)
end


function FamiliarInit:main(baby)

end

function FamiliarInit:mainRobobaby3(baby)
    Robobaby3test:FamiliarInitRobobaby3(baby)
end

function FamiliarInit:mainMediaPlayer(familiar)
    MediaPlayer:FamiliarInitMediaPlayer(familiar)
end

function FamiliarInit:mainMechaDrone(baby)
    MechaDrone:FamiliarInitDrone(baby)
end

function FamiliarInit:mainMechaDefenseDrone(baby)
    MechaDefenseDrone:FamiliarInitDrone(baby)
end

function FamiliarInit:mainStratagemSentry(baby)
    StratagemSentry:FamiliarInitStratagemSentry(baby)
end

function FamiliarInit:mainCustomMini(baby)
    CustomMini:FamiliarInitCustomMini(baby)
end

function FamiliarInit:mainMiniDeadBird(baby)
    MiniDeadBird:FamiliarInitMiniDeadBird(baby)
end

function FamiliarInit:mainMiniIncubus(baby)
    MiniIncubus:FamiliarInitMiniIncubus(baby)
end

function FamiliarInit:mainWisp(baby)
    MiniWisp:FamiliarInitMiniWisp(baby)
end

function FamiliarInit:mainMedicalDrone(baby)
    MedicalDrone:FamiliarInitDrone(baby)
end


return FamiliarInit