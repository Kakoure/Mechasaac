local GetShaderParams = {}

local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")

function GetShaderParams:init(mod)
    mod:AddCallback(ModCallbacks.MC_GET_SHADER_PARAMS, GetShaderParams.main)
end

function GetShaderParams:main(shaderName)
    local retVal = PolarizedPlanet:GetShaderParams(shaderName)
    if retVal then
        return retVal
    end
end


return GetShaderParams