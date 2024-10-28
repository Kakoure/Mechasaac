local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local CompletionUnlocks = {}

CompletionUnlocks.mechaMarks = {
    [CompletionType.MOMS_HEART] = nil,
    [CompletionType.ISAAC] = MechUtil.Achievements.PHOTONBOMBS,
    [CompletionType.SATAN] = MechUtil.Achievements.MEDIAPLAYER,
    [CompletionType.BOSS_RUSH] = MechUtil.Achievements.BREACHINGBOMBS,
    [CompletionType.BLUE_BABY] = MechUtil.Achievements.CHARACTERSHEET,
    [CompletionType.LAMB] = MechUtil.Achievements.ATGMISSILES,
    [CompletionType.MEGA_SATAN] = MechUtil.Achievements.MEDICALDRONE,
    [CompletionType.ULTRA_GREED] = nil,
    [CompletionType.ULTRA_GREEDIER] = MechUtil.Achievements.WORKSUIT,
    [CompletionType.DELIRIUM] = MechUtil.Achievements.POWERCORE,
    [CompletionType.MOTHER] = MechUtil.Achievements.STRATAGEMSPHERE,
    [CompletionType.BEAST] = MechUtil.Achievements.CLIMATECHANGE,
    [CompletionType.HUSH] = MechUtil.Achievements.WARPCAP,
    ["AllHardMarks"] = MechUtil.Achievements.OUTERCHILD,
}

--Callback Funcs--
function CompletionUnlocks:PostCompletionEvent(completionType)
    local settingsSave = SaveManager.GetSettingsSave()
    if not settingsSave then
        return
    end
    if not settingsSave.AchievementsEnabled then
        settingsSave.AchievementsEnabled = true
    end

    if settingsSave.AchievementsEnabled then
        CompletionUnlocks:CheckMechaUnlocks(completionType)
    end
end

--Item Funcs--

function CompletionUnlocks:CheckMechaUnlocks(completionType)
    local playerList = MechUtil.Funcs:GetPlayerList()

    for i = 0, #playerList do
        local player = playerList[i]
       
        if (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) and not player.Parent then
            if completionType == CompletionType.ULTRA_GREEDIER and CompletionUnlocks.mechaMarks[CompletionType.ULTRA_GREED] then
                CompletionUnlocks:Unlock((CompletionUnlocks.mechaMarks[CompletionType.ULTRA_GREED]));
            end
            if CompletionUnlocks.mechaMarks[completionType] then
                CompletionUnlocks:Unlock((CompletionUnlocks.mechaMarks[completionType]));
            end

            if CompletionUnlocks:AreAllHardMarksObtained() then
                CompletionUnlocks:Unlock("AllHardMarks");
            end

        end

    end
end

function CompletionUnlocks:Unlock(achievement, force, blockPaper)
    if blockPaper == nil then
        blockPaper = false
    end
    local pgd = Isaac.GetPersistentGameData()
	if not force then
		if not Game():AchievementUnlocksDisallowed() then
			if not pgd:Unlocked(achievement) then
				pgd:TryUnlock(achievement, blockPaper)
			end
		end
	else
		pgd:TryUnlock(achievement, blockPaper)
	end
end

function CompletionUnlocks:Lock(achievement)
    Isaac.ExecuteCommand('lockachievement '..achievement)
end

function CompletionUnlocks:ToggleMarkForMecha(mark, unlock, force, blockPaper)
    if unlock then
        CompletionUnlocks:Unlock(mark, force, blockPaper)
    else
        CompletionUnlocks:Lock(mark)
    end
end

function CompletionUnlocks:ToggleAllMarksForMecha(unlock, force, blockPaper)
    for key, value in pairs(CompletionUnlocks.mechaMarks) do
        if value then
            CompletionUnlocks:ToggleMarkForMecha(value, unlock, force, blockPaper)
        end
        
    end
end

function CompletionUnlocks:AreAllMechaMarksUnlocked()
    local pgd = Isaac.GetPersistentGameData()
    for key, value in pairs(CompletionUnlocks.mechaMarks) do
        if value then
            if not pgd:Unlocked(value) then
                return false
            end
        end
    end
    return true
end

function CompletionUnlocks:IsMechaMarkUnlocked(mark)
    local pgd = Isaac.GetPersistentGameData()
    if not pgd:Unlocked(mark) then
        return false
    end
    return true
end

function CompletionUnlocks:AreAllHardMarksObtained()
    local marks = Isaac.GetCompletionMarks(MechUtil.Players.MECHA)
    for key, value in pairs(marks) do
        if value ~= 2 and key ~= "UltraGreedier" then
            return false
        end
    end
    return true
end


return CompletionUnlocks
