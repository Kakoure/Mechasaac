local MechUtil = require("mechasaac_scripts.common")
local ImplosionBlackHole = {}

local DEFUALT_TIMEOUT = 60
local PULL_STRENGTH = 3000
local DEFUALT_DAMAGE = 5
local MAX_TIMEOUT = 150

--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()

--Callback Funcs--
function ImplosionBlackHole:PostEffectInitImplosionBlackHole(effect)
    ImplosionBlackHole:InitAnimation(effect)
end

function ImplosionBlackHole:PostEffectUpdateImplosionBlackHole(effect)
    if effect.Timeout > MAX_TIMEOUT then
        effect.Timeout = MAX_TIMEOUT
    end
    ImplosionBlackHole:HandleAnimation(effect)
    ImplosionBlackHole:AbsorbNearbyEntities(effect)
    ImplosionBlackHole:SpawnParticles(effect)
end
--Effect Funcs--
function ImplosionBlackHole:InitAnimation(effect)
    effect:GetSprite():Play("Appear", true)
    effect.DepthOffset = 1000

    local data = effect:GetData()
    local player = nil
    if effect.SpawnerEntity then
        player = effect.SpawnerEntity:ToPlayer()
    end

    data.Mechasaac_ImplosionAbsorbed = 0
    if player then
        local implosionLvl = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.IMPLOSIONMODULE)
        data.Mechasaac_ImplosionLevel = implosionLvl
        if implosionLvl <= 1 then
            data.Mechasaac_ImplosionDmg = player.Damage / 2
            effect.Timeout = 60
        else
            data.Mechasaac_ImplosionDmg = player.Damage
            effect.Timeout = 90
        end
    else
        data.Mechasaac_ImplosionDmg = DEFUALT_DAMAGE
        if effect.Timeout <= 0 then
            effect.Timeout = DEFUALT_TIMEOUT
        end
    end
end

function ImplosionBlackHole:HandleAnimation(effect)
    local sprite = effect:GetSprite()
    if sprite:IsFinished("Appear") then
        sprite:Play("Idle", true)
    end
    if sprite:IsFinished("Fade") then
        Game():MakeShockwave(effect.Position, -.05, .01, 5)
        local nearbyProjectiles = Isaac.FindInRadius(effect.Position, 60, EntityPartition.BULLET)
        for index, value in ipairs(nearbyProjectiles) do
            local projectile = value:ToProjectile()
            if projectile then
                projectile:Die()
            else
                value:Remove()
            end
        end
        effect:Remove()
    end
    if effect.Timeout <= 15 and not sprite:IsPlaying("Fade") then
        sprite:Play("Fade", true)
    end
end

function ImplosionBlackHole:AbsorbNearbyEntities(effect)
    local targetPos = effect.Position
    local data = effect:GetData()

    if not data.Mechasaac_ImplosionAbsorbed then
        data.Mechasaac_ImplosionAbsorbed = 0
    end

    local visualImplosionAmount = math.min(data.Mechasaac_ImplosionAbsorbed, 8)

    local implosionShockwaveMod = visualImplosionAmount * .0025
    local implosionPullStrengthMod = data.Mechasaac_ImplosionAbsorbed * 200
    local imploslionScaleMod = visualImplosionAmount * .1
    effect.SpriteScale = Vector(1 + imploslionScaleMod, 1 + imploslionScaleMod)
    Game():MakeShockwave(targetPos, .025 + implosionShockwaveMod, .005, 10)
        
    for key, value in pairs(Isaac.GetRoomEntities()) do
        local player = nil
        if effect.SpawnerEntity then
            player = effect.SpawnerEntity:ToPlayer()
        end
        local enemy = value:ToNPC()
        local projectile = value:ToProjectile()
        local tear = value:ToTear()
        local bomb = value:ToBomb()
        local pickup = value:ToPickup()

        if(enemy or projectile or tear or bomb or pickup) then
            local dirToTarget = value.Position - targetPos
            local distFromTarget = dirToTarget:Length()
            if not value:HasEntityFlags(EntityFlag.FLAG_NO_KNOCKBACK) then
                dirToTarget = dirToTarget:Normalized() * -1 * math.min(((PULL_STRENGTH + implosionPullStrengthMod) / distFromTarget / distFromTarget), 80)
                value.Velocity = value.Velocity + (dirToTarget / value.Friction)
                if value.Velocity:Length() > distFromTarget / 2 then
                    if projectile then
                        value.Velocity = (dirToTarget:Normalized() * distFromTarget / value.Friction)
                    else
                        value.Velocity = MechUtil.Funcs:Lerpv(value.Velocity:Resized(distFromTarget), Vector.Zero, .2)
                    end
                end
            end

            if distFromTarget < 60 and player and enemy and enemy:IsVulnerableEnemy() and Game():GetFrameCount() % 15 == 0 then
                if data.Mechasaac_ImplosionDmg then
                    enemy:TakeDamage(data.Mechasaac_ImplosionDmg, 0, EntityRef(effect), 0)
                end
            end

            if (distFromTarget < 10 or distFromTarget < 40 and effect:GetSprite():GetAnimation() == "Fading") and projectile then
                projectile:Die()
                if effect:GetData().Mechasaac_ImplosionLevel and effect:GetData().Mechasaac_ImplosionLevel >= 2 then
                    effect.Timeout = math.max(effect.Timeout - 2, 2)
                else
                    effect.Timeout = math.max(effect.Timeout - 5, 2)
                end
            end
        end

    end
end

function ImplosionBlackHole:SpawnParticles(effect)
    Game():SpawnParticles(effect.Position, EffectVariant.EMBER_PARTICLE, rng:RandomInt(1, 5), rng:RandomFloat() * 5,  Color(1, 1, 1, 1, 0, 1, 1), 100000, 0)
    --bloodParticle.Color = splatColor
end

return ImplosionBlackHole