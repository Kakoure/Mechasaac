local MechUtil = require("mechasaac_scripts.common")
local Item = {}


--Callback Funcs--
function Item:PostBombInit(bomb)
    if bomb.SpawnerEntity and bomb.SpawnerEntity:ToPlayer() and bomb.SpawnerEntity:ToPlayer():HasCollectible(MechUtil.Items.PHOTONBOMBS) then
        bomb:GetData().Mechasaac_PhotonTriggered = false
    end
    
end

function Item:PostBombUpdate(bomb)
    if bomb.SpawnerEntity and bomb.SpawnerEntity:ToPlayer() then
        if bomb:GetExplosionCountdown() <= 0 and bomb:GetData().Mechasaac_PhotonTriggered == false then
            bomb:GetData().Mechasaac_PhotonTriggered = true
            local nearbyEnemies = Isaac.FindInRadius(bomb.Position, 10000, EntityPartition.ENEMY)
            local hitTarget = nil
            local closestLen = nil
            for k, v in pairs(nearbyEnemies) do 
                if not v:Exists() or v:IsDead() or v:HasMortalDamage() or not v:IsVulnerableEnemy() or v.Type == EntityType.ENTITY_FIREPLACE or (v.SpawnerEntity ~= nil and v.SpawnerEntity:ToPlayer() ~= nil) or v:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then
                    --not valid target
                else
                    if not closestLen or (v.Position - bomb.Position):LengthSquared() < closestLen then
                        closestLen = (v.Position - bomb.Position):LengthSquared()
                        hitTarget = v
                    end
                end
            end
            if hitTarget == nil then
               return
            end

            local dirEnemyToBomb = (bomb.Position - hitTarget.Position):Normalized()
            local targetPos = hitTarget.Position + (dirEnemyToBomb * (hitTarget.Size + bomb.Size) * 1)
            local targetDist = (targetPos - bomb.Position):Length()



            SFXManager():Play(SoundEffect.SOUND_LIGHTBOLT, .8, 1, false, 1.5)
            Item:SpawnTrail(bomb)
            SFXManager():Stop(SoundEffect.SOUND_REDLIGHTNING_ZAP)
            --hitTarget:TakeDamage(3.5, 0, EntityRef(bomb), 0)

            local linehit, explodePos = Game():GetRoom():CheckLine(bomb.Position, targetPos, LineCheckMode.PROJECTILE, 0, true)
            if bomb:HasTearFlags(TearFlags.TEAR_SPECTRAL) then
                explodePos = targetPos
            end

            bomb.Position = explodePos
        end
    end
 end

--Item Funcs--
function Item:SpawnTrail(bomb)
    local data = bomb:GetData()
    local trail = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.SPRITE_TRAIL, 0, bomb.Position, Vector.Zero, nil):ToEffect()
    trail:FollowParent(bomb)
    trail:GetSprite().Color = Color(1, 1, 0)
    trail.MinRadius = 0.05
    trail:Update()
    trail.Size = bomb.Size
    trail.ParentOffset = Vector(0, -8)
    data.photonBomb_Trail = trail
end


return Item