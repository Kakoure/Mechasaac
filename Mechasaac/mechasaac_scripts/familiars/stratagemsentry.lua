local MechUtil = require("mechasaac_scripts.common")
local Familiar = {}

local IMPACTDAMAGE = 20
local STARTAIMDIR = Vector(0, 1)
local BURSTCOUNT = 3
local BURSTINTERVAL = 3
local BURSTCD = 60
local ROTATESPEED = 10


--Callback Funcs--

function Familiar:FamiliarInitStratagemSentry(familiar)
    Familiar:SetupSentryParams(familiar)
end

function Familiar:FamiliarUpdateStratagemSentry(familiar)
    Familiar:HandleAnimationEvents(familiar)
    Familiar:UpdateTarget(familiar)
    Familiar:RotateTowardsTarget(familiar)
    Familiar:UpdateSpriteDir(familiar)
    Familiar:FireAtTarget(familiar)
end


--Item Funcs--

function Familiar:SetupSentryParams(familiar)
    familiar:GetData().StratSentryAimDir = STARTAIMDIR
    familiar:GetData().StratSentryLastBurstFrame = Game():GetFrameCount()
end

function Familiar:UpdateSpriteDir(familiar)
    local s = familiar:GetSprite()
    if s:IsPlaying("Falling") then
        return
    end

    local angle = familiar:GetData().StratSentryAimDir:GetAngleDegrees()

    if angle >= -157.5 and angle < -112.5 then
        s:Play("Top Left", true)
    elseif angle >= -112.5 and angle < -67.5 then
        s:Play("Top", true)
    elseif angle >= -67.5 and angle < -22.5 then
        s:Play("Top Right", true)
    elseif angle >= -22.5 and angle < 22.5 then
        s:Play("Right", true)
    elseif angle >= 22.5 and angle < 67.5 then
        s:Play("Bottom Right", true)
    elseif angle >= 67.5 and angle < 112.5 then
        s:Play("Bottom", true)
    elseif angle >= 112.5 and angle < 157.5 then
        s:Play("Bottom Left", true)
    elseif angle >= 157.5 or angle < -157.5 then
        s:Play("Left", true)
    end

end

function Familiar:HandleAnimationEvents(familiar)
    if familiar:GetSprite():IsEventTriggered("Impact") then
        Familiar:LandingImpact(familiar)
    end
end

function Familiar:LandingImpact(familiar)
    --hitnearby enemies
    local potentialTargets = Isaac.FindInRadius(familiar.Position, 20, EntityPartition.ENEMY)
    for _, entity in ipairs(potentialTargets) do
        if (entity:IsVulnerableEnemy() and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) or entity.Type == EntityType.ENTITY_FIREPLACE then
            entity:TakeDamage(IMPACTDAMAGE, 0, EntityRef(familiar), 1)
        end
    end

    --Destroy grid if landed on
    local index = Game():GetRoom():GetGridIndex(familiar.Position)
    if index ~= -1 then
        Game():GetRoom():DestroyGrid(index, false)
    end
    
    SFXManager():Play(SoundEffect.SOUND_FORESTBOSS_STOMPS)
    Game():ShakeScreen(15)

    --Dust clouds
    for i=1,10 do 
        local dust = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DUST_CLOUD, 0, familiar.Position, familiar:GetDropRNG():RandomVector() * 5, familiar):ToEffect()
        dust:SetTimeout(15)
        dust.Rotation = familiar:GetDropRNG():RandomVector():GetAngleDegrees()
        dust.Color = Color(.85, .75, .61, .3)
    end

end

function Familiar:UpdateTarget(familiar)
    local data = familiar:GetData()
    if data.StratSentryTarget then
        if not Familiar:MeetsTargetCriteria(data.StratSentryTarget) then
            data.StratSentryTarget = nil
        else
            return
        end
    end
    --target nearest enemy
     local potentialTargets = Isaac.FindInRadius(familiar.Position, 1000, EntityPartition.ENEMY)
     local selectedTarget = nil
     local closestLen = nil
     for _, entity in ipairs(potentialTargets) do
         if Familiar:MeetsTargetCriteria(entity) then
             if not closestLen or (entity.Position - familiar.Position):LengthSquared() < closestLen then
                 closestLen = (entity.Position - familiar.Position):LengthSquared()
                 selectedTarget = entity
             end
         end
     end
     --Enemy targeted
     if selectedTarget ~= nil then
        data.StratSentryTarget = selectedTarget
     end

end

function Familiar:MeetsTargetCriteria(entity)
    if entity:IsVulnerableEnemy() and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY then
        return true
    end
    return false
end

function Familiar:RotateTowardsTarget(familiar)
    local target = familiar:GetData().StratSentryTarget
    if not target then
       return
    end
    local angleToTarget = (target.Position - familiar.Position):GetAngleDegrees()
    local aimDir = familiar:GetData().StratSentryAimDir:GetAngleDegrees()
    local diff = MechUtil.Funcs:GetAngleDifference(aimDir, angleToTarget)
    local rotationAmount = diff
    if math.abs(diff) > ROTATESPEED then
        rotationAmount = MechUtil.Funcs:Sign(diff) * ROTATESPEED
    end

    familiar:GetData().StratSentryAimDir =  familiar:GetData().StratSentryAimDir:Rotated(rotationAmount)
end

function Familiar:FireAtTarget(familiar)
    local data = familiar:GetData()
    

    if Game():GetFrameCount() - data.StratSentryLastBurstFrame > BURSTCD then
       if data.StratSentryTarget and math.abs(MechUtil.Funcs:GetAngleDifference(data.StratSentryAimDir:GetAngleDegrees(), (data.StratSentryTarget.Position - familiar.Position):GetAngleDegrees())) < 10  then
            data.StratSentryLastBurstFrame = Game():GetFrameCount()
            data.StratSentryShootEnabled = true
       end
    end

    local timeSinceSalvoStart = Game():GetFrameCount() -  data.StratSentryLastBurstFrame
    if data.StratSentryShootEnabled and  timeSinceSalvoStart < BURSTCOUNT * BURSTINTERVAL then
        if timeSinceSalvoStart % BURSTINTERVAL ~= 0 then
            return nil
        end
        --Fire a bullet this frame
        SFXManager():Play(SoundEffect.SOUND_GFUEL_GUNSHOT)
    end
end

return Familiar