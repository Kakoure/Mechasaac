local PostRenderHearts = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local DavidB = require("mechasaac_scripts.characters.davidb")

function PostRenderHearts:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYERHUD_RENDER_HEARTS, PostRenderHearts.main)
end


function PostRenderHearts:main(offset, heartSprite, position, unknown, player)
    Mechasaac:PostPlayerHUDRenderHearts(offset, heartSprite, position, unknown, player)
    DavidB:PostPlayerHUDRenderHearts(offset, heartSprite, position, unknown, player)
end


return PostRenderHearts