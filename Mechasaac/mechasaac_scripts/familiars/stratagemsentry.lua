local MechUtil = require("mechasaac_scripts.common")
local Sentry = {}

local IMPACTDAMAGE = 20
local IMPACTRADIUS = 40
local STARTAIMDIR = Vector(0, 1)
local BURSTCOUNT = 60
local BURSTINTERVAL = 1
local BURSTCD = 30
local ROTATESPEED = 10
local AMMOCOUNT = 500

local BASEDAMAGE = 2
local DAMAGESCALING = .2


--Callback Funcs--

function Sentry:FamiliarInitStratagemSentry(familiar)
    Sentry:SetupSentryParams(familiar)
end

function Sentry:FamiliarUpdateStratagemSentry(familiar)
    if familiar:GetData().StratSentryReturned then
        return
    end
    Sentry:HandleAnimationEvents(familiar)
    Sentry:UpdateTarget(familiar)
    Sentry:RotateTowardsTarget(familiar)
    Sentry:UpdateSpriteDir(familiar)
    Sentry:FireAtTarget(familiar)
    Sentry:CheckReturn(familiar)
end


--Item Funcs--

function Sentry:SetupSentryParams(familiar)
    local familiarData = familiar:GetData()
    familiarData.StratSentryAimDir = STARTAIMDIR
    familiarData.StratSentryLastBurstFrame = Game():GetFrameCount()
    familiarData.StratSentryReturned = false

    familiar.Position = Game():GetRoom():GetClampedPosition(familiar.Position, 20)
end

function Sentry:UpdateSpriteDir(familiar)
    local s = familiar:GetSprite()
    if s:IsPlaying("Falling") or s:IsPlaying("Returning") then
        return
    end
    local familiarData = familiar:GetData()

    local angle = familiarData.StratSentryAimDir:GetAngleDegrees()

    if angle >= -157.5 and angle < -112.5 then
        if not s:IsPlaying("Top Left") then
            s:Play("Top Left", true)
        end
    elseif angle >= -112.5 and angle < -67.5 then
        if not s:IsPlaying("Top") then
            s:Play("Top", true)
        end
    elseif angle >= -67.5 and angle < -22.5 then
        if not s:IsPlaying("Top Right") then
            s:Play("Top Right", true)
        end
    elseif angle >= -22.5 and angle < 22.5 then
        if not s:IsPlaying("Right") then
            s:Play("Right", true)
        end
    elseif angle >= 22.5 and angle < 67.5 then
        if not s:IsPlaying("Bottom Right") then
            s:Play("Bottom Right", true)
        end
    elseif angle >= 67.5 and angle < 112.5 then
        if not s:IsPlaying("Bottom") then
            s:Play("Bottom", true)
        end
    elseif angle >= 112.5 and angle < 157.5 then
        if not s:IsPlaying("Bottom Left") then
            s:Play("Bottom Left", true)
        end
    elseif angle >= 157.5 or angle < -157.5 then
        if not s:IsPlaying("Left") then
            s:Play("Left", true)
        end
    end

    if not familiarData.StratSentryTarget then
       s:Stop()
    elseif familiarData.StratSentryTarget and not s:IsPlaying() then
        s:Play()
    end

end

function Sentry:HandleAnimationEvents(familiar)
    if familiar:GetSprite():IsEventTriggered("Impact") then
        Sentry:LandingImpact(familiar)
    end

    if familiar:GetSprite():IsEventTriggered("PopLid") then
        Sentry:PopLid(familiar)
    end
end

function Sentry:LandingImpact(familiar)
    local impactRadius = IMPACTRADIUS
    local impactDamage = IMPACTDAMAGE
    if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
        impactRadius = impactRadius * 1.5
        impactDamage = impactDamage * 2
    end
    --hitnearby enemies
    local potentialTargets = Isaac.FindInRadius(familiar.Position, impactRadius, EntityPartition.ENEMY)
    for _, entity in ipairs(potentialTargets) do
        if (entity:IsVulnerableEnemy() and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) or entity.Type == EntityType.ENTITY_FIREPLACE then
            entity:TakeDamage(impactDamage, 0, EntityRef(familiar), 1)
        end
    end

    

    --Destroy grid if landed on
    local gridTargets = MechUtil.Funcs:GetAllGridEntities(Game():GetRoom())
    for index, value in ipairs(gridTargets) do
        local dist = (value.Position - familiar.Position):Length()
        if dist - MechUtil.GRID_TILE_SIZE <= impactRadius then
            value:Destroy(false)
        end
    end
    
    SFXManager():Play(SoundEffect.SOUND_FORESTBOSS_STOMPS)
    Game():ShakeScreen(15)

    --Dust clouds
    for i=1,10 do 
        local dust = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DUST_CLOUD, 0, familiar.Position, familiar:GetDropRNG():RandomVector() * 5, familiar):ToEffect()
        if dust == nil then
            return
        end
        dust:SetTimeout(25)
        dust.SpriteScale = Vector(1.5, 1.5)
        dust.Rotation = familiar:GetDropRNG():RandomVector():GetAngleDegrees()
        dust.Color = Color(.85, .75, .61, .3)
    end

end

function Sentry:PopLid(familiar)
    local lid = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.STRATAGEM_LID, 0, familiar.Position, familiar:GetDropRNG():RandomVector() * 3, familiar):ToEffect()
    local dust = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DUST_CLOUD, 0, familiar.Position, Vector(0, 0), familiar):ToEffect()
    if dust == nil then
        return
    end
    dust:SetTimeout(25)
    dust.SpriteScale = Vector(1.5, 1.5)
end

function Sentry:UpdateTarget(familiar)
    local data = familiar:GetData()
    if data.StratSentryTarget then
        if not Sentry:MeetsTargetCriteria(familiar, data.StratSentryTarget) then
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
         if Sentry:MeetsTargetCriteria(familiar, entity) then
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

function Sentry:MeetsTargetCriteria(familiar, entity)
    if entity:IsVulnerableEnemy() and not entity:IsInvincible() and  entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY then
        
        local sentryGrid = Game():GetRoom():GetGridIndex(familiar.Position)
        local targetGrid = Game():GetRoom():GetGridIndex(entity.Position)

        if sentryGrid == -1 or targetGrid == -1 then
            return false
        end

        local gridsInPath = MechUtil.Funcs:GetGridsInPath(sentryGrid, targetGrid)

        for index, value in ipairs(gridsInPath) do
            if MechUtil.Funcs:IsSolidGrid(value) then
                return false
            end
        end

        return true
    end
    return false
end

function Sentry:RotateTowardsTarget(familiar)
    --Rotate back to start after ammo gone
    local familiarData = familiar:GetData()
    if familiarData.StratSentryFiredShots and familiarData.StratSentryFiredShots >= AMMOCOUNT then
        local angleToTarget = (STARTAIMDIR):GetAngleDegrees()
        local aimDir = familiarData.StratSentryAimDir:GetAngleDegrees()
        local diff = MechUtil.Funcs:GetAngleDifference(aimDir, angleToTarget)
        local rotationAmount = diff
        if math.abs(diff) > ROTATESPEED then
            rotationAmount = MechUtil.Funcs:Sign(diff) * ROTATESPEED
        end
    
        familiarData.StratSentryAimDir =  familiarData.StratSentryAimDir:Rotated(rotationAmount)
        return
    end

    local target = familiarData.StratSentryTarget
    if not target then
       return
    end
    local angleToTarget = (target.Position - familiar.Position):GetAngleDegrees()
    local aimDir = familiarData.StratSentryAimDir:GetAngleDegrees()
    local diff = MechUtil.Funcs:GetAngleDifference(aimDir, angleToTarget)
    local rotationAmount = diff
    if math.abs(diff) > ROTATESPEED then
        rotationAmount = MechUtil.Funcs:Sign(diff) * ROTATESPEED
    end

    familiarData.StratSentryAimDir =  familiarData.StratSentryAimDir:Rotated(rotationAmount)
end

function Sentry:CheckReturn(familiar)
    local familiarData = familiar:GetData()
    if familiarData.StratSentryFiredShots and familiarData.StratSentryFiredShots >= AMMOCOUNT then
        local angleToTarget = (STARTAIMDIR):GetAngleDegrees()
        local aimDir = familiarData.StratSentryAimDir:GetAngleDegrees()
        local diff = MechUtil.Funcs:GetAngleDifference(aimDir, angleToTarget)

        if math.abs(diff) < 10 then
            familiar:GetSprite():Play("Returning", true)
            familiarData.StratSentryReturned = true
        end
    end
end

function Sentry:FireAtTarget(familiar)
    local data = familiar:GetData()
    local s = familiar:GetSprite()
    if s:IsPlaying("Falling") or s:IsPlaying("Returning") then
        return
    end

    if Game():GetFrameCount() - data.StratSentryLastBurstFrame > BURSTCD then
       if data.StratSentryTarget and math.abs(MechUtil.Funcs:GetAngleDifference(data.StratSentryAimDir:GetAngleDegrees(), (data.StratSentryTarget.Position - familiar.Position):GetAngleDegrees())) < 10  then
            data.StratSentryLastBurstFrame = Game():GetFrameCount()
            data.StratSentryShootEnabled = true
       end
    end

    if not data.StratSentryFiredShots then
        data.StratSentryFiredShots = 0
    end

    local timeSinceSalvoStart = Game():GetFrameCount() -  data.StratSentryLastBurstFrame
    if data.StratSentryFiredShots < AMMOCOUNT and data.StratSentryTarget and data.StratSentryShootEnabled and  timeSinceSalvoStart < BURSTCOUNT * BURSTINTERVAL then
        if timeSinceSalvoStart % BURSTINTERVAL ~= 0 then
            return nil
        end
        if math.abs(data.StratSentryAimDir:GetAngleDegrees() - (data.StratSentryTarget.Position - familiar.Position):GetAngleDegrees()) > 15 then
            return nil
        end
        --Fire a bullet this frame
        SFXManager():Play(SoundEffect.SOUND_GFUEL_GUNSHOT_SMALL)
        local angleSpread = (familiar:GetDropRNG():RandomFloat() * 10) - 5
        local tear = Isaac.Spawn(MechUtil.EntityTypes.SENTRY_TEAR, MechUtil.TearVariants.SENTRY_TEAR, 0, familiar.Position + (data.StratSentryAimDir * 40), data.StratSentryAimDir:Rotated(angleSpread) * 30, familiar):ToTear()
        if tear == nil then
            return
        end

        local tearDamage = BASEDAMAGE + (DAMAGESCALING * Game():GetLevel():GetAbsoluteStage())
        if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
            tear.CollisionDamage = tearDamage * 2
        else
            tear.CollisionDamage = tearDamage
        end
        tear.TearFlags = TearFlags.TEAR_PIERCING
        tear:GetSprite():Play("RegularTear6")

        --Bullet casing
        -- number inside RandomInt is the max speed
        local velocity = MechUtil.GibRNG:RandomVector() * (MechUtil.GibRNG:RandomInt(2) + 2)
        local gib = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.BULLETCASING, 0,
            tear.Position, velocity, familiar):ToEffect()
        gib:GetSprite().Rotation = MechUtil.GibRNG:RandomInt(360) + 1
        gib.PositionOffset = Vector(0, -23)
        gib.FallingSpeed = MechUtil.GibRNG:RandomFloat() * -2 - 5
        gib.FallingAcceleration = 1.2
        

        data.StratSentryFiredShots = data.StratSentryFiredShots + 1
    end
end

return Sentry