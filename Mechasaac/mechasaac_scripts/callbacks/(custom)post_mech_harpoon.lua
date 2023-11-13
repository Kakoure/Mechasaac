local PostMechHarpoon = {}
local MechUtil = require("mechasaac_scripts.common")

function PostMechHarpoon:init(mod)
    mod:AddCallback(MechUtil.Callbacks.POST_MECH_HARPOON, PostMechHarpoon.main)
end


function PostMechHarpoon:main(player, laser)

end


return PostMechHarpoon