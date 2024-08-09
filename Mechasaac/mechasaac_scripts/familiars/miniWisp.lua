local MechUtil = require("mechasaac_scripts.common")
local MiniWisp = {}


--Callback Funcs--

function MiniWisp:FamiliarInitMiniWisp(familiar)

end

function MiniWisp:FamiliarUpdateMiniWisp(familiar)
    MiniWisp:OrbitMinisaac(familiar)
end

function MiniWisp:FamiliarRenderMiniWisp(familiar, renderOffset)
   
end

--Familiar Funcs--

function MiniWisp:OrbitMinisaac(familiar, renderOffset)

    if familiar.SubType ~= MechUtil.Items.CHARACTERSHEET or not familiar.SpawnerEntity then
        return
    end

    familiar.OrbitDistance = Vector(25, 25)
    familiar.Velocity = familiar:GetOrbitPosition(familiar.SpawnerEntity.Position + familiar.SpawnerEntity.Velocity) - familiar.Position
    
end

return MiniWisp