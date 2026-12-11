local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local Harpoon = {}

local MAX_RANGE = 600
local TELEPORT_FALL_THRESHOLD = 300
local HEAL_TICKS = 3
local DAMAGE_TICKS = 6
local BUFF_TICKS = 6
local BUFF_AMOUNT = 4
local MAX_TIMEOUT = 150

--Callback Funcs--

function Harpoon:PostEffectInitHarpoon(effect)
    Harpoon:RotateTowardsDir(effect)
    Harpoon:SetHarpoonParams(effect)
end

function Harpoon:PostEffectUpdateHarpoon(effect)
    Harpoon:SetupFirstFrameParams(effect)
    Harpoon:HandleChain(effect)
    Harpoon:HandleState(effect)
end

function Harpoon:PostEntityRemoveHarpoon(entity)
    if entity.Variant ~= MechUtil.EntityVariants.MEDICAL_HARPOON then
        return
    end
    local entityData = entity:GetData()
    if entityData.MechasaacHarpoonChain then
        entityData.MechasaacHarpoonChain:Remove()
    end

    local drone = entity.SpawnerEntity
    local droneData = nil
    if drone then
        drone = drone:ToFamiliar()
        if drone then
            droneData = drone:GetData()
        end
    end
    
    if drone and droneData and droneData.Mechasaac_DroneTarget and droneData.Mechasaac_DroneTarget:ToPlayer() and not entityData.MechasaacHarpoonHealing and entityData.MechasaacHarpoonState == "stuck" then
        local player = droneData.Mechasaac_DroneTarget:ToPlayer()
        player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
        player:EvaluateItems()
        droneData.Mechasaac_DroneCombatFrames = 0
        droneData.Mechasaac_DroneTarget = nil
    end

end

function Harpoon:PostEntityKill(entity)
    Harpoon:ExplodeEnemyOnKill(entity)
end

function Harpoon:EvaluateCache(player, cacheFlag)
    Harpoon:BuffFriendlies(player, cacheFlag)
end

--Item Funcs--

function Harpoon:GetPlayer(effect)
    local player = effect.SpawnerEntity:ToPlayer()
    local fam = effect.SpawnerEntity:ToFamiliar()
    if effect.SpawnerEntity:ToPlayer() then
       return player
    elseif fam then
        return fam.Player
    end
end

function Harpoon:SetHarpoonParams(effect)

    effect.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_NONE
    
    effect.SpriteOffset = Vector(0, -10)
    effect:GetSprite():Play("Fly", true)
    local data = effect:GetData()
    data.MechasaacHarpoonState = "flying"
    data.MechasaacHarpoonFramesSinceDmg = 0
    SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
end

function Harpoon:SetupFirstFrameParams(effect)

end

function Harpoon:HandleChain(effect)
    local data = effect:GetData()
    if not data.MechasaacHarpoonChain then

		local rope = Isaac.Spawn(EntityType.ENTITY_EVIS, 10, MechUtil.EntitySubTypes.MECHA_HARPOON_CHAIN, effect.Position, Vector.Zero, effect)
		data.MechasaacHarpoonChain = rope

		rope.Parent = effect.SpawnerEntity
        if data.MechasaacHarpoonParent ~= nil then
            rope.Parent = data.MechasaacHarpoonParent
        end

		rope.Target = effect

		rope:AddEntityFlags(EntityFlag.FLAG_NO_STATUS_EFFECTS | EntityFlag.FLAG_NO_TARGET | EntityFlag.FLAG_NO_KNOCKBACK | EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK)
		rope:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
		rope.DepthOffset = -40
		
        if data.MechasaacHarpoonHealing then
            rope:GetSprite():Load(MechUtil.AnmPaths.MEDICAL_HARPOONROPE_HEAL, true)
        else
            rope:GetSprite():Load(MechUtil.AnmPaths.MEDICAL_HARPOONROPE, true)
        end
        


		rope:GetSprite():Play("Idle", true)
		rope:GetSprite():SetFrame(100)
		rope:Update()

		rope.SplatColor = Color(1,1,1,0,0,0,0)
	end

end

function Harpoon:RotateTowardsDir(effect, reversed) 
    if reversed == nil then
        reversed = false
    end
    local dir
    if reversed == false then
        dir = effect.Velocity:GetAngleDegrees()
    else
        dir = effect.Velocity:GetAngleDegrees() + 180
    end
    
    effect:GetSprite().Rotation = dir
end

function Harpoon:HandleState(effect)
    local effectData = effect:GetData()
    local state = effectData.MechasaacHarpoonState
    local baseHarpoon = Harpoon:GetBaseHarpoon(effect)
    local baseData = baseHarpoon:GetData()
    if state == "flying" then
        Harpoon:RotateTowardsDir(effect)
        --check for hit enemy
        local target = effectData.MechasaacHarpoonAimTarget
        local hitTarget = nil
        if effectData.MechasaacHarpoonAimTarget then
            local posDiff = (target.Position - effect.Position)
            if target and posDiff:Length() < effect.Velocity:Length() then
                hitTarget = target
            else
                effect.Velocity = posDiff:Normalized() * effect.Velocity:Length()
            end
        end

        --Enemy hit
        if hitTarget ~= nil then
            effectData.MechasaacHarpoonHitTarget = hitTarget
            effectData.MechasaacHarpoonHitOffset = (hitTarget.Position - hitTarget.Position)

            if hitTarget.Type ~= EntityType.ENTITY_PLAYER then
                hitTarget:AddVelocity(effect.Velocity * .75)
                hitTarget:AddKnockback(EntityRef(effect), effect.Velocity * .25, 5, false)
            end

            
            SFXManager():Play(SoundEffect.SOUND_HEARTIN)
            effect:GetSprite():Play("Impact", true)
            effectData.MechasaacHarpoonState = "stuck"
            effectData.MechasaacHarpoonImpactTime = effect.FrameCount
            if not hitTarget:ToPlayer() then
                hitTarget:AddEntityFlags(EntityFlag.FLAG_EXTRA_GORE)
            else
                if not effectData.MechasaacHarpoonHealing then
                    local player = hitTarget:ToPlayer()
                    player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
                    player:EvaluateItems()
                end
            end
            return

        end

        if effect:CollidesWithGrid() then
            SFXManager():Play(SoundEffect.SOUND_SCYTHE_BREAK)
            effectData.MechasaacHarpoonState = "returning"
            return
        end
        --check if exceeded range
        if effect.SpawnerEntity then
            if (effect.Position - effect.SpawnerEntity.Position):Length() > MAX_RANGE then
                SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
                effectData.MechasaacHarpoonState = "returning"
                return
            end
        else
            if (effect.Position - Harpoon:GetPlayer(effect).Position):Length() > MAX_RANGE then
                SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
                effectData.MechasaacHarpoonState = "returning"
                return
            end
        end

        if effect.FrameCount > MAX_TIMEOUT then
            SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
            effectData.MechasaacHarpoonState = "returning"
            return
        end
        
    end

    if state == "stuck" then
        effect.DepthOffset = -20
        effect.Velocity = Vector.Zero
        local target = effectData.MechasaacHarpoonHitTarget
        local hitPlayer = target:ToPlayer()

        local bffMult = 1
        if effectData.MechasaacHarpoonBFF then
            bffMult = 2
        end
      

        if(not target:Exists() or (not target:IsVulnerableEnemy() and not hitPlayer) or Harpoon:IsTimedOut(effect)) then
            Harpoon:RetrieveHarpoon(effect)
            return
        end
        if not target:Exists() then
            return
        end
        if not hitPlayer then
            target:AddEntityFlags(EntityFlag.FLAG_EXTRA_GORE)
        end
        --Fall off if enemy does some map tele effect
        local targetPos = target.Position + effectData.MechasaacHarpoonHitOffset
        local posChange = (effect.Position - targetPos):Length()
        if posChange > TELEPORT_FALL_THRESHOLD or effectData.MechasaacHarpoonYanked then
            Harpoon:RetrieveHarpoon(effect)
            return
        end
        
        effect.Position = targetPos
        
       
        if effectData.MechasaacHarpoonFramesSinceDmg > (30) then
            
            if not hitPlayer then
                target:TakeDamage(4 * bffMult,  0, EntityRef(effect), 10)
                target:AddPoison(EntityRef(effect), 150, 1)
                local slowColor = Color(0, 1, 0, 1, 0, 0, 0)
                target:AddSlowing(EntityRef(effect), 150, 1 - (.3 * bffMult), slowColor)
                SFXManager():Play(SoundEffect.SOUND_BLOODSHOOT)

                if not effectData.MechasaacHarpoonDamageTicks then
                    effectData.MechasaacHarpoonDamageTicks = 1
                else
                    effectData.MechasaacHarpoonDamageTicks = effectData.MechasaacHarpoonDamageTicks + 1
                end

            else
                if effectData.MechasaacHarpoonHealing then
                    if hitPlayer:GetHealthType() == HealthType.COIN then
                        local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 0, Vector(target.Position.X, target.Position.Y - 75), Vector.Zero, effect)
                        hitPlayer:AddCoins(1)
                        SFXManager():Play(SoundEffect.SOUND_PENNYPICKUP)
                        local healColor = Color(1, 1, 0, 1)
                        hitPlayer:SetColor(healColor, 30, 1, true, false)
                    elseif hitPlayer:GetHealthType() == HealthType.LOST then
                        local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 4, Vector(target.Position.X, target.Position.Y - 75), Vector.Zero, effect)
                        hitPlayer:GetEffects():AddCollectibleEffect(CollectibleType.COLLECTIBLE_HOLY_MANTLE)
                        hitPlayer:GetEffects():AddNullEffect(NullItemID.ID_HOLY_CARD)
                        SFXManager():Play(SoundEffect.SOUND_HOLY)
                        local healColor = Color(1, 1, 1, 1)
                        hitPlayer:SetColor(healColor, 30, 1, true, false)
                        effectData.MechasaacHarpoonHealTicks = HEAL_TICKS
                    else
                        if hitPlayer:CanPickRedHearts() then
                            local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 0, Vector(target.Position.X, target.Position.Y - 75), Vector.Zero, effect)
                            hitPlayer:AddHearts(2)
                            local healColor = Color(1, 0, 0, 1)
                            hitPlayer:SetColor(healColor, 30, 1, true, false)
                        else
                            local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 4, Vector(target.Position.X, target.Position.Y - 75), Vector.Zero, effect)
                            hitPlayer:AddSoulHearts(1)
                            local healColor = Color(0, 0, 1, 1)
                            hitPlayer:SetColor(healColor, 30, 1, true, false)
                        end
                        SFXManager():Play(SoundEffect.SOUND_VAMP_GULP)
                    end
    
                   
                   
                    if not effectData.MechasaacHarpoonHealTicks then
                        effectData.MechasaacHarpoonHealTicks = 1
                    else
                        effectData.MechasaacHarpoonHealTicks = effectData.MechasaacHarpoonHealTicks + 1
                    end
    
                    local floorData = SaveManager.GetFloorSave(effect.SpawnerEntity:ToFamiliar().Player)
                    if not floorData then
                        floorData = {}
                    end
                    if not floorData.medicalDroneHealTicks then
                        floorData.medicalDroneHealTicks = 1
                    else
                        floorData.medicalDroneHealTicks = floorData.medicalDroneHealTicks + 1
                    end

                    effectData.MechasaacHarpoonHealTicks =  floorData.medicalDroneHealTicks
                    
                    if floorData.medicalDroneHealTicks >= HEAL_TICKS * bffMult then
                        floorData.medicalDroneHealed = true
                    end
                else
                    if not effectData.MechasaacHarpoonBuffTicks then
                        effectData.MechasaacHarpoonBuffTicks = 1
                    else
                        effectData.MechasaacHarpoonBuffTicks = effectData.MechasaacHarpoonBuffTicks + 1
                    end
                    SFXManager():Play(SoundEffect.SOUND_BLOODSHOOT)
                    local healColor = Color(1, 0, 0, 1)
                    hitPlayer:SetColor(healColor, 30, 1, true, false)
                end
                
            end
            
            effectData.MechasaacHarpoonFramesSinceDmg = 0
        else 
            effectData.MechasaacHarpoonFramesSinceDmg = effectData.MechasaacHarpoonFramesSinceDmg + 1
        end

        if Harpoon:IsTimedOut(effect) then
           Harpoon:RetrieveHarpoon(effect)
           return
        end

        if Harpoon:IsTimedOut(effect) then
            Harpoon:RetrieveHarpoon(effect)
            return
         end

        if Harpoon:IsTimedOut(effect) then
            Harpoon:RetrieveHarpoon(effect)
            return
         end

        return
    end

    if state == "returning" then
        Harpoon:RotateTowardsDir(effect, true)
        local targetPos = effect.SpawnerEntity.Position
        if effectData.MechasaacHarpoonParent ~= nil then
            targetPos = effectData.MechasaacHarpoonParent.Position
        end


        local dirToTarget = (targetPos - effect.Position):Normalized()

        if (effect.Position - targetPos):LengthSquared() >= 200 then
            effect.Velocity = dirToTarget * 20
        else 
            effect.Velocity = Vector.Zero
            effect.Position = targetPos
        end

        
        if (effect.Position - targetPos):LengthSquared() < 200 then
            effect.SpawnerEntity:GetData().Mechasaac_ActiveHarpoons = effect.SpawnerEntity:GetData().Mechasaac_ActiveHarpoons - 1
            effect:Remove()
            return
        end
       
    end

end

function Harpoon:ExplodeEnemyOnKill(entity)
    local harpoons = Isaac.FindByType(MechUtil.EntityTypes.MEDICAL_HARPOON, MechUtil.EntityVariants.MEDICAL_HARPOON)
    local friendlyGlobins = nil
    for key, value in pairs(harpoons) do
        if value:GetData().MechasaacHarpoonHitTarget then
            local target = value:GetData().MechasaacHarpoonHitTarget
            local hitPlayer = target:ToPlayer()
            if not hitPlayer then
                if GetPtrHash(target) == GetPtrHash(entity) then

                    --[[
                    if not friendlyGlobins then
                        friendlyGlobins = 0
                        local globins = Isaac.FindByType(EntityType.ENTITY_GLOBIN)
                        for index, value in ipairs(globins) do
                            if value:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) then
                                friendlyGlobins = friendlyGlobins + 1
                            end
                        end
                    end

                    if friendlyGlobins < 3  then
                        local meat = Isaac.Spawn(EntityType.ENTITY_GLOBIN, 0, 0, entity.Position, Vector.Zero, value.SpawnerEntity:ToFamiliar().Player)
                        meat:AddCharmed(EntityRef(value.SpawnerEntity), -1)
                        meat:Kill()
                        friendlyGlobins = friendlyGlobins + 1
                    else
                        local meat = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_HEART, HeartSubType.HEART_FULL, entity.Position, Vector.Zero, value.SpawnerEntity:ToFamiliar().Player):ToPickup()
                        meat.Timeout = 90
                    end           
                    ]]--
                    value.SpawnerEntity:GetData().Mechasaac_DroneCombatFrames = 0
                end
            end
        end
    end
end

function Harpoon:BuffFriendlies(player, cacheFlag)

    if(cacheFlag & CacheFlag.CACHE_DAMAGE == CacheFlag.CACHE_DAMAGE) then
        local harpoons = Isaac.FindByType(MechUtil.EntityTypes.MEDICAL_HARPOON, MechUtil.EntityVariants.MEDICAL_HARPOON)
        local buffCounter = 0
        for key, value in pairs(harpoons) do
            local valueData = value:GetData()
            if valueData.MechasaacHarpoonHitTarget then
                local target = valueData.MechasaacHarpoonHitTarget
                local hitPlayer = target:ToPlayer()
                if hitPlayer then
                    if GetPtrHash(target) == GetPtrHash(player) and not valueData.MechasaacHarpoonHealing and valueData.MechasaacHarpoonState == "stuck" then
                        buffCounter = buffCounter + 1
                    end
                end
            end
        end
    
        player.Damage = player.Damage + (BUFF_AMOUNT * buffCounter)
    
    end
   
end

function Harpoon:RetrieveHarpoon(effect)
    local drone = effect.SpawnerEntity:ToFamiliar()

    SFXManager():Play(SoundEffect.SOUND_HEARTOUT)
    local droneData = nil
    local effectData = effect:GetData()
    if drone then
        droneData = drone:GetData()
        droneData.Mechasaac_DroneCombatFrames = 0
    end

    if drone and droneData and droneData.Mechasaac_DroneTarget and droneData.Mechasaac_DroneTarget:ToPlayer() and (effectData.MechasaacHarpoonHealTicks and effectData.MechasaacHarpoonHealTicks >= 1) then
        droneData.Mechasaac_DroneTarget = nil
        droneData.Mechasaac_DroneHealing = false
    end

    effect:GetData().MechasaacHarpoonState = "returning"

    if drone and droneData and droneData.Mechasaac_DroneTarget and droneData.Mechasaac_DroneTarget:ToPlayer() and not effectData.MechasaacHarpoonHealing then
        local player = droneData.Mechasaac_DroneTarget:ToPlayer()
        player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
        player:EvaluateItems()
        droneData.Mechasaac_DroneTarget = nil
        droneData.Mechasaac_DroneHealing = false
    end
    
    if droneData and Harpoon:IsTimedOut(effect) then
        droneData.Mechasaac_DroneTarget = nil
        droneData.Mechasaac_DroneHealing = false
    end

end

function Harpoon:HarpoonReturned(effect)


end

function Harpoon:IsTimedOut(effect)
    local data = effect:GetData()

    local bffMult = 1
    if data.MechasaacHarpoonBFF then
        bffMult = 2
    end

    if data.MechasaacHarpoonHealTicks and data.MechasaacHarpoonHealTicks >= HEAL_TICKS * bffMult then
        return true
     end

     if data.MechasaacHarpoonBuffTicks and data.MechasaacHarpoonBuffTicks >= BUFF_TICKS then
        return true
      end

     if data.MechasaacHarpoonDamageTicks and data.MechasaacHarpoonDamageTicks >= DAMAGE_TICKS then
        return true
      end


    if effect.FrameCount - data.MechasaacHarpoonImpactTime >= 3000 then
        return true
    else 
        return false
    end

end

--Gets first harpoon in chain
function Harpoon:GetBaseHarpoon(effect)
    local data = effect:GetData()
    if  data.MechasaacHarpoonParent == nil then
        return effect
    else 
        return Harpoon:GetBaseHarpoon(data.MechasaacHarpoonParent)
    end

end

function Harpoon:HasChildren(effect)
    local data = effect:GetData()
    if data.MechasaacHarpoonNumChildren == nil or data.MechasaacHarpoonNumChildren == 0 then
        return false
    else
        return true
    end
end



return Harpoon