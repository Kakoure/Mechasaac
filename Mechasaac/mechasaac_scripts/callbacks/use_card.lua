local UseCard = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local EAT17 = require("mechasaac_scripts.pickups.eat17")
local OuterChild = require("mechasaac_scripts.items.outerChild")

function UseCard:init(mod)
    mod:AddCallback(ModCallbacks.MC_USE_CARD, UseCard.main)
    mod:AddCallback(ModCallbacks.MC_USE_CARD, UseCard.mainEAT, MechUtil.CardSubTypes.EAT_17)
    mod:AddCallback(ModCallbacks.MC_USE_CARD, UseCard.mainRDeath, Card.CARD_REVERSE_DEATH)


     if FiendFolio then
        mod:AddCallback(ModCallbacks.MC_USE_CARD, UseCard.mainJackOfHearts, FiendFolio.ITEM.CARD.JACK_OF_HEARTS)
    end
end


function UseCard:main(card, player, useFlags)
    Mechasaac:UseCard(card, player, useFlags)
end

function UseCard:mainEAT(card, player, useFlags)
    EAT17:PostUseCardEAT17(card, player, useFlags)
end

function UseCard:mainRDeath(card, player, useFlags)
    OuterChild:PostUseCardRDeath(card, player, useFlags)
end

function UseCard:mainJackOfHearts(card, player, useFlags)
    Mechasaac:PostUseCardJackOfHearts(card, player, useFlags)
end

return UseCard