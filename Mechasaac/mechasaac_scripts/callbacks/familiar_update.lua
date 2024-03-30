local FamiliarUpdate = {}
local MechUtil = require("mechasaac_scripts.common")
local Robobaby3test = require("mechasaac_scripts.items.robobaby3test")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local MechaDefenseDrone = require("mechasaac_scripts.familiars.mechadefensedrone")
local MechRubble = require("mechasaac_scripts.npcs.mechrubble")
local MediaPlayer = require("mechasaac_scripts.items.mediaplayer")

function FamiliarUpdate:init(mod)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.main)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainRobobaby3, MechUtil.FamiliarVariants.ROBOBABY3TEST)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainMediaPlayer, MechUtil.FamiliarVariants.MEDIA_PLAYER)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainDrone, MechUtil.FamiliarVariants.MECHA_DRONE)
    mod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, FamiliarUpdate.mainDefenseDrone, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE)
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

return FamiliarUpdate