local PostRender = {}
local MechUtil = require("mechasaac_scripts.common")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")
local SupportDrone = require("mechasaac_scripts.familiars.mechasupportdrone")

function PostRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_RENDER, PostRender.main)
end


function PostRender:main()
   MechUtil.CallBackFuncs:PostRender()
   PolarizedPlanet:PostRender()
   SupportDrone:PostRender()
end


return PostRender