local MechUtil = require("mechasaac_scripts.common")
local RecruitSupply = {}

local const IMPACTDAMAGE = 20
local const IMPACTRADIUS = 40
local const NUM_RECRUITS = 1
local const MAX_RECRUITS = 4

--Callback Funcs--
function RecruitSupply:PostEffectInitRecruitSupply(effect)
    effect.Position = Game():GetRoom():GetClampedPosition(effect.Position, 20)
    effect.DepthOffset = -100
end

function RecruitSupply:PostEffectUpdateRecruitSupply(effect)
    --[[if effect:GetData().StratResupply_ShouldRemove then
        effect:Remove()
    end]]
    RecruitSupply:HandleAnimationEvents(effect)
    RecruitSupply:SpawnRecruitOnEnd(effect)
end
--Effect Funcs--
function RecruitSupply:SpawnRecruitOnEnd(effect)

    local currentRecruitCount = 0
    local existingRecruits = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, MechUtil.CustomMinisaacSubTypes.HELLDIVER)
    for index, value in ipairs(existingRecruits) do
        if GetPtrHash(value.SpawnerEntity) == GetPtrHash(effect.SpawnerEntity) then
            currentRecruitCount = currentRecruitCount + 1
        end
    end

    if effect:GetSprite():IsFinished("Falling") then
       for i=1,NUM_RECRUITS do
        if currentRecruitCount < MAX_RECRUITS then
            local angleOffset = (360 / NUM_RECRUITS) * i
            local offset = Vector.One:Rotated(angleOffset)
    
            local recruit = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, MechUtil.CustomMinisaacSubTypes.HELLDIVER, effect.Position + offset, Vector.Zero, effect.SpawnerEntity)
            recruit:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
            currentRecruitCount = currentRecruitCount + 1
        end
       end
       effect:GetSprite():Play("Idle")
    end
end

function RecruitSupply:HandleAnimationEvents(effect)
    if effect:GetSprite():IsEventTriggered("Impact") then
        RecruitSupply:LandingImpact(effect)
    end

    if effect:GetSprite():IsEventTriggered("PopLid") then
        RecruitSupply:PopLid(effect)
    end
end

function RecruitSupply:LandingImpact(effect)
    local impactRadius = IMPACTRADIUS
    local impactDamage = IMPACTDAMAGE
    --hitnearby enemies
    local potentialTargets = Isaac.FindInRadius(effect.Position, impactRadius, EntityPartition.ENEMY)
    for _, entity in ipairs(potentialTargets) do
        if (entity:IsVulnerableEnemy() and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) or entity.Type == EntityType.ENTITY_FIREPLACE then
            entity:TakeDamage(impactDamage, 0, EntityRef(effect), 1)
        end
    end

    

    --Destroy grid if landed on
    local gridTargets = MechUtil.Funcs:GetAllGridEntities(Game():GetRoom())
    for index, value in ipairs(gridTargets) do
        local dist = (value.Position - effect.Position):Length()
        if dist - MechUtil.GRID_TILE_SIZE <= impactRadius then
            value:Destroy(false)
        end
    end
    
    SFXManager():Play(SoundEffect.SOUND_FORESTBOSS_STOMPS)
    Game():ShakeScreen(15)

    --Dust clouds
    for i=1,10 do 
        local dust = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DUST_CLOUD, 0, effect.Position, effect:GetDropRNG():RandomVector() * 5, effect):ToEffect()
        if dust == nil then
            return
        end
        dust:SetTimeout(25)
        dust.SpriteScale = Vector(1.5, 1.5)
        dust.Rotation = effect:GetDropRNG():RandomVector():GetAngleDegrees()
        dust.Color = Color(.85, .75, .61, .3)
    end

end

function RecruitSupply:PopLid(effect)

    local lid = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.STRATAGEM_LID, 0, effect.Position, effect:GetDropRNG():RandomVector() * 3, effect):ToEffect()
    local dust = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DUST_CLOUD, 0, effect.Position, Vector(0, 0), effect):ToEffect()
    if dust == nil then
        return
    end
    dust:SetTimeout(25)
    dust.SpriteScale = Vector(1.5, 1.5)
end

return RecruitSupply