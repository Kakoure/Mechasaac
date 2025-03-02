local PostEntityKill = {}
local MechUtil = require("mechasaac_scripts.common")
local MedicalHarpoon = require("mechasaac_scripts.projectiles.medicalHarpoon")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local CharacterSheet = require("mechasaac_scripts.items.charactersheet")


function PostEntityKill:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_ENTITY_KILL, PostEntityKill.main)
    mod:AddCallback(ModCallbacks.MC_POST_ENTITY_KILL, PostEntityKill.mainFamiliar, EntityType.ENTITY_FAMILIAR)
end


function PostEntityKill:main(entity)
    MedicalHarpoon:PostEntityKill(entity)
end

function PostEntityKill:mainFamiliar(entity)
    Mechasaac:PostFamiliarKill(entity)
    CharacterSheet:PostFamiliarKill(entity)
end

return PostEntityKill