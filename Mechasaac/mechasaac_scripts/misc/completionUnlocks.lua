local MechUtil = require("mechasaac_scripts.common")
local CompletionUnlocks = {}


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
            local marks = {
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
            if completionType == CompletionType.ULTRA_GREEDIER and marks[CompletionType.ULTRA_GREED] then
                CompletionUnlocks:Unlock((marks[CompletionType.ULTRA_GREED]));
            end
            if marks[completionType] then
                CompletionUnlocks:Unlock((marks[completionType]));
            end
        end

    end
end

function CompletionUnlocks:Unlock(achievement, force)
    local pgd = Isaac.GetPersistentGameData()
	if not force then
		if not Game():AchievementUnlocksDisallowed() then
			if not pgd:Unlocked(achievement) then
				pgd:TryUnlock(achievement)
			end
		end
	else
		pgd:TryUnlock(achievement)
	end
end

return CompletionUnlocks
