local MechUtil = require("mechasaac_scripts.common")
local CompletionUnlocks = require("mechasaac_scripts.misc.completionUnlocks")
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
    ImGui.AddTab("Mechasaac_SettingsTabs", "Mechasaac_UnlocksTab", "Unlocks")
    ImGui.AddCheckbox("Mechasaac_UnlocksTab", "Mechasaac_UnlockAll", "Unlock All Mechasaac Completion Mark Unlocks", 
    function (bool)
        CompletionUnlocks:ToggleAllMarksForMecha(bool, true, true)
        MechImGui:UpdateUnlockBoxValues()
    end)
end

function MechImGui:UpdateUnlockBoxValues()
    ImGui.UpdateData("Mechasaac_UnlockAll", ImGuiData.Value, CompletionUnlocks:AreAllMechaMarksUnlocked())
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

Mechasaac:AddCallback(ModCallbacks.MC_POST_SAVESLOT_LOAD, MechImGui.OnSaveSlotLoad)


return MechImGui
