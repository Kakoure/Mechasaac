local TearGridCollision = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local DavidB = require("mechasaac_scripts.characters.davidb")

function TearGridCollision:init(mod)
    mod:AddCallback(ModCallbacks.MC_TEAR_GRID_COLLISION, TearGridCollision.main)
end


function TearGridCollision:main(tear, gridIndex, gridEntity)
    DavidB:TearGridCollision(tear, gridIndex, gridEntity)
end


return TearGridCollision