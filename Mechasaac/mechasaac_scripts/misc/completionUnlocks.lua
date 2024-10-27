local MechUtil = require("mechasaac_scripts.common")
local CompletionUnlocks = {}

local mechaMarks = {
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
}

--Callback Funcs--
function CompletionUnlocks:PostCompletionEvent(completionType)
    CompletionUnlocks:CheckMechaUnlocks(completionType)
end

--Item Funcs--

function CompletionUnlocks:CheckMechaUnlocks(completionType)
    local playerList = MechUtil.Funcs:GetPlayerList()

    for i = 0, #playerList do
        local player = playerList[i]
       
        if (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) and not player.Parent then
           
            if completionType == CompletionType.ULTRA_GREEDIER and mechaMarks[CompletionType.ULTRA_GREED] then
                CompletionUnlocks:Unlock((mechaMarks[CompletionType.ULTRA_GREED]));
            end
            if mechaMarks[completionType] then
                CompletionUnlocks:Unlock((mechaMarks[completionType]));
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

function CompletionUnlocks:ToggleAllMarksForMecha(unlock, force, blockPaper)
    for key, value in pairs(mechaMarks) do
        if unlock then
            CompletionUnlocks:Unlock(value, force, blockPaper)
        else
            CompletionUnlocks:Lock(value)
        end
    end
end

function CompletionUnlocks:AreAllMechaMarksUnlocked()
    local pgd = Isaac.GetPersistentGameData()
    for key, value in pairs(mechaMarks) do
        if not pgd:Unlocked(value) then
            return false
        end
    end
    return true
end


return CompletionUnlocks
