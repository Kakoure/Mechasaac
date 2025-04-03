local MechUtil = require("mechasaac_scripts.common")
local MechChainsaw = {}

local chainsawsLoaded = false
local chainsawData = {}

--Distance chainsaw is offset towards aim dir
local CHAINSAW_AIM_DISTANCE = 10
local CHAINSAW_SHAKE_STRENGTH = .5
local CHAINSAW_DELAY_AFTER_HIT = 30
local CHAINSAW_HIT_DELAY = 3

local CHAINSAW_SPRITE_OFFSET = Vector(0, -10)

local CHAINSAW_AMOUNTS = {
    [-1] = 0,
    [0] = 1,
    [1] = 2,
    [2] = 2,
    [3] = 2,
    [4] = 4,
}

local CHAINSAW_ANGLE_OFFSETS = {
    [0] = {0},
    [1] = {0, 0},
    [2] = {0, 0},
    [3] = {0, 0},
    [4] = {20, -20, 10, -10},
}

local CHAINSAW_POS_OFFSETS = {
    [0] = {Vector(5, 0)},
    [1] = {Vector(0, -12.5), Vector(0, 12.5)},
    [2] = {Vector(0, -15), Vector(0, 15)},
    [3] = {Vector(0, -17.5), Vector(0, 17.5)},
    [4] = {Vector(-5, -35), Vector(-5, 35), Vector(5, -15), Vector(5, 15)},
}


local bladeActive = false
local bladeSpinning = false
local bladeFading = false

--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()

--Callback Funcs--
function MechChainsaw:EvaluateCache(player, cacheFlag)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if (cacheFlag & CacheFlag.CACHE_COLOR == CacheFlag.CACHE_COLOR) and chainsawData[playerDataId] and chainsawData[playerDataId].Chainsaws and #chainsawData[playerDataId].Chainsaws > 0 then
        Isaac.CreateTimer( function ()
            MechChainsaw:SetSpritesheet(player, playerDataId)
        end
        , 1, 1, true)
       
    end
end

function MechChainsaw:PreEffectRenderMechChainsaw(effect, renderOffset)
    if Game():GetRoom():GetRenderMode() == RenderMode.RENDER_WATER_REFLECT then
        --Cant figure this out agh
        return false
    end
end

function MechChainsaw:PostPEffectUpdate(player, playerDataId)
    MechChainsaw:SetupPlayerLevel(player,playerDataId)
    MechChainsaw:ChainsawHitEnemies(player, playerDataId)
    MechChainsaw:ChainsawHitGrids(player, playerDataId)
end

function MechChainsaw:PostPlayerUpdate(player, playerDataId)
    MechChainsaw:UpdateChainsawsPosRot(player, playerDataId)
end


function MechChainsaw:PostUpdate()
    MechChainsaw:HandleSound()
end

--Effect Funcs--
function MechChainsaw:SetSpritesheet(player, playerDataId)
    local colorName = MechUtil.Funcs:GetSkinColorName(player:GetBodyColor())
    local colorAppend = ".png"
    if colorName ~= nil then
        colorAppend = "_"..colorName..".png"
    end
    local spriteSheetPath = MechUtil.ImagePaths.MECHACHAINSAWBASE..colorAppend
    for _, chainsaw in ipairs(chainsawData[playerDataId].Chainsaws) do
        local sprite = chainsaw:GetSprite()
        local animation = sprite:GetAnimation()
        sprite:ReplaceSpritesheet(0, spriteSheetPath)
        sprite:LoadGraphics()
    end
end



function MechChainsaw:ClearChainsaws()
    if chainsawsLoaded == false then
        for index, value in ipairs(Isaac.FindByType(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MECHA_CHAINSAW)) do
            value:Remove()
        end
        chainsawsLoaded = true
    end
end

function MechChainsaw:HandleSound()
    if bladeSpinning then
        if not SFXManager():IsPlaying(MechUtil.SFX.MECHSAW) then
            SFXManager():Play(MechUtil.SFX.MECHSAW, 2, 2, true)
        end
    elseif bladeFading then
        SFXManager():Stop(MechUtil.SFX.MECHSAW)
        SFXManager():Play(MechUtil.SFX.MECHSAWEND, 2)
    elseif not bladeActive and SFXManager():IsPlaying(MechUtil.SFX.MECHSAW) then
        SFXManager():Stop(MechUtil.SFX.MECHSAW)
    end
    
    bladeSpinning = false
    bladeFading = false
    bladeActive = false
end

function MechChainsaw:UpdateChainsawsPosRot(player, playerDataId)
    if chainsawData[playerDataId] and chainsawData[playerDataId].Chainsaws and #chainsawData[playerDataId].Chainsaws > 0 then

        local aimDir = MechUtil.Funcs:DirectionToVector(player:GetHeadDirection())
        local timeSinceHit = Game():GetFrameCount() - chainsawData[playerDataId].LastFrameHit
        if timeSinceHit < CHAINSAW_HIT_DELAY then
            bladeSpinning = true
            bladeActive = true
        elseif timeSinceHit == 15 then
            bladeFading = true
            bladeActive = true
        elseif timeSinceHit < 15  then
            bladeActive = true
        end
        
        if not chainsawData[playerDataId].BloodColor then
            chainsawData[playerDataId].BloodColor = Color(1, 1, 1, 0)
        end

        if timeSinceHit > 90 and chainsawData[playerDataId].BloodColor.A > 0 then
            local color = chainsawData[playerDataId].BloodColor
            chainsawData[playerDataId].BloodColor = Color(color.R, color.G, color.B, math.max(color.A - .01, 0), color.RO, color.GO, color.BO, color.RC, color.GC, color.BC, color.AC)
            chainsawData[playerDataId].UpdateBloodColor = true
        end

        local hitShakeMod = math.max(CHAINSAW_DELAY_AFTER_HIT - timeSinceHit, 0) / CHAINSAW_DELAY_AFTER_HIT

        if player:GetAimDirection():LengthSquared() > .1 then
            aimDir = player:GetAimDirection()
        end
        local aimDegrees = aimDir:GetAngleDegrees()
        if not chainsawData[playerDataId].CurrAim then
            chainsawData[playerDataId].CurrAim = aimDegrees
        else
            local diff = MechUtil.Funcs:GetAngleDifference(chainsawData[playerDataId].CurrAim, aimDegrees)
            local targetAngle = chainsawData[playerDataId].CurrAim + diff
            chainsawData[playerDataId].CurrAim = MechUtil.Funcs:Lerpf(chainsawData[playerDataId].CurrAim, targetAngle, .6)
        end
        aimDegrees = chainsawData[playerDataId].CurrAim
       
        for index, chainsaw in ipairs(chainsawData[playerDataId].Chainsaws) do
            local sprite = chainsaw:GetSprite()
            local posOffset = CHAINSAW_POS_OFFSETS[chainsawData[playerDataId].ChainsawLevel][index]
            local angleOffset = CHAINSAW_ANGLE_OFFSETS[chainsawData[playerDataId].ChainsawLevel][index]
            local shakeOffset = Vector.Zero

            if sprite:IsFinished("BeginSaw") then
                sprite:Play("Sawing")
            end
            if sprite:IsFinished("EndSaw") then
                sprite:Play("Idle")
            end
            if sprite:IsPlaying("Sawing") then
                shakeOffset = rng:RandomVector() * CHAINSAW_SHAKE_STRENGTH * hitShakeMod
            end

            if timeSinceHit > CHAINSAW_DELAY_AFTER_HIT and sprite:IsPlaying("Sawing") then
                sprite:Play("EndSaw")
            elseif timeSinceHit == 0 and (sprite:GetAnimation() == "EndSaw" or sprite:GetAnimation() == "Idle") then
                sprite:Play("BeginSaw")
            end

            if chainsawData[playerDataId].BloodColor and chainsawData[playerDataId].UpdateBloodColor and chainsawData[playerDataId].UpdateBloodColor == true then
                local layer = sprite:GetLayer("blood")
                if layer then
                    layer:SetColor(chainsawData[playerDataId].BloodColor)
                end
                
            end

            chainsaw.Position = player.Position + shakeOffset + posOffset:Rotated(aimDegrees) + (Vector(1, 0):Rotated(aimDegrees) * CHAINSAW_AIM_DISTANCE)
            chainsaw.SpriteRotation = aimDegrees + angleOffset
            chainsaw.Velocity = Vector.Zero

            if chainsawData[playerDataId].BloodColor and chainsawData[playerDataId].BloodColor.A > .3 then
                if rng:RandomFloat() < .025 then
                    local drip = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, chainsaw.Position + rng:RandomVector() * 5, Vector.Zero, chainsaw):ToEffect()
                    drip.Color = chainsawData[playerDataId].BloodColor
                    local dripSize = rng:RandomFloat() * .2
                    drip.Scale = .1 + dripSize
                end
            end
        end
    end
end

function MechChainsaw:ChainsawHitEnemies(player, playerDataId)
    if Game():GetFrameCount() % CHAINSAW_HIT_DELAY == 0 then
        return
    end
    if chainsawData[playerDataId] and chainsawData[playerDataId].Chainsaws and #chainsawData[playerDataId].Chainsaws > 0 then
        local hitSomething = false
        local knockBackAmount = Vector(1, 0):Rotated(chainsawData[playerDataId].CurrAim or 0) * .5
        for index, chainsaw in ipairs(chainsawData[playerDataId].Chainsaws) do
            local capsule = chainsaw:GetNullCapsule("Hitbox")
            local potentialHits = Isaac.FindInCapsule(capsule, EntityPartition.ENEMY)
            local collisionDmgMod = 0
            --.025 ratio for collision dmg to saw dmg
            if player:HasCollectible(CollectibleType.COLLECTIBLE_MOMS_HEELS) then
                collisionDmgMod = collisionDmgMod + .3
            end

            if player:HasCollectible(CollectibleType.COLLECTIBLE_VIRUS) then
                collisionDmgMod = collisionDmgMod + .3
            end

            if player:HasCollectible(CollectibleType.COLLECTIBLE_MIDAS_TOUCH) then
                collisionDmgMod = collisionDmgMod + .0875 + math.min(player:GetNumCoins(), 99) * .005
            end

            local damageFlags = 0
            if player:HasCollectible(CollectibleType.COLLECTIBLE_SERPENTS_KISS) then
                local chainRNG = player:GetCollectibleRNG(MechUtil.Items.CHAINSAWMODULE)
                local outcome = chainRNG:RandomFloat()
                local chance = .05 + math.min(player.Luck, 20) * .001

                if outcome < chance then
                    damageFlags = damageFlags | DamageFlag.DAMAGE_SPAWN_BLACK_HEART
                end
            end

            for index, value in ipairs(potentialHits) do
                if not value:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) and value:IsVulnerableEnemy() or value.Type == EntityType.ENTITY_FIREPLACE or value.Type == EntityType.ENTITY_POOP then
                    value:AddEntityFlags(EntityFlag.FLAG_EXTRA_GORE)
                    
                    MechChainsaw:ChainsawContactEffects(player, playerDataId, value)
                    if chainsawData[playerDataId].ChainsawLevel <= 1 then
                        value:TakeDamage(((MechUtil.Funcs:GetPlayerDPS(player)) * .03) + collisionDmgMod, damageFlags, EntityRef(player), 0)
                    elseif chainsawData[playerDataId].ChainsawLevel <= 2 then
                        value:TakeDamage(((MechUtil.Funcs:GetPlayerDPS(player)) * .04) + collisionDmgMod, damageFlags, EntityRef(player), 0)
                    elseif chainsawData[playerDataId].ChainsawLevel >= 3 then
                        value:TakeDamage(((MechUtil.Funcs:GetPlayerDPS(player)) * .06) + collisionDmgMod, damageFlags, EntityRef(player), 0)
                    end

                    

                    
                    if value.Friction > 0 then
                        value.Velocity = value.Velocity + (knockBackAmount / value.Friction)
                    end

                    --Spawn particles
                    local splatColor = value.SplatColor
                    local entityConfig = EntityConfig.GetEntity(value.Type)
                    if entityConfig and splatColor.A > .01 then
                        if entityConfig:HasGibFlags(GibFlag.ROCK) then
                            if rng:RandomFloat() < .5 then
                                local rockParticle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.ROCK_PARTICLE, 0, value.Position, (knockBackAmount * rng:RandomFloat() * -35):Rotated(rng:RandomFloat() * 30 - 15), value):ToEffect()
                                rockParticle.FallingSpeed = -20
                                rockParticle.Color = splatColor
                            end
                        elseif entityConfig:HasGibFlags(GibFlag.BLOOD) or entityConfig:HasGibFlags(GibFlag.GUT) then
                            local bloodSplat = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, value.Position, rng:RandomVector()* rng:RandomFloat() * 15, value)
                            bloodSplat.Color = splatColor
                            if rng:RandomFloat() < .5 then
                                local bloodParticle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_PARTICLE, 0, value.Position, (knockBackAmount * rng:RandomFloat() * -35):Rotated(rng:RandomFloat() * 30 - 15), value):ToEffect()
                                bloodParticle.FallingSpeed = -20
                                bloodParticle.Color = splatColor
                            end
                        elseif entityConfig:HasGibFlags(GibFlag.POOP) then
                            local bloodSplat = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, value.Position, rng:RandomVector()* rng:RandomFloat() * 15, value)
                            bloodSplat.Color = splatColor
                            if rng:RandomFloat() < .5 then
                                local poopParticle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOP_PARTICLE, 0, value.Position, (knockBackAmount * rng:RandomFloat() * -35):Rotated(rng:RandomFloat() * 30 - 15), value):ToEffect()
                                poopParticle.FallingSpeed = -20
                            end
                        elseif entityConfig:HasGibFlags(GibFlag.BONE) then
                            if rng:RandomFloat() < .5 then
                                local boneParticle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.COIN_PARTICLE, 0, value.Position, (knockBackAmount * rng:RandomFloat() * -35):Rotated(rng:RandomFloat() * 30 - 15), value):ToEffect()
                                boneParticle.FallingSpeed = -20
                                local color = splatColor
                                color:SetColorize(2, 2, 2, 1)
                                boneParticle.Color = color
                            end
                        end
                    
                    end

                    if value:HasMortalDamage() and entityConfig then
                        if entityConfig:HasGibFlags(GibFlag.ROCK) or entityConfig:HasGibFlags(GibFlag.BLOOD) or entityConfig:HasGibFlags(GibFlag.GUT) or entityConfig:HasGibFlags(GibFlag.POOP) or entityConfig:HasGibFlags(GibFlag.BONE) then
                            if chainsawData[playerDataId].BloodColor.A <= .01 
                            or (chainsawData[playerDataId].BloodColor.R == splatColor.R
                            and chainsawData[playerDataId].BloodColor.G == splatColor.G
                            and chainsawData[playerDataId].BloodColor.B == splatColor.B
                            and chainsawData[playerDataId].BloodColor.RO == splatColor.RO
                            and chainsawData[playerDataId].BloodColor.GO == splatColor.GO
                            and chainsawData[playerDataId].BloodColor.BO == splatColor.BO) then
                                chainsawData[playerDataId].BloodColor = splatColor
                                chainsawData[playerDataId].UpdateBloodColor = true
                            else
                                chainsawData[playerDataId].BloodColor = Color.Lerp(chainsawData[playerDataId].BloodColor, splatColor, .5)
                                chainsawData[playerDataId].UpdateBloodColor = true
                            end
                        end
                    elseif entityConfig then
                        if entityConfig:HasGibFlags(GibFlag.ROCK) or entityConfig:HasGibFlags(GibFlag.BLOOD) or entityConfig:HasGibFlags(GibFlag.GUT) or entityConfig:HasGibFlags(GibFlag.POOP) or entityConfig:HasGibFlags(GibFlag.BONE) then
                            if chainsawData[playerDataId].BloodColor.A <= 0 then
                                chainsawData[playerDataId].BloodColor =  Color(splatColor.R, splatColor.G, splatColor.B, .01, splatColor.RO, splatColor.GO, splatColor.BO)
                                chainsawData[playerDataId].UpdateBloodColor = true
                            else
                                chainsawData[playerDataId].BloodColor = Color.Lerp(chainsawData[playerDataId].BloodColor, splatColor, .03)
                                chainsawData[playerDataId].UpdateBloodColor = true
                            end
                        end
                    end
                  

                    hitSomething = true
                end
            end
        end

        if hitSomething then
            chainsawData[playerDataId].LastFrameHit = Game():GetFrameCount()
        end
        local timeSinceHit = Game():GetFrameCount() - chainsawData[playerDataId].LastFrameHit
        
    end
end

function MechChainsaw:ChainsawContactEffects(player, playerDataId, entity)
    local chainRNG = player:GetCollectibleRNG(MechUtil.Items.CHAINSAWMODULE)
    local eColi = player:HasCollectible(CollectibleType.COLLECTIBLE_E_COLI)
    local midasTouch = player:HasCollectible(CollectibleType.COLLECTIBLE_MIDAS_TOUCH)

    if eColi and entity:IsBoss() == false then
        local outcome = chainRNG:RandomFloat()
        local chance = .005 + math.min(player.Luck, 8) * .0005
        if outcome < chance then
            if not midasTouch then
                if entity:ToNPC() and entity:IsActiveEnemy() then
                    entity:Remove()
                    Isaac.Spawn(EntityType.ENTITY_POOP, EntityPoopVariant.NORMAL, 0, entity.Position, Vector.Zero, player)
                end
            else
                if entity:ToNPC() and entity:IsActiveEnemy() then
                    entity:Remove()
                    Isaac.Spawn(EntityType.ENTITY_POOP, EntityPoopVariant.GOLDEN, 0, entity.Position, Vector.Zero, player)
                end
            end
        end
    elseif midasTouch then
        local outcome = chainRNG:RandomFloat()
        local chance = .005 + math.min(player.Luck, 8) * .0005

        if outcome < chance then
            entity:AddMidasFreeze(EntityRef(player), 90)
        end
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_VIRUS) then
        local outcome = chainRNG:RandomFloat()
        local chance = .01 + math.min(player.Luck, 15) * .001

        if outcome < chance then
            local hearts = (player:GetMaxHearts() // 2) + player:GetBoneHearts()
            local poisionDmg = (.2 * hearts) + 2
            entity:AddPoison(EntityRef(player), 123, poisionDmg)
        end
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_SERPENTS_KISS) then
        local outcome = chainRNG:RandomFloat()
        local chance = .01 + math.min(player.Luck, 15) * .001

        if outcome < chance then
            local poisionDmg = player.Damage
            entity:AddPoison(EntityRef(player), 103, poisionDmg)
        end
    end
end

function MechChainsaw:ChainsawHitGrids(player, playerDataId)
    if Game():GetFrameCount() % CHAINSAW_HIT_DELAY == 0 then
        return
    end

    if chainsawData[playerDataId] and chainsawData[playerDataId].Chainsaws and #chainsawData[playerDataId].Chainsaws > 0 then
        
        for index, chainsaw in ipairs(chainsawData[playerDataId].Chainsaws) do
            local capsule = chainsaw:GetNullCapsule("Hitbox")

            local gridHit = Game():GetRoom():GetGridEntityFromPos(capsule:GetPosition())
            if gridHit then
                if gridHit:ToPoop() and gridHit.State < 1000 then
                    gridHit:Hurt(1)
                    chainsawData[playerDataId].LastFrameHit = Game():GetFrameCount()
                end               
            end
        end
    end
end

function MechChainsaw:SetupPlayerLevel(player,playerDataId)
    MechChainsaw:ClearChainsaws()
    if not chainsawData[playerDataId] then
        chainsawData[playerDataId] = {}
    end
    local currentChainsawLevel = -1
    if player:GetPlayerType() == MechUtil.Players.MECHA and not MechChainsaw:PlayingTransitionAnim(player) then
        currentChainsawLevel = MechUtil.Funcs:GetModuleLevelValue(player,MechUtil.Items.CHAINSAWMODULE)
        --If level 0 and no special modules do not spawn
        if currentChainsawLevel == 0 and not MechUtil.Funcs:HasBirthcake(player) then
            currentChainsawLevel = -1
        end
    end
    if chainsawData[playerDataId].ChainsawLevel ~= nil and chainsawData[playerDataId].ChainsawLevel ~= currentChainsawLevel then
        if chainsawData[playerDataId].Chainsaws then
             --Revoke previous chainsaws
            for key, value in pairs(chainsawData[playerDataId].Chainsaws) do
                value:Remove()
            end
        end
    end


    if chainsawData[playerDataId].ChainsawLevel == currentChainsawLevel then
        if chainsawData[playerDataId].Chainsaws and #chainsawData[playerDataId].Chainsaws >= 1 and chainsawData[playerDataId].Chainsaws[1]:Exists() then
            return
        end
    end

    chainsawData[playerDataId].ChainsawLevel = currentChainsawLevel
    chainsawData[playerDataId].LastFrameHit = 0
    chainsawData[playerDataId].Chainsaws = {}
    if not  chainsawData[playerDataId].BloodColor then
        chainsawData[playerDataId].BloodColor = Color(1, 1, 1, 0)
    end
    chainsawData[playerDataId].UpdateBloodColor = false
    if currentChainsawLevel <= -1 then
        return
    end

    local chainsawAnimPath = MechUtil.AnmPaths.MECHA_CHAINSAWBASE .. currentChainsawLevel .. ".anm2"
    local aimDir = MechUtil.Funcs:DirectionToVector(player:GetHeadDirection())
    for i = 1, CHAINSAW_AMOUNTS[currentChainsawLevel], 1 do
        local posOffset = CHAINSAW_POS_OFFSETS[currentChainsawLevel][i]
        local angleOffset = CHAINSAW_ANGLE_OFFSETS[currentChainsawLevel][i]
        local chainsaw = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MECHA_CHAINSAW, 0, player.Position + posOffset + (aimDir * CHAINSAW_AIM_DISTANCE), Vector.Zero, player)
        local sprite = chainsaw:GetSprite()
        chainsaw.SpriteRotation = aimDir:GetAngleDegrees() + angleOffset
        chainsaw.SpriteOffset = CHAINSAW_SPRITE_OFFSET
        sprite:Load(chainsawAnimPath, true)
        sprite:Play("Idle", true)
        sprite:GetLayer("blood"):SetColor(chainsawData[playerDataId].BloodColor)
        table.insert(chainsawData[playerDataId].Chainsaws, chainsaw)
    end
    MechChainsaw:SetSpritesheet(player, playerDataId)
end

function MechChainsaw:PlayingTransitionAnim(player)
    local s = player:GetSprite()
    return (s:IsPlaying("MechDeath") or s:IsPlaying("MechReturn") or s:IsPlaying("CallMech") or s:IsPlaying("JumpMech"))
end

return MechChainsaw