local MechUtil = require("mechasaac_scripts.common")
local CompletionUnlocks = require("mechasaac_scripts.misc.completionUnlocks")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local MechImGui = {}

local menu = "Mechasaac"


function MechImGui:init()
    MechImGui:CreateMenu()
end

function MechImGui:CreateMenu()
	if not ImGui.ElementExists(menu) then
		ImGui.CreateMenu(menu, "\u{f544} Mechasaac")
		ImGui.AddElement(menu, "Mechasaac_SettingButton", ImGuiElement.MenuItem, "\u{f013} Mod Settings")
		ImGui.CreateWindow("Mechasaac_SettingWindow", "Mechasaac Settings")
		ImGui.LinkWindowToElement("Mechasaac_SettingWindow", "Mechasaac_SettingButton")
	end
end

function MechImGui:CreateImguiWindows()
    ImGui.AddTabBar("Mechasaac_SettingWindow", "Mechasaac_SettingsTabs")
    ImGui.AddTab("Mechasaac_SettingsTabs", "Mechasaac_GeneralTab", "General")
    ImGui.AddTab("Mechasaac_SettingsTabs", "Mechasaac_UnlocksTab", "Unlocks")

    for _, setting in ipairs(MechUtil.SettingsOrdered) do
        if setting.ElementType == "Checkbox" then
            local varName = MechUtil.Funcs:GetSettingsVarName(setting)
		    local elementName = MechUtil.Funcs:GetSettingsVarName(setting, true)
		    ImGui.AddCheckbox(setting.ParentElement, elementName, setting.Name,
                function(bool)
                    local settingsSave = SaveManager.GetSettingsSave()
                    if not settingsSave then return end
                    settingsSave[varName] = bool
                    SaveManager.Save()
                end,
			    MechUtil.Funcs:GetSettingsVarValue(setting))
		    ImGui.SetHelpmarker(elementName, setting.Helpmarker)
        end

        if setting.ElementType == "FloatSlider" then
            local varName = MechUtil.Funcs:GetSettingsVarName(setting)
		    local elementName = MechUtil.Funcs:GetSettingsVarName(setting, true)
		    ImGui.AddSliderFloat(setting.ParentElement, elementName, setting.Name,
                function(float)
                    local settingsSave = SaveManager.GetSettingsSave()
                    if not settingsSave then return end
                    settingsSave[varName] = float
                    SaveManager.Save()
                end,
			    MechUtil.Funcs:GetSettingsVarValue(setting), 0, 1)
		    ImGui.SetHelpmarker(elementName, setting.Helpmarker)
        end
		
	end

    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Text, "\n")
	ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)

    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.SeparatorText, "Mechasaac Mark Unlocks")
    ImGui.AddButton("Mechasaac_UnlocksTab", "Mechasaac_UnlockAll", "Unlock All",
        function ()
            CompletionUnlocks:ToggleAllMarksForMecha(true, true, true)
            MechImGui:UpdateUnlockBoxValues()
        end)
    ImGui.AddButton("Mechasaac_UnlocksTab", "Mechasaac_LockAll", "Lock All",
    function (bool)
        CompletionUnlocks:ToggleAllMarksForMecha(false, true, true)
        MechImGui:UpdateUnlockBoxValues()
    end)
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Text, "\n")
	ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)
    for index, value in pairs(CompletionUnlocks.mechaMarks) do
        if value then
            ImGui.AddCheckbox("Mechasaac_UnlocksTab", "Mechasaac_Unlock_" .. MechUtil.AchievementNames[value], "Unlock " .. MechUtil.AchievementNames[value],
            function (bool)
                CompletionUnlocks:ToggleMarkForMecha(value, bool, true, true)
                MechImGui:UpdateUnlockBoxValues()
            end)
        end
    end

end

function MechImGui:UpdateUnlockBoxValues()

    
    local unlocksEnabled = MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.ENABLEUNLOCKS)
    if unlocksEnabled ~= nil then
        ImGui.UpdateData("Mechasaac_EnableUnlocks", ImGuiData.Value, unlocksEnabled)
    end

    for index, value in pairs(CompletionUnlocks.mechaMarks) do
        if value then
            ImGui.UpdateData("Mechasaac_Unlock_" .. MechUtil.AchievementNames[value], ImGuiData.Value, CompletionUnlocks:IsMechaMarkUnlocked(value))
        end
    end
end

function MechImGui:OnSaveSlotLoad(saveSlot, isSlotSelected, rawSlot)
	if not isSlotSelected then
		if rawSlot == 0 and not ImGui.ElementExists("Mechasaac_saveSlotNotice") then
			ImGui.AddText("Mechasaac_SettingWindow",
				"NOTICE: No options are accessible until a slot is selected. Please select a save file!", true,
				"Mechasaac_saveSlotNotice")
			ImGui.SetTextColor("Mechasaac_saveSlotNotice", 1, 0.9, 0)
		end
		return
	end
	if ImGui.ElementExists("Mechasaac_saveSlotNotice") then
		ImGui.RemoveElement("Mechasaac_saveSlotNotice")
		MechImGui:CreateImguiWindows()
        MechImGui:UpdateUnlockBoxValues()
		return
	end
end

return MechImGui
