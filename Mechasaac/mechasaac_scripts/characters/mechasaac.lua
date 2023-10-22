local MechUtil = require("mechasaac_scripts.common")
local Character = {}

--Local Variables--
local mechaDied = {}
local ejectedDied = {}
local wasMecha = {}
local wasMini = {}
local mechaTearFireCount = {}
local usedPill = {}
local usedItem = {}
local usedCard = {}
local usedPowerCore = {}

--Character-related vars--
local MAX_HEALTH = 12
local EJECTED_STAT_CHANGES = {
    speedChange = .2,
    sizeChange = .5,
    damageChange = .8,
    tearSizeChange = .5,
    tearHeightChange = .25,
    tearRangeChange = .8,
}

--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()
rng:SetSeed(startSeed, MechUtil.RECOMMENDED_SHIFT_IDX)


--Callback Funcs--
function Character:PreUseItem(collectibleType, rng, player, useFlags, slot)
    Character:SetItemFlag(collectibleType, rng, player, useFlags, slot)
end

function Character:UseCard(card, player, useFlags)
    Character:SetCardFlag(card, player, useFlags)
end

function Character:UsePill(pillEffect, player, useFlags)
    Character:SetPillFlag(pillEffect, player, useFlags)
end

function Character:PostPlayerInit(player)
    Character:InitLocals(player)
end

function Character:EvaluateCache(player, cacheFlag)
    Character:SetSpritesheet(player, cacheFlag)
end

function Character:EvaluateCacheLate(player, cacheFlag)
    Character:EjectionStats(player, cacheFlag)
end

function Character:PostPlayerUpdate(player, playerDataId)
    Character:HandleFormSwap(player, playerDataId)
    Character:LimitHealth(player)
    Character:HandleAnimationEvents(player)
    Character:HandleRevival(player, playerDataId)
    Character:CheckPowerCoreUsage(player, playerDataId)
    Character:ResetUsageFlags(player, playerDataId)
end

function Character:PostTearUpdate(Tear)
    Character:ResizeMinisaacTears(Tear)
end

function Character:PostFireTear(Tear)
    Character:UnstableTechTearEffect(Tear)
end

function Character:UseItemCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Character:UseCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end

end

function Character:UseItemPowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Character:UsePowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end

end

function Character:EntityTakeDmgPlayer(entity, amount, damageFlags, source, countdownframes)
    local retVal = Character:CoreDmgIntercept(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end

end

function Character:PrePickupCollisionHeart(pickup, collider, low, variant)
    local retVal = Character:HandleHeartPickup(pickup, collider, low, variant)
    if retVal ~= nil then
        return retVal
    end

end

function Character:PostGameStarted(isContinued) 
    Character:InitRNG()
end

--Character Funcs--
function Character:InitRNG()
    local seeds = Game():GetSeeds()
    local startSeed = seeds:GetStartSeed()
    rng = RNG()
    rng:SetSeed(startSeed, MechUtil.RECOMMENDED_SHIFT_IDX)
end

function Character:SetItemFlag(collectibleType, rng, player, useFlags, slot)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    usedItem[playerDataId] = true
end

function Character:SetCardFlag(card, player, useFlags)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    usedCard[playerDataId] = true
end

function Character:SetPillFlag(pillEffect, player, useFlags)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    usedPill[playerDataId] = true
end

function Character:InitLocals(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    mechaTearFireCount[playerDataId] = 0
    if(player:GetPlayerType() ~= MechUtil.Players.MECHA) then
        player:GetEffects():RemoveCollectibleEffect(MechUtil.Costumes.ATTENAE, -1)
    end
end


function Character:SetSpritesheet(player, cacheFlag)
    local s = player:GetSprite()
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        if s:GetFilename() ~= MechUtil.AnmPaths.MECHA then
            s:Load(MechUtil.AnmPaths.MECHA, true)
            s:Update()
        end
    end
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        if s:GetFilename() ~= MechUtil.AnmPaths.MINISAAC then
            s:Load(MechUtil.AnmPaths.MINISAAC, true)
            s:Update()
        end
    end
end

function Character:EjectionStats(player, cacheFlag)
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        if(cacheFlag & CacheFlag.CACHE_SPEED == CacheFlag.CACHE_SPEED) then
            player.MoveSpeed = player.MoveSpeed + EJECTED_STAT_CHANGES.speedChange
        end
        
        if(cacheFlag & CacheFlag.CACHE_SIZE == CacheFlag.CACHE_SIZE) then
            player.SpriteScale = player.SpriteScale * EJECTED_STAT_CHANGES.sizeChange
        end
    
        if(cacheFlag & CacheFlag.CACHE_DAMAGE == CacheFlag.CACHE_DAMAGE) then
            player.Damage = player.Damage * EJECTED_STAT_CHANGES.damageChange
        end

        if(cacheFlag & CacheFlag.CACHE_RANGE == CacheFlag.CACHE_RANGE) then
            player.TearRange = player.TearRange * EJECTED_STAT_CHANGES.tearRangeChange
        end

        if(cacheFlag & CacheFlag.CACHE_RANGE == CacheFlag.CACHE_RANGE) then
            player.TearHeight = player.TearHeight * EJECTED_STAT_CHANGES.tearHeightChange
        end
    end

end

function Character:HandleFormSwap(player, playerDataId)
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        --Handle swap from this player type
        if wasMecha[playerDataId] then
            player:GetEffects():RemoveCollectibleEffect(MechUtil.Costumes.ATTENAE, -1)
            wasMecha[playerDataId] = false
        end
        if mechaDied[playerDataId] then
            mechaDied[playerDataId] = false
        end
        --Handle swap to this player type
        if not wasMini[playerDataId] then
            wasMini[playerDataId] = true;
            player.SplatColor = Color(1, 0, 0, 1)
            player:SetPocketActiveItem(MechUtil.Items.CALLMECH, ActiveSlot.SLOT_POCKET, true)
        end   
       
    end
  

    if player:GetPlayerType() == MechUtil.Players.MECHA then
        --Handle swap from this player type
        if wasMini[playerDataId] then
            wasMini[playerDataId] = false
        end
        if ejectedDied[playerDataId] then
            ejectedDied[playerDataId] = false
        end
        --Handle swap to this player type
        if not wasMecha[playerDataId] then
            wasMecha[playerDataId] = true;
            mechaTearFireCount[playerDataId] = 0
            player:SetPocketActiveItem(MechUtil.Items.POWERCORE, ActiveSlot.SLOT_POCKET, true)
            player:GetEffects():AddCollectibleEffect(MechUtil.Costumes.ATTENAE, 1)
            player.SplatColor = Color(1, 1, 1, 1)
            
        else
            player:GetEffects():RemoveNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
        end
    end
end

function Character:LimitHealth(player)
    --Limit max amount of hearts based on MAX_HEALTH
    if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
        local remainingFreeHealth = MAX_HEALTH
        --Brokenhearts have highest prio
        local numBroken = player:GetBrokenHearts()
        if  numBroken > remainingFreeHealth then
            local diff = numBroken - remainingFreeHealth
            player:AddBrokenHearts(-diff)
            numBroken = numBroken - diff
            player:Die()
        end
        remainingFreeHealth = remainingFreeHealth - numBroken
        --then red
        local maxRed = player:GetMaxHearts()
        if  maxRed > remainingFreeHealth then
            local diff = maxRed - remainingFreeHealth
            player:AddMaxHearts(-diff)
            maxRed = maxRed - diff
        end
        remainingFreeHealth = remainingFreeHealth - maxRed
        --Then Bone Hearts
        local numBone = player:GetBoneHearts() * 2
        if  numBone > remainingFreeHealth then
            local diff = numBone - remainingFreeHealth
            player:AddBoneHearts(-diff)
            numBone = numBone - diff
        end
        remainingFreeHealth = remainingFreeHealth - numBone
        --Then soul
        local numSoul = player:GetSoulHearts()
        if  numSoul > remainingFreeHealth then
            local diff = numSoul - remainingFreeHealth
            player:AddSoulHearts(-diff)
            numSoul = numSoul - diff
        end
        remainingFreeHealth = remainingFreeHealth - numSoul
        --dunno how to handle customehealthAPI health rip

    end
end

function Character:HandleAnimationEvents(player)
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        --Check for death Tick
        if player:GetSprite():IsEventTriggered("DeathTicking") then
            SFXManager():Play(SoundEffect.SOUND_WAR_BOMB_TICK, 1.5)
        end
        --Check for mech landed
        if player:GetSprite():IsEventTriggered("Impact") then
            SFXManager():Play(SoundEffect.SOUND_EXPLOSION_STRONG)
            player:UseActiveItem(CollectibleType.COLLECTIBLE_WAIT_WHAT, UseFlag.USE_NOANIM | UseFlag.USE_NOANNOUNCER | UseFlag.USE_MIMIC)
            SFXManager():Stop(SoundEffect.SOUND_FART)
            Game():ShakeScreen(30)
            Game():MakeShockwave(player.Position, .1, .025, 10)
        end

        if player:GetSprite():IsEventTriggered("SwapComplete") then
            player.ControlsEnabled = true
            player:ClearEntityFlags(EntityFlag.FLAG_NO_DAMAGE_BLINK)
        end
    elseif player:GetPlayerType() == MechUtil.Players.MINISAAC then
        --Check for mech call
        if player:GetSprite():IsEventTriggered("Jumped") then
            SFXManager():Play(SoundEffect.SOUND_HELL_PORTAL2)
        end

        if player:GetSprite():IsEventTriggered("SwapToMech") then
            player:ChangePlayerType(MechUtil.Players.MECHA)
            player:PlayExtraAnimation("MechReturn")
        end
    end

    
end

function Character:HandleRevival(player, playerDataId)
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        if(wasMecha[playerDataId])then
            player:GetEffects():RemoveNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
        end

        --Add revival passive
        local s = player:GetSprite()
        player:GetEffects():AddNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
        --Check if revival happening
        if(s:IsPlaying("MechDeath") or s:IsPlaying("Death") or s:IsPlaying("HoleDeath") or s:IsPlaying("LostDeath")) then
            mechaDied[playerDataId] = true

        --Check if death animation complete, then xplode
        elseif mechaDied[playerDataId] and not player:IsDead() then
            Game():BombExplosionEffects(player.Position, 100, TearFlags.TEAR_NORMAL, Color.Brown, player, 1, true, true, DamageFlag.DAMAGE_EXPLOSION)
            mechaDied[playerDataId] = false
            player:ChangePlayerType(MechUtil.Players.MINISAAC)
            player:GetEffects():RemoveNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
            player.SplatColor = Color(1, 0, 0, 1)
            player:PlayExtraAnimation("Jump")
            player:SetMinDamageCooldown(120)
            player.ControlsEnabled = true

            player:AddCacheFlags(CacheFlag.CACHE_ALL)
                

            player:EvaluateItems()
                
            local rubble = Isaac.Spawn(MechUtil.EnityTypes.MECHA_RUBBLE, MechUtil.EntityVariants.MECHA_RUBBLE, 0, player.Position, Vector(0,0), nil)
            rubble.SplatColor = Color(0, 0, 0, 1)
            rubble:AddEntityFlags(EntityFlag.FLAG_NO_SPIKE_DAMAGE)

        end
    elseif player:GetPlayerType() == MechUtil.Players.MINISAAC then
         --Revive as mech if revival items are used
         if ejectedDied[playerDataId] and not player:IsDead() then
            player:ChangePlayerType(MechUtil.Players.MECHA)
        end


        ejectedDied[playerDataId] = player:IsDead()
    end
end

function Character:CheckPowerCoreUsage(player, playerDataId)
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        --Handle Pocket use at partial charge
        if  Character:CanUsePowerPartial(player, playerDataId) then
            player:UseActiveItem(MechUtil.Items.POWERCORE, ActiveSlot.SLOT_POCKET)
            if player:HasCollectible(CollectibleType.COLLECTIBLE_CAR_BATTERY) then
                player:UseActiveItem(MechUtil.Items.POWERCORE, ActiveSlot.SLOT_POCKET)
            end
        end
    end
end

function Character:CanUsePowerPartial(player, playerDataId)
    local totalCharge = player:GetBatteryCharge(ActiveSlot.SLOT_POCKET) + player:GetActiveCharge(ActiveSlot.SLOT_POCKET)
    local maxCharge = Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(ActiveSlot.SLOT_POCKET)).MaxCharges
    local retVal = Input.IsActionTriggered(ButtonAction.ACTION_PILLCARD, player.ControllerIndex) and player:GetCard(0) == 0 and player:GetPill(0) == 0 and not usedCard[playerDataId] and not usedPill[playerDataId] and not usedItem[playerDataId] and (player:GetActiveCharge(ActiveSlot.SLOT_POCKET) == totalCharge and player:GetActiveCharge(ActiveSlot.SLOT_POCKET) < maxCharge)
    return retVal
end

function Character:ResetUsageFlags(player, playerDataId)
    usedCard[playerDataId] = false
    usedPill[playerDataId] = false
    usedItem[playerDataId] = false
    usedPowerCore[playerDataId] = false
end



function Character:ResizeMinisaacTears(Tear)
    local player = Tear.SpawnerEntity

    if (player == nil or player.Type ~= EntityType.ENTITY_PLAYER) then
        return
    end

    player = player:ToPlayer()

    if player:GetPlayerType() == MechUtil.Players.MINISAAC and Tear.FrameCount == 0 then
        Tear.Scale = Tear.Scale * EJECTED_STAT_CHANGES.tearSizeChange
    
    end
    
end

function Character:UnstableTechTearEffect(Tear)
    local player = Tear.SpawnerEntity

    if (player.Type ~= EntityType.ENTITY_PLAYER) then
        return
    end

    player = player:ToPlayer()

    if player:GetPlayerType() == MechUtil.Players.MECHA then
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        --Every 5 shots as mech fire a laser instead with random effects
        mechaTearFireCount[playerDataId] = mechaTearFireCount[playerDataId] + 1
    
        if mechaTearFireCount[playerDataId] >= 5 then
            mechaTearFireCount[playerDataId] = 0
            local randInt = rng:RandomInt(8)
            local randEye = rng:RandomInt(2)
            local ogTearFlags = player.TearFlags
            local laserOrigin = LaserOffset.LASER_TECH1_OFFSET
            local leftEye = true

            if randInt == 1 then
                Tear.TearFlags = Tear.TearFlags | TearFlags.TEAR_ORBIT
            elseif randInt == 2 then
                Tear.TearFlags = Tear.TearFlags | TearFlags.TEAR_SQUARE
            elseif randInt == 3 then 
                Tear.TearFlags = Tear.TearFlags | TearFlags.TEAR_WIGGLE
            elseif randInt == 4 then
                Tear.TearFlags = Tear.TearFlags | TearFlags.TEAR_BIG_SPIRAL
            elseif randInt == 5 then
                Tear.TearFlags = Tear.TearFlags | TearFlags.TEAR_BOUNCE_WALLSONLY
            elseif randInt == 6 then
                Tear.TearFlags = Tear.TearFlags | TearFlags.TEAR_SPIRAL
            elseif randInt == 7 then
                Tear.TearFlags = Tear.TearFlags | TearFlags.TEAR_TURN_HORIZONTAL
            end

            if randEye == 1 then
                laserOrigin = LaserOffset.LASER_TECH2_OFFSET
                leftEye = false
            end

            player.TearFlags = Tear.TearFlags
            player:FireTechLaser(player.Position, laserOrigin, Tear.Velocity, leftEye, true)
            
            player.TearFlags = ogTearFlags

            Tear:Remove()
        end

    end

end

function Character:UseCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    --Pocket as Minisaac
    if playerUsingItem:GetPlayerType() == MechUtil.Players.MINISAAC then
        playerUsingItem:AddEntityFlags(EntityFlag.FLAG_NO_FLASH_ON_DAMAGE)
        playerUsingItem:SetMinDamageCooldown(180)
        playerUsingItem:PlayExtraAnimation("CallMech")
        playerUsingItem.ControlsEnabled = false
        return
    end
end

function Character:UsePowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    --Pocket as Mechasaac
    if playerUsingItem:GetPlayerType() == MechUtil.Players.MECHA then
        local playerDataId = MechUtil.Funcs:GetPlayerID(playerUsingItem);

        if playerUsingItem:NeedsCharge(ActiveSlot.SLOT_PRIMARY) then

            if(playerUsingItem:HasCollectible(CollectibleType.COLLECTIBLE_CAR_BATTERY) and usedPowerCore[playerDataId]) then
                --Car battery gets second use free
                Character:ChargeActiveItem(playerUsingItem, 1, ActiveSlot.SLOT_PRIMARY)
                return {
                    Discharge = false,
                    Remove = false,
                    ShowAnim = true,
                }
            end

            if(Character:DrainActiveItem(playerUsingItem, 1, ActiveSlot.SLOT_POCKET) and Character:ChargeActiveItem(playerUsingItem, 1, ActiveSlot.SLOT_PRIMARY)) then
                SFXManager():Play(SoundEffect.SOUND_BEEP)
                usedPowerCore[playerDataId] = true
            else
                SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
            end
        else
            SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
        end

        
        return {
            Discharge = false,
            Remove = false,
            ShowAnim = true,
        }
    end
end

function Character:DrainActiveItem(player, amount, slot)
    local totalCharge = player:GetBatteryCharge(slot) + player:GetActiveCharge(slot)
    local chargeType = Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(slot)).ChargeType
    if chargeType == 1 then
        --timed item--
        amount = amount * 150
    end
    if totalCharge < amount or chargeType == 2 then
        return false
    end

    player:SetActiveCharge(player:GetActiveCharge(slot) + player:GetBatteryCharge(slot) - amount, slot)

    return true
end

function Character:ChargeActiveItem(player, amount, slot)
    local maxCharge = Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(slot)).MaxCharges
    local chargeType = Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(slot)).ChargeType
    if chargeType == 1 then
        --timed item--
        amount = amount * 150
    end
    if chargeType == 2 then
        return false
    end
    player:SetActiveCharge(player:GetActiveCharge(slot) + player:GetBatteryCharge(slot) + amount, slot)

   
    return true
end

--Drains pocket item charge to prevent damage when playing as mech--
function Character:CoreDmgIntercept(entity, amount, damageFlags, source, countdownframes)
    local player = entity:ToPlayer()
    if not player then
        return nil
    end
    
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        local currCharge = player:GetActiveCharge(ActiveSlot.SLOT_POCKET) + player:GetBatteryCharge(ActiveSlot.SLOT_POCKET)
        if (damageFlags & DamageFlag.DAMAGE_RED_HEARTS ~=  DamageFlag.DAMAGE_RED_HEARTS and damageFlags & DamageFlag.DAMAGE_FAKE ~=  DamageFlag.DAMAGE_FAKE) then
            local newCharge = currCharge - (2 * amount)
            
            local volume = 1
            local pitch = 1
            local dmgCooldown = 60

            if amount >= 2 then
                volume = 1.5
                pitch = .5
                dmgCooldown = 120
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 3, Vector(player.Position.X + 5, player.Position.Y - 75), Vector(0,0), player)
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 3, Vector(player.Position.X - 5, player.Position.Y - 75), Vector(0,0), player)
            else
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 3, Vector(player.Position.X, player.Position.Y - 75), Vector(0,0), player)
            end

            player:SetActiveCharge(math.max(0, newCharge), ActiveSlot.SLOT_POCKET)
            player:SetMinDamageCooldown(dmgCooldown)

            player:UseActiveItem(CollectibleType.COLLECTIBLE_DULL_RAZOR, UseFlag.USE_NOANIM | UseFlag.USE_NOANNOUNCER | UseFlag.USE_MIMIC)
            SFXManager():Stop(SoundEffect.SOUND_ISAAC_HURT_GRUNT)
           
            if newCharge >= 0 and not player:GetEffects():HasNullEffect(NullItemID.ID_LOST_CURSE) then
                player:PlayExtraAnimation("Hit")
                
            else
                player:PlayExtraAnimation("MechDeath")
                SFXManager():Play(SoundEffect.SOUND_BOSS2INTRO_ERRORBUZZ)
                player.ControlsEnabled = false
            end
            

           

            SFXManager():Play(SoundEffect.SOUND_BATTERYDISCHARGE, volume , 0, false, pitch)
            SFXManager():Play(SoundEffect.SOUND_POT_BREAK, .5)
            return false
        end
    end

end

--Prevents picking up hearts at max health
function Character:HandleHeartPickup(pickup, collider, low, variant)
    local player = collider:ToPlayer()
    if not player then
        return nil
    end

    if pickup.SubType == HeartSubType.HEART_ETERNAL or pickup.SubType == HeartSubType.HEART_GOLDEN then
        return nil
    end


    local numBroken = player:GetBrokenHearts()
    local maxRed = player:GetMaxHearts()
    local numSoul = player:GetSoulHearts()
    local numBone = player:GetBoneHearts()
    local numBlack = player:GetBlackHearts()

    if pickup.SubType == HeartSubType.HEART_BONE then
        if numBroken + maxRed + (numBone * 2) < MAX_HEALTH then
            return nil
        end
    end

    if pickup.SubType == HeartSubType.HEART_BLACK then
        if not MechUtil.Funcs:IsAllOnes(numBlack, ((numSoul + 1) // 2)) then
            return nil
        end
    end

    if numBroken + maxRed + numSoul + (numBone * 2) >= MAX_HEALTH then

        if pickup.SubType == HeartSubType.HEART_BLENDED then
            if player:CanPickRedHearts() then
                return nil
            end
        end

        if pickup.SubType ~= HeartSubType.HEART_DOUBLEPACK and pickup.SubType ~= HeartSubType.HEART_SCARED and pickup.SubType ~= HeartSubType.HEART_FULL and pickup.SubType ~= HeartSubType.HEART_HALF then
            return false
        end

        return nil
    else
        return nil
    end

end


return Character