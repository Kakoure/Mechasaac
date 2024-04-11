local PostPlayerRender = {}
local MechUtil = require("mechasaac_scripts.common")
local StratagemSphere = require("mechasaac_scripts.items.stratagemsphere")

function PostPlayerRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_RENDER, PostPlayerRender.main)
    mod:AddCallback(ModCallbacks.MC_POST_PLAYER_RENDER, PostPlayerRender.mainPlayer, PlayerVariant.PLAYER)
end


function PostPlayerRender:main(player, offset)
end

function PostPlayerRender:mainPlayer(player, offset)
    StratagemSphere:PostPlayerRender(player, offset)
end


return PostPlayerRender