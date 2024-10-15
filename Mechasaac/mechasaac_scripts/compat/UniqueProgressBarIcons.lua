local ProgressBarCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = MechasaacMod

function ProgressBarCompat:init()
    if not UniqueProgressBarIcon then
        return
    end

   UniqueProgressBarIcon.SetIcon(MechUtil.Players.MINISAAC, "gfx/compat/eid_minisaac_icon.anm2", "IconCentered")
   UniqueProgressBarIcon.SetIcon(MechUtil.Players.MINISAAC_PURE, "gfx/compat/eid_minisaac_icon.anm2", "IconCentered")
end



return ProgressBarCompat