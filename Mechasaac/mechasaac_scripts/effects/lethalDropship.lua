local MechUtil = require("mechasaac_scripts.common")
local Dropship = {}

local THRUSTER_SOUND_DURATION = 25
local THRUSTER_SOUND_VOL_MULT = 3


local thrusterEntering = false
local thrusterFading = false
local thrusterStartFrame = 0

--Callback Funcs--
function Dropship:PostEffectInitLethalDropship(effect)
    effect.Position = Game():GetRoom():GetClampedPosition(effect.Position, 20)
    if effect.SubType == MechUtil.LethalDropshipTypes.DEPARTING then
        effect:GetSprite():Play("Departing", true)
    end

    if effect.SubType == MechUtil.LethalDropshipTypes.FALLING then
        thrusterEntering = true
        thrusterFading = false
        thrusterStartFrame = Game():GetFrameCount()
    end
end

function Dropship:PostEffectUpdateLethalDropship(effect)
    Dropship:HandleAnimationEvents(effect)
    Dropship:SpawnChestOnEnd(effect)
    Dropship:HandleThrusterSound()
end
--Effect Funcs--
function Dropship:SpawnChestOnEnd(effect)
    if effect:GetSprite():IsFinished("Falling") then
        local chest = Isaac.Spawn(EntityType.ENTITY_PICKUP, MechUtil.PickupVariants.LETHAL_DROPSHIP_CHEST, ChestSubType.CHEST_CLOSED, effect.Position, Vector(0, 0), effect.SpawnerEntity):ToPickup()
        if chest == nil then
            return
        end
        thrusterEntering = false
        thrusterFading = false
        SFXManager():Stop(MechUtil.SFX.LETHALTHRUSTER)
        effect:Remove()
    end
    if effect:GetSprite():IsFinished("Departing") then
        thrusterEntering = false
        thrusterFading = false
        SFXManager():Stop(MechUtil.SFX.LETHALTHRUSTER)
        effect:Remove()
    end
end

function Dropship:HandleAnimationEvents(effect)
    local s  = effect:GetSprite()
    if s:IsEventTriggered("Impact") then
        Dropship:LandingImpact(effect)
    end

    if s:IsEventTriggered("ThrusterFadeStart") then
        thrusterEntering = false
        thrusterFading = true
        thrusterStartFrame = Game():GetFrameCount()
    end

end

function Dropship:HandleThrusterSound()
    if not thrusterEntering and not thrusterFading then
        if SFXManager():IsPlaying(MechUtil.SFX.LETHALTHRUSTER) then
            SFXManager():Stop(MechUtil.SFX.LETHALTHRUSTER)
        end
    else
        local targetVolume = 0
        local timeSinceStarted =  Game():GetFrameCount() - thrusterStartFrame

        if timeSinceStarted > THRUSTER_SOUND_DURATION then
            thrusterEntering = false
            thrusterFading = false
            SFXManager():Stop(MechUtil.SFX.LETHALTHRUSTER)
        end

        if thrusterEntering then
            targetVolume = ((timeSinceStarted)  / THRUSTER_SOUND_DURATION)
        else
            targetVolume = ((THRUSTER_SOUND_DURATION - timeSinceStarted)  / THRUSTER_SOUND_DURATION)
        end
        targetVolume = targetVolume * THRUSTER_SOUND_VOL_MULT

        if not SFXManager():IsPlaying(MechUtil.SFX.LETHALTHRUSTER) then
            SFXManager():Play(MechUtil.SFX.LETHALTHRUSTER, targetVolume, 0, true)
        else
            SFXManager():AdjustVolume(MechUtil.SFX.LETHALTHRUSTER, targetVolume)
        end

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