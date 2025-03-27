local MechUtil = require("mechasaac_scripts.common")
local Harpoon = {}

local MAX_RANGE = 600
local TELEPORT_FALL_THRESHOLD = 300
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

function Harpoon:PostMechDoubleTap(player, dir)
    local effects = Isaac.FindByType(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, -1, false, false)
    for _, entity in ipairs(effects) do
        local effect = entity:ToEffect()

        local doubleTapDetected = false
        local harpoonOwner = Harpoon:GetPlayer(effect)
        if GetPtrHash(harpoonOwner:ToPlayer()) == GetPtrHash(player) then
            doubleTapDetected = true
        end

        if doubleTapDetected then
            --Run callback for each harpoon
            Harpoon:YankOut(effect)
            
        end
    end
end

function Harpoon:PostEntityRemoveHarpoon(entity)
    if entity.Variant ~= MechUtil.EntityVariants.MECHA_HARPOON then
        return
    end
    if entity:GetData().MechasaacHarpoonChain then
        entity:GetData().MechasaacHarpoonChain:Remove()
    end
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

    if Harpoon:GetPlayer(effect).TearFlags & TearFlags.TEAR_SPECTRAL == TearFlags.TEAR_SPECTRAL then
        effect.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
    else 
        effect.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_BULLET
    end
    
    effect.SpriteOffset = Vector(0, -10)
    effect:GetSprite():Play("Fly", true)
    effect:GetData().MechasaacHarpoonState = "flying"
    effect:GetData().MechasaacHarpoonChildren = {}
    effect:GetData().MechasaacHarpoonFramesSinceDmg = 0
    SFXManager():Play(SoundEffect.SOUND_WHIP, 1.5, 0, false, 1)
end

function Harpoon:SetupFirstFrameParams(effect)
    if effect.FrameCount == 1 then
        local sprite = effect:GetSprite()
        local baseHarpoon = Harpoon:GetBaseHarpoon(effect)
        local baseData = baseHarpoon:GetData()
        if baseData.MechasaacHarpoonHitTable == nil then
            baseData.MechasaacHarpoonHitTable = {}
        end

        local harpoonType = MechUtil.Funcs:Clamp(effect:GetData().MechasaacHarpoonLvl - 1, -1, 3)
        local harpoonAnimPath = MechUtil.AnmPaths.MECHA_HARPOONBASE .. harpoonType .. ".anm2"
        sprite:Load(harpoonAnimPath, true)
        sprite:Play("Fly", true)
        
        local player = Harpoon:GetPlayer(effect)
        local harpoonDmg = nil
        if effect:GetData().MechasaacHarpoonLvl >= 1 then
           --harpoonDmg = player.Damage * MechUtil.Funcs:GetTearsPerSecond(player.MaxFireDelay) / 3
            harpoonDmg = MechUtil.Funcs:GetPlayerDPS(player) / 2
        else
            --harpoonDmg = (player.Damage / 2) * MechUtil.Funcs:GetTearsPerSecond(player.MaxFireDelay) / 3
            harpoonDmg = MechUtil.Funcs:GetPlayerDPS(player) / 4
        end
        effect:GetData().MechasaacHarpoonImpactDamage = harpoonDmg
    end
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
		rope.DepthOffset = -20
		

        local harpoonType = MechUtil.Funcs:Clamp(effect:GetData().MechasaacHarpoonLvl - 1, -1, 3)

        local harpoonRopeAnimPath = MechUtil.AnmPaths.MECHA_HARPOONROPEBASE .. harpoonType .. ".anm2"
        rope:GetSprite():Load(harpoonRopeAnimPath, true)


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
    local player = Harpoon:GetPlayer(effect)
    if state == "flying" then
        Harpoon:RotateTowardsDir(effect)
        --check for hit enemy
        local potentialTargets = Isaac.FindInRadius(effect.Position, 10, EntityPartition.ENEMY)
        local hitTarget = nil
        local closestLen = nil
        for _, entity in ipairs(potentialTargets) do
            if entity:IsVulnerableEnemy() and not baseData.MechasaacHarpoonHitTable[GetPtrHash(entity)] then
                if not closestLen or (entity.Position - effect.Position):LengthSquared() < closestLen then
                    if entity.HitPoints + 1 < effect:GetData().MechasaacHarpoonImpactDamage then
                        entity:TakeDamage(effect:GetData().MechasaacHarpoonImpactDamage,  0, EntityRef(effect), 10)
                        effect:GetData().MechasaacHarpoonImpactDamage = effect:GetData().MechasaacHarpoonImpactDamage - entity.HitPoints
                    else
                        closestLen = (entity.Position - effect.Position):LengthSquared()
                        hitTarget = entity
                    end
                end
            end
        end
        --Enemy hit
        if hitTarget ~= nil then
            effect:GetData().MechasaacHarpoonHitTarget = hitTarget
            effect:GetData().MechasaacHarpoonHitOffset = (hitTarget.Position - hitTarget.Position)

            if effect:GetData().MechasaacHarpoonLvl >= 1 then
                hitTarget:AddKnockback(EntityRef(effect), effect.Velocity * .75, 5, false)
                hitTarget:TakeDamage(effect:GetData().MechasaacHarpoonImpactDamage,  0, EntityRef(effect), 10)
            else
                hitTarget:AddVelocity(effect.Velocity * .75)
                hitTarget:AddKnockback(EntityRef(effect), effect.Velocity * .25, 5, false)
                hitTarget:TakeDamage(effect:GetData().MechasaacHarpoonImpactDamage,  0, EntityRef(effect), 10)
            end

            
            SFXManager():Play(SoundEffect.SOUND_HEARTIN)
            effect:GetSprite():Play("Impact", true)
            effect:GetData().MechasaacHarpoonState = "stuck"
            effect:GetData().MechasaacHarpoonImpactTime = effect.FrameCount
           
            baseData.MechasaacHarpoonHitTable[GetPtrHash(hitTarget)] = true
        
            if effect:GetData().MechasaacHarpoonLvl >= 2 then
                --hitTarget:AddConfusion(EntityRef(effect), 30, false)
            end

            if effect:GetData().MechasaacHarpoonLvl >= 4 then
                hitTarget:AddWeakness(EntityRef(effect), 30)
            end

            if effect:GetData().MechasaacHarpoonLockedLvl and effect:GetData().MechasaacHarpoonLockedLvl >= 1 then
                --fire 2 more harpoons with one less locked lvl
                for i = 1,2 do
                    local target = Harpoon:GetValidChainTarget(effect)
                    if target ~= nil then
                        local dirToTarget = (target.Position - effect.Position):Normalized()
                        local harpoon = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, 0, effect.Position, dirToTarget * 30 * player.ShotSpeed, player)
                        harpoon:GetData().MechasaacHarpoonLvl = effect:GetData().MechasaacHarpoonLvl
                        harpoon:GetData().MechasaacHarpoonArcadeLvl = effect:GetData().MechasaacHarpoonArcadeLvl
                        harpoon:GetData().MechasaacHarpoonLockedLvl = effect:GetData().MechasaacHarpoonLockedLvl - 1
                        harpoon:GetData().MechasaacHarpoonParent = effect
                        
                        if effect:GetData().MechasaacHarpoonChildren == nil then
                            effect:GetData().MechasaacHarpoonChildren = {}
                        end
                        effect:GetData().MechasaacHarpoonChildren[GetPtrHash(harpoon)] = true
                        if effect:GetData().MechasaacHarpoonNumChildren == nil then
                            effect:GetData().MechasaacHarpoonNumChildren = 0
                        end
                        effect:GetData().MechasaacHarpoonNumChildren = effect:GetData().MechasaacHarpoonNumChildren + 1
                    end
                end


                
            end

            return
        else 
            --No enemies hit
            local potentialTargets = Isaac.FindInRadius(effect.Position, 10, EntityPartition.PICKUP)
            local hitTarget = nil
            local closestLen = nil
            for _, entity in ipairs(potentialTargets) do
                local pickup = entity:ToPickup()
                if pickup ~= nil and MechUtil.Funcs:IsHarpoonablePickup(pickup) and not (MechUtil.Funcs:IsChestPickup(pickup) and pickup.SubType == ChestSubType.CHEST_OPENED) and not baseData.MechasaacHarpoonHitTable[GetPtrHash(entity)] then
                    if not closestLen or (entity.Position - effect.Position):LengthSquared() < closestLen then
                        closestLen = (entity.Position - effect.Position):LengthSquared()
                        hitTarget = entity
                    end
                end
            end
            --pickup hit
            if hitTarget ~= nil then
                if MechUtil.Funcs:IsChestPickup(hitTarget:ToPickup()) then
                    if MechUtil.Funcs:IsFreeChestPickup(hitTarget:ToPickup()) then
                        if hitTarget:ToPickup():TryOpenChest(player) then
                            SFXManager():Play(SoundEffect.SOUND_FETUS_LAND)
                        else 
                            SFXManager():Play(SoundEffect.SOUND_BONE_BOUNCE)
                        end
                    elseif MechUtil.Funcs:IsSmallChestPickup(hitTarget:ToPickup()) then
                        effect:GetData().MechasaacHarpoonHitPickup = hitTarget
                        SFXManager():Play(SoundEffect.SOUND_FETUS_LAND)
                    else
                        SFXManager():Play(SoundEffect.SOUND_BONE_BOUNCE)
                    end
                   
                    
                else
                    effect:GetData().MechasaacHarpoonHitPickup = hitTarget
                    SFXManager():Play(SoundEffect.SOUND_FETUS_LAND)
                end             
                
                effect:GetSprite():Play("Impact", true)
                baseData.MechasaacHarpoonHitTable[GetPtrHash(hitTarget)] = true
                effect:GetData().MechasaacHarpoonState = "returning"


                if effect:GetData().MechasaacHarpoonLockedLvl and effect:GetData().MechasaacHarpoonLockedLvl >= 1 then
                    --fire 2 more harpoons with one less locked lvl
                    for i = 1,2 do
                        local target = Harpoon:GetValidChainTarget(effect)
                        if target ~= nil then
                            local dirToTarget = (target.Position - effect.Position):Normalized()
                            local harpoon = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, 0, effect.Position, dirToTarget * 30 * player.ShotSpeed, player)
                            harpoon:GetData().MechasaacHarpoonLvl = effect:GetData().MechasaacHarpoonLvl
                            harpoon:GetData().MechasaacHarpoonArcadeLvl = effect:GetData().MechasaacHarpoonArcadeLvl
                            harpoon:GetData().MechasaacHarpoonLockedLvl = effect:GetData().MechasaacHarpoonLockedLvl - 1
                            harpoon:GetData().MechasaacHarpoonParent = effect
                            
                            if effect:GetData().MechasaacHarpoonChildren == nil then
                                effect:GetData().MechasaacHarpoonChildren = {}
                            end
                            effect:GetData().MechasaacHarpoonChildren[GetPtrHash(harpoon)] = true
                            if effect:GetData().MechasaacHarpoonNumChildren == nil then
                                effect:GetData().MechasaacHarpoonNumChildren = 0
                            end
                            effect:GetData().MechasaacHarpoonNumChildren = effect:GetData().MechasaacHarpoonNumChildren + 1
                        end
                    end     
                end
                return
            end

        end

        if effect:CollidesWithGrid() then
            SFXManager():Play(SoundEffect.SOUND_BONE_BOUNCE)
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

        if(not target:Exists() or not target:IsVulnerableEnemy() or Harpoon:IsTimedOut(effect)) then
            if effect:GetData().MechasaacHarpoonYanked then
                Harpoon:YankOut(effect)
            else
                SFXManager():Play(SoundEffect.SOUND_HEARTOUT)
                effect:GetData().MechasaacHarpoonState = "returning"
            end     
            return
        end
        if not target:Exists() then
            return
        end

        --Fall off if enemy does some map tele effect
        local targetPos = target.Position + effect:GetData().MechasaacHarpoonHitOffset
        local posChange = (effect.Position - targetPos):Length()
        if posChange > TELEPORT_FALL_THRESHOLD then
            SFXManager():Play(SoundEffect.SOUND_HEARTOUT)
            effect:GetData().MechasaacHarpoonState = "returning"
            return
        end
        effect.Position = targetPos

        
        if effect:GetData().MechasaacHarpoonFramesSinceDmg > (MechUtil.Funcs:GetAdjustedFireDelay(player) * 2) then

            if effect:GetData().MechasaacHarpoonLvl >= 1 then
                target:TakeDamage(player.Damage / 2,  0, EntityRef(effect), 10)
            else
                target:TakeDamage(player.Damage / 4,  0, EntityRef(effect), 10)
            end
            
           
            if effect:GetData().MechasaacHarpoonLvl >= 4 then
                target:AddWeakness(EntityRef(effect), 30)
            end
            effect:GetData().MechasaacHarpoonFramesSinceDmg = 0
        else 
            effect:GetData().MechasaacHarpoonFramesSinceDmg = effect:GetData().MechasaacHarpoonFramesSinceDmg + 1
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
       

        if effect:GetData().MechasaacHarpoonHitPickup ~= nil then
            effect:GetData().MechasaacHarpoonHitPickup.Position = effect.Position
            effect:GetData().MechasaacHarpoonHitPickup.Velocity = Vector.Zero
        end


        if not Harpoon:HasChildren(effect) and (effect.Position - targetPos):LengthSquared() < 200 then
            if effect:GetData().MechasaacHarpoonChain then
                effect:GetData().MechasaacHarpoonChain:Remove()
            end
           

            if effect:GetData().MechasaacHarpoonParent == nil then
                effect.SpawnerEntity:GetData().Mechasaac_ActiveHarpoons = effect.SpawnerEntity:GetData().Mechasaac_ActiveHarpoons - 1
            else
                effect:GetData().MechasaacHarpoonParent:GetData().MechasaacHarpoonChildren[GetPtrHash(effect)] = nil
                effect:GetData().MechasaacHarpoonParent:GetData().MechasaacHarpoonNumChildren = effect:GetData().MechasaacHarpoonParent:GetData().MechasaacHarpoonNumChildren - 1
                if effect:GetData().MechasaacHarpoonYanked then
                    effect:GetData().MechasaacHarpoonParent:GetData().MechasaacHarpoonYanked = true
                    Harpoon:YankOut(effect:GetData().MechasaacHarpoonParent)
                end
            end

            effect:Remove()

            return
        end
    end

end

function Harpoon:IsTimedOut(effect)
    local data = effect:GetData()
    local timeMultiplier = 1
    if data.MechasaacHarpoonArcadeLvl and data.MechasaacHarpoonArcadeLvl >= 2 then
        timeMultiplier = 2
    elseif data.MechasaacHarpoonArcadeLvl and data.MechasaacHarpoonArcadeLvl >= 1 then
        timeMultiplier = 1.25
    end

    if data.MechasaacHarpoonLvl >= 4 then
        if effect.FrameCount - data.MechasaacHarpoonImpactTime >= 300 * timeMultiplier then
            return true
        else 
            return false
        end
    end
    if data.MechasaacHarpoonLvl == 3 then
        if effect.FrameCount - data.MechasaacHarpoonImpactTime >= 240 * timeMultiplier then
            return true
        else 
            return false
        end
    end
    if data.MechasaacHarpoonLvl == 2 then
        if effect.FrameCount - data.MechasaacHarpoonImpactTime >= 180 * timeMultiplier then
            return true
        else 
            return false
        end
    end
    if data.MechasaacHarpoonLvl <= 1 then
        if effect.FrameCount - data.MechasaacHarpoonImpactTime >= 90 * timeMultiplier then
            return true
        else 
            return false
        end
    end

end

function Harpoon:YankOut(effect)
    local state = effect:GetData().MechasaacHarpoonState
    local player = Harpoon:GetPlayer(effect)
    local data = effect:GetData()
    if state == "stuck" then
        if data.MechasaacHarpoonArcadeLvl and data.MechasaacHarpoonArcadeLvl >= 1 then
            --arcade effect, shoves target
            SFXManager():Play(MechUtil.SFX.ARCADEBEEP, 5)
    
            local target = data.MechasaacHarpoonHitTarget

            if target and player then
                local shoveDir = MechUtil.Funcs:GetShootingDirection(player)
                if data.MechasaacHarpoonArcadeLvl >= 2 then
                    shoveDir = shoveDir * 1.25
                end
                if data.MechasaacHarpoonLvl >= 2 then
                    target:AddKnockback(EntityRef(effect), shoveDir * 25, 10, true)
                    --target:TakeDamage(player.Damage * 3 * MechUtil.Funcs:GetTearsPerSecond(player.MaxFireDelay) / 3,  0, EntityRef(effect), 10)
                    target:TakeDamage(MechUtil.Funcs:GetPlayerDPS(player) / 2,  0, EntityRef(effect), 10)
                elseif data.MechasaacHarpoonLvl >= 1 then
                    target:AddKnockback(EntityRef(effect), shoveDir * 25, 10, true)
                    --target:TakeDamage(player.Damage * 1.5 * MechUtil.Funcs:GetTearsPerSecond(player.MaxFireDelay) / 3,  0, EntityRef(effect), 10)
                    target:TakeDamage(MechUtil.Funcs:GetPlayerDPS(player) / 4,  0, EntityRef(effect), 10)
                else
                    target:AddKnockback(EntityRef(effect), shoveDir * 15, 10, true)
                    --target:TakeDamage(player.Damage * MechUtil.Funcs:GetTearsPerSecond(player.MaxFireDelay) / 3,  0, EntityRef(effect), 10)    
                    target:TakeDamage(MechUtil.Funcs:GetPlayerDPS(player) / 8,  0, EntityRef(effect), 10)
                end
    
    
                if data.MechasaacHarpoonLvl >= 3 then
                    target:AddBleeding(EntityRef(effect), 120)
                end
             end
        elseif (data.MechasaacHarpoonLvl >= 2 or (player and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.HARPOONMODULE) >= 2)) and not Harpoon:HasChildren(effect) then
            --yanks out
            SFXManager():Play(SoundEffect.SOUND_KNIFE_PULL)
            data.MechasaacHarpoonState = "returning"
            data.MechasaacHarpoonYanked = true
    
            local target = data.MechasaacHarpoonHitTarget
            if target then
                local dirToSpawner = (effect.SpawnerEntity.Position - target.Position):Normalized()
                if data.MechasaacHarpoonParent ~= nil then
                    dirToSpawner = (data.MechasaacHarpoonParent.Position - target.Position):Normalized()
                end
               
                if data.MechasaacHarpoonLvl >= 1 then
                    target:AddVelocity(dirToSpawner * 25)
                    target:TakeDamage(MechUtil.Funcs:GetPlayerDPS(player) / 1.5,  0, EntityRef(effect), 10)    
                else
                    target:AddVelocity(dirToSpawner * 15)
                    target:TakeDamage(MechUtil.Funcs:GetPlayerDPS(player) / 3,  0, EntityRef(effect), 10)    
                end
    
    
                if data.MechasaacHarpoonLvl >= 3 then
                    target:AddBleeding(EntityRef(effect), 120)
                end
             end

        end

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

function Harpoon:GetValidChainTarget(effect)
    local baseData = Harpoon:GetBaseHarpoon(effect):GetData()
    if baseData.MechasaacHarpoonChainTargetedTable == nil then
        baseData.MechasaacHarpoonChainTargetedTable = {}
    end

    local potentialTargets = Isaac.FindInRadius(effect.Position, 1000, EntityPartition.ENEMY)
    local chainTarget = nil
    local closestLen = nil
    for _, entity in ipairs(potentialTargets) do
        if entity:IsVulnerableEnemy() and not baseData.MechasaacHarpoonHitTable[GetPtrHash(entity)] and not baseData.MechasaacHarpoonChainTargetedTable[GetPtrHash(entity)] then
            if not closestLen or (entity.Position - effect.Position):LengthSquared() < closestLen then
                closestLen = (entity.Position - effect.Position):LengthSquared()
                chainTarget = entity
                
                if not baseData.MechasaacHarpoonChainTargetedTable[GetPtrHash(entity)] then
                    baseData.MechasaacHarpoonChainTargetedTable[GetPtrHash(entity)] = true
                end
            end
        end
    end
    return chainTarget
end

return Harpoon