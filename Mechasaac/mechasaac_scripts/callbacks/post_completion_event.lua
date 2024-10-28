local PostCompletionEvent = {}
local MechUtil = require("mechasaac_scripts.common")
local CompletionUnlocks = require("mechasaac_scripts.misc.completionUnlocks")
local MechImGui = require("mechasaac_scripts.misc.imgui")



function PostCompletionEvent:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_COMPLETION_EVENT, PostCompletionEvent.main)
end


function PostCompletionEvent:main(completionType)
    CompletionUnlocks:PostCompletionEvent(completionType)
    MechImGui:UpdateUnlockBoxValues()
end



return PostCompletionEvent