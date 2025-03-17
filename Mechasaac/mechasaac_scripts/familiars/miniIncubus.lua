local MechUtil = require("mechasaac_scripts.common")
local MiniIncubus = {}

local FOLLOWSPEED = .1
local FOLLOW_OWNER_DIST = 20

--Callback Funcs--

function MiniIncubus:FamiliarInitMiniIncubus(familiar)
    familiar:GetSprite():Play("FloatDown")
    local data = familiar:GetData()
    local ownerData = familiar.SpawnerEntity:GetData()
    data.MiniIncubus_Follow = ownerData.CustomMini_LastIncubus
    if data.MiniIncubus_Follow == nil then
        data.MiniIncubus_Follow = familiar.SpawnerEntity
    end
end

function MiniIncubus:FamiliarUpdateMiniIncubus(familiar)
    MiniIncubus:RemoveOnOwnerDeath(familiar)
    MiniIncubus:CheckTarget(familiar)
    MiniIncubus:HandleAnimation(familiar)
    MiniIncubus:HandleOwnerShoot(familiar)
    MiniIncubus:FlyTowardsTarget(familiar)
end

function MiniIncubus:PostNewRoom()
    local incubi = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC_INCUBUS, -1, false, false)
    for key, incubus in pairs(incubi) do
        incubus:Remove()
    end
end

--Familiar Funcs--

function MiniIncubus:CheckTarget(familiar)
    if not familiar.SpawnerEntity then
        return
    end
    local data = familiar:GetData()
    local ownerData = familiar.SpawnerEntity:GetData()
    data.MiniIncubus_Target = ownerData.CustomMini_Target
end

function MiniIncubus:RemoveOnOwnerDeath(familiar)
    if not familiar.SpawnerEntity or (not familiar.SpawnerEntity:Exists() or familiar.SpawnerEntity:IsDead()) then
        familiar:Remove()
    end
end

function MiniIncubus:HandleAnimation(familiar)
    if not familiar.SpawnerEntity then
        return
    end
    local s = familiar:GetSprite()
    local data = familiar:GetData()
    local ownerData = familiar.SpawnerEntity:GetData()
    local currentAnim = s:GetAnimation()
    local frame = s:GetFrame()
    local targetDir = familiar.Velocity
    local animHeader = "Float"

    if not(data.MiniIncubus_Target == nil) then
        targetDir = ownerData.CustomMini_Target.Position - familiar.Position
        local dir = MechUtil.Funcs:GetDirectionFromVector(targetDir)
        if (ownerData.CustomMini_LastFiredFrame and Game():GetFrameCount() - ownerData.CustomMini_LastFiredFrame < 2) then
            animHeader = "FloatShoot"
        end

        if dir == Direction.DOWN then
            if currentAnim == animHeader .. "Down" then

            else 
                s:SetAnimation(animHeader .. "Down", false)

            end
        end
    
        if dir == Direction.LEFT then
            if currentAnim == animHeader .. "SideL" then

            else 
                s:SetAnimation(animHeader .. "SideL", false)
            end
        end
    
        if dir == Direction.RIGHT then
            if currentAnim == animHeader .. "SideR" then

            else 
                s:SetAnimation(animHeader .. "SideR", false)
            end
        end
    
        if dir == Direction.UP then
            if currentAnim == animHeader .. "Up" then
     
            else 
                s:SetAnimation(animHeader .. "Up", false)
            end
        end
    else
        if currentAnim == animHeader .. "Down" then

        else 
            s:SetAnimation(animHeader .. "Down", false)
        end
    end

end

function MiniIncubus:HandleOwnerShoot(familiar)
    if not familiar.SpawnerEntity then
        return
    end
    local ownerData = familiar.SpawnerEntity:GetData()
    if not ownerData.CustomMini_LastFiredFrame then
        return
    end
    if (Game():GetFrameCount() - ownerData.CustomMini_LastFiredFrame == 0) then
        local babyBender = false
        if familiar.SpawnerEntity.SpawnerEntity and familiar.SpawnerEntity.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity.SpawnerEntity:ToPlayer():HasTrinket(TrinketType.TRINKET_BABY_BENDER) then
            babyBender = true
        end
        
        local tear = Isaac.Spawn(EntityType.ENTITY_TEAR, TearVariant.BLUE, 0, familiar.Position, (ownerData.CustomMini_LastFiredDir * 15) + (familiar.Velocity * .25), familiar):ToTear()
        if tear == nil then
            return
        end
    
        local tearDamage = ownerData.CustomMini_Damage + (ownerData.CustomMini_Damage * .1 * Game():GetLevel():GetAbsoluteStage())
        if familiar.SpawnerEntity.SpawnerEntity and familiar.SpawnerEntity.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
            tear.CollisionDamage = tearDamage * 2
        else
            tear.CollisionDamage = tearDamage
        end
        tear.Scale = 0.5
        tear.Height = -6
        tear.FallingSpeed = tear.FallingSpeed - .4
        tear:GetData().CustomMini_FiredThis = true
        local tearFlags = TearFlags.TEAR_NORMAL
        if babyBender then
            tearFlags = tearFlags | TearFlags.TEAR_HOMING
            tear.Color = Color(0.4, 0.15, 0.38, 1, 0.27843, 0, 0.4549)
        end
        tear:AddTearFlags(tearFlags)
    end
end

function MiniIncubus:FlyTowardsTarget(familiar)
    if not familiar.SpawnerEntity then
        return
    end
    local data = familiar:GetData()
    if data.MiniIncubus_Follow ~= nil then
        local targetPos
        if ((familiar.Position - data.MiniIncubus_Follow.Position):Length() > FOLLOW_OWNER_DIST) then
            targetPos = MechUtil.Funcs:Lerpv(familiar.Position, data.MiniIncubus_Follow.Position, FOLLOWSPEED)
            familiar.Velocity = (targetPos - familiar.Position) / 2
        else
            familiar.Velocity = familiar.Velocity * .8
        end
        
    else
        familiar.Velocity = familiar.Velocity * .9
    end
    
end

return MiniIncubus