local MechUtil = require("mechasaac_scripts.common")
local Harpoon = {}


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
        if effect.SpawnerEntity:ToPlayer() then
            if GetPtrHash(effect.SpawnerEntity:ToPlayer()) == GetPtrHash(player) then
                doubleTapDetected = true
            end
        elseif effect.SpawnerEntity:ToFamiliar() then
            local fam = effect.SpawnerEntity:ToFamiliar()
            if GetPtrHash(fam.Player) == GetPtrHash(player) then
                doubleTapDetected = true
            end
        end

        if doubleTapDetected then
            --Run callback for each harpoon
            Harpoon:YankOut(effect)
        end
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
    SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
end

function Harpoon:SetupFirstFrameParams(effect)
    if effect.FrameCount == 1 then
        local sprite = effect:GetSprite()

        local harpoonType = MechUtil.Funcs:Clamp(effect:GetData().MechasaacHarpoonLvl - 1, -1, 3)
        local harpoonAnimPath = MechUtil.AnmPaths.MECHA_HARPOONBASE .. harpoonType .. ".anm2"
        sprite:Load(harpoonAnimPath, true)
        sprite:Play("Fly", true)
    end
end

function Harpoon:HandleChain(effect)
    if not effect:GetData().MechasaacHarpoonChain then

		local rope = Isaac.Spawn(EntityType.ENTITY_EVIS, 10, MechUtil.EntitySubTypes.MECHA_HARPOON_CHAIN, effect.Position, Vector.Zero, effect)
		effect:GetData().MechasaacHarpoonChain = rope

		rope.Parent = effect.SpawnerEntity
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
    if state == "flying" then
        Harpoon:RotateTowardsDir(effect)
        --check for hit enemy
        local potentialTargets = Isaac.FindInRadius(effect.Position, 10, EntityPartition.ENEMY)
        local hitTarget = nil
        local closestLen = nil
        for _, entity in ipairs(potentialTargets) do
            if entity:IsVulnerableEnemy() then
                if not closestLen or (entity.Position - effect.Position):LengthSquared() < closestLen then
                    closestLen = (entity.Position - effect.Position):LengthSquared()
                    hitTarget = entity
                end
            end
        end

        if hitTarget ~= nil then
            effect:GetData().MechasaacHarpoonHitTarget = hitTarget
            effect:GetData().MechasaacHarpoonHitOffset = (hitTarget.Position - hitTarget.Position)

            if effect:GetData().MechasaacHarpoonLvl >= 1 then
                hitTarget:AddKnockback(EntityRef(effect), effect.Velocity * .75, 5, false)
                hitTarget:TakeDamage(Harpoon:GetPlayer(effect).Damage,  0, EntityRef(effect), 10)
            else
                hitTarget:AddVelocity(effect.Velocity * .75)
                hitTarget:AddKnockback(EntityRef(effect), effect.Velocity * .25, 5, false)
                hitTarget:TakeDamage(Harpoon:GetPlayer(effect).Damage / 2,  0, EntityRef(effect), 10)
            end

            
            SFXManager():Play(SoundEffect.SOUND_HEARTIN)
            effect:GetSprite():Play("Impact", true)
            effect:GetData().MechasaacHarpoonState = "stuck"
            effect:GetData().MechasaacHarpoonImpactTime = effect.FrameCount

        
            if effect:GetData().MechasaacHarpoonLvl >= 2 then
                hitTarget:AddConfusion(EntityRef(effect), 30, false)
            end

            if effect:GetData().MechasaacHarpoonLvl >= 4 then
                hitTarget:AddWeakness(EntityRef(effect), 30)
            end

            return
        end

        if effect:CollidesWithGrid() then
            SFXManager():Play(SoundEffect.SOUND_SCYTHE_BREAK)
            effect:GetData().MechasaacHarpoonState = "returning"
            return
        end

    end

    if state == "stuck" then
        effect.DepthOffset = -20
        effect.Velocity = Vector.Zero
        local target = effect:GetData().MechasaacHarpoonHitTarget

        if not target:Exists() or not target:IsVulnerableEnemy() or Harpoon:IsTimedOut(effect) then
            SFXManager():Play(SoundEffect.SOUND_HEARTOUT)
            effect:GetData().MechasaacHarpoonState = "returning"
            return
        end

        effect.Position = target.Position + effect:GetData().MechasaacHarpoonHitOffset


        if effect.FrameCount % 30 == 0 then

            if effect:GetData().MechasaacHarpoonLvl >= 1 then
                target:TakeDamage(Harpoon:GetPlayer(effect).Damage / 2,  0, EntityRef(effect), 10)
            else
                target:TakeDamage(Harpoon:GetPlayer(effect).Damage / 4,  0, EntityRef(effect), 10)
            end
            
           
            if effect:GetData().MechasaacHarpoonLvl >= 4 then
                target:AddWeakness(EntityRef(effect), 30)
            end
        end

        return
    end

    if state == "returning" then
        Harpoon:RotateTowardsDir(effect, true)
        local dirToPlayer = (effect.SpawnerEntity.Position - effect.Position):Normalized()
        effect.Velocity = dirToPlayer * 20

        if (effect.Position - effect.SpawnerEntity.Position):LengthSquared() < 200 then
            if effect:GetData().MechasaacHarpoonChain then
                effect:GetData().MechasaacHarpoonChain:Remove()
            end
            effect:Remove()

            effect.SpawnerEntity:GetData().Mechasaac_ActiveHarpoons = effect.SpawnerEntity:GetData().Mechasaac_ActiveHarpoons - 1

            return
        end
    end

end

function Harpoon:IsTimedOut(effect)
    local data = effect:GetData()
    local timeMultiplier = 1
    if data.MechasaacHarpoonArcadeLvl >= 2 then
        timeMultiplier = 2
    elseif data.MechasaacHarpoonArcadeLvl >= 1 then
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
    if state == "stuck" then
        if effect:GetData().MechasaacHarpoonArcadeLvl >= 1 then
            --arcade effect, shoves target
            SFXManager():Play(MechUtil.SFX.ARCADEBEEP, 5)
    
            local target = effect:GetData().MechasaacHarpoonHitTarget
            local player = effect.SpawnerEntity:ToPlayer()
            if target and player then
                local shoveDir = MechUtil.Funcs:GetShootingDirection(player)
                if effect:GetData().MechasaacHarpoonArcadeLvl >= 2 then
                    shoveDir = shoveDir * 1.25
                end
                if effect:GetData().MechasaacHarpoonLvl >= 2 then
                    target:AddKnockback(EntityRef(effect), shoveDir * 25, 15, false)
                    target:TakeDamage(Harpoon:GetPlayer(effect).Damage * 1.5,  0, EntityRef(effect), 10)    
                elseif effect:GetData().MechasaacHarpoonLvl >= 1 then
                    target:AddKnockback(EntityRef(effect), shoveDir * 25, 15, false)
                    target:TakeDamage(Harpoon:GetPlayer(effect).Damage,  0, EntityRef(effect), 10)    
                else
                    target:AddKnockback(EntityRef(effect), shoveDir * 15, 15, false)
                    target:TakeDamage(Harpoon:GetPlayer(effect).Damage / 2,  0, EntityRef(effect), 10)    
                end
    
    
                if effect:GetData().MechasaacHarpoonLvl >= 3 then
                    target:AddBleeding(EntityRef(effect), 120)
                end
             end
        elseif effect:GetData().MechasaacHarpoonLvl >= 2 then
            --yanks out
            SFXManager():Play(SoundEffect.SOUND_HEARTOUT)
            SFXManager():Play(SoundEffect.SOUND_WHIP)
            effect:GetData().MechasaacHarpoonState = "returning"
    
            local target = effect:GetData().MechasaacHarpoonHitTarget
            if target then
                local dirToSpawner = (effect.SpawnerEntity.Position - target.Position):Normalized()
               
                if effect:GetData().MechasaacHarpoonLvl >= 1 then
                    target:AddVelocity(dirToSpawner * 25)
                    target:TakeDamage(Harpoon:GetPlayer(effect).Damage,  0, EntityRef(effect), 10)    
                else
                    target:AddVelocity(dirToSpawner * 15)
                    target:TakeDamage(Harpoon:GetPlayer(effect).Damage / 2,  0, EntityRef(effect), 10)    
                end
    
    
                if effect:GetData().MechasaacHarpoonLvl >= 3 then
                    target:AddBleeding(EntityRef(effect), 120)
                end
             end

        end

    end
end

return Harpoon