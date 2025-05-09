local MechUtil = require("mechasaac_scripts.common")
local Dropship = {}

--Callback Funcs--
function Dropship:PostEffectInitLethalDropship(effect)
    effect.Position = Game():GetRoom():GetClampedPosition(effect.Position, 20)
    if effect.SubType == MechUtil.LethalDropshipTypes.DEPARTING then
        effect:GetSprite():Play("Departing", true)
    end
end

function Dropship:PostEffectUpdateLethalDropship(effect)
    Dropship:HandleAnimationEvents(effect)
    Dropship:SpawnChestOnEnd(effect)
end
--Effect Funcs--
function Dropship:SpawnChestOnEnd(effect)
    if effect:GetSprite():IsFinished("Falling") then
        local chest = Isaac.Spawn(EntityType.ENTITY_PICKUP, MechUtil.PickupVariants.LETHAL_DROPSHIP_CHEST, ChestSubType.CHEST_CLOSED, effect.Position, Vector(0, 0), effect.SpawnerEntity):ToPickup()
        if chest == nil then
            return
        end
        effect:Remove()
    end
    if effect:GetSprite():IsFinished("Departing") then
        effect:Remove()
    end
end

function Dropship:HandleAnimationEvents(effect)
    if effect:GetSprite():IsEventTriggered("Impact") then
        Dropship:LandingImpact(effect)
    end
end

function Dropship:LandingImpact(effect)

    
    SFXManager():Play(SoundEffect.SOUND_FORESTBOSS_STOMPS, .7)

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

return Dropship