local PostRender = {}
local MechUtil = require("mechasaac_scripts.common")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")

function PostRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_RENDER, PostRender.main)
end


function PostRender:main()
   MechUtil.CallBackFuncs:PostRender()
   PolarizedPlanet:PostRender()
end


return PostRender