local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local MEDIASPEED = .5
local STATUSBASEDUR = 90
local DEFAULTCOLDMG = 4
local POSSIBLECOLORS = {
    WHITE = {
        id = 1,
        collDmg = DEFAULTCOLDMG,
        r = 1,
        g = 1,
        b = 1,
        status = "slow"
    },
    ORANGE = {
        id = 2,
        collDmg = DEFAULTCOLDMG,
        r = 1,
        g = .725,
        b = 0,
        status = "burn"
    },
    PURPLE = {
        id = 3,
        collDmg = DEFAULTCOLDMG,
        r = .7,
        g = 0,
        b = 1,
        status = "fear"
    },
    CYAN = {
        id = 4,
        collDmg = DEFAULTCOLDMG,
        r = 0,
        g = 1,
        b = 1,
        status = "freeze"
    },
    GREEN = {
        id = 5,
        collDmg = DEFAULTCOLDMG,
        r = 0,
        g = 1,
        b = 0,
        status = "poison"
    },
    YELLOW = {
        id = 6,
        collDmg = DEFAULTCOLDMG / 5,
        r = 1,
        g = 1,
        b = 0,
        status = "midas"
    },
    MAGENTA = {
        id = 7,
        collDmg = DEFAULTCOLDMG,
        r = 1,
        g = 0,
        b = 1,
        status = "charm"
    },
    RED = {
        id = 8,
        collDmg = DEFAULTCOLDMG,
        r = 1,
        g = 0,
        b = 0,
        status = "bait"
    },
    BLUE = {
        id = 8,
        collDmg = DEFAULTCOLDMG * 1.5,
        r = 0,
        g = 0,
        b = 1,
        status = "none"
    },
}

local POSSIBLECOLORSKEYS = {}
for k in pairs(POSSIBLECOLORS) do
    table.insert(POSSIBLECOLORSKEYS, k)
end

--Callback Funcs--
function Item:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if source.Type == EntityType.ENTITY_FAMILIAR and source.Variant == MechUtil.FamiliarVariants.MEDIA_PLAYER then
        Item:ApplyStatus(entity, source.Entity:ToFamiliar())
    end
end

function Item:FamiliarInitMediaPlayer(familiar)
    Item:SetMediaColor(familiar, POSSIBLECOLORS.WHITE)
end

function Item:FamiliarUpdateMediaPlayer(familiar)
    Item:HandleMovement(familiar)
    Item:HandleAnimation(familiar)
    Item:HandleBounce(familiar)
end

function Item:EvaluateCache(player, cacheFlag)
    Item:MediaPlayerCache(player, cacheFlag)
end


--Item Funcs--
function Item:MediaPlayerCache(player, cacheFlag)
    if cacheFlag == CacheFlag.CACHE_FAMILIARS then
        player:CheckFamiliar(MechUtil.FamiliarVariants.MEDIA_PLAYER, player:GetCollectibleNum(MechUtil.Items.MEDIAPLAYER), player:GetCollectibleRNG(MechUtil.Items.MEDIAPLAYER), Isaac.GetItemConfig():GetCollectible(MechUtil.Items.MEDIAPLAYER))
    end
end

function Item:HandleMovement(familiar)
    familiar:MoveDiagonally(MEDIASPEED)
end

function Item:HandleAnimation(familiar)
    local s = familiar:GetSprite()
    --[[if s:IsFinished("Idle") then
        s:Play("Float")
    end]]--
end

function Item:HandleBounce(familiar)
    local data = familiar:GetData()

    if data.Mechasaac_MediaBounced == nil then
        data.Mechasaac_MediaBounced = 0
    end

    local timeSinceBounced = Game():GetFrameCount() - data.Mechasaac_MediaBounced
    if data.Mechasaac_MediaLastVel ~= nil and timeSinceBounced > 2 then
        local velDiff = familiar.Velocity - data.Mechasaac_MediaLastVel
        local angleDiff = math.abs(familiar.Velocity:GetAngleDegrees() -  data.Mechasaac_MediaLastVel:GetAngleDegrees())

        local perfectBounce = (familiar.Velocity.X * data.Mechasaac_MediaLastVel.X < 0 and familiar.Velocity.Y * data.Mechasaac_MediaLastVel.Y < 0)
        if velDiff:LengthSquared() > MechUtil.EPSILON and angleDiff > 10 then
            data.Mechasaac_MediaBounced = Game():GetFrameCount()
            if perfectBounce then
                --Game():GetRoom():MamaMegaExplosion(familiar.Position)
                SFXManager():Play(SoundEffect.SOUND_THUMBSUP)
            end
        end

    end

    if timeSinceBounced == 5 then
        Item:DoBounce(familiar)
    end

    data.Mechasaac_MediaLastVel = familiar.Velocity
end

function Item:DoBounce(familiar)
    if familiar == nil or not familiar:Exists() then
        return
    end
    Item:SelectRandomColor(familiar)
end

function Item:SelectRandomColor(familiar)
    local data = familiar:GetData()
    local index = familiar.Player:GetCollectibleRNG(MechUtil.Items.MEDIAPLAYER):RandomInt(1, #POSSIBLECOLORSKEYS )
    while data.Mechasaac_MediaColor ~= nil and POSSIBLECOLORS[POSSIBLECOLORSKEYS[index]].id == data.Mechasaac_MediaColor do
        index = familiar.Player:GetCollectibleRNG(MechUtil.Items.MEDIAPLAYER):RandomInt(1, #POSSIBLECOLORSKEYS )
    end
    Item:SetMediaColor(familiar, POSSIBLECOLORS[POSSIBLECOLORSKEYS[index]])
end

function Item:SetMediaColor(familiar, MediaColor)
    local data = familiar:GetData()
    data.Mechasaac_MediaColor = MediaColor.id
    data.Mechasaac_MediaStatus = MediaColor.status
    local color = Color(1, 1, 1, 1, 0, 0, 0)
    color:SetColorize(MediaColor.r, MediaColor.g, MediaColor.b, 1)
    familiar:GetSprite().Color = color
    familiar.CollisionDamage = MediaColor.collDmg
end

function Item:ApplyStatus(target, familiar)
    if not target:IsVulnerableEnemy() then
        return
    end
    local data = familiar:GetData()
    local status = data.Mechasaac_MediaStatus
    local source = EntityRef(familiar)
    local statusMaxDur = target:ComputeStatusEffectDuration(STATUSBASEDUR, source)
    --local status = "freeze"
    if status == "slow" then
        local toAddDur = statusMaxDur - target:GetSlowingCountdown()
        local slowColor = Color(.9, .9, .9, 1, .3, .3, .3)
        if toAddDur > 0 then
            target:AddSlowing(EntityRef(familiar), toAddDur, .5, slowColor)
        end
    end
    if status == "burn" then
        local toAddDur = statusMaxDur - target:GetBurnCountdown()
        if toAddDur > 0 then
            target:AddBurn(EntityRef(familiar), toAddDur, 1)
        end
    end
    if status == "freeze" then
        local toAddDur = statusMaxDur - target:GetIceCountdown()
        local slowColor = Color(1, 1, 1, 1, .25, .4, .5)
        if toAddDur > 0 then
            target:AddSlowing(EntityRef(familiar), toAddDur, .1, slowColor)
            target:AddIce(EntityRef(familiar), toAddDur)
        end
    end
    if status == "fear" then
        local toAddDur = statusMaxDur - target:GetFearCountdown()
        if toAddDur > 0 then
            target:AddFear(EntityRef(familiar), toAddDur)
        end
    end
    if status == "poison" then
        local toAddDur = statusMaxDur - target:GetPoisonCountdown()
        if toAddDur > 0 then
            target:AddPoison(EntityRef(familiar), toAddDur, 1)
        end
    end
    if status == "bait" then
        local toAddDur = statusMaxDur - target:GetBaitedCountdown()
        if toAddDur > 0 then
            target:AddBaited(EntityRef(familiar), toAddDur)
        end
    end
    if status == "midas" then
        local toAddDur = statusMaxDur - target:GetMidasFreezeCountdown()
        if toAddDur > 0 then
            target:AddMidasFreeze(EntityRef(familiar), toAddDur)
        end
    end
    if status == "charm" then
        local toAddDur = statusMaxDur - target:GetCharmedCountdown()
        if toAddDur > 0 then
            target:AddCharmed(EntityRef(familiar), toAddDur)
        end
    end
end

return Item