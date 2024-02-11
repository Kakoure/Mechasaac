local MechUtil = require("mechasaac_scripts.common")
local DefenseDrone = {}

--Callback Funcs--
function DefenseDrone:FamiliarInitDrone(drone)

end

function DefenseDrone:FamiliarUpdateDrone(drone)
    DefenseDrone:HandleLevelChange(drone)
end

function DefenseDrone:FamiliarRenderDrone(drone)
    DefenseDrone:RenderBody(drone)
    DefenseDrone:RenderEye(drone)
end

--Drone Funcs--
function DefenseDrone:GetDrone(drone)
    local data = drone:GetData()
    local sprite = drone:GetSprite()
    sprite:Play("Idle", true)
    drone:AddToOrbit(2)
    --drone eye stuff
    data.Mechasaac_DroneEye = Sprite()
    data.Mechasaac_DroneEye:Load(MechUtil.AnmPaths.MECHA_DRONE_EYE, true)
    data.Mechasaac_DroneEye:Play("Idle", true)
end

function DefenseDrone:HandleLevelChange(drone)
    local data = drone:GetData()
    local level = data.Mechasaac_DroneSetLvl
    if level == nil then
        return
    end
    if not data.Mechasaac_DroneLvl or data.Mechasaac_DroneLvl ~= level then
        data.Mechasaac_DroneLvl = level

        local droneType = MechUtil.Funcs:Clamp(level - 1, 0, 3)

        local droneAnimPath = MechUtil.AnmPaths.MECHA_DEFENSE_DRONEBASE .. droneType .. ".anm2"
        drone:GetSprite():Load(droneAnimPath, true)
        drone:GetSprite():Play("Idle", true)


        local droneEyeAnimPath = MechUtil.AnmPaths.MECHA_DEFENSE_DRONE_EYEBASE .. droneType .. ".anm2"
        data.Mechasaac_DroneEye:Load(droneEyeAnimPath, true)
        data.Mechasaac_DroneEye:Play("Idle", true)
    end

end

return DefenseDrone