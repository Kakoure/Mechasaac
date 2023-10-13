local MechMod = RegisterMod("Mechasaac", 1)
--PlayerTypes--
local MECHA = Isaac.GetPlayerTypeByName("Mechasaac")
local MECHAEJECTED = Isaac.GetPlayerTypeByName("Minisaac")
--Costumes/Costume Items--
local ATTENAE = Isaac.GetItemIdByName("MechAttenae")
local COCKPIT = Isaac.GetCostumeIdByPath("gfx/characters/mechasaac_cockpit.anm2")
local MINIHEADOFFSET = Isaac.GetItemIdByName("MinisaacBody")
--Acutal Items--
local CALLMECH = Isaac.GetItemIdByName("Call Mech")
local POWERCORE = Isaac.GetItemIdByName("Power Core")
local ROBOBABY3ITEM = Isaac.GetItemIdByName("Robo-Baby 3.0?")
--Anim2--
local MECHA_FILENAME = "gfx/characters/character_mechasaac.anm2"
local EJECTED_FILENAME = "gfx/characters/character_Minisaac.anm2"

--Audio--
local DISCORDPING = Isaac.GetSoundIdByName("discord_ping")

--Entities--
local MECHA_RUBBLE_TYPE = Isaac.GetEntityTypeByName("Mecha Rubble")
local MECHA_RUBBLE_VARIANT = Isaac.GetEntityVariantByName("Mecha Rubble")
local ROBOBABY3VARIANT = Isaac.GetEntityVariantByName("Robo-Baby 3.0?")

--Local Variables--
local mechaDied = {}
local ejectedDied = {}
local wasMecha = {}
local wasMini = {}
local mechaTearFireCount = {}
local usedPill = {}
local usedItem = {}
local usedCard = {}

--RNG Stuff--
local RECOMMENDED_SHIFT_IDX = 35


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


local function GetPocketItem(player, slot)
    local card = player:GetCard(slot)
    local pill = player:GetPill(slot)
    if card ~= 0 then return {card,'card'}
    elseif pill ~= 0 then return {pill,'pill'}
    else return end
  end

local function IsAllOnes(binaryNum)
    return (((binaryNum + 1) & binaryNum == 0) and (binaryNum ~= 0))
end

function MechMod:ItemCheck(collectibleType, rng, player, useFlags, slot)
    local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()
    usedItem[playerDataId] = true
end
MechMod:AddCallback(ModCallbacks.MC_PRE_USE_ITEM, MechMod.ItemCheck)

function MechMod:CardCheck(card, player, useFlags)
    local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()
    usedCard[playerDataId] = true
end
MechMod:AddCallback(ModCallbacks.MC_USE_CARD, MechMod.CardCheck)

function MechMod:PillCheck(pillEffect, player, useFlags)
    local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()
    usedPill[playerDataId] = true
end
MechMod:AddCallback(ModCallbacks.MC_USE_PILL, MechMod.PillCheck)

function MechMod:MechInit(player)
    local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()
    wasMecha[playerDataId] = false
end
MechMod:AddCallback(ModCallbacks.MC_POST_PLAYER_INIT, MechMod.MechInit)

function MechMod:MechAnim(player, cacheFlag)
    local s = player:GetSprite()
    if player:GetPlayerType() == MECHA then
        if s:GetFilename() ~= MECHA_FILENAME then
            s:Load(MECHA_FILENAME, true)
            s:Update()
        end
    end
    if player:GetPlayerType() == MECHAEJECTED then
        if s:GetFilename() ~= EJECTED_FILENAME then
            s:Load(EJECTED_FILENAME, true)
            s:Update()

        end
    end
end
MechMod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, MechMod.MechAnim)

function MechMod:EjectionStats(player, cacheFlag)
    if player:GetPlayerType() == MECHAEJECTED then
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

    if player:GetPlayerType() == MECHA then
       
    
    end

end
MechMod:AddPriorityCallback(ModCallbacks.MC_EVALUATE_CACHE, CallbackPriority.LATE, MechMod.EjectionStats)

function MechMod:MechUpdate(player)
    local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()

    --Limit max amount of hearts
    if player:GetPlayerType() == MECHA or player:GetPlayerType() == MECHAEJECTED then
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

    
    if player:GetPlayerType() == MECHAEJECTED then
        
        if not wasMini[playerDataId] then
            wasMini[playerDataId] = true;
            --player:GetEffects():AddCollectibleEffect(MINIHEADOFFSET, 1)
            player.SplatColor = Color(1, 0, 0, 1)
            player:SetPocketActiveItem(CALLMECH, ActiveSlot.SLOT_POCKET, true)
        else
           
        end

        --Revive as mech if revival items are used
        if ejectedDied[playerDataId] and not player:IsDead() then
            player:ChangePlayerType(MECHA)
        end


        ejectedDied[playerDataId] = player:IsDead()



        --Check for mech call
        if player:GetSprite():IsEventTriggered("Jumped") then
            SFXManager():Play(SoundEffect.SOUND_HELL_PORTAL2)
        end

        if player:GetSprite():IsEventTriggered("SwapToMech") then
            player:ChangePlayerType(MECHA)
            player:PlayExtraAnimation("MechReturn")
        end
      


    else
        if wasMini[playerDataId] then
            --player:GetEffects():RemoveCollectibleEffect(MINIHEADOFFSET, -1)
            wasMini[playerDataId] = false
        end
        
    end


    if player:GetPlayerType() == MECHA then

        --Handle swap to this player type
        if not wasMecha[playerDataId] then
            wasMecha[playerDataId] = true;
            mechaTearFireCount[playerDataId] = 0
            player:SetPocketActiveItem(POWERCORE, ActiveSlot.SLOT_POCKET, true)
            player:GetEffects():AddCollectibleEffect(ATTENAE, 1)
            player.SplatColor = Color(1, 1, 1, 1)
            
        else
            player:GetEffects():RemoveNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
        end
        
        if ejectedDied[playerDataId] then
            ejectedDied[playerDataId] = false
        end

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
        
        --Handle Revive Passive
        local s = player:GetSprite()
        player:GetEffects():AddNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
            
        if(s:IsPlaying("MechDeath") or s:IsPlaying("Death") or s:IsPlaying("HoleDeath") or s:IsPlaying("LostDeath")) then
            mechaDied[playerDataId] = true


        elseif mechaDied[playerDataId] and not player:IsDead() then
            Game():BombExplosionEffects(player.Position, 100, TearFlags.TEAR_NORMAL, Color.Brown, player, 1, true, true, DamageFlag.DAMAGE_EXPLOSION)
            mechaDied[playerDataId] = false
            player:ChangePlayerType(MECHAEJECTED)
            player:GetEffects():RemoveNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
            player.SplatColor = Color(1, 0, 0, 1)
            player:PlayExtraAnimation("Jump")
            player:SetMinDamageCooldown(120)
            player.ControlsEnabled = true

            player:AddCacheFlags(CacheFlag.CACHE_ALL)
                

            player:EvaluateItems()
                
            local rubble = Isaac.Spawn(MECHA_RUBBLE_TYPE, MECHA_RUBBLE_VARIANT, 0, player.Position, Vector(0,0), nil)
            rubble.SplatColor = Color(0, 0, 0, 1)
            rubble:AddEntityFlags(EntityFlag.FLAG_NO_SPIKE_DAMAGE)

        end
        --Handle Pocket use at partial charge
        if Input.IsActionTriggered(ButtonAction.ACTION_PILLCARD, player.ControllerIndex) and player:GetCard(0) == 0 and player:GetPill(0) == 0 and not usedCard[playerDataId] and not usedPill[playerDataId] and not usedItem[playerDataId] and player:NeedsCharge(ActiveSlot.SLOT_POCKET) then
            player:UseActiveItem(POWERCORE, ActiveSlot.SLOT_POCKET)
        end



    else
        if wasMecha[playerDataId] then
            player:GetEffects():RemoveCollectibleEffect(ATTENAE, -1)
            wasMecha[playerDataId] = false
        end
        if mechaDied[playerDataId] then
            mechaDied[playerDataId] = false
        end

    end 

    
    usedCard[playerDataId] = false
    usedPill[playerDataId] = false
    usedItem[playerDataId] = false
end
MechMod:AddCallback(ModCallbacks.MC_POST_PLAYER_UPDATE, MechMod.MechUpdate)

function MechMod:TearUpdate(Tear)
    local player = Tear.SpawnerEntity

    if (player == nil or player.Type ~= EntityType.ENTITY_PLAYER) then
        return
    end

    player = player:ToPlayer()

    if player:GetPlayerType() == MECHAEJECTED and Tear.FrameCount == 0 then
        Tear.Scale = Tear.Scale * EJECTED_STAT_CHANGES.tearSizeChange
    
    end
    
end
MechMod:AddCallback(ModCallbacks.MC_POST_TEAR_UPDATE, MechMod.TearUpdate)

function MechMod:FireTear(Tear)
    local player = Tear.SpawnerEntity

    if (player.Type ~= EntityType.ENTITY_PLAYER) then
        return
    end

    player = player:ToPlayer()

    if player:GetPlayerType() == MECHA then
        local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()

        --Every 5 shots as mech fire a laser instead with random effects
        mechaTearFireCount[playerDataId] = mechaTearFireCount[playerDataId] + 1
    
        if mechaTearFireCount[playerDataId] >= 5 then
            mechaTearFireCount[playerDataId] = 0
            local randInt = math.random(0, 6)
            local randEye = math.random(0, 1)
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
MechMod:AddCallback(ModCallbacks.MC_POST_FIRE_TEAR, MechMod.FireTear)

function MechMod:UseCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    --Pocket as Minisaac
    if playerUsingItem:GetPlayerType() == MECHAEJECTED then
        playerUsingItem:AddEntityFlags(EntityFlag.FLAG_NO_FLASH_ON_DAMAGE)
        playerUsingItem:SetMinDamageCooldown(180)
        playerUsingItem:PlayExtraAnimation("CallMech")
        playerUsingItem.ControlsEnabled = false
        return
    end
end
MechMod:AddCallback(ModCallbacks.MC_USE_ITEM, MechMod.UseCallMech, CALLMECH)

function MechMod:UsePowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    --Pocket as Mechasaac
    if playerUsingItem:GetPlayerType() == MECHA then
        
        if playerUsingItem:NeedsCharge(ActiveSlot.SLOT_PRIMARY) and playerUsingItem:GetActiveCharge(ActiveSlot.SLOT_POCKET) > 0 and Isaac.GetItemConfig():GetCollectible(playerUsingItem:GetActiveItem()).ChargeType == 0 then
            playerUsingItem:SetActiveCharge(playerUsingItem:GetActiveCharge(ActiveSlot.SLOT_PRIMARY) + 1, ActiveSlot.SLOT_PRIMARY)
            playerUsingItem:SetActiveCharge(playerUsingItem:GetActiveCharge(ActiveSlot.SLOT_POCKET) - 1, ActiveSlot.SLOT_POCKET)
            SFXManager():Play(SoundEffect.SOUND_BEEP)
        elseif playerUsingItem:NeedsCharge(ActiveSlot.SLOT_PRIMARY) and playerUsingItem:GetActiveCharge(ActiveSlot.SLOT_POCKET) > 0 and Isaac.GetItemConfig():GetCollectible(playerUsingItem:GetActiveItem()).ChargeType == 1 then
            playerUsingItem:SetActiveCharge(playerUsingItem:GetActiveCharge(ActiveSlot.SLOT_PRIMARY) + 150, ActiveSlot.SLOT_PRIMARY)
            playerUsingItem:SetActiveCharge(playerUsingItem:GetActiveCharge(ActiveSlot.SLOT_POCKET) - 1, ActiveSlot.SLOT_POCKET)
            SFXManager():Play(SoundEffect.SOUND_BEEP)   
        elseif playerUsingItem:GetActiveCharge(ActiveSlot.SLOT_POCKET) == 0 then
            SFXManager():Play(SoundEffect.SOUND_BIRD_FLAP)
        end

        return {
            Discharge = false,
            Remove = false,
            ShowAnim = true,
        }
    end
end
MechMod:AddCallback(ModCallbacks.MC_USE_ITEM, MechMod.UsePowerCore, POWERCORE)

--Drains pocket item charge to prevent damage when playing as mech--
function MechMod:CoreDmgIntercept(entity, amount, damageFlags, source, countdownframes)
    local player = entity:ToPlayer()
    if not player then
        return nil
    end
    
    if player:GetPlayerType() == MECHA then
        local currCharge = player:GetActiveCharge(ActiveSlot.SLOT_POCKET)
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
           
            if newCharge > 0 and not player:GetEffects():HasNullEffect(NullItemID.ID_LOST_CURSE) then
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
MechMod:AddCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, MechMod.CoreDmgIntercept, EntityType.ENTITY_PLAYER)

--Prevents picking up hearts at max health
function MechMod:LimitHearts(pickup, collider, low, variant)
    local player = collider:ToPlayer()
    if not player then
        return nil
    end

    if pickup.SubType == HeartSubType.HEART_ETERNAL then
        return nil
    end


    local numBroken = player:GetBrokenHearts()
    local maxRed = player:GetMaxHearts()
    local numSoul = player:GetSoulHearts()
    local numBone = player:GetBoneHearts()
    local numBlack = player:GetBlackHearts()

    if pickup.SubType == HeartSubType.HEART_BONE or (pickup.SubType == HeartSubType.HEART_BLACK and IsAllOnes(numBlack)) then
        if numBroken + maxRed + (numBone * 2) < MAX_HEALTH then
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
MechMod:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, MechMod.LimitHearts, PickupVariant.PICKUP_HEART)

function MechMod:GetRobobaby3(baby)
    local data = baby:GetData()
    baby:AddToFollowers()
    if data.Cooldown == nil then data.Cooldown = 0 end
    baby.IsFollower = true
    SFXManager():Preload(DISCORDPING)
end
MechMod:AddCallback(ModCallbacks.MC_FAMILIAR_INIT, MechMod.GetRobobaby3, ROBOBABY3VARIANT)

local ROBOBABY3COOLDOWN = 1200
function MechMod:UpdateRoboBaby3(baby)
    local data = baby:GetData()
    local sprite = baby:GetSprite()

    if Game():GetRoom():GetFrameCount() % 300 == 0 then
        sprite:Play("Spawn", true)
    end

    if sprite:IsEventTriggered("Ping") then
        SFXManager():Play(DISCORDPING)
        Game():ShakeScreen(15)
        Game():MakeShockwave(baby.Position, .1, .025, 10)
        for _,i in pairs(Isaac.GetRoomEntities()) do 
            if i:IsVulnerableEnemy() then 
                i:AddConfusion(EntityRef(baby), 60, false)
            end 
        end
    end

    if sprite:IsFinished("Spawn") then
        sprite:Play("Idle", true)
    end

    baby:FollowParent()

end
MechMod:AddCallback(ModCallbacks.MC_FAMILIAR_UPDATE, MechMod.UpdateRoboBaby3, ROBOBABY3VARIANT)


function MechMod:Robobaby3Cache(player, cacheFlag)
    if cacheFlag == CacheFlag.CACHE_FAMILIARS then
        local babyCount = 0
        player:CheckFamiliar(ROBOBABY3VARIANT, player:GetCollectibleNum(ROBOBABY3ITEM), RNG())
    end

end
MechMod:AddCallback(ModCallbacks.MC_EVALUATE_CACHE, MechMod.Robobaby3Cache)
