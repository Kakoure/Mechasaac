local UniqueMinisaacsCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = Mechasaac

function UniqueMinisaacsCompat:init()
    if not UniqueMinisaacs then
        return
    end

    UniqueMinisaacsCompat:AddMinisaacData()
end


function UniqueMinisaacsCompat:AddMinisaacData()
    UniqueMinisaacs.CharacterData[MechUtil.Players.MECHA] = {
        Name = "Mechasaac",
        Filename = "mechasaac",
        AppendSkinColor = true,
    }
end


return UniqueMinisaacsCompat