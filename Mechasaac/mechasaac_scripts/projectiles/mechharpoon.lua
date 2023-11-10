local MechUtil = require("mechasaac_scripts.common")
local Harpoon = {}


--Callback Funcs--

function Harpoon:PostEffectInitHarpoon(effect)
    Harpoon:RotateTowardsDir(effect)
    Harpoon:SetHarpoonParams(effect)
end

function Harpoon:PostEffectUpdateHarpoon(effect)
    Harpoon:HandleChain(effect)
    Harpoon:HandleState(effect)
end


--Item Funcs--

function Harpoon:SetHarpoonParams(effect)
    if effect.SpawnerEntity:ToPlayer().TearFlags & TearFlags.TEAR_SPECTRAL == TearFlags.TEAR_SPECTRAL then
        effect.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
    else 
        effect.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_BULLET
    end
    
    effect.SpriteOffset = Vector(0, -10)
    effect:GetSprite():Play("Fly", true)
    effect:GetData().MechasaacHarpoonState = "flying"
    SFXManager():Play(SoundEffect.SOUND_WHIP)
end

function Harpoon:HandleChain(effect)
    if not effect:GetData().MechasaacHarpoonChain then

		local rope = Isaac.Spawn(EntityType.ENTITY_EVIS, 10, MechUtil.EntitySubTypes.MECHA_HARPOON_CHAIN, effect.Position, Vector(0, 0), effect)
		effect:GetData().MechasaacHarpoonChain = rope

		rope.Parent = effect.SpawnerEntity
		rope.Target = effect

		rope:AddEntityFlags(EntityFlag.FLAG_NO_STATUS_EFFECTS | EntityFlag.FLAG_NO_TARGET | EntityFlag.FLAG_NO_KNOCKBACK | EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK)
		rope:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
		rope.DepthOffset = -20
		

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
            hitTarget:AddVelocity(effect.Velocity * 1.5)
            hitTarget:TakeDamage(effect.SpawnerEntity:ToPlayer().Damage,  0, EntityRef(effect), 10)
            SFXManager():Play(SoundEffect.SOUND_HEARTIN)
            effect:GetSprite():Play("Impact", true)
            effect:GetData().MechasaacHarpoonState = "stuck"

            if effect:GetData().MechasaacHarpoonLvl >= 3 then
                hitTarget:AddEntityFlags(EntityFlag.FLAG_BLEED_OUT)
            end
            if effect:GetData().MechasaacHarpoonLvl >= 2 then
                hitTarget:AddConfusion(EntityRef(effect), 30, false)
            end
            if effect:GetData().MechasaacHarpoonLvl >= 4 then
                hitTarget:AddEntityFlags(EntityFlag.FLAG_WEAKNESS)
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

        if not target:Exists() or not target:IsVulnerableEnemy() then
            SFXManager():Play(SoundEffect.SOUND_HEARTOUT)
            effect:GetData().MechasaacHarpoonState = "returning"
        end

        effect.Position = target.Position + effect:GetData().MechasaacHarpoonHitOffset  


        if effect.FrameCount % 30 == 0 then
            target:TakeDamage(effect.SpawnerEntity:ToPlayer().Damage / 2,  0, EntityRef(effect), 10)
            if effect:GetData().MechasaacHarpoonLvl >= 3 then
                target:AddEntityFlags(EntityFlag.FLAG_BLEED_OUT)
            end
            if effect:GetData().MechasaacHarpoonLvl >= 4 then
                target:AddEntityFlags(EntityFlag.FLAG_WEAKNESS)
            end
        end

        return
    end

    if state == "returning" then
        Harpoon:RotateTowardsDir(effect, true)
        local dirToPlayer = (effect.SpawnerEntity.Position - effect.Position):Normalized()
        effect.Velocity = dirToPlayer * 20

        if (effect.Position - effect.SpawnerEntity.Position):LengthSquared() < 100 then
            if effect:GetData().MechasaacHarpoonChain then
                effect:GetData().MechasaacHarpoonChain:Remove()
            end
            effect:Remove()

            effect.SpawnerEntity:GetData().Mechasaac_ActiveHarpoons = effect.SpawnerEntity:GetData().Mechasaac_ActiveHarpoons - 1

            return
        end
    end

end

return Harpoon