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
        ImGui.AddElement(menu, "Mechasaac_CreditButton", ImGuiElement.MenuItem, "\u{f03a} Credits")
        ImGui.CreateWindow("Mechasaac_SettingWindow", "Mechasaac Settings")
        ImGui.LinkWindowToElement("Mechasaac_SettingWindow", "Mechasaac_SettingButton")
        MechImGui:LoadCredits()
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

        if setting.ElementType == "RGB" then
            local varName = MechUtil.Funcs:GetSettingsVarName(setting)
            local elementName = MechUtil.Funcs:GetSettingsVarName(setting, true)
            ImGui.AddInputColor(setting.ParentElement, elementName, setting.Name,
                function(r, g, b)
                    local settingsSave = SaveManager.GetSettingsSave()
                    if not settingsSave then return end
                    settingsSave[varName] = { R = r, G = g, B = b, A = 1 }
                    SaveManager.Save()
                    if setting == MechUtil.SettingsInfo.FAVORITECOLOR then
                        MechImGui:UpdateYourColor()
                    end
                end,
                MechUtil.Funcs:GetSettingsVarValue(setting).R,
                MechUtil.Funcs:GetSettingsVarValue(setting).G,
                MechUtil.Funcs:GetSettingsVarValue(setting).B)
            ImGui.SetHelpmarker(elementName, setting.Helpmarker)
        end
    end

    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Text, "\n")
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)

    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.SeparatorText, "Mechasaac Mark Unlocks")
    ImGui.AddButton("Mechasaac_UnlocksTab", "Mechasaac_UnlockAll", "Unlock All",
        function()
            CompletionUnlocks:ToggleAllMarksForMecha(true, true, true)
            MechImGui:UpdateUnlockBoxValues()
        end)
    ImGui.AddButton("Mechasaac_UnlocksTab", "Mechasaac_LockAll", "Lock All",
        function(bool)
            CompletionUnlocks:ToggleAllMarksForMecha(false, true, true)
            MechImGui:UpdateUnlockBoxValues()
        end)

    ImGui.AddButton("Mechasaac_UnlocksTab", "Mechasaac_MatchMarks", "Match Marks",
        function(bool)
            CompletionUnlocks:SetUnlocksToCompletionMarks()
            MechImGui:UpdateUnlockBoxValues()
        end)
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Text, "\n")
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)
    for index, value in pairs(CompletionUnlocks.mechaMarks) do
        if value then
            ImGui.AddCheckbox("Mechasaac_UnlocksTab", "Mechasaac_Unlock_" .. MechUtil.AchievementNames[value],
                "Unlock " .. MechUtil.AchievementNames[value],
                function(bool)
                    CompletionUnlocks:ToggleMarkForMecha(value, bool, true, true)
                    MechImGui:UpdateUnlockBoxValues()
                end)
        end
    end


    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Text, "\n")
    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.Separator)

    ImGui.AddElement('Mechasaac_UnlocksTab', '', ImGuiElement.SeparatorText, "Mechasaac Challenge Unlocks")
    for index, value in pairs(CompletionUnlocks.challengeUnlocks) do
        if value then
            ImGui.AddCheckbox("Mechasaac_UnlocksTab", "Mechasaac_Unlock_" .. MechUtil.AchievementNames[value],
                "Unlock " .. MechUtil.AchievementNames[value],
                function(bool)
                    CompletionUnlocks:ToggleMarkForMecha(value, bool, true, true)
                    MechImGui:UpdateUnlockBoxValues()
                end)
        end
    end

     MechImGui:UpdateUnlockBoxValues()
end

function MechImGui:UpdateUnlockBoxValues()
    local unlocksEnabled = MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.ENABLEUNLOCKS)
    if unlocksEnabled ~= nil then
        ImGui.UpdateData(MechUtil.Funcs:GetSettingsVarName(MechUtil.SettingsInfo.ENABLEUNLOCKS, true), ImGuiData.Value, unlocksEnabled)
    end

    for index, value in pairs(CompletionUnlocks.mechaMarks) do
        if value then
            ImGui.UpdateData("Mechasaac_Unlock_" .. MechUtil.AchievementNames[value], ImGuiData.Value,
                CompletionUnlocks:IsMechaMarkUnlocked(value))
        end
    end

    for index, value in pairs(CompletionUnlocks.challengeUnlocks) do
        if value then
            ImGui.UpdateData("Mechasaac_Unlock_" .. MechUtil.AchievementNames[value], ImGuiData.Value,
                CompletionUnlocks:IsMechaMarkUnlocked(value))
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
        return
    end
    MechImGui:UpdateYourColor()
    MechImGui:UpdateUnlockBoxValues()
end

function MechImGui:LoadCredits()
    local baseElement = "Mechasaac_CreditWindow"
    ImGui.CreateWindow(baseElement, "Mechasaac Credits")
    ImGui.LinkWindowToElement(baseElement, "Mechasaac_CreditButton")

    ImGui.AddElement(baseElement, '', ImGuiElement.SeparatorText, "Kakoure")
    ImGui.AddElement(baseElement, '', ImGuiElement.Text, "\n")
    ImGui.AddText(baseElement,
        "  - Design", true,
        "")
    ImGui.AddText(baseElement,
        "  - Programming", true,
        "")
    ImGui.AddText(baseElement,
        "  - Spriting", true,
        "")
    ImGui.AddText(baseElement,
        "  - Everything else", true,
        "")
    ImGui.AddElement(baseElement, '', ImGuiElement.Text, "\n")
    ImGui.AddElement(baseElement, '', ImGuiElement.SeparatorText, "Asffg123")
    ImGui.AddElement(baseElement, '', ImGuiElement.Text, "\n")
    ImGui.AddText(baseElement,
        "  - Playtesting/feedback", true,
        "")
    ImGui.AddText(baseElement,
        "  - WARP hat sprites", true,
        "")
    ImGui.AddText(baseElement,
        "  - Helldiver sprites", true,
        "")
    ImGui.AddText(baseElement,
        "  - Media player sprites", true,
        "")
    ImGui.AddElement(baseElement, '', ImGuiElement.Text, "\n")
    ImGui.AddElement(baseElement, 'Mechasaac_Credits_You_Title', ImGuiElement.SeparatorText, "You")
    ImGui.AddElement(baseElement, '', ImGuiElement.Text, "\n")
    ImGui.AddText(baseElement,
        "  - Trying out the mod", true,
        "")
    ImGui.AddText(baseElement,
        "  - Thanks for playing!", true,
        "")
    ImGui.AddElement(baseElement, '', ImGuiElement.Text, "\n")
end

function MechImGui:UpdateYourColor()
    local color = MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.FAVORITECOLOR)
    if color then
        ImGui.SetColor('Mechasaac_Credits_You_Title', ImGuiColor.Separator, color.R, color.G, color.B)
    end
end

return MechImGui
