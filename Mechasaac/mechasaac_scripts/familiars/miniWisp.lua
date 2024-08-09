local MechUtil = require("mechasaac_scripts.common")
local MiniWisp = {}


--Callback Funcs--

function MiniWisp:FamiliarInitMiniWisp(familiar)

end

function MiniWisp:FamiliarUpdateMiniWisp(familiar)
    MiniWisp:ValidateSpawnerEntity(familiar)
    MiniWisp:CheckStopShootAnim(familiar)
    MiniWisp:OrbitMinisaac(familiar)
end

function MiniWisp:FamiliarRenderMiniWisp(familiar, renderOffset)
   
end

--Familiar Funcs--

function MiniWisp:ValidateSpawnerEntity(familiar)
    if familiar.SubType ~= MechUtil.Items.CHARACTERSHEET then
        return
    end

    if not familiar.SpawnerEntity or (familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer()) then
        local newOwner = nil

        local miniBeths = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, MechUtil.CustomMinisaacSubTypes.BETHANY)
        for key, value in pairs(miniBeths) do
            newOwner = value
            familiar.SpawnerEntity = value:ToFamiliar()
            return
        end

        if not newOwner then
            familiar:Remove()
        end
    end

    if familiar.SpawnerEntity and familiar.SpawnerEntity:ToFamiliar() then
        if not familiar.SpawnerEntity:Exists() then
            familiar:Die()
        end
    end


end

function MiniWisp:OrbitMinisaac(familiar, renderOffset)

    if familiar.SubType ~= MechUtil.Items.CHARACTERSHEET or not familiar.SpawnerEntity then
        return
    end

    familiar.OrbitDistance = Vector(25, 25)
    familiar.Velocity = familiar:GetOrbitPosition(familiar.SpawnerEntity.Position + familiar.SpawnerEntity.Velocity) - familiar.Position
    
end

function MiniWisp:CheckStopShootAnim(familiar)
    if familiar.SubType ~= MechUtil.Items.CHARACTERSHEET or not familiar.SpawnerEntity then
        return
    end

    local data = familiar:GetData()

    if data.MiniWisp_LastFiredFrame and Game():GetFrameCount() - data.MiniWisp_LastFiredFrame > 3 then
        familiar:PlayFloatAnim(Direction.RIGHT)
        data.MiniWisp_LastFiredFrame = nil
    end


end


return MiniWisp