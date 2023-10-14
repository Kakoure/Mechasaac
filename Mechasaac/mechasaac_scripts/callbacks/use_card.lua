local UseCard = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function UseCard:init(mod)
    mod:AddCallback(ModCallbacks.MC_USE_CARD, UseCard.main)
end


function UseCard:main(card, player, useFlags)
    Mechasaac:UseCard(card, player, useFlags)
end


return UseCard