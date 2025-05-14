local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechChainsaw = {}

local chainsawsLoaded = false
local chainsawData = {}
local chainsawDataDrone = {}
local chainsawDataDecrepit = {}

--Distance chainsaw is offset towards aim dir
local CHAINSAW_AIM_DISTANCE = 10
local CHAINSAW_AIM_DISTANCE_DRONE = 7.5
local CHAINSAW_SHAKE_STRENGTH = .5
local CHAINSAW_DELAY_AFTER_HIT = 30
local CHAINSAW_HIT_DELAY = 3
local CHAINSAW_HIT_DELAY_DRONE = 5

local CHAINSAW_SPRITE_OFFSET = Vector(0, -10)
local DRONE_DEFAULT_DIR = Vector(0, 1)

local DRONE_BASE_DMG = 3.5
local DRONE_STG_DMG = .5
local DRONE_DMG_MOD = .4
local DRONE_LUCK_MOD = .4

local DECREPIT_DEFAULT_DIR = Vector(0, 1)
local DECREPIT_BASE_DMG = 3.5
local DECREPIT_STG_DMG = .5
local DECREPIT_DMG_MOD = 1
local CHAINSAW_HIT_DELAY_DECREPIT = 3

local CHAINSAW_LVL_DIST_CHECK = {
    [-1] = 50,
    [0] = 50,
    [1] = 50,
    [2] = 60,
    [3] = 70,
    [4] = 100,
}

local CHAINSAW_AMOUNTS = {
    [-1] = 0,
    [0] = 1,
    [1] = 2,
    [2] = 2,
    [3] = 2,
    [4] = 2,
}

local CHAINSAW_ANGLE_OFFSETS = {
    [0] = {0},
    [1] = {0, 0},
    [2] = {0, 0},
    [3] = {0, 0},
    [4] = {0, 0},
}

local CHAINSAW_POS_OFFSETS = {
    [0] = {Vector(5, 0)},
    [1] = {Vector(0, -12.5), Vector(0, 12.5)},
    [2] = {Vector(0, -15), Vector(0, 15)},
    [3] = {Vector(0, -17.5), Vector(0, 17.5)},
    [4] = {Vector(0, -20), Vector(0, 20)},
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

function MechChainsaw:FamiliarUpdateDrone(drone)
    MechChainsaw:SetupDroneLevel(drone)
    MechChainsaw:ChainsawHitEnemiesDrone(drone)
end

function  MechChainsaw:FamiliarRenderDrone(drone, renderOffset)
    MechChainsaw:UpdateChainsawsPosRotDrone(drone)
end

function MechChainsaw:NPCUpdateDecrepitMech(npc)
    MechChainsaw:SetupDecrepitLevel(npc)
    MechChainsaw:ChainsawHitEnemiesDecrepit(npc)
end

function MechChainsaw:PostNPCRenderDecrepitMech(npc)
    MechChainsaw:UpdateChainsawsPosRotDecrepit(npc)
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
    MechChainsaw:CleanUnusedDroneSaws()
    MechChainsaw:CleanUnusedDecrepitSaws()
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
        if bladeFading then
            SFXManager():Play(MechUtil.SFX.MECHSAWEND, 2)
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

function MechChainsaw:CleanUnusedDroneSaws()
    local keysToRemove = {}
    for key, value in pairs(chainsawDataDrone) do
        if not value.Drone or not value.Drone:Exists() then
            table.insert(keysToRemove, key)
            if value.Chainsaws then
                for index, chainsaw in ipairs(value.Chainsaws) do
                    chainsaw:Remove()
                end
            end
        end
    end
    for index, value in ipairs(keysToRemove) do
        chainsawDataDrone[value] = nil
    end
end

function MechChainsaw:CleanUnusedDecrepitSaws()
    local keysToRemove = {}
    for key, value in pairs(chainsawDataDecrepit) do
        if not value.DecrepitMech or not value.DecrepitMech:Exists() then
            table.insert(keysToRemove, key)
            if value.Chainsaws then
                for index, chainsaw in ipairs(value.Chainsaws) do
                    chainsaw:Remove()
                end
            end
        end
    end
    for index, value in ipairs(keysToRemove) do
        chainsawDataDecrepit[value] = nil
    end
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

function MechChainsaw:UpdateChainsawsPosRotDrone(drone)
    if Game():IsPaused() then
        return
    end
    local renderMode = Game():GetRoom():GetRenderMode()
    if renderMode == RenderMode.RENDER_NORMAL or renderMode == RenderMode.RENDER_WATER_ABOVE then
        
    else
        return
    end
    local droneId = GetPtrHash(drone)
    if chainsawDataDrone[droneId] and chainsawDataDrone[droneId].Chainsaws and #chainsawDataDrone[droneId].Chainsaws > 0 then
        local data = drone:GetData()
        local aimDir = DRONE_DEFAULT_DIR
        local timeSinceHit = Game():GetFrameCount() - chainsawDataDrone[droneId].LastFrameHit
        if timeSinceHit < CHAINSAW_HIT_DELAY then
            bladeSpinning = true
            bladeActive = true
        elseif timeSinceHit == 15 then
            bladeFading = true
            bladeActive = true
        elseif timeSinceHit < 15  then
            bladeActive = true
        end
        
        if not chainsawDataDrone[droneId].BloodColor then
            chainsawDataDrone[droneId].BloodColor = Color(1, 1, 1, 0)
        end

        if timeSinceHit > 90 and chainsawDataDrone[droneId].BloodColor.A > 0 then
            local color = chainsawDataDrone[droneId].BloodColor
            chainsawDataDrone[droneId].BloodColor = Color(color.R, color.G, color.B, math.max(color.A - .01, 0), color.RO, color.GO, color.BO, color.RC, color.GC, color.BC, color.AC)
            chainsawDataDrone[droneId].UpdateBloodColor = true
        end

        local hitShakeMod = math.max(CHAINSAW_DELAY_AFTER_HIT - timeSinceHit, 0) / CHAINSAW_DELAY_AFTER_HIT
        local hasTarget = false
        if data.Mechasaac_DroneTarget then
            aimDir = (data.Mechasaac_DroneTarget.Position - drone.Position):Normalized()
            hasTarget = true
        end
        local aimDegrees = aimDir:GetAngleDegrees()

        --Movement lean
        if not hasTarget then
            local xVel = drone.Velocity.X
            local lean = MechUtil.Funcs:Clamp(xVel * 20, -90, 90) + 90

            aimDegrees = MechUtil.Funcs:Lerpf(aimDegrees, lean, .2)
        end

        if not chainsawDataDrone[droneId].CurrAim then
            chainsawDataDrone[droneId].CurrAim = aimDegrees
        else
            local diff = MechUtil.Funcs:GetAngleDifference(chainsawDataDrone[droneId].CurrAim, aimDegrees)
            local targetAngle = chainsawDataDrone[droneId].CurrAim + diff
            chainsawDataDrone[droneId].CurrAim = MechUtil.Funcs:Lerpf(chainsawDataDrone[droneId].CurrAim, targetAngle, .6)
        end
        aimDegrees = chainsawDataDrone[droneId].CurrAim
       
        for index, chainsaw in ipairs(chainsawDataDrone[droneId].Chainsaws) do
            local sprite = chainsaw:GetSprite()
            local posOffset = CHAINSAW_POS_OFFSETS[chainsawDataDrone[droneId].ChainsawLevel][index]
            local angleOffset = CHAINSAW_ANGLE_OFFSETS[chainsawDataDrone[droneId].ChainsawLevel][index]
            local shakeOffset = Vector.Zero

            if sprite:IsFinished("BeginSaw") then
                sprite:Play("Sawing")
            end
            if sprite:IsFinished("EndSaw") then
                sprite:Play("Idle")
            end
            if sprite:IsFinished("Retract") then
                sprite:Play("IdleRetracted")
            end
            if sprite:IsFinished("Extend") then
                sprite:Play("Idle")
            end
            if not hasTarget and sprite:GetAnimation() == "Idle" then
                sprite:Play("Retract")
            end
            if hasTarget and sprite:GetAnimation() == "IdleRetracted" then
                sprite:Play("Extend")
            end
            if sprite:IsPlaying("Sawing") then
                shakeOffset = rng:RandomVector() * CHAINSAW_SHAKE_STRENGTH * hitShakeMod
            end

            if timeSinceHit > CHAINSAW_DELAY_AFTER_HIT and sprite:IsPlaying("Sawing") then
                sprite:Play("EndSaw")
            elseif timeSinceHit == 0 and (sprite:GetAnimation() == "EndSaw" or sprite:GetAnimation() == "Idle") then
                sprite:Play("BeginSaw")
            end

            if chainsawDataDrone[droneId].BloodColor and chainsawDataDrone[droneId].UpdateBloodColor and chainsawDataDrone[droneId].UpdateBloodColor == true then
                local layer = sprite:GetLayer("blood")
                if layer then
                    layer:SetColor(chainsawDataDrone[droneId].BloodColor)
                end
                
            end

            chainsaw.Position = drone.Position + shakeOffset + posOffset:Rotated(aimDegrees) + (Vector(1, 0):Rotated(aimDegrees) * CHAINSAW_AIM_DISTANCE_DRONE)
            chainsaw.SpriteRotation = aimDegrees + angleOffset
            chainsaw.Velocity = drone.Velocity

            if chainsawDataDrone[droneId].BloodColor and chainsawDataDrone[droneId].BloodColor.A > .3 then
                if rng:RandomFloat() < .025 then
                    local drip = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, chainsaw.Position + rng:RandomVector() * 5, Vector.Zero, chainsaw):ToEffect()
                    drip.Color = chainsawDataDrone[droneId].BloodColor
                    local dripSize = rng:RandomFloat() * .2
                    drip.Scale = .1 + dripSize
                end
            end
        end
    end
end

function MechChainsaw:UpdateChainsawsPosRotDecrepit(npc)
    if Game():IsPaused() then
        return
    end
    local renderMode = Game():GetRoom():GetRenderMode()
    if renderMode == RenderMode.RENDER_NORMAL or renderMode == RenderMode.RENDER_WATER_ABOVE then
        
    else
        return
    end
    local npcId = GetPtrHash(npc)
    if chainsawDataDecrepit[npcId] and chainsawDataDecrepit[npcId].Chainsaws and #chainsawDataDecrepit[npcId].Chainsaws > 0 then
        local data = npc:GetData()
        local aimDir = DECREPIT_DEFAULT_DIR
        local timeSinceHit = Game():GetFrameCount() - chainsawDataDecrepit[npcId].LastFrameHit
        if timeSinceHit < CHAINSAW_HIT_DELAY then
            bladeSpinning = true
            bladeActive = true
        elseif timeSinceHit == 15 then
            bladeFading = true
            bladeActive = true
        elseif timeSinceHit < 15  then
            bladeActive = true
        end
        
        if not chainsawDataDecrepit[npcId].BloodColor then
            chainsawDataDecrepit[npcId].BloodColor = Color(1, 1, 1, 0)
        end

        if timeSinceHit > 90 and chainsawDataDecrepit[npcId].BloodColor.A > 0 then
            local color = chainsawDataDecrepit[npcId].BloodColor
            chainsawDataDecrepit[npcId].BloodColor = Color(color.R, color.G, color.B, math.max(color.A - .01, 0), color.RO, color.GO, color.BO, color.RC, color.GC, color.BC, color.AC)
            chainsawDataDecrepit[npcId].UpdateBloodColor = true
        end

        local hitShakeMod = math.max(CHAINSAW_DELAY_AFTER_HIT - timeSinceHit, 0) / CHAINSAW_DELAY_AFTER_HIT
        local hasTarget = false
        local target = npc:GetPlayerTarget()
        if target and not target:ToPlayer() then
            hasTarget = true
            aimDir = (target.Position - npc.Position):Normalized()
        end
        local aimDegrees = aimDir:GetAngleDegrees()


        if not chainsawDataDecrepit[npcId].CurrAim then
            chainsawDataDecrepit[npcId].CurrAim = aimDegrees
        else
            local diff = MechUtil.Funcs:GetAngleDifference(chainsawDataDecrepit[npcId].CurrAim, aimDegrees)
            local targetAngle = chainsawDataDecrepit[npcId].CurrAim + diff
            chainsawDataDecrepit[npcId].CurrAim = MechUtil.Funcs:Lerpf(chainsawDataDecrepit[npcId].CurrAim, targetAngle, .2)
        end
        aimDegrees = chainsawDataDecrepit[npcId].CurrAim
       
        for index, chainsaw in ipairs(chainsawDataDecrepit[npcId].Chainsaws) do
            local sprite = chainsaw:GetSprite()
            local posOffset = CHAINSAW_POS_OFFSETS[chainsawDataDecrepit[npcId].ChainsawLevel][index]
            local angleOffset = CHAINSAW_ANGLE_OFFSETS[chainsawDataDecrepit[npcId].ChainsawLevel][index]
            local shakeOffset = Vector.Zero

            if sprite:IsFinished("BeginSaw") then
                sprite:Play("Sawing")
            end
            if sprite:IsFinished("EndSaw") then
                sprite:Play("Idle")
            end
            if sprite:IsFinished("Retract") then
                sprite:Play("IdleRetracted")
            end
            if sprite:IsFinished("Extend") then
                sprite:Play("Idle")
            end
            if not hasTarget and sprite:GetAnimation() == "Idle" then
                sprite:Play("Retract")
            end
            if hasTarget and sprite:GetAnimation() == "IdleRetracted" then
                sprite:Play("Extend")
            end
            if sprite:IsPlaying("Sawing") then
                shakeOffset = rng:RandomVector() * CHAINSAW_SHAKE_STRENGTH * hitShakeMod
            end

            if timeSinceHit > CHAINSAW_DELAY_AFTER_HIT and sprite:IsPlaying("Sawing") then
                sprite:Play("EndSaw")
            elseif timeSinceHit == 0 and (sprite:GetAnimation() == "EndSaw" or sprite:GetAnimation() == "Idle") then
                sprite:Play("BeginSaw")
            end

            if chainsawDataDecrepit[npcId].BloodColor and chainsawDataDecrepit[npcId].UpdateBloodColor and chainsawDataDecrepit[npcId].UpdateBloodColor == true then
                local layer = sprite:GetLayer("blood")
                if layer then
                    layer:SetColor(chainsawDataDecrepit[npcId].BloodColor)
                end
                
            end

            chainsaw.Position = npc.Position + shakeOffset + posOffset:Rotated(aimDegrees) + (Vector(1, 0):Rotated(aimDegrees) * CHAINSAW_AIM_DISTANCE)
            chainsaw.SpriteRotation = aimDegrees + angleOffset
            chainsaw.Velocity = npc.Velocity

            if chainsawDataDecrepit[npcId].BloodColor and chainsawDataDecrepit[npcId].BloodColor.A > .3 then
                if rng:RandomFloat() < .025 then
                    local drip = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, chainsaw.Position + rng:RandomVector() * 5, Vector.Zero, chainsaw):ToEffect()
                    drip.Color = chainsawDataDecrepit[npcId].BloodColor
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
        if player:GetGnawedLeafTimer() > 90 then
            return
        end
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
                if not value:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) and value:IsVulnerableEnemy() or (value.Type == EntityType.ENTITY_FIREPLACE and value.Variant ~= 2 and value.Variant ~= 3) or value.Type == EntityType.ENTITY_POOP then
                    value:AddEntityFlags(EntityFlag.FLAG_EXTRA_GORE)
                    
                    MechChainsaw:ChainsawContactEffects(player, playerDataId, value)
                    if chainsawData[playerDataId].ChainsawLevel <= 1 then
                        value:TakeDamage(((MechUtil.Funcs:GetPlayerDPS(player) * .03) + collisionDmgMod), damageFlags, EntityRef(player), 0)
                    elseif chainsawData[playerDataId].ChainsawLevel <= 2 then
                        value:TakeDamage(((MechUtil.Funcs:GetPlayerDPS(player) * .04) + collisionDmgMod), damageFlags, EntityRef(player), 0)
                    elseif chainsawData[playerDataId].ChainsawLevel <= 3 then
                        value:TakeDamage(((MechUtil.Funcs:GetPlayerDPS(player) * .06) + collisionDmgMod), damageFlags, EntityRef(player), 0)
                    elseif chainsawData[playerDataId].ChainsawLevel >= 4 then
                        value:TakeDamage(((MechUtil.Funcs:GetPlayerDPS(player) * .09) + collisionDmgMod), damageFlags, EntityRef(player), 0)
                    end

                    

                    
                    if value.Friction > 0 and value:HasEntityFlags(EntityFlag.FLAG_NO_KNOCKBACK) == false then
                        value.Velocity = value.Velocity + (knockBackAmount / value.Friction)
                    end

                    --Spawn particles
                    local splatColor = value.SplatColor
                    local entityConfig = EntityConfig.GetEntity(value.Type)
                    MechChainsaw:ChainsawHitParticles(value, knockBackAmount)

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
        
    end
end

function MechChainsaw:ChainsawHitEnemiesDrone(drone)
    if Game():GetFrameCount() % CHAINSAW_HIT_DELAY_DRONE == 0 then
        return
    end
    local droneId = GetPtrHash(drone)
    if chainsawDataDrone[droneId] and chainsawDataDrone[droneId].Chainsaws and #chainsawDataDrone[droneId].Chainsaws > 0 then
        local player = drone.Player
        local droneData = drone:GetData()
        if not player or player:GetGnawedLeafTimer() > 90 then
            return
        end
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        local hitSomething = false
        local knockBackAmount = Vector(1, 0):Rotated(chainsawDataDrone[droneId].CurrAim or 0) * .05
        for index, chainsaw in ipairs(chainsawDataDrone[droneId].Chainsaws) do
            local collisionDmgMod = 0
            --.025 ratio for collision dmg to saw dmg
            -- if player:HasCollectible(CollectibleType.COLLECTIBLE_MOMS_HEELS) then
            --     collisionDmgMod = collisionDmgMod + .3
            -- end

            -- if player:HasCollectible(CollectibleType.COLLECTIBLE_VIRUS) then
            --     collisionDmgMod = collisionDmgMod + .3
            -- end

            -- if player:HasCollectible(CollectibleType.COLLECTIBLE_MIDAS_TOUCH) then
            --     collisionDmgMod = collisionDmgMod + .0875 + math.min(player:GetNumCoins(), 99) * .005
            -- end

            -- collisionDmgMod = collisionDmgMod / 2

            local damageFlags = 0
            -- if player:HasCollectible(CollectibleType.COLLECTIBLE_SERPENTS_KISS) then
            --     local chainRNG = player:GetCollectibleRNG(MechUtil.Items.CHAINSAWMODULE)
            --     local outcome = chainRNG:RandomFloat()
            --     local chance = (.05 + math.min(player.Luck, 20) * .001) * DRONE_LUCK_MOD

            --     if outcome < chance then
            --         damageFlags = damageFlags | DamageFlag.DAMAGE_SPAWN_BLACK_HEART
            --     end
            -- end

            if droneData.Mechasaac_DroneNearTarget and droneData.Mechasaac_DroneTarget then
                local target = droneData.Mechasaac_DroneTarget
                if not target:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) and target:IsVulnerableEnemy() or (target.Type == EntityType.ENTITY_FIREPLACE and target.Variant ~= 2 and target.Variant ~= 3) or target.Type == EntityType.ENTITY_POOP then
                    target:AddEntityFlags(EntityFlag.FLAG_EXTRA_GORE)
                    
                    --MechChainsaw:ChainsawContactEffects(player, playerDataId, target, DRONE_LUCK_MOD)
                    local dmgMult = 1
                    if chainsawDataDrone[droneId].BFFs then
                        dmgMult = 2
                    end

                    if chainsawDataDrone[droneId].IsMirror and chainsawDataDrone[droneId].MirrorMod <= 1 then
                        dmgMult = dmgMult / 2
                    end

                    if chainsawDataDrone[droneId].ChainsawLevel <= 1 then
                        target:TakeDamage(((DRONE_BASE_DMG * .03) + collisionDmgMod) * (DRONE_DMG_MOD + Game():GetLevel():GetAbsoluteStage() * DRONE_STG_DMG) * dmgMult, damageFlags, EntityRef(drone), 0)
                    elseif chainsawDataDrone[droneId].ChainsawLevel <= 2 then
                        target:TakeDamage(((DRONE_BASE_DMG * .04) + collisionDmgMod) * (DRONE_DMG_MOD + Game():GetLevel():GetAbsoluteStage() * DRONE_STG_DMG) * dmgMult, damageFlags, EntityRef(drone), 0)
                    elseif chainsawDataDrone[droneId].ChainsawLevel <= 3 then
                        target:TakeDamage(((DRONE_BASE_DMG * .06) + collisionDmgMod) * (DRONE_DMG_MOD + Game():GetLevel():GetAbsoluteStage() * DRONE_STG_DMG) * dmgMult, damageFlags, EntityRef(drone), 0)
                    elseif chainsawDataDrone[droneId].ChainsawLevel >= 4 then
                        target:TakeDamage(((DRONE_BASE_DMG * .09) + collisionDmgMod) * (DRONE_DMG_MOD + Game():GetLevel():GetAbsoluteStage() * DRONE_STG_DMG) * dmgMult, damageFlags, EntityRef(drone), 0)
                    end
                    
                    if target.Friction > 0 and target:HasEntityFlags(EntityFlag.FLAG_NO_KNOCKBACK) == false then
                        target.Velocity = target.Velocity + (knockBackAmount / target.Friction)
                    end

                    --Spawn particles
                    local splatColor = target.SplatColor
                    local entityConfig = EntityConfig.GetEntity(target.Type)
                    MechChainsaw:ChainsawHitParticles(target, knockBackAmount)

                    if target:HasMortalDamage() and entityConfig then
                        if entityConfig:HasGibFlags(GibFlag.ROCK) or entityConfig:HasGibFlags(GibFlag.BLOOD) or entityConfig:HasGibFlags(GibFlag.GUT) or entityConfig:HasGibFlags(GibFlag.POOP) or entityConfig:HasGibFlags(GibFlag.BONE) then
                            if chainsawDataDrone[droneId].BloodColor.A <= .01 
                            or (chainsawDataDrone[droneId].BloodColor.R == splatColor.R
                            and chainsawDataDrone[droneId].BloodColor.G == splatColor.G
                            and chainsawDataDrone[droneId].BloodColor.B == splatColor.B
                            and chainsawDataDrone[droneId].BloodColor.RO == splatColor.RO
                            and chainsawDataDrone[droneId].BloodColor.GO == splatColor.GO
                            and chainsawDataDrone[droneId].BloodColor.BO == splatColor.BO) then
                                chainsawDataDrone[droneId].BloodColor = splatColor
                                chainsawDataDrone[droneId].UpdateBloodColor = true
                            else
                                chainsawDataDrone[droneId].BloodColor = Color.Lerp(chainsawDataDrone[droneId].BloodColor, splatColor, .5)
                                chainsawDataDrone[droneId].UpdateBloodColor = true
                            end
                        end
                    elseif entityConfig then
                        if entityConfig:HasGibFlags(GibFlag.ROCK) or entityConfig:HasGibFlags(GibFlag.BLOOD) or entityConfig:HasGibFlags(GibFlag.GUT) or entityConfig:HasGibFlags(GibFlag.POOP) or entityConfig:HasGibFlags(GibFlag.BONE) then
                            if chainsawDataDrone[droneId].BloodColor.A <= 0 then
                                chainsawDataDrone[droneId].BloodColor =  Color(splatColor.R, splatColor.G, splatColor.B, .01, splatColor.RO, splatColor.GO, splatColor.BO)
                                chainsawDataDrone[droneId].UpdateBloodColor = true
                            else
                                chainsawDataDrone[droneId].BloodColor = Color.Lerp(chainsawDataDrone[droneId].BloodColor, splatColor, .03)
                                chainsawDataDrone[droneId].UpdateBloodColor = true
                            end
                        end
                    end
                  

                    hitSomething = true
                end
            end
        end

        if hitSomething then
            chainsawDataDrone[droneId].LastFrameHit = Game():GetFrameCount()
        end
        
    end
end

function MechChainsaw:ChainsawHitEnemiesDecrepit(npc)
    if Game():GetFrameCount() % CHAINSAW_HIT_DELAY_DECREPIT == 0 then
        return
    end
    local npcId = GetPtrHash(npc)
    if chainsawDataDecrepit[npcId] and chainsawDataDecrepit[npcId].Chainsaws and #chainsawDataDecrepit[npcId].Chainsaws > 0 then
        local npcData = npc:GetData()
        local hitSomething = false
        local knockBackAmount = Vector(1, 0):Rotated(chainsawDataDecrepit[npcId].CurrAim or 0) * .05
        local target = npc:GetPlayerTarget()

        local distFromTarget = (npc.Position - target.Position):Length()

        for index, chainsaw in ipairs(chainsawDataDecrepit[npcId].Chainsaws) do
            local collisionDmgMod = 0
            local damageFlags = 0
            
            if target and not target:ToPlayer() and distFromTarget < CHAINSAW_LVL_DIST_CHECK[chainsawDataDecrepit[npcId].ChainsawLevel] then
                if not target:HasEntityFlags(EntityFlag.FLAG_FRIENDLY) and target:IsVulnerableEnemy() or (target.Type == EntityType.ENTITY_FIREPLACE and target.Variant ~= 2 and target.Variant ~= 3) or target.Type == EntityType.ENTITY_POOP then
                    target:AddEntityFlags(EntityFlag.FLAG_EXTRA_GORE)
                    
                    if chainsawDataDecrepit[npcId].ChainsawLevel <= 1 then
                        target:TakeDamage(((DECREPIT_BASE_DMG * .03) + collisionDmgMod) * (DECREPIT_DMG_MOD + Game():GetLevel():GetAbsoluteStage() * DECREPIT_STG_DMG), damageFlags, EntityRef(npc), 0)
                    elseif chainsawDataDecrepit[npcId].ChainsawLevel <= 2 then
                        target:TakeDamage(((DECREPIT_BASE_DMG * .04) + collisionDmgMod) * (DECREPIT_DMG_MOD + Game():GetLevel():GetAbsoluteStage() * DECREPIT_STG_DMG), damageFlags, EntityRef(npc), 0)
                    elseif chainsawDataDecrepit[npcId].ChainsawLevel <= 3 then
                        target:TakeDamage(((DECREPIT_BASE_DMG * .06) + collisionDmgMod) * (DECREPIT_DMG_MOD + Game():GetLevel():GetAbsoluteStage() * DECREPIT_STG_DMG), damageFlags, EntityRef(npc), 0)
                    elseif chainsawDataDecrepit[npcId].ChainsawLevel >= 4 then
                        target:TakeDamage(((DECREPIT_BASE_DMG * .09) + collisionDmgMod) * (DECREPIT_DMG_MOD + Game():GetLevel():GetAbsoluteStage() * DECREPIT_STG_DMG), damageFlags, EntityRef(npc), 0)
                    end

                    if target.Friction > 0 and target:HasEntityFlags(EntityFlag.FLAG_NO_KNOCKBACK) == false then
                        target.Velocity = target.Velocity + (knockBackAmount / target.Friction)
                    end

                    --Spawn particles
                    local splatColor = target.SplatColor
                    local entityConfig = EntityConfig.GetEntity(target.Type)
                    MechChainsaw:ChainsawHitParticles(target, knockBackAmount)

                    if target:HasMortalDamage() and entityConfig then
                        if entityConfig:HasGibFlags(GibFlag.ROCK) or entityConfig:HasGibFlags(GibFlag.BLOOD) or entityConfig:HasGibFlags(GibFlag.GUT) or entityConfig:HasGibFlags(GibFlag.POOP) or entityConfig:HasGibFlags(GibFlag.BONE) then
                            if chainsawDataDecrepit[npcId].BloodColor.A <= .01 
                            or (chainsawDataDecrepit[npcId].BloodColor.R == splatColor.R
                            and chainsawDataDecrepit[npcId].BloodColor.G == splatColor.G
                            and chainsawDataDecrepit[npcId].BloodColor.B == splatColor.B
                            and chainsawDataDecrepit[npcId].BloodColor.RO == splatColor.RO
                            and chainsawDataDecrepit[npcId].BloodColor.GO == splatColor.GO
                            and chainsawDataDecrepit[npcId].BloodColor.BO == splatColor.BO) then
                                chainsawDataDecrepit[npcId].BloodColor = splatColor
                                chainsawDataDecrepit[npcId].UpdateBloodColor = true
                            else
                                chainsawDataDecrepit[npcId].BloodColor = Color.Lerp(chainsawDataDecrepit[npcId].BloodColor, splatColor, .5)
                                chainsawDataDecrepit[npcId].UpdateBloodColor = true
                            end
                        end
                    elseif entityConfig then
                        if entityConfig:HasGibFlags(GibFlag.ROCK) or entityConfig:HasGibFlags(GibFlag.BLOOD) or entityConfig:HasGibFlags(GibFlag.GUT) or entityConfig:HasGibFlags(GibFlag.POOP) or entityConfig:HasGibFlags(GibFlag.BONE) then
                            if chainsawDataDecrepit[npcId].BloodColor.A <= 0 then
                                chainsawDataDecrepit[npcId].BloodColor =  Color(splatColor.R, splatColor.G, splatColor.B, .01, splatColor.RO, splatColor.GO, splatColor.BO)
                                chainsawDataDecrepit[npcId].UpdateBloodColor = true
                            else
                                chainsawDataDecrepit[npcId].BloodColor = Color.Lerp(chainsawDataDecrepit[npcId].BloodColor, splatColor, .03)
                                chainsawDataDecrepit[npcId].UpdateBloodColor = true
                            end
                        end
                    end
                  

                    hitSomething = true
                end
            end
        end

        if hitSomething then
            chainsawDataDecrepit[npcId].LastFrameHit = Game():GetFrameCount()
        end
        
    end
end

function MechChainsaw:ChainsawHitParticles(entity, hitForce)
    --Spawn particles
    local splatColor = entity.SplatColor
    local entityConfig = EntityConfig.GetEntity(entity.Type)
    local data = entity:GetData()
    if not data.Mechasaac_LastParticleGibFrame then
        data.Mechasaac_LastParticleGibFrame = 0
    end

    if  data.Mechasaac_LastParticleGibFrame == Game():GetFrameCount() then
        return
    end

    data.Mechasaac_LastParticleGibFrame = Game():GetFrameCount()

    if entityConfig and splatColor.A > MechUtil.EPSILON then
        if entityConfig:HasGibFlags(GibFlag.BLOOD) or entityConfig:HasGibFlags(GibFlag.GUT) then
            local bloodSplat = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, entity.Position, rng:RandomVector()* rng:RandomFloat() * 15, entity)
            bloodSplat.Color = splatColor
            if rng:RandomFloat() < .5 then
                local bloodParticle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_PARTICLE, 0, entity.Position, (hitForce * rng:RandomFloat() * -35):Rotated(rng:RandomFloat() * 30 - 15), entity):ToEffect()
                bloodParticle.FallingSpeed = -20
                bloodParticle.Color = splatColor
            end
        elseif entityConfig:HasGibFlags(GibFlag.POOP) then
            local bloodSplat = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, entity.Position, rng:RandomVector()* rng:RandomFloat() * 15, entity)
            bloodSplat.Color = splatColor
            if rng:RandomFloat() < .5 then
                local poopParticle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOP_PARTICLE, 0, entity.Position, (hitForce * rng:RandomFloat() * -35):Rotated(rng:RandomFloat() * 30 - 15), entity):ToEffect()
                poopParticle.FallingSpeed = -20
            end
        elseif entityConfig:HasGibFlags(GibFlag.ROCK) then
            if rng:RandomFloat() < .5 then
                local rockParticle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.ROCK_PARTICLE, 0, entity.Position, (hitForce * rng:RandomFloat() * -35):Rotated(rng:RandomFloat() * 30 - 15), entity):ToEffect()
                rockParticle.FallingSpeed = -20
                rockParticle.Color = splatColor
            end
        elseif entityConfig:HasGibFlags(GibFlag.BONE) then
            if rng:RandomFloat() < .5 then
                local boneParticle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.COIN_PARTICLE, 0, entity.Position, (hitForce * rng:RandomFloat() * -35):Rotated(rng:RandomFloat() * 30 - 15), entity):ToEffect()
                boneParticle.FallingSpeed = -20
                local color = splatColor
                color:SetColorize(2, 2, 2, 1)
                boneParticle.Color = color
            end
        end

    end
end

function MechChainsaw:ChainsawContactEffects(player, playerDataId, entity, luckMod)
    luckMod = luckMod or 1
    local chainRNG = player:GetCollectibleRNG(MechUtil.Items.CHAINSAWMODULE)
    local eColi = player:HasCollectible(CollectibleType.COLLECTIBLE_E_COLI)
    local midasTouch = player:HasCollectible(CollectibleType.COLLECTIBLE_MIDAS_TOUCH)

    if eColi and entity:IsBoss() == false then
        local outcome = chainRNG:RandomFloat()
        local chance = (.005 + math.min(player.Luck, 8) * .0005) * luckMod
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
        local chance = (.005 + math.min(player.Luck, 8) * .0005) * luckMod

        if outcome < chance then
            entity:AddMidasFreeze(EntityRef(player), 90)
        end
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_VIRUS) then
        local outcome = chainRNG:RandomFloat()
        local chance = (.01 + math.min(player.Luck, 15) * .001) * luckMod

        if outcome < chance then
            local hearts = (player:GetMaxHearts() // 2) + player:GetBoneHearts()
            local poisionDmg = (.2 * hearts) + 2
            entity:AddPoison(EntityRef(player), 123, poisionDmg)
        end
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_SERPENTS_KISS) then
        local outcome = chainRNG:RandomFloat()
        local chance = (.01 + math.min(player.Luck, 15) * .001) * luckMod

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
    local currentDroneChainsawLevel = -1
    if player:GetPlayerType() == MechUtil.Players.MECHA and not Mechasaac:PlayingTransitionAnim(player) then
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

    --Load Mech chainsaws if needed
    if chainsawData[playerDataId].ChainsawLevel == currentChainsawLevel and (chainsawData[playerDataId].Chainsaws and #chainsawData[playerDataId].Chainsaws >= 1 and chainsawData[playerDataId].Chainsaws[1]:Exists()) then    
        --Chainsaws exist already, no need to load
    else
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
end

function MechChainsaw:SetupDroneLevel(drone)
    MechChainsaw:ClearChainsaws()
    local droneId = GetPtrHash(drone)
    local droneData = drone:GetData()
    if not chainsawDataDrone[droneId] then
        chainsawDataDrone[droneId] = {}
    end
    local currentChainsawLevel = -1
    local currentDroneChainsawLevel = -1

    local player = drone.Player

    currentChainsawLevel = MechUtil.Funcs:GetModuleLevelValue(player,MechUtil.Items.CHAINSAWMODULE)
    --If level 0 and no special modules do not spawn
    if currentChainsawLevel == 0 then
        currentChainsawLevel = -1
    end

    local droneLevel = droneData.Mechasaac_DroneLvl
    if currentChainsawLevel >= 1 and droneLevel >= 2 then
        if droneLevel >= 4 then
            currentDroneChainsawLevel = 1
        else
            currentDroneChainsawLevel = 0
        end
    end

    local isMirror = drone.SubType == MechUtil.SupportDroneTypes.MIRROR
    local mirrorMod = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MIRRORMODULE)

    if chainsawDataDrone[droneId].ChainsawLevel ~= nil and chainsawDataDrone[droneId].ChainsawLevel ~= currentDroneChainsawLevel or (chainsawDataDrone[droneId].MirrorMod ~= nil and chainsawDataDrone[droneId].MirrorMod ~= mirrorMod) then
        if chainsawDataDrone[droneId].Chainsaws then
             --Revoke previous chainsaws
            for key, value in pairs(chainsawDataDrone[droneId].Chainsaws) do
                value:Remove()
            end
        end
    end

    local hasBFFs = player:HasCollectible(CollectibleType.COLLECTIBLE_BFFS)


    --Load Mech chainsaws if needed
    if chainsawDataDrone[droneId].ChainsawLevel == currentDroneChainsawLevel and hasBFFs == chainsawDataDrone[droneId].BFFs and chainsawDataDrone[droneId].MirrorMod == mirrorMod and (chainsawDataDrone[droneId].Chainsaws and #chainsawDataDrone[droneId].Chainsaws >= 1 and chainsawDataDrone[droneId].Chainsaws[1]:Exists()) then
        --Chainsaws exist already, no need to load
    else
        chainsawDataDrone[droneId].ChainsawLevel = currentDroneChainsawLevel
        chainsawDataDrone[droneId].BFFs = hasBFFs
        chainsawDataDrone[droneId].IsMirror = isMirror
        chainsawDataDrone[droneId].MirrorMod = mirrorMod
        chainsawDataDrone[droneId].Drone = drone
        chainsawDataDrone[droneId].LastFrameHit = 0
        chainsawDataDrone[droneId].Chainsaws = {}
        if not chainsawDataDrone[droneId].BloodColor then
            chainsawDataDrone[droneId].BloodColor = Color(1, 1, 1, 0)
        end
        chainsawDataDrone[droneId].UpdateBloodColor = false
        if currentDroneChainsawLevel <= -1 then
            droneData.Mechasaac_DroneHasChainsaw = false
            return
        else
            droneData.Mechasaac_DroneHasChainsaw = true
        end
        
        local chainsawLevelSprite = currentDroneChainsawLevel
        if hasBFFs then
            chainsawLevelSprite = 2
        end

        local chainsawAnimPath = MechUtil.AnmPaths.MECHA_CHAINSAWBASE .. chainsawLevelSprite .. ".anm2"
        local aimDir = DRONE_DEFAULT_DIR
        for i = 1, CHAINSAW_AMOUNTS[currentDroneChainsawLevel], 1 do
            local posOffset = CHAINSAW_POS_OFFSETS[currentDroneChainsawLevel][i]
            local angleOffset = CHAINSAW_ANGLE_OFFSETS[currentDroneChainsawLevel][i]
            local chainsaw = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MECHA_CHAINSAW, 0, player.Position + posOffset + (aimDir * CHAINSAW_AIM_DISTANCE_DRONE), Vector.Zero, player)
            local sprite = chainsaw:GetSprite()
            chainsaw.SpriteRotation = aimDir:GetAngleDegrees() + angleOffset
            chainsaw.SpriteOffset = CHAINSAW_SPRITE_OFFSET
            sprite:Load(chainsawAnimPath, true)
            sprite:Play("IdleRetracted", true)
            sprite:GetLayer("blood"):SetColor(chainsawDataDrone[droneId].BloodColor)
            table.insert(chainsawDataDrone[droneId].Chainsaws, chainsaw)

            if isMirror then
                sprite.Color.A = sprite.Color.A / 2
            end
        end
    end
end

function MechChainsaw:SetupDecrepitLevel(npc)
    MechChainsaw:ClearChainsaws()
    local npcId = GetPtrHash(npc)
    local npcData = npc:GetData()
    if not chainsawDataDecrepit[npcId] then
        chainsawDataDecrepit[npcId] = {}
    end
    local currentChainsawLevel = -1
    if npcData.Mechasaac_DecrepitChainsawLvl then
        currentChainsawLevel = npcData.Mechasaac_DecrepitChainsawLvl
    end

    --If level 0 and no special modules do not spawn
    if currentChainsawLevel == 0 then
        currentChainsawLevel = -1
    end

    if chainsawDataDecrepit[npcId].ChainsawLevel ~= nil and chainsawDataDecrepit[npcId].ChainsawLevel ~= currentChainsawLevel then
        if chainsawDataDecrepit[npcId].Chainsaws then
             --Revoke previous chainsaws
            for key, value in pairs(chainsawDataDecrepit[npcId].Chainsaws) do
                value:Remove()
            end
        end
    end

    --Load Mech chainsaws if needed
    if chainsawDataDecrepit[npcId].ChainsawLevel == currentChainsawLevel and (chainsawDataDecrepit[npcId].Chainsaws and #chainsawDataDecrepit[npcId].Chainsaws >= 1 and chainsawDataDecrepit[npcId].Chainsaws[1]:Exists()) then
        --Chainsaws exist already, no need to load
    else
        chainsawDataDecrepit[npcId].ChainsawLevel = currentChainsawLevel
        chainsawDataDecrepit[npcId].DecrepitMech = npc
        chainsawDataDecrepit[npcId].LastFrameHit = 0
        chainsawDataDecrepit[npcId].Chainsaws = {}
        if not chainsawDataDecrepit[npcId].BloodColor then
            chainsawDataDecrepit[npcId].BloodColor = Color(1, 1, 1, 0)
        end
        chainsawDataDecrepit[npcId].UpdateBloodColor = false
        if currentChainsawLevel <= -1 then
            npcData.Mechasaac_MechHasChainsaw = false
            return
        else
            npcData.Mechasaac_MechHasChainsaw = true
        end
        
        local chainsawLevelSprite = currentChainsawLevel

        local chainsawAnimPath = MechUtil.AnmPaths.MECHA_CHAINSAWBASE .. chainsawLevelSprite .. ".anm2"
        local aimDir = DECREPIT_DEFAULT_DIR
        for i = 1, CHAINSAW_AMOUNTS[currentChainsawLevel], 1 do
            local posOffset = CHAINSAW_POS_OFFSETS[currentChainsawLevel][i]
            local angleOffset = CHAINSAW_ANGLE_OFFSETS[currentChainsawLevel][i]
            local chainsaw = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MECHA_CHAINSAW, 0, npc.Position + posOffset + (aimDir * CHAINSAW_AIM_DISTANCE_DRONE), Vector.Zero, npc)
            local sprite = chainsaw:GetSprite()
            chainsaw.SpriteRotation = aimDir:GetAngleDegrees() + angleOffset
            chainsaw.SpriteOffset = CHAINSAW_SPRITE_OFFSET
            sprite:Load(chainsawAnimPath, true)
            sprite:Play("IdleRetracted", true)
            sprite:GetLayer("blood"):SetColor(chainsawDataDecrepit[npcId].BloodColor)
            table.insert(chainsawDataDecrepit[npcId].Chainsaws, chainsaw)
        end
    end
end

return MechChainsaw