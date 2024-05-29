local UseCard = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local EAT17 = require("mechasaac_scripts.pickups.eat17")

function UseCard:init(mod)
    mod:AddCallback(ModCallbacks.MC_USE_CARD, UseCard.main)
    mod:AddCallback(ModCallbacks.MC_USE_CARD, UseCard.mainEAT, MechUtil.CardSubTypes.EAT_17)
end


function UseCard:main(card, player, useFlags)
    Mechasaac:UseCard(card, player, useFlags)
end

function UseCard:mainEAT(card, player, useFlags)
    EAT17:PostUseCardEAT17(card, player, useFlags)
end

return UseCard