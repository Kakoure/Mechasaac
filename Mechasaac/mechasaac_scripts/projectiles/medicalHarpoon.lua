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
    if entity:GetData().MechasaacHarpoonChain then
        entity:GetData().MechasaacHarpoonChain:Remove()
    end

    local drone = entity.SpawnerEntity
    if drone then
        drone = drone:ToFamiliar()
    end
    if drone and drone:GetData().Mechasaac_DroneTarget and drone:GetData().Mechasaac_DroneTarget:ToPlayer() and not entity:GetData().MechasaacHarpoonHealing and entity:GetData().MechasaacHarpoonState == "stuck" then
        local player = drone:GetData().Mechasaac_DroneTarget:ToPlayer()
        player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
        player:EvaluateItems()
        drone:GetData().Mechasaac_DroneCombatFrames = 0
        drone:GetData().Mechasaac_DroneTarget = nil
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
    effect:GetData().MechasaacHarpoonState = "flying"
    effect:GetData().MechasaacHarpoonFramesSinceDmg = 0
    SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
end

function Harpoon:SetupFirstFrameParams(effect)

end

function Harpoon:HandleChain(effect)
    if not effect:GetData().MechasaacHarpoonChain then

		local rope = Isaac.Spawn(EntityType.ENTITY_EVIS, 10, MechUtil.EntitySubTypes.MECHA_HARPOON_CHAIN, effect.Position, Vector.Zero, effect)
		effect:GetData().MechasaacHarpoonChain = rope

		rope.Parent = effect.SpawnerEntity
        if effect:GetData().MechasaacHarpoonParent ~= nil then
            rope.Parent = effect:GetData().MechasaacHarpoonParent
        end

		rope.Target = effect

		rope:AddEntityFlags(EntityFlag.FLAG_NO_STATUS_EFFECTS | EntityFlag.FLAG_NO_TARGET | EntityFlag.FLAG_NO_KNOCKBACK | EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK)
		rope:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
		rope.DepthOffset = -40
		
        if effect:GetData().MechasaacHarpoonHealing then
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
    local state = effect:GetData().MechasaacHarpoonState
    local baseHarpoon = Harpoon:GetBaseHarpoon(effect)
    local baseData = baseHarpoon:GetData()
    if state == "flying" then
        Harpoon:RotateTowardsDir(effect)
        --check for hit enemy
        local target = effect:GetData().MechasaacHarpoonAimTarget
        local hitTarget = nil
        if effect:GetData().MechasaacHarpoonAimTarget then
            local posDiff = (target.Position - effect.Position)
            if target and posDiff:Length() < effect.Velocity:Length() then
                hitTarget = target
            else
                effect.Velocity = posDiff:Normalized() * effect.Velocity:Length()
            end
        end

        --Enemy hit
        if hitTarget ~= nil then
            effect:GetData().MechasaacHarpoonHitTarget = hitTarget
            effect:GetData().MechasaacHarpoonHitOffset = (hitTarget.Position - hitTarget.Position)

            if hitTarget.Type ~= EntityType.ENTITY_PLAYER then
                hitTarget:AddVelocity(effect.Velocity * .75)
                hitTarget:AddKnockback(EntityRef(effect), effect.Velocity * .25, 5, false)
            end

            
            SFXManager():Play(SoundEffect.SOUND_HEARTIN)
            effect:GetSprite():Play("Impact", true)
            effect:GetData().MechasaacHarpoonState = "stuck"
            effect:GetData().MechasaacHarpoonImpactTime = effect.FrameCount
            if not hitTarget:ToPlayer() then
                hitTarget:AddEntityFlags(EntityFlag.FLAG_EXTRA_GORE)
            else
                if not effect:GetData().MechasaacHarpoonHealing then
                    local player = hitTarget:ToPlayer()
                    player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
                    player:EvaluateItems()
                end
            end
            return

        end

        if effect:CollidesWithGrid() then
            SFXManager():Play(SoundEffect.SOUND_SCYTHE_BREAK)
            effect:GetData().MechasaacHarpoonState = "returning"
            return
        end
        --check if exceeded range
        if effect.SpawnerEntity then
            if (effect.Position - effect.SpawnerEntity.Position):Length() > MAX_RANGE then
                SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
                effect:GetData().MechasaacHarpoonState = "returning"
                return
            end
        else
            if (effect.Position - Harpoon:GetPlayer(effect).Position):Length() > MAX_RANGE then
                SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
                effect:GetData().MechasaacHarpoonState = "returning"
                return
            end
        end

        if effect.FrameCount > MAX_TIMEOUT then
            SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
            effect:GetData().MechasaacHarpoonState = "returning"
            return
        end
        
    end

    if state == "stuck" then
        effect.DepthOffset = -20
        effect.Velocity = Vector.Zero
        local target = effect:GetData().MechasaacHarpoonHitTarget
        local hitPlayer = target:ToPlayer()

        local bffMult = 1
        if effect:GetData().MechasaacHarpoonBFF then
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
        local targetPos = target.Position + effect:GetData().MechasaacHarpoonHitOffset
        local posChange = (effect.Position - targetPos):Length()
        if posChange > TELEPORT_FALL_THRESHOLD or effect:GetData().MechasaacHarpoonYanked then
            Harpoon:RetrieveHarpoon(effect)
            return
        end
        
        effect.Position = targetPos
        
       
        if effect:GetData().MechasaacHarpoonFramesSinceDmg > (30) then
            
            if not hitPlayer then
                target:TakeDamage(4 * bffMult,  0, EntityRef(effect), 10)
                target:AddPoison(EntityRef(effect), 60, 1)
                local slowColor = Color(0, 1, 0, 1, 0, 0, 0)
                target:AddSlowing(EntityRef(effect), 60, 1 - (.3 * bffMult), slowColor)
                SFXManager():Play(SoundEffect.SOUND_BLOODSHOOT)

                if not effect:GetData().MechasaacHarpoonDamageTicks then
                    effect:GetData().MechasaacHarpoonDamageTicks = 1
                else
                    effect:GetData().MechasaacHarpoonDamageTicks = effect:GetData().MechasaacHarpoonDamageTicks + 1
                end

            else
                if effect:GetData().MechasaacHarpoonHealing then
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
                        effect:GetData().MechasaacHarpoonHealTicks = HEAL_TICKS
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
    
                   
                   
                    if not effect:GetData().MechasaacHarpoonHealTicks then
                        effect:GetData().MechasaacHarpoonHealTicks = 1
                    else
                        effect:GetData().MechasaacHarpoonHealTicks = effect:GetData().MechasaacHarpoonHealTicks + 1
                    end
    
                    local floorData = SaveManager.GetFloorSave(effect.SpawnerEntity:ToFamiliar().Player)
                    if not floorData then
                        floorData = {}
                    end
                    floorData.medicalDroneHealed = true
                else
                    if not effect:GetData().MechasaacHarpoonBuffTicks then
                        effect:GetData().MechasaacHarpoonBuffTicks = 1
                    else
                        effect:GetData().MechasaacHarpoonBuffTicks = effect:GetData().MechasaacHarpoonBuffTicks + 1
                    end
                    SFXManager():Play(SoundEffect.SOUND_BLOODSHOOT)
                    local healColor = Color(1, 0, 0, 1)
                    hitPlayer:SetColor(healColor, 30, 1, true, false)
                end
                
            end
            
            effect:GetData().MechasaacHarpoonFramesSinceDmg = 0
        else 
            effect:GetData().MechasaacHarpoonFramesSinceDmg = effect:GetData().MechasaacHarpoonFramesSinceDmg + 1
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
        if effect:GetData().MechasaacHarpoonParent ~= nil then
            targetPos = effect:GetData().MechasaacHarpoonParent.Position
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
            if value:GetData().MechasaacHarpoonHitTarget then
                local target = value:GetData().MechasaacHarpoonHitTarget
                local hitPlayer = target:ToPlayer()
                if hitPlayer then
                    if GetPtrHash(target) == GetPtrHash(player) and not value:GetData().MechasaacHarpoonHealing and value:GetData().MechasaacHarpoonState == "stuck" then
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

    if drone then
        drone:GetData().Mechasaac_DroneCombatFrames = 0
    end

    if drone and drone:GetData().Mechasaac_DroneTarget and drone:GetData().Mechasaac_DroneTarget:ToPlayer() and (effect:GetData().MechasaacHarpoonHealTicks and effect:GetData().MechasaacHarpoonHealTicks >= 1) then
        drone:GetData().Mechasaac_DroneTarget = nil
        drone:GetData().Mechasaac_DroneHealing = false
    end

    effect:GetData().MechasaacHarpoonState = "returning"

    if drone and drone:GetData().Mechasaac_DroneTarget and drone:GetData().Mechasaac_DroneTarget:ToPlayer() and not effect:GetData().MechasaacHarpoonHealing then
        local player = drone:GetData().Mechasaac_DroneTarget:ToPlayer()
        player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
        player:EvaluateItems()
        drone:GetData().Mechasaac_DroneTarget = nil
        drone:GetData().Mechasaac_DroneHealing = false
    end
    
    if Harpoon:IsTimedOut(effect) then
        drone:GetData().Mechasaac_DroneTarget = nil
        drone:GetData().Mechasaac_DroneHealing = false
    end

end

function Harpoon:HarpoonReturned(effect)


end

function Harpoon:IsTimedOut(effect)
    local data = effect:GetData()

    local bffMult = 1
    if effect:GetData().MechasaacHarpoonBFF then
        bffMult = 2
    end

    if effect:GetData().MechasaacHarpoonHealTicks and effect:GetData().MechasaacHarpoonHealTicks >= HEAL_TICKS * bffMult then
        return true
     end

     if effect:GetData().MechasaacHarpoonBuffTicks and effect:GetData().MechasaacHarpoonBuffTicks >= BUFF_TICKS then
        return true
      end

     if effect:GetData().MechasaacHarpoonDamageTicks and effect:GetData().MechasaacHarpoonDamageTicks >= DAMAGE_TICKS then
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