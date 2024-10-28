
local MechUtil = require("mechasaac_scripts.common")
local MechImGui = require("mechasaac_scripts.misc.imgui")

local PostSaveSlotLoad = {}

function PostSaveSlotLoad:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_SAVESLOT_LOAD, PostSaveSlotLoad.main)
end


function PostSaveSlotLoad:main(saveSlot, isSlotSelected, rawSlot)
    MechImGui:OnSaveSlotLoad(saveSlot, isSlotSelected, rawSlot)
end

return PostSaveSlotLoad