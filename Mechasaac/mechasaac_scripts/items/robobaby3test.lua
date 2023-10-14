local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local ROBOBABY3COOLDOWN = 1200

--Callback Funcs--
function Item:FamiliarInitRobobaby3(baby)
    Item:GetRobobaby3(baby)
end

function Item:FamiliarUpdateRobobaby3(baby)
    Item:UpdateRoboBaby3(baby)
end

function Item:EvaluateCache(player, cacheFlag)
    Item:Robobaby3Cache(player, cacheFlag)
end


--Item Funcs--
function Item:GetRobobaby3(baby)
    local data = baby:GetData()
    baby:AddToFollowers()
    if data.Cooldown == nil then data.Cooldown = 0 end
    baby.IsFollower = true
    SFXManager():Preload(MechUtil.SFX.DISCORDPING)
end


function Item:UpdateRoboBaby3(baby)
    local data = baby:GetData()
    local sprite = baby:GetSprite()

    if Game():GetRoom():GetFrameCount() % 300 == 0 then
        sprite:Play("Spawn", true)
    end

    if sprite:IsEventTriggered("Ping") then
        SFXManager():Play(MechUtil.SFX.DISCORDPING)
        Game():ShakeScreen(15)
        Game():MakeShockwave(baby.Position, .1, .025, 10)
        for _,i in pairs(Isaac.GetRoomEntities()) do 
            if i:IsVulnerableEnemy() then 
                i:AddConfusion(EntityRef(baby), 60, false)
            end 
        end
    end

    if sprite:IsFinished("Spawn") then
        sprite:Play("Idle", true)
    end

    baby:FollowParent()

end


function Item:Robobaby3Cache(player, cacheFlag)
    if cacheFlag == CacheFlag.CACHE_FAMILIARS then
        player:CheckFamiliar(MechUtil.FamiliarVariants.ROBOBABY3TEST, player:GetCollectibleNum(MechUtil.Items.ROBOBABY3TEST), RNG())
    end

end


return Item