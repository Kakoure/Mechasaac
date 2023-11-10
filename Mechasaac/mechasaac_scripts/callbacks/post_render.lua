local PostRender = {}
local MechUtil = require("mechasaac_scripts.common")

function PostRender:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_RENDER, PostRender.main)
end


function PostRender:main()
   MechUtil.CallBackFuncs:PostRender()
end


return PostRender