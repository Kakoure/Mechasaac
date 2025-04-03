local MechUtil = require("mechasaac_scripts.common")
local EATSupply = {}

local const IMPACTDAMAGE = 20
local const IMPACTRADIUS = 40

--Callback Funcs--
function EATSupply:PostEffectInitEATSupply(effect)
    effect.Position = Game():GetRoom():GetClampedPosition(effect.Position, 20)
end

function EATSupply:PostEffectUpdateEATSupply(effect)
    --[[if effect:GetData().StratResupply_ShouldRemove then
        effect:Remove()
    end]]
    EATSupply:HandleAnimationEvents(effect)
    EATSupply:SpawnChestOnEnd(effect)
end
--Effect Funcs--
function EATSupply:SpawnChestOnEnd(effect)
    if effect:GetSprite():IsFinished("Falling") then
        local chest = Isaac.Spawn(EntityType.ENTITY_PICKUP, MechUtil.PickupVariants.EAT_SUPPLY_CHEST, ChestSubType.CHEST_CLOSED, effect.Position, Vector(0, 0), effect.SpawnerEntity):ToPickup()
        if chest == nil then
            return
        end
        effect:Remove()
    end
end

function EATSupply:HandleAnimationEvents(effect)
    if effect:GetSprite():IsEventTriggered("Impact") then
        EATSupply:LandingImpact(effect)
    end

    if effect:GetSprite():IsEventTriggered("PopLid") then
        EATSupply:PopLid(effect)
    end
end

function EATSupply:LandingImpact(effect)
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

function EATSupply:PopLid(effect)

    local lid = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.STRATAGEM_LID, 0, effect.Position, effect:GetDropRNG():RandomVector() * 3, effect):ToEffect()
    local dust = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DUST_CLOUD, 0, effect.Position, Vector(0, 0), effect):ToEffect()
    if dust == nil then
        return
    end
    dust:SetTimeout(25)
    dust.SpriteScale = Vector(1.5, 1.5)
end

return EATSupply