local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local MechImGui = require("mechasaac_scripts.misc.imgui")
local ConfigSettings = {}

local menu = "Mechasaac"

function ConfigSettings:init()
    local settingsSave = SaveManager.GetSettingsSave()
    if not settingsSave then
        return
    end
    if not settingsSave.AchievementsEnabled then
        settingsSave.AchievementsEnabled = true
    end

    if not settingsSave.WarningBeepEnabled then
        settingsSave.WarningBeepEnabled = true
    end


    MechImGui:UpdateUnlockBoxValues()
end


return ConfigSettings