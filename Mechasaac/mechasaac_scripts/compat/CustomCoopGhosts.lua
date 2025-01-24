local CustomCoopGhostsCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = Mechasaac

function CustomCoopGhostsCompat:init()
    if CustomCoopGhost then
        CustomCoopGhost.ChangeSkin(MechUtil.Players.MECHA, MechUtil.ImagePaths.MECHALOCALGHOST) --Not sure when exactly this would be triggered but I already made the sprites so why not
        CustomCoopGhost.ChangeSkin(MechUtil.Players.MINISAAC, MechUtil.ImagePaths.MECHALOCALGHOSTMINI)
        CustomCoopGhost.ChangeSkin(MechUtil.Players.MINISAAC_PURE, MechUtil.ImagePaths.MECHALOCALGHOSTMINI)
    end
end

return CustomCoopGhostsCompat