local InputAction = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")


function InputAction:init(mod)
    mod:AddCallback(ModCallbacks.MC_INPUT_ACTION, InputAction.main)
end


function InputAction:main(entity, inputHook, buttonAction)
    local retVal = Mechasaac:InputAction(entity, inputHook, buttonAction)
    if retVal ~= nil then
        return retVal
    end
end


return InputAction