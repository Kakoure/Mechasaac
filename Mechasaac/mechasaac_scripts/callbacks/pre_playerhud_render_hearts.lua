local PreRenderHearts = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")

function PreRenderHearts:init(mod)
    mod:AddCallback(ModCallbacks.MC_PRE_PLAYERHUD_RENDER_HEARTS, PreRenderHearts.main)

end


function PreRenderHearts:main(offset, heartSprite, position, unknown, player)

end




return PreRenderHearts