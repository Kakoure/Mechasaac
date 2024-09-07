local MechUtil = require("mechasaac_scripts.common")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")
local Lightning = {}

local const IMPACTRADIUS = 60;
local const IMPACTDAMAGE = 100;

--Callback Funcs--
function Lightning:PostEffectInitLightning(effect)
    effect.DepthOffset = 10
end

function Lightning:PostEffectUpdateLightning(effect)
   if effect:GetSprite():IsFinished() then
        effect:Remove()
   end


   if effect:GetSprite():IsEventTriggered("Impact") then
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
        
        Game():ShakeScreen(15)

        local splash = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BIG_SPLASH, 0, effect.Position, Vector.Zero, nil)
        local crater = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BOMB_CRATER, 0, effect.Position, Vector.Zero, nil)
        PolarizedPlanet:SetLightningIntensity(1)
        SFXManager():Play(MechUtil.SFX.LIGHTNING)
        SFXManager():Play(SoundEffect.SOUND_BOSS2_DIVE)
   end
end

--Effect Funcs--


return Lightning