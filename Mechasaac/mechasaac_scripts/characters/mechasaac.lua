local MechUtil = require("mechasaac_scripts.common")
local MechMissile = require("mechasaac_scripts.projectiles.mechamissile")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local Character = {}
--####Local Variables###--
--Config stuff--

--Mech Revival Stuff
local mechaDied = {}
local ejectedDied = {}
local wasMecha = {}
local wasMini = {}
local mechTransformStarted = {}
local mechLandingTriggered = {}
local LANDMAXKB = 40
local LANDKBRANGE = 80
--Laser Passive Stuff
local mechaUnstableFired = {}
local mechaUnstableTotalFired = {}
local mechaUnstableStaticLaser = {}
local mechaUnstableFiredFrame = {}
local UNSTABLELASERCOOLDOWN = 5
local LASERMODREDUCTION = 1
--PowerCore Morph Stuff
local usedPill = {}
local usedItem = {}
local usedCard = {}
--Missile Vars
local checkMissileThisFrame = {}
local lastMissileFiredFrame = {}
--Harpoon Vars
local doubleTapDir = {}
local doubleTapTimer = {}
local doubleTapCD = {}
--Self Destruct Vars
local implosionBlackHole = {}
--PowerCore Charge Mechanic Stuff
local coreCharged = {} 
local lastCoreCharge = {} --Amount of charge last time it was checked
local lastCoreOverheat = {}
local mechaCombatFrames = {} --Frames in active room as mecha
local CHARGETOCOREMULT = 100 --How much timed core charge one charge pip is worth for mecha
local CHARGETOCALLMULT = 100 --How much timed core charge one charge pip is worth for mini
local CHARGEDRAINRATE = 0 --Charge drain per frame as mecha
local OVERCLOCKEDCHARGEDRAINMOD = 0 --Overclocked Module addition to drain rate
local CHARGEDRAINFRAMES = 1 --Number of frames between charge drain ticks
local CHARGEGAINRATE = 1 --Charge gain per frame as mini
local OVERCLOCKEDCHARGEGAINMOD = 3 --Overclocked Module addition to gain rate
local CHARGEGAINFRAMES = 1 --Number of frames between charge gain ticks
local CHARGEDMGGAINRATEMINI = .5 --multiplier for Charge gain per damage dealt as mini
local CHARGEDMGGAINRATEMECHA = 1 --multiplier for Charge gain per damage dealt as mecha
local CHARGEONKILLMINI = 60 --Amount of charge to reward per kill as mini
local COMBATFRAMESONDMG = 0 --How much taking dmg accelerates overheat gague
local OVERHEATCHARGEMOD = 0 --Impact of overheat on charge drain per level, per frame
local overChargePercent = {} --Percentage Call mech was overcharged on usage
local transformCharge = {} --Charge value at time of transformation
local MINICHARGETIMEOUT = 30 --Frames wihtout dealing dmg before mini stops gaining charge to prevent stalling too hard
local miniLastDmgFrame = {} --Last frame mini dealt dmg
local mechLastBeepFrame = {} --Last frame beeped
local lastCallMechReady = {} --Was call mech usable last frame
local lastCoreReady = {} --Was core maxed last frame
local lastChargePercentage = {} --Amount of charge in core last frame
local corePressedFrame = {}
local coreFirstPressed = {}
local coreConsecutiveSpent = {}
local coreHoldPercentage = {}
local RELEASETIMER = 10 --How short a press is to put core away
local CHARGETIME = 20 --How long to hold to charge item
local POSTTRANSFORMIFRAMES = 60 -- num iframes after transforming
local powerCoreChargeSprite = {}
local powerCoreChargeSpriteLoaded = {}
local autoCallMechReadyLastFrame = {}
--Error Module Stuff
--local MechUtil.errorModEffects = {}
--NormalBattery Stuff (UI)
local nbContainerSprite = {}
local nbChargeSprite = {}
local nbOverChargeSprite = {}
local nbContainerP1Offset = Vector(11, 10)
local nbContainerPXOffset = Vector(11, 20)
local nbCropMinVal = 34 --Value of crop when charge at min (only crop along x axis)
local nbCropMaxVal = 5 --Value of crop when charge at max (only crop along x axis)
--SoulBattery Stuff
local SOULPIPCHARGEAMOUNTMINI = 1
local SOULPIPCHARGEAMOUNTMECHA = 2
local SBPIPLIMIT = 10
local sbContainerSprite = {}
local sbPipSprites = {}
local sbContainerP1Offset = Vector(47, 10)
local sbContainerPXOffset = Vector(11, 31)
local sbPipRootOffset = Vector(-13, 0)
local sbPipIndexOffset = Vector(3, 0)
local NORMALCOLOR = Color(1, 1, 1, 1)
local TRANSPARENTCOLOR = Color(1, 1, 1, .5)
local tabPressed = false
--SelfDestruct Stuff
local SDCHARGETIME = 30 --How long to hold to self destruct
local sdPressedFrame = {}
local sdHoldPercentage = {}
local sdChargeSprite = {}
local sdChargeSpriteLoaded = {}
local sdTriggered = {}
local DEFENSEDRONESONDAMAGED = 2


local OVERHEAT_STAT_CHANGES = {
    damageChange = 1.1,

}

local SOULPIP = {
    SOUL = "S",
    BLACK = "B",
    IMMORAL = "I",
    BLOOD = "R",
    ROTTEN = "r",
    NONE = "0",
}

--Render HUD related things
local playerHUDsRenderedFrame = 0
local numHUDSRenderedAtFrame = 0

--Character-related vars--
local MAX_HEALTH = 12
local EJECTED_STAT_CHANGES = {
    speedChange = .2,
    sizeChange = .5,
    damageChange = .9,
    tearSizeChange = .5,
    tearHeightChange = .25,
    tearRangeChange = .8,
    fireDelayChange = 1,
}

local OVERCLOCKED_STAT_CHANGES = {
    speedChange = .02, --Lvl 1 only gets this
    damageChange = .25, --Lvl 1 only gets this
    fireDelayChange = -.1, --Lvl 1 only gets this
    luckChange = .5,
    rangeChange = 20,
    shotSpeedChange = .05,
    devilChance = .025,
    planetariumChance = .025,
}

local lastOverclockedCheck = {}

--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()


--Callback Funcs--
function Character:InputAction(entity, inputHook, buttonAction)
    local retVal = Character:NoPocketOnTransition(entity, inputHook, buttonAction)
    if retVal ~= nil then
        return retVal
    end
end

function Character:PostPlayerHUDRenderHearts(offset, heartSprite, position, unknown, player)
    --Record player index
    local pIndex = 1;
    local playerList = MechUtil.Funcs:GetPlayerList()

    for i = 0, #playerList do
        local playerCheck = playerList[i]
        if GetPtrHash(player) == GetPtrHash(playerCheck) then
           pIndex = i + 1
        end
    end

    --Callback Funcs here
    Character:RenderNormalBattery(offset, heartSprite, position, unknown, player, pIndex)
    Character:RenderSoulBattery(offset, heartSprite, position, unknown, player, pIndex)
    Character:RenderPowerCoreChargeCircle(player)
    Character:RenderPowerCoreSelfDestructChargeCircle(player)
    --
end


function Character:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    Character:CheckSpawnMissileOnDmg(entity, amount, damageFlags, source, countdownframes)
    --Character:AddChargeVamp(entity, amount, damageFlags, source, countdownframes)
    --Character:RegisterMiniDmg(entity, amount, damageFlags, source, countdownframes)
end

function Character:EntityTakeDmgPlayer(entity, amount, damageFlags, source, countdownframes)
    local retVal = Character:SharpPlugPocketImmunity(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
    local retVal = Character:ReturnPowerCoreWhenDamaged(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end

    if entity:ToPlayer() and entity:ToPlayer():GetPlayerType() == MechUtil.Players.MECHA then
        --Defense module effect (Dull razor/other sources)
        local player = entity:ToPlayer()
        if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE) >= 1 or MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) >= 1 then
            Character:SpawnSingleDefenseDrone(player)
        end
    end
end

function Character:EntityTakeDmgPlayerEarly(entity, amount, damageFlags, source, countdownframes)
    local retVal = Character:CoreDmgIntercept(entity, amount, damageFlags, source, countdownframes)
    if retVal ~= nil then
        return retVal
    end
end

function Character:EvaluateCache(player, cacheFlag)
    Character:SetSpritesheet(player, cacheFlag)
    Character:OverclockedStats(player, cacheFlag)
end

function Character:EvaluateCacheLate(player, cacheFlag)
    Character:EjectionStats(player, cacheFlag)
    --Character:OverheatStats(player, cacheFlag)
end

function Character:PostAddCollectible(type, charge, firstTime, slot, varData, player)
    Character:BirthrightSpawnModule(type, charge, firstTime, slot, varData, player)
    Character:ConvertBlankModules(type, charge, firstTime, slot, varData, player)
    Character:NoAbaddonDeath(type, charge, firstTime, slot, varData, player)
    if type == MechUtil.Items.ERRORMODULE then
        Character:GenerateErrorModuleTable(player, MechUtil.Funcs:GetPlayerID(player), true)
    end

    if type == MechUtil.Items.TITANIUMMODULE and not firstTime then
        Character:TitaniumCharge(player)
    end

    --Stop most interacitons of items removing red hearts from killing
    -- if player:GetMaxHearts() < 2 then
    --     player:AddMaxHearts(2)
    -- end

    -- if player:GetHearts() < 1 then
    --     player:AddHearts(1)
    -- end

    -- Isaac.CreateTimer(function()
    --     --Trigger a frame later as some modded effects dont take place immediately
    --     if player:GetMaxHearts() < 2 then
    --         player:AddMaxHearts(2)
    --     end
    
    --     if player:GetHearts() < 1 then
    --         player:AddHearts(1)
    --     end
    -- end, 1, 1, true)
end

function Character:PostFamiliarKill(entity)
    local familiar = entity:ToFamiliar()
    if familiar and familiar.Variant == MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE then
        Character:DefenseDroneDestroyed(familiar)
    end
end

function Character:PostFireBomb(bomb)
    if bomb.SpawnerEntity and bomb.SpawnerEntity:ToPlayer() then
        local player = bomb.SpawnerEntity:ToPlayer()
        Character:MinisaacSmallBombs(player, bomb)
        Character:ResizeMinisaacBombs(bomb)

        --Fix dr fetus range for mini
        if player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE then
            bomb.Velocity = bomb.Velocity * 2
        end

    end
    
end

function Character:PostFireBrimstone(laser)
    Character:ResizeMinisaacLasers(laser)
end

function Character:PostFireTear(tear)
   
end

function Character:PostFireTechLaser(laser)
    Character:ResizeMinisaacLasers(laser)
end

function Character:PostGameStarted(isContinued)
    Character:InitRNG()
    Character:GenerateErrorModuleTables(false)
end

function Character:PostLaserCollision(laser, collider)
    Character:CheckSpawnMissileFromLaser(laser, collider)
end

function Character:PostLaserUpdate(laser)
    
end

function Character:PostNewRoom()
    Character:ResetActiveHarpoons()
    Character:ReturnPowerCoreOnNewRoom()
    Character:ForceSpawnMecha()
    Character:BossRoomCharge()
end

function Character:PostNPCDeath(npc)
    Character:CheckGreedModuleDrop(npc)
    --Character:ChargeCallOnKill(npc)
    --Character:CheckRubbleDeath(npc)
end

function Character:PostPEffectUpdate(player, playerDataId)
    Character:HandleFormSwap(player, playerDataId)
    Character:DropExcessModules(player)
    Character:SetPowerCoreLevel(player, playerDataId)
    Character:PowerCoreSoundIndicator(player, playerDataId)
    Character:UpdateChargeTracker(player, playerDataId)
    --Character:HandleExternalChargeChanges(player, playerDataId)
    --Character:HandleMechaCoreActiveDrain(player, playerDataId)
    Character:ReturnPowerCoreOnCallMaxed(player)
    Character:PreventLockAsMecha(player, playerDataId)
    Character:LowCoreSoundWarning(player, playerDataId)
    --Character:CallReadySoundIndicator(player, playerDataId)
    Character:HandleAnimationEvents(player, playerDataId)
    Character:HandleRevival(player, playerDataId)
    Character:ChallengeStartCharge(player)
    Character:UnstableTechTearEffect(player, playerDataId)
    Character:AutoCallMech(player)
    Character:NoEsauJrDeath(player)
end

function Character:PostPickupInit(pickup)
    Character:DiceModuleEffect(pickup)
end

function Character:PostPlayerInit(player)
    Character:InitLocals(player)
    Character:GiveStartingCharge(player)
end

function Character:PostPlayerRevive(player)
    Character:NoDeathOnRevive(player)
end

function Character:PostPlayerUpdate(player, playerDataId)
    --Character:HandleLocalGhost(player, playerDataId)
    Character:TriggerPowerCore(player, playerDataId)
    Character:CheckHarpoonDoubleTap(player, playerDataId)
    Character:CheckPowerCoreUsage(player, playerDataId)
    Character:HandlePowerCorePressHold(player, playerDataId)
    Character:HandlePowerCoreSelfDestructPressHold(player, playerDataId)
    Character:ResetUsageFlags(player, playerDataId)
end

function Character:PostPlayerUseBomb(player, bomb)
    Character:MinisaacSmallBombs(player, bomb)
end

function Character:PostTearInitEraser(tear)
    Character:FixMinisaacEraser(tear)
end

function Character:PostTearUpdate(tear)
    Character:ResizeMinisaacTears(tear)
   
end

function Character:PostUpdate()
    tabPressed = MechUtil.Funcs:TabPressed()
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        Character:ConvertSoulToBattery(player)
        Character:LimitHealth(player)
    end
    
end

function Character:PostWeaponFire(wep, fireDir, isShooting, isInterpolated)
   
end

function Character:PreAddCollectible(type, charge, firstTime, slot, varData, player)
    Character:ResetUnstableFlag(player)
end

function Character:PreAddHeartsCHAPI(player, key, hp)
    if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
        
        if key == "IMMORAL_HEART" then
            if not CustomHealthAPI or not FiendFolio then
                Character:AddSoulCharge(player, hp)
                return key, 0
            else
                Character:AddImmoralCharge(player, hp)
                return key, 0
            end
        end

        if key == "SOUL_HEART" then
            Character:AddSoulCharge(player, hp)
            return key, 0
        end

        if key == "BLACK_HEART" then
            Character:AddBlackCharge(player, hp)
            return key, 0
        end
        
    end
end

function Character:PreDevilApplyItems(chance)
    local retVal = Character:OverclockedDevilChance(chance)
    if retVal ~= nil then
        return retVal
    end
end

function Character:PreNewRoom(room, descriptor)
    Character:GenerateErrorModuleTables(true)
end

function Character:PreNPCUpdateSucker(npc)
    local retVal = Character:DisableBulbNearMechTransform(npc)
    if retVal ~= nil then
        return retVal
    end
end

function Character:PrePickupCollision(pickup, collider, low)
    local retVal = Character:PreventModulePickup(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function Character:PrePickupCollisionImmoralHeart(pickup, collider, low)
    local retVal = Character:HandleImmoralHeartPickup(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function Character:PrePickupCollisionHeart(pickup, collider, low)
    local retVal = Character:HandleHeartPickup(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function Character:PrePlanetariumApplyItems(chance)
    local retVal = Character:OverclockedPlanetChance(chance)
    if retVal ~= nil then
        return retVal
    end
end

function Character:PrePlayerAddHearts(player, amount, addhealthType, optionalArg)
    --Doesnt seem to work with chapi let the chapi callback handle it instead
    if CustomHealthAPI then
        return amount
    end
    if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
        if addhealthType == AddHealthType.BLACK then
            Character:AddBlackCharge(player, amount)
            return 0
        end

        if addhealthType == AddHealthType.SOUL then
            Character:AddSoulCharge(player, amount)
            return 0
        end
    end
end

function Character:PrePlayerCollision(player, collider, low)
    local retVal = Character:NoCollideOnTransform(player, collider, low)
    if retVal ~= nil then
        return retVal
    end
    -- local retVal = Character:PreventModulePickup(player, collider, low)
    -- if retVal ~= nil then
    --     return retVal
    -- end
end

function Character:PrePlayerUseBomb(player)
    if not player:GetPlayerType() == MechUtil.Players.MECHA then
        return
    end

    if Character:IsHoldingCore(player) then
        return false
    end
end

function Character:PreRoomExit(player, newLevel)
    Character:UnmorphModules(player, newLevel)
end

function Character:PreSpawnCleanAward(rng, spawnPos)
    Character:UpdateSpeed(rng, spawnPos)
end

function Character:PreUseItem(collectibleType, rng, player, useFlags, slot)
    local retVal = Character:CancelItemOnTransiton(collectibleType, rng, player, useFlags, slot)
    if retVal ~= nil then
        return retVal
    end
    retVal = Character:SetItemFlag(collectibleType, rng, player, useFlags, slot)
    if retVal ~= nil then
        return retVal
    end
end

function Character:TriggerPlayerDeathPostRevive(player)
    local retVal = Character:FloppyDiskRevive(player)
    if retVal ~= nil then
        return retVal
    end
end

function Character:UseCard(card, player, useFlags)
    Character:SetCardFlag(card, player, useFlags)
end

function Character:PostUseCardJackOfHearts(card, player, useFlags)
    Character:ConvertChanges(player, SOULPIP.BLACK, SOULPIP.IMMORAL)
    Character:ConvertChanges(player, SOULPIP.SOUL, SOULPIP.IMMORAL)
end

function Character:UseItem(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)

end

function Character:UseItemCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Character:UseCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end

end

function Character:UseItemConverter(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Character:UseConverter(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end

end

function Character:UseItemPowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Character:UsePowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    --local retVal = {Discharge = false, Remove = false, ShowAnim = false}
    if retVal ~= nil then
        return retVal
    end

end

function Character:UsePill(pillEffect, player, useFlags)
    Character:SetPillFlag(pillEffect, player, useFlags)
end
--Character Funcs--
function Character:InitRNG()
    local seeds = Game():GetSeeds()
    local startSeed = seeds:GetStartSeed()
    rng = RNG()
    rng:SetSeed(startSeed, MechUtil.RECOMMENDED_SHIFT_IDX)
end

function Character:SetItemFlag(collectibleType, rng, player, useFlags, slot)
    if slot < 0 then
        return
    end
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

function Character:ResetUnstableFlag(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    mechaUnstableFired[playerDataId] = nil
end

function Character:TrackCoreCharge(player, playerDataId)
    if not coreCharged[playerDataId] then
        coreCharged[playerDataId] = {}
    end
    coreCharged[playerDataId][1] = coreCharged[playerDataId][0]
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        coreCharged[playerDataId][0] = player:NeedsCharge(ActiveSlot.SLOT_POCKET)
    else
        coreCharged[playerDataId][0] = false
    end
    
end

function Character:CheckHarpoonDoubleTap(player, playerDataId)
    --Check if valid double tap
    if not doubleTapTimer[playerDataId] then
        doubleTapTimer[playerDataId] = 0
    end
    if not doubleTapCD[playerDataId] then
        doubleTapCD[playerDataId] = 0
    end

    local data = player:GetData()

    if not data.Mechasaac_ActiveHarpoons then
        data.Mechasaac_ActiveHarpoons = 0
    end
    local harpoonLvl = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.HARPOONMODULE)
    local arcadeLvl = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.ARCADEMODULE)
    local lockedLvl = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.LOCKEDMODULE)
    doubleTapTimer[playerDataId] = doubleTapTimer[playerDataId] - 1
    doubleTapCD[playerDataId] = doubleTapCD[playerDataId] - 1
    local harpoonFired = false

    if player:GetPlayerType() == MechUtil.Players.MECHA and doubleTapCD[playerDataId] < 0 and player.ControlsEnabled and not Character:PlayingTransitionAnim(player) and player:IsExtraAnimationFinished() then

        --Get tapped info
        local tappedDir = MechUtil.Funcs:TappedShoot(player.ControllerIndex)
        if tappedDir then
            if tappedDir == doubleTapDir[playerDataId] and doubleTapTimer[playerDataId] > 0 then
                harpoonFired = true
                doubleTapCD[playerDataId] = MechUtil.HARPOON_CD
            else
                doubleTapDir[playerDataId] = tappedDir
                doubleTapTimer[playerDataId] = 30
            end
        end
        
    end 

    if harpoonFired and player and doubleTapDir[playerDataId] then
        Isaac.RunCallback(MechUtil.Callbacks.POST_MECH_DOUBLETAP, player, doubleTapDir[playerDataId])
    end

    --Fire the harpoon
    if  (harpoonLvl >= 1 or arcadeLvl >= 1 or lockedLvl >= 1 or MechUtil.Funcs:HasBirthcake(player)) and data.Mechasaac_ActiveHarpoons < 1 then
        if harpoonFired then
            local harpoon = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EntityVariants.MECHA_HARPOON, 0, player.Position, MechUtil.Funcs:GetShootingDirection(player) * 30 * player.ShotSpeed + player:GetTearMovementInheritance(MechUtil.Funcs:GetShootingDirection(player)), player)
            local harpoonData = harpoon:GetData()
            harpoonData.MechasaacHarpoonLvl = harpoonLvl
            harpoonData.MechasaacHarpoonArcadeLvl = arcadeLvl
            harpoonData.MechasaacHarpoonLockedLvl = lockedLvl
            data.Mechasaac_ActiveHarpoons =  data.Mechasaac_ActiveHarpoons + 1
            Isaac.RunCallback(MechUtil.Callbacks.POST_MECH_HARPOON, player, harpoon)
        end
    end
   
end

function Character:ResetActiveHarpoons()
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        player:GetData().Mechasaac_ActiveHarpoons = 0
    end
    
end

function Character:GiveStartingCharge(player)
    if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
        if not Character:IsSoulBatteryInit(player) then --Only add for new mechs, not continued runs
            Character:AddSoulCharge(player, 2)
        end
    end
end

function Character:InitLocals(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    mechaUnstableFired[playerDataId] = nil
    checkMissileThisFrame[playerDataId] = false
    lastMissileFiredFrame[playerDataId] = 0
    coreCharged[playerDataId] = {}
    coreCharged[playerDataId][0] = false
    coreCharged[playerDataId][1] = false
    mechaCombatFrames[playerDataId] = 0
    lastChargePercentage[playerDataId] = nil
    doubleTapTimer[playerDataId] = 0
    player:GetData().Mechasaac_ActiveHarpoons = 0
end


function Character:SetSpritesheet(player, cacheFlag)
    if player:IsCoopGhost() then
        return
    end
    local s = player:GetSprite()
    local colorName = MechUtil.Funcs:GetSkinColorName(player:GetBodyColor())
    local updated = false

    if player:GetPlayerType() == MechUtil.Players.MECHA then
        if s:GetFilename() ~= MechUtil.AnmPaths.MECHA then
            s:Load(MechUtil.AnmPaths.MECHA, true)
            s:Update()
            updated = true
        end
    end
    if player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE then
        if s:GetFilename() ~= MechUtil.AnmPaths.MINISAAC then
            s:Load(MechUtil.AnmPaths.MINISAAC, true)
            s:Update()
            updated = true
        end
    end

    if updated or cacheFlag & CacheFlag.CACHE_COLOR == CacheFlag.CACHE_COLOR then
        local colorAppend = ".png"
        if colorName ~= nil then
            colorAppend = "_"..colorName..".png"
        end
        if player:GetPlayerType() == MechUtil.Players.MECHA then
            for i=0,14 do
                if i ~= 13 then --don't replace ghost spritesheet
                    s:ReplaceSpritesheet(i, MechUtil.ImagePaths.MECHASPRITEBASE..colorAppend)
                end
            end
        end
        if player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE then
            for i=0,14 do
                if i ~= 13 then --don't replace ghost spritesheet
                    s:ReplaceSpritesheet(i, MechUtil.ImagePaths.MINISPRITEBASE..colorAppend)
                end
            end
        end
        s:LoadGraphics()
    end
end

function Character:SetPowerCoreLevel(player, playerDataId)
--Set power core version based on durability modules owned
    if player:GetPlayerType() ~= MechUtil.Players.MECHA then
        return
    end
    local numModules = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DURABILITYMODULE)
    local changed = false
    if numModules <= 0 and player:GetActiveItem(ActiveSlot.SLOT_POCKET) ~= MechUtil.Items.POWERCORE1 then
        player:SetPocketActiveItem(MechUtil.Items.POWERCORE1, ActiveSlot.SLOT_POCKET, true)
        changed = true
    elseif numModules == 1 and player:GetActiveItem(ActiveSlot.SLOT_POCKET) ~= MechUtil.Items.POWERCORE2 then
        player:SetPocketActiveItem(MechUtil.Items.POWERCORE2, ActiveSlot.SLOT_POCKET, true)
        changed = true
    elseif numModules == 2 and player:GetActiveItem(ActiveSlot.SLOT_POCKET) ~= MechUtil.Items.POWERCORE3 then
        player:SetPocketActiveItem(MechUtil.Items.POWERCORE3, ActiveSlot.SLOT_POCKET, true)
        changed = true
    elseif numModules == 3 and player:GetActiveItem(ActiveSlot.SLOT_POCKET) ~= MechUtil.Items.POWERCORE4 then
        player:SetPocketActiveItem(MechUtil.Items.POWERCORE4, ActiveSlot.SLOT_POCKET, true)
        changed = true
    elseif numModules >= 4 and player:GetActiveItem(ActiveSlot.SLOT_POCKET) ~= MechUtil.Items.POWERCORE5 then
        player:SetPocketActiveItem(MechUtil.Items.POWERCORE5, ActiveSlot.SLOT_POCKET, true)
        changed = true
    end
    if changed then
        if not lastCoreCharge[playerDataId] then
            lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
        end
        local chargeDiff = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) - lastCoreCharge[playerDataId]
        player:AddActiveCharge(-chargeDiff, ActiveSlot.SLOT_POCKET)
        lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
        lastChargePercentage[playerDataId] = 1
        transformCharge[playerDataId] = lastCoreCharge[playerDataId]
        player:AddCacheFlags(CacheFlag.CACHE_SPEED)
        Character:OverClockedCheckStats(player)
        player:EvaluateItems()
    end
   
end

function Character:EjectionStats(player, cacheFlag)
    if player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE then
        if(cacheFlag & CacheFlag.CACHE_SPEED == CacheFlag.CACHE_SPEED) then
            player.MoveSpeed = player.MoveSpeed + EJECTED_STAT_CHANGES.speedChange
        end
        
        if(cacheFlag & CacheFlag.CACHE_SIZE == CacheFlag.CACHE_SIZE) then
            player.SpriteScale = player.SpriteScale * EJECTED_STAT_CHANGES.sizeChange
        end

        if  not (player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT)) then    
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
    

        if(cacheFlag & CacheFlag.CACHE_FIREDELAY == CacheFlag.CACHE_FIREDELAY) then
            player.MaxFireDelay = player.MaxFireDelay * EJECTED_STAT_CHANGES.fireDelayChange
        end
    end

end

function Character:OverclockedStats(player, cacheFlag)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA then
        return
    end
    local modLevel = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.OVERCLOCKEDMODULE)
    local numCharges = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
    if numCharges < player:GetActiveMinUsableCharge(ActiveSlot.SLOT_POCKET) then
        return
    end
    if modLevel >= 1 then
        if(cacheFlag & CacheFlag.CACHE_DAMAGE == CacheFlag.CACHE_DAMAGE) then
            player.Damage = player.Damage + (OVERCLOCKED_STAT_CHANGES.damageChange * numCharges)
        end

        if(cacheFlag & CacheFlag.CACHE_FIREDELAY == CacheFlag.CACHE_FIREDELAY) then
            player.MaxFireDelay = player.MaxFireDelay + (OVERCLOCKED_STAT_CHANGES.fireDelayChange * numCharges)
        end
        
        if(cacheFlag & CacheFlag.CACHE_SPEED == CacheFlag.CACHE_SPEED) then
            player.MoveSpeed = player.MoveSpeed + (OVERCLOCKED_STAT_CHANGES.speedChange * numCharges)
        end
    end

    if modLevel >= 2 then

        if(cacheFlag & CacheFlag.CACHE_RANGE == CacheFlag.CACHE_RANGE) then
            player.TearRange = player.TearRange + (OVERCLOCKED_STAT_CHANGES.rangeChange * numCharges)
        end

        if(cacheFlag & CacheFlag.CACHE_SHOTSPEED == CacheFlag.CACHE_SHOTSPEED) then
            player.ShotSpeed = player.ShotSpeed + (OVERCLOCKED_STAT_CHANGES.shotSpeedChange * numCharges)
        end

        if(cacheFlag & CacheFlag.CACHE_LUCK == CacheFlag.CACHE_LUCK) then
            player.Luck = player.Luck + (OVERCLOCKED_STAT_CHANGES.luckChange * numCharges)
        end
    end

end

function Character:OverclockedDevilChance(chance)
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if (player:GetPlayerType() == MechUtil.Players.MECHA) and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.OVERCLOCKEDMODULE) >= 2 then
            local numCharges = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
            chance = chance + (OVERCLOCKED_STAT_CHANGES.devilChance * numCharges)
           
        end
    end
    return chance
end

function Character:OverclockedPlanetChance(chance)
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if (player:GetPlayerType() == MechUtil.Players.MECHA) and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.OVERCLOCKEDMODULE) >= 2 then
            local numCharges = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
            chance = chance + (OVERCLOCKED_STAT_CHANGES.planetariumChance * numCharges)
        end
    end
    return chance
end

function Character:MinisaacSmallBombs(player, bomb)
    if player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE then
        bomb:SetScale(.75)
        bomb:SetLoadCostumes(true)
    end
end

function Character:HandleLocalGhost(player, playerDataId) 
    if (player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE) and player:IsCoopGhost() then
        player:ChangePlayerType(MechUtil.Players.MECHA)
    end

    if player:GetPlayerType() == MechUtil.Players.MECHA then

    end
end

function Character:HandleFormSwap(player, playerDataId)
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        --Handle swap from this player type
        if wasMecha[playerDataId] then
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
            lastCoreCharge[playerDataId] = 0
            transformCharge[playerDataId] = 0
            if player:HasCollectible(CollectibleType.COLLECTIBLE_9_VOLT) then
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 1, Vector(player.Position.X, player.Position.Y - 50), Vector.Zero, player)
                player:AddActiveCharge(1, ActiveSlot.SLOT_POCKET, true, false, true)
            end
            sdTriggered[playerDataId] = false
        end
       
    end
  

    if player:GetPlayerType() == MechUtil.Players.MECHA then
        --Handle swap from this player type
        if wasMini[playerDataId] then
            wasMini[playerDataId] = false
            --Allow to still go over grid during jump despite cache refresh
            --player.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
            --Character:SpawnDefenseDrones(player, playerDataId)
        end
        if ejectedDied[playerDataId] then
            ejectedDied[playerDataId] = false
        end
        --Handle swap to this player type
        if not wasMecha[playerDataId] then
            wasMecha[playerDataId] = true;
            mechaUnstableFired[playerDataId] = nil
            mechaCombatFrames[playerDataId] = 0
            player.SplatColor = Color(1, 1, 1, 1)
        else
            --player:GetEffects():RemoveNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
        end
    end
    Character:OverClockedCheckStats(player)
end

function Character:SpawnSingleDefenseDrone(player)
    --Remove existing drones
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE, -1, false, false)
    local defDroneExisting = 0
    local droneDroneExisting = 0
    local overCapDrones = 0
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        if familiar and GetPtrHash(familiar.Player) == GetPtrHash(player) then
            if familiar.SubType == MechUtil.DefenseDroneTypes.DRONE or familiar.SubType == MechUtil.DefenseDroneTypes.DRONESTRONG then
                droneDroneExisting = droneDroneExisting + 1
            else
                local data = familiar:GetData()
                if data.Mechasaac_DroneDecrepitMech then
                    overCapDrones = overCapDrones + 1
                end
                defDroneExisting = defDroneExisting + 1
            end
        end
    end


    --spawn defense drones
    local droneDroneNeeded = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DRONEMODULE) >= 1 --very reasonable and easy to understand variable name yes

    local defModLevel = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE)
    if defModLevel > 0 then
        defModLevel = defModLevel * 2
    end
    if defModLevel == 0 and (MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) >= 1 or MechUtil.Funcs:HasBirthcake(player)) then
        defModLevel = 2
    end

    defModLevel = defModLevel + overCapDrones

    local newDronesNeeded = math.min(defModLevel, defDroneExisting + DEFENSEDRONESONDAMAGED)
    local droneDronesToSpawn = 0
    if droneDroneNeeded then
        droneDronesToSpawn = math.min(DEFENSEDRONESONDAMAGED, defModLevel - (droneDroneExisting))
        newDronesNeeded = newDronesNeeded + math.min(2, droneDroneExisting + DEFENSEDRONESONDAMAGED)
    end
    local newDrones = player:CheckFamiliarEx(MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE, newDronesNeeded, player:GetCollectibleRNG(MechUtil.Items.DEFENSEMODULE), Isaac.GetItemConfig():GetCollectible(MechUtil.Items.DEFENSEMODULE))
    for _, value in pairs(newDrones) do
        if droneDronesToSpawn > 0 then
            if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DRONEMODULE) <= 3 then
                value.SubType = 10
            else
                value.SubType = 11
            end

            droneDronesToSpawn = droneDronesToSpawn - 1
        elseif MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE) >= 4 then
            value.SubType = 2
        elseif MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE) >= 1 then
            value.SubType = 1
        else
            value.SubType = 0
        end
    end
end

function Character:SpawnDefenseDrones(player, playerDataId)
    local overCapDrones = 0
    --Remove existing drones
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        local data = familiar:GetData()

        if data.Mechasaac_DroneDecrepitMech then
            overCapDrones = overCapDrones + 1
        else
            if GetPtrHash(familiar.Player) == GetPtrHash(player) then
                familiar:Remove()
            end
        end
    end


    --spawn defense drones
    local droneDroneNeeded = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DRONEMODULE) >= 1 and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE) >= 1 --very reasonable and easy to understand variable name yes
    local defDronesNeeded = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE)
    if defDronesNeeded > 0 then
        defDronesNeeded = defDronesNeeded * 2
    end
    if defDronesNeeded == 0 and (MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) >= 1 or MechUtil.Funcs:HasBirthcake(player)) then
        defDronesNeeded = 2
    end
    local droneDronesToSpawn = 0
    if droneDroneNeeded then
        droneDronesToSpawn = 2
        defDronesNeeded = defDronesNeeded + 2
    end
    defDronesNeeded = defDronesNeeded + overCapDrones
    local newDrones = player:CheckFamiliarEx(MechUtil.FamiliarVariants.MECHA_DEFENSE_DRONE, defDronesNeeded, player:GetCollectibleRNG(MechUtil.Items.DEFENSEMODULE), Isaac.GetItemConfig():GetCollectible(MechUtil.Items.DEFENSEMODULE))
    for _, value in pairs(newDrones) do
        if droneDronesToSpawn > 0 then
            if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DRONEMODULE) <= 3 then
                value.SubType = 10
            else
                value.SubType = 11
            end
            value:GetData().Mechasaac_DroneOrbiting = Character:GetSupportDrone(player)
            droneDronesToSpawn = droneDronesToSpawn - 1
        elseif MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE) >= 4 then
            value.SubType = 2
        elseif MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE) >= 1 then
            value.SubType = 1
        else
            value.SubType = 0
        end
    end
end

function Character:DefenseDroneDestroyed(familiar)
    if familiar.SpawnerEntity == nil or familiar.SpawnerEntity:ToPlayer() == nil then
        return
    end
    local player = familiar.SpawnerEntity:ToPlayer()

    if (familiar.SubType == 10 or familiar.SubType == 11) and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DRONEMODULE) < 3 then
        return
    end

    local familiarData = familiar:GetData()
    if familiarData.Mechasaac_DroneDecrepitMech then
        return
    end

    local dirVect = (familiar.Position - player.Position):Normalized()
    if player:GetAimDirection():LengthSquared() >= .2 and not (familiar.SubType == 10 or familiar.SubType == 11) then
        dirVect = player:GetAimDirection()
    end


    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) == 1 then
        local shield = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DIVINE_INTERVENTION, 0, familiar.Position, dirVect * 10, player):ToEffect()
        shield.Timeout = 60
        shield.Rotation = dirVect:GetAngleDegrees()
        shield:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.DEFENSEDRONEINTERVENTION, true)
        SFXManager():Play(SoundEffect.SOUND_BISHOP_HIT)
    end
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) >= 2 then
        local shield = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DIVINE_INTERVENTION, 0, familiar.Position, dirVect * 10, player):ToEffect()
        shield.Timeout = 120
        shield.Rotation = dirVect:GetAngleDegrees()
        shield:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.DEFENSEDRONEINTERVENTION, true)
        SFXManager():Play(SoundEffect.SOUND_BISHOP_HIT)
        shield:AddMagnetized(EntityRef(player), 120)
    end
end

function Character:TitaniumCharge(player)
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) <= 0 then
        return
    end
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    player:AddActiveCharge((player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)) * 2, ActiveSlot.SLOT_POCKET)
    lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
    mechaCombatFrames[playerDataId] = 0
    lastChargePercentage[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) / player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)
    Character:OverClockedCheckStats(player)
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) == 1 then
        Character:AddSoulCharge(player, 2)
    end
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) >= 2 then
        Character:AddBlackCharge(player, 2)
    end
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        Character:SpawnDefenseDrones(player, playerDataId)
    end
end

function Character:BossRoomCharge()
    local curRoom = Game():GetRoom()
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) and (curRoom:GetType() == RoomType.ROOM_BOSS or curRoom:GetType() == RoomType.ROOM_MINIBOSS) and curRoom:IsFirstVisit() then
            Character:TitaniumCharge(player)
        end
    end
end

function Character:ChallengeStartCharge(player)
    if MechUtil.Funcs:ChallengeStartedThisFrame() then
        Character:TitaniumCharge(player)
    end
end

function Character:HandleAnimationEvents(player, playerDataId)
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        --Check for death Tick
        if player:GetSprite():IsEventTriggered("DeathTicking") then
            SFXManager():Play(SoundEffect.SOUND_WAR_BOMB_TICK, 1.5)
        end

        if player:GetSprite():IsEventTriggered("DropStuff") then
            Character:EjectFromMech(player)
        end
        
        --Check for mech landed
        if player:GetSprite():IsEventTriggered("Impact") then
            if not mechLandingTriggered[playerDataId] then
                Character:TriggerMechLanding(player)
            end
        end

        if player:GetSprite():IsEventTriggered("SwapComplete") then
            Character:FinishMechTransform(player)
        end

        --failsafe for bulb shenanegains 
        if mechTransformStarted[playerDataId] and player:IsExtraAnimationFinished() then
            Character:FinishMechTransform(player)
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

        if player:GetSprite():IsEventTriggered("Landed") then
             --Check if land on pit
            local room = Game():GetRoom()
            local gridcoll = room:GetGridCollisionAtPos(player.Position)
            if not player.CanFly and not (gridcoll >= 2 and gridcoll <= 4) then
                player.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_GROUND
            end
            SFXManager():Play(MechUtil.SFX.MINILAND, 2)
            player:ResetDamageCooldown()
            player:SetMinDamageCooldown(POSTTRANSFORMIFRAMES)
        end
        
        --failsafe for bulb shenanegains 
        if mechTransformStarted[playerDataId] and player:IsExtraAnimationFinished() and not Character:PlayingTransitionAnim(player) then
            player:ChangePlayerType(MechUtil.Players.MECHA)
            player:PlayExtraAnimation("MechReturn")
        end
    end

    
end

function Character:TriggerMechLanding(player)
    player:ClearEntityFlags(EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK)
    --Check if land on pit
    local room = Game():GetRoom()
    local gridcoll = room:GetGridCollisionAtPos(player.Position)
    if not player.CanFly and not (gridcoll >= 2 and gridcoll <= 4) then
        player.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_GROUND
    end

   

    --shockwaves for fat mechs    
    if player:CanCrushRocks() then
        SFXManager():Play(SoundEffect.SOUND_EXPLOSION_STRONG)
        player:UseActiveItem(CollectibleType.COLLECTIBLE_WAIT_WHAT, UseFlag.USE_NOANIM | UseFlag.USE_NOANNOUNCER | UseFlag.USE_MIMIC)
        SFXManager():Stop(SoundEffect.SOUND_FART)
    else
        SFXManager():Play(SoundEffect.SOUND_FORESTBOSS_STOMPS)
        --Pushback nearby enemies and projectiles
        local nearbyEnemies = Isaac.FindInRadius(player.Position, LANDKBRANGE, EntityPartition.ENEMY)
        local nearbyProjectiles = Isaac.FindInRadius(player.Position, LANDKBRANGE, EntityPartition.BULLET)
        local nearbyPickups = Isaac.FindInRadius(player.Position, LANDKBRANGE, EntityPartition.PICKUP)

        for _, v in pairs(nearbyEnemies) do
            local dirFromPlayer = v.Position - player.Position
            local kbMulti = (LANDKBRANGE - dirFromPlayer:Length()) / LANDKBRANGE
            v:AddKnockback(EntityRef(player), dirFromPlayer:Normalized() * kbMulti * LANDMAXKB, 5, false)
            if dirFromPlayer:Length() < 40 and v:IsVulnerableEnemy() then
                v:TakeDamage(MechUtil.Funcs:GetPlayerDPS(player) * 2, DamageFlag.DAMAGE_CRUSH ,EntityRef(player), 10)
            elseif dirFromPlayer:Length() < 60 and v:IsVulnerableEnemy() then
                v:TakeDamage(MechUtil.Funcs:GetPlayerDPS(player), DamageFlag.DAMAGE_CRUSH ,EntityRef(player), 10)
            end
        end
        --[[
        for _, v in pairs(nearbyProjectiles) do
            local dirFromPlayer = v.Position - player.Position
            local kbMulti = (LANDKBRANGE - dirFromPlayer:Length()) / LANDKBRANGE
            local projectile = v:ToProjectile()
            if projectile ~= nil then
                projectile:AddProjectileFlags(ProjectileFlags.HIT_ENEMIES)
                projectile.Velocity = dirFromPlayer:Normalized() * projectile.Velocity:Length()
            else
                v:AddKnockback(EntityRef(player), dirFromPlayer:Normalized() * kbMulti * LANDMAXKB, 1, true)
            end
        end
        ]]
        
        for _, v in pairs(nearbyPickups) do
            local dirFromPlayer = v.Position - player.Position
            local kbMulti = (LANDKBRANGE - dirFromPlayer:Length()) / LANDKBRANGE
            v:AddKnockback(EntityRef(player), dirFromPlayer:Normalized() * kbMulti * LANDMAXKB, 5, true)
        end
    end


    Game():ShakeScreen(30)
    Game():MakeShockwave(player.Position, .1, .025, 10)
    player:SetMinDamageCooldown(POSTTRANSFORMIFRAMES)
   
    mechLandingTriggered[MechUtil.Funcs:GetPlayerID(player)] = true
end

function Character:FinishMechTransform(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    
    if not mechTransformStarted[playerDataId] then
        return
    end

    if not mechLandingTriggered[(MechUtil.Funcs:GetPlayerID(player))] then
        Character:TriggerMechLanding(player)
    end

    player:ClearEntityFlags(EntityFlag.FLAG_NO_DAMAGE_BLINK)
    mechTransformStarted[playerDataId] = false
end

function Character:StartMechDeath(player)
    player:DischargeActiveItem(ActiveSlot.SLOT_POCKET)
    player:PlayExtraAnimation("MechDeath")
    player:SetMinDamageCooldown(60)
    if MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.DEATHBUZZ) then
        SFXManager():Play(SoundEffect.SOUND_BOSS2INTRO_ERRORBUZZ, .8, 0, false, 1)
    end 
    --SFXManager():Play(MechUtil.SFX.WARNDING)
    player.ControlsEnabled = false
    local data = player:GetData()
    if data.Mechasaac_UsingPowerCore then
        data.Mechasaac_UsingPowerCore = false
    end
end

function Character:EjectFromMech(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    mechaDied[playerDataId] = false
    local playerSize = player.SpriteScale
    player:ChangePlayerType(MechUtil.Players.MINISAAC)
    player.SplatColor = Color(1, 0, 0, 1)
    player:PlayExtraAnimation("JumpMech")
    player:SetMinDamageCooldown(45)
    player.ControlsEnabled = true
    SFXManager():Play(MechUtil.SFX.MINIJUMP, 3, 1, false, .75)
    player:AddCacheFlags(CacheFlag.CACHE_ALL)
    player:EvaluateItems()
    player:AddEntityFlags(EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK)
    Isaac.CreateTimer(function() 
        player:ClearEntityFlags(EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK)
     end, 60, 1, true)
    --Spawn exploding mech remains
    local rubble = Isaac.Spawn(MechUtil.EntityTypes.MECHA_RUBBLE, MechUtil.EntityVariants.MECHA_RUBBLE, 0, player.Position, Vector.Zero, player)
    local rubbleData = rubble:GetData()
    rubbleData.Mechasaac_RubbleSize = playerSize
    rubbleData.Mechasaac_NoExplodeAnim = false
    rubbleData.Mechasaac_FirstSpawn = true
    
end

function Character:PlayingDeathAnim(player)
    local s = player:GetSprite()
    return (s:IsPlaying("MechDeath") or s:IsPlaying("Death") or s:IsPlaying("HoleDeath") or s:IsPlaying("LostDeath"))
end

function Character:PlayingTransitionAnim(player)
    local s = player:GetSprite()
    return (s:IsPlaying("MechDeath") or s:IsPlaying("MechReturn") or s:IsPlaying("CallMech") or s:IsPlaying("JumpMech"))
end

function Character:HandleRevival(player, playerDataId)
    if player:GetPlayerType() == MechUtil.Players.MECHA then

        --Add revival passive
        local s = player:GetSprite()
        --Check if revival happening
        if(Character:PlayingDeathAnim(player)) then
            mechaDied[playerDataId] = true

        --Check if death animation complete, then xplode
        elseif mechaDied[playerDataId] and not player:IsDead() then
            local playerSize = player.SpriteScale
            Character:TriggerSelfDestruct(player, player.Position, false)
            
            mechaDied[playerDataId] = false
            player:ChangePlayerType(MechUtil.Players.MINISAAC)
            --player:GetEffects():RemoveNullEffect(NullItemID.ID_LAZARUS_SOUL_REVIVE)
            player.SplatColor = Color(1, 0, 0, 1)
            player:PlayExtraAnimation("Jump")
            player:SetMinDamageCooldown(120)
            player.ControlsEnabled = true

            player:AddCacheFlags(CacheFlag.CACHE_ALL)
                

            player:EvaluateItems()
                
            local rubble = Isaac.Spawn(MechUtil.EntityTypes.MECHA_RUBBLE, MechUtil.EntityVariants.MECHA_RUBBLE, 0, player.Position, Vector.Zero, player)         
            local rubbleData = rubble:GetData()
            rubbleData.Mechasaac_RubbleSize = playerSize
            rubbleData.Mechasaac_NoExplodeAnim = true
            rubbleData.Mechasaac_FirstSpawn = true


        end
    elseif player:GetPlayerType() == MechUtil.Players.MINISAAC then

        ejectedDied[playerDataId] = player:IsDead()
    end
end
--Triggers self destruct effects of mech
function Character:TriggerSelfDestruct(player, expPosition, damageSource)
    damageSource = damageSource or true
    local destructSizeMult = math.max(1, player.SpriteScale:Length())
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Game():BombExplosionEffects(expPosition, 50, TearFlags.TEAR_NORMAL, nil, player, .9 * destructSizeMult, true, damageSource, DamageFlag.DAMAGE_EXPLOSION | DamageFlag.DAMAGE_IGNORE_ARMOR)
    Isaac.RunCallback(MechUtil.Callbacks.POST_MECH_SELF_DESTRUCT, player)
end
--prevents bug preventing transform if anim skipped by changing rooms
function Character:ForceSpawnMecha()
    for i = 0, Game():GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i)
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        if mechTransformStarted[playerDataId] == nil then
            mechTransformStarted[playerDataId] = false
            mechLandingTriggered[playerDataId] = true
        end
        if mechTransformStarted[playerDataId] then
            player:ChangePlayerType(MechUtil.Players.MECHA)
            Character:FinishMechTransform(player)
        end
    end
end

function Character:CheckPowerCoreUsage(player, playerDataId)
    if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
        if player:IsCoopGhost() then
            return
        end
        --Handle Pocket use at partial charge
        if Character:CanUsePowerPartial(player, playerDataId, ActiveSlot.SLOT_POCKET) then
            player:UseActiveItem(MechUtil.Items.POWERCORE, ActiveSlot.SLOT_POCKET)
        end
    end
end

function Character:CanUsePowerPartial(player, playerDataId, slot)
    --Returns false if item can be used normally (at full charge)
    
    local totalCharge = player:GetTotalActiveCharge(slot)
    local item = Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(slot))
    if item == nil then
        return false
    end

    local maxCharge = player:GetActiveMinUsableCharge(slot)
    local retVal = Input.IsActionTriggered(ButtonAction.ACTION_PILLCARD, player.ControllerIndex) and player:GetCard(0) == 0 and player:GetPill(0) == 0 and not usedCard[playerDataId] and not usedPill[playerDataId] and not usedItem[playerDataId] and (player:GetActiveCharge(slot) == totalCharge and player:GetActiveCharge(slot) < maxCharge) and not Character:PlayingTransitionAnim(player)
    return retVal
end

function Character:ResetUsageFlags(player, playerDataId)
    usedCard[playerDataId] = false
    usedPill[playerDataId] = false
    usedItem[playerDataId] = false
    checkMissileThisFrame[playerDataId] = false
end



function Character:ResizeMinisaacTears(tear)
    local player = tear.SpawnerEntity

    if (player == nil or player.Type ~= EntityType.ENTITY_PLAYER) then
        return
    end

    player = player:ToPlayer()
    
    if  not player or (player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT)) then
        return
    end

    
    if (player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE) and tear.FrameCount == 0 then
        tear.Scale = tear.Scale * EJECTED_STAT_CHANGES.tearSizeChange
    end
    
end

function Character:ResizeMinisaacLasers(laser)
    local player = laser.SpawnerEntity

    if (player == nil or player.Type ~= EntityType.ENTITY_PLAYER) then
        return
    end

    player = player:ToPlayer()
    
    if  not player or (player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT)) then
        return
    end

    
    if (player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE) and laser.FrameCount == 0 then
        laser:SetScale(laser:GetScale() * EJECTED_STAT_CHANGES.tearSizeChange)
    end
    
end


function Character:ResizeMinisaacBombs(bomb)
    local player = bomb.SpawnerEntity

    if (player == nil or player.Type ~= EntityType.ENTITY_PLAYER) then
        return
    end

    player = player:ToPlayer()
    
    if  not player or (player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT)) then
        return
    end

    
    if (player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE) and bomb.FrameCount == 0 then
        bomb.RadiusMultiplier = bomb.RadiusMultiplier * (EJECTED_STAT_CHANGES.tearSizeChange * 1.5)
    end
    
end

function Character:FixMinisaacEraser(tear)
    if tear.SpawnerEntity and tear.SpawnerEntity:ToPlayer() and tear.Variant == TearVariant.ERASER then
        --Fix eraser range for mini
        local player = tear.SpawnerEntity:ToPlayer()
        if player:GetPlayerType() == MechUtil.Players.MINISAAC or player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE then
            Isaac.CreateTimer(function()
                tear.Height = tear.Height * 4
            end, 1, 1, false)
        end
    end

end

function Character:UnstableTechTearEffect(player, playerDataId)
    if not MechUtil.Funcs:ShootActionPressed(player) or player:IsExtraAnimationFinished() == false then
        return
    end
    local wep = player:GetWeapon(1)
    if wep == nil then
        return
    end
    local playerSprite = player:GetSprite()
    local data = player:GetData()
    if not data.Mechasaac_PowerCoreTriggeredFrame then
        data.Mechasaac_PowerCoreTriggeredFrame = Game():GetFrameCount()
    end
    if player:GetPlayerType() == MechUtil.Players.MECHA and Game():GetFrameCount() - data.Mechasaac_PowerCoreTriggeredFrame > 10 then
        if (mechaUnstableFired[playerDataId] == nil) then
            mechaUnstableFired[playerDataId] = 0
        end
        if (mechaUnstableFiredFrame[playerDataId] == nil) then
            mechaUnstableFiredFrame[playerDataId] = 0
        end
        local timeSinceFired = Game():GetFrameCount() - mechaUnstableFiredFrame[playerDataId]
        local laserTotalCooldown = (UNSTABLELASERCOOLDOWN - (LASERMODREDUCTION * MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.LASERMODULE))) * (MechUtil.Funcs:GetAdjustedFireDelay(player) + 1) - 1
        --Every 5 shots as mech fires a laser with random effects, reduced by one for each laser upgrade module
        if timeSinceFired > laserTotalCooldown then
            mechaUnstableFiredFrame[playerDataId] = Game():GetFrameCount()
            if not mechaUnstableTotalFired[playerDataId] then
                mechaUnstableTotalFired[playerDataId] = 1
            else 
                mechaUnstableTotalFired[playerDataId] = mechaUnstableTotalFired[playerDataId] + 1
            end

            local angelMod = false
            local demonMod = false
            if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.ANGELICMODULE) == 1 and mechaUnstableTotalFired[playerDataId] % 8 == 0 then
                angelMod = true
            elseif MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.ANGELICMODULE) >= 2 and mechaUnstableTotalFired[playerDataId] % 4 == 0 then
                angelMod = true
            end
            if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEMONICMODULE) >= 1 and mechaUnstableTotalFired[playerDataId] % 8 == 0 then
                demonMod = true
            end

            local randInt = rng:RandomInt(6)
            local randEye = rng:RandomInt(2)
            --local laserOrigin = LaserOffset.LASER_TECH1_OFFSET
            local laserOrigin = LaserOffset.LASER_SHOOP_OFFSET
            local leftEye = true
            local laserFlags = player.TearFlags

            -- #Not using random laser effects for now
            -- if randInt == 1 then
            --     laserFlags = laserFlags | TearFlags.TEAR_SQUARE
            -- elseif randInt == 2 then 
            --     laserFlags = laserFlags | TearFlags.TEAR_WIGGLE
            -- elseif randInt == 3 then
            --     laserFlags = laserFlags | TearFlags.TEAR_BOUNCE_WALLSONLY
            -- elseif randInt == 4 then
            --     laserFlags = laserFlags | TearFlags.TEAR_SPIRAL
            -- elseif randInt == 5 then
            --     laserFlags = laserFlags | TearFlags.TEAR_TURN_HORIZONTAL
            -- end

            if randEye == 1 then
                --laserOrigin = LaserOffset.LASER_TECH2_OFFSET
                leftEye = false
            end

            local laser = nil
            local multiShotParams = player:GetMultiShotParams(WeaponType.WEAPON_LASER)
            local lasersToFire = multiShotParams:GetNumTears()
            local fireVect = MechUtil.Funcs:GetShootingDirection(player)
            local laserCustomTag = ""
            local specialLaserLength = 8
            local laserDmg = player.Damage / 2
        
            --local laser = player:FireTechLaser(player.Position, laserOrigin, directionVect, leftEye, true)
            mechaUnstableStaticLaser[playerDataId] = {}
            if angelMod and demonMod then
                laserCustomTag = MechUtil.MechLaserCustomTags.DOGMA
                --Handle primary fire direction
                for i = 1,lasersToFire do
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, fireVect, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEMONICMODULE) >= 2 then
                        laser = EntityLaser.ShootAngle(LaserVariant.THICKER_RED, player.Position + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength * 2, player:GetLaserOffset(laserOrigin, directionVect), player)
                        laser.CollisionDamage = laserDmg * 3
                        mechaUnstableStaticLaser[playerDataId][i] = laser
                    else
                        laser = EntityLaser.ShootAngle(LaserVariant.THICK_RED, player.Position + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength * 2, player:GetLaserOffset(laserOrigin, directionVect), player)
                        laser.CollisionDamage = laserDmg * 1.5
                        mechaUnstableStaticLaser[playerDataId][i] = laser
                    end
                    laser.TearFlags = laserFlags
                    laser.SpawnerEntity = player
                end
                --Handle lokis horns and mom's eye and eye sore
                local sidewaysAngles = {}
                if multiShotParams:IsShootingBackwards() then
                    table.insert(sidewaysAngles, 180)
                end
                if multiShotParams:IsShootingSideways() then
                    table.insert(sidewaysAngles, 90)
                    table.insert(sidewaysAngles, 270)
                end
                for i = 1, multiShotParams:GetNumRandomDirTears(), 1 do
                    table.insert(sidewaysAngles, rng:RandomInt(0, 360))
                end
                for _, sidewaysAngle in pairs(sidewaysAngles) do
                    local sidewaysDir = fireVect:Rotated(sidewaysAngle)
                    
                    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEMONICMODULE) >= 2 then
                        laser = EntityLaser.ShootAngle(LaserVariant.THICKER_RED, player.Position, sidewaysDir:GetAngleDegrees(), specialLaserLength * 2, player:GetLaserOffset(LaserOffset.LASER_MOMS_EYE_OFFSET, sidewaysDir), player)
                        laser.CollisionDamage = laserDmg * 2
                        mechaUnstableStaticLaser[playerDataId][#mechaUnstableStaticLaser[playerDataId]+1] = laser
                    else
                        laser = EntityLaser.ShootAngle(LaserVariant.THICK_RED, player.Position, sidewaysDir:GetAngleDegrees(), specialLaserLength * 2, player:GetLaserOffset(LaserOffset.LASER_MOMS_EYE_OFFSET, sidewaysDir), player)
                        laser.CollisionDamage = laserDmg
                        mechaUnstableStaticLaser[playerDataId][#mechaUnstableStaticLaser[playerDataId]+1] = laser
                    end
                    laser.TearFlags = laserFlags
                    laser.SpawnerEntity = player
                end
                if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEMONICMODULE) >= 2 then
                    laserCustomTag = MechUtil.MechLaserCustomTags.DOGMABIG
                    Isaac.CreateTimer(function()
                        SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER_LARGER)
                        SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER)
                        SFXManager():Play(SoundEffect.SOUND_DOGMA_BRIMSTONE_SHOOT, .5, 20, false, .8)
                        for i = 1, #mechaUnstableStaticLaser[playerDataId] do
                            mechaUnstableStaticLaser[playerDataId][i]:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.STATICLASERLARGE)
                            local color = Color(1, 1, 1, 1)
                            color:SetColorize(10, 10, 10, 1)
                            mechaUnstableStaticLaser[playerDataId][i]:GetSprite().Color = color
                            mechaUnstableStaticLaser[playerDataId][i]:GetSprite():LoadGraphics()
                        end
                    end, 1, 1, false)
                else
                    Isaac.CreateTimer(function()
                        SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER_LARGER)
                        SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER)
                        SFXManager():Play(SoundEffect.SOUND_DOGMA_BRIMSTONE_SHOOT, .3)
                        for i = 1, #mechaUnstableStaticLaser[playerDataId] do
                            mechaUnstableStaticLaser[playerDataId][i]:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.STATICLASER)
                            local color = Color(1, 1, 1, 1)
                            color:SetColorize(10, 10, 10, 1)
                            mechaUnstableStaticLaser[playerDataId][i]:GetSprite().Color = color
                            mechaUnstableStaticLaser[playerDataId][i]:GetSprite():LoadGraphics()
                        end
                    end, 1, 1, false)
                end
            elseif angelMod then
                laserCustomTag = MechUtil.MechLaserCustomTags.ANGELIC
                for i = 1,lasersToFire do
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i- 1, WeaponType.WEAPON_BRIMSTONE, fireVect, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    laser = EntityLaser.ShootAngle(LaserVariant.LIGHT_BEAM, player.Position + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength * 2, player:GetLaserOffset(laserOrigin, directionVect), player)
                    laser.CollisionDamage = laserDmg
                    laser.TearFlags = laserFlags
                    laser.SpawnerEntity = player
                end
                --Handle lokis horns and mom's eye and eye sore
                local sidewaysAngles = {}
                if multiShotParams:IsShootingBackwards() then
                    table.insert(sidewaysAngles, 180)
                end
                if multiShotParams:IsShootingSideways() then
                    table.insert(sidewaysAngles, 90)
                    table.insert(sidewaysAngles, 270)
                end
                for i = 1, multiShotParams:GetNumRandomDirTears(), 1 do
                    table.insert(sidewaysAngles, rng:RandomInt(0, 360))
                end
                for _, sidewaysAngle in pairs(sidewaysAngles) do
                    local sidewaysDir = fireVect:Rotated(sidewaysAngle)
                    laser = EntityLaser.ShootAngle(LaserVariant.LIGHT_BEAM, player.Position, sidewaysDir:GetAngleDegrees(), specialLaserLength, player:GetLaserOffset(LaserOffset.LASER_MOMS_EYE_OFFSET, sidewaysDir), player)
                    laser.CollisionDamage = laserDmg
                    laser.TearFlags = laserFlags
                    laser.SpawnerEntity = player
                end
            elseif demonMod then
                laserCustomTag = MechUtil.MechLaserCustomTags.DEMONIC
                for i = 1,lasersToFire do
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_BRIMSTONE, fireVect, player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEMONICMODULE) >= 2 then
                        laserCustomTag = MechUtil.MechLaserCustomTags.DEMONICBIG
                        laser = EntityLaser.ShootAngle(LaserVariant.THICKER_BRIM_TECH, player.Position + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength, player:GetLaserOffset(laserOrigin, directionVect), player)
                        laser.CollisionDamage = laserDmg * 2
                    else
                        laser = EntityLaser.ShootAngle(LaserVariant.BRIM_TECH, player.Position + multishotPosVel.Position, directionVect:GetAngleDegrees(), specialLaserLength, player:GetLaserOffset(laserOrigin, directionVect), player)
                        laser.CollisionDamage = laserDmg
                    end
                    laser.TearFlags = laserFlags
                    laser.SpawnerEntity = player
                end
                --Handle lokis horns and mom's eye and eye sore
                local sidewaysAngles = {}
                if multiShotParams:IsShootingBackwards() then
                    table.insert(sidewaysAngles, 180)
                end
                if multiShotParams:IsShootingSideways() then
                    table.insert(sidewaysAngles, 90)
                    table.insert(sidewaysAngles, 270)
                end
                for i = 1, multiShotParams:GetNumRandomDirTears(), 1 do
                    table.insert(sidewaysAngles, rng:RandomInt(0, 360))
                end
                for _, sidewaysAngle in pairs(sidewaysAngles) do
                    local sidewaysDir = fireVect:Rotated(sidewaysAngle)
                    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEMONICMODULE) >= 2 then
                        laserCustomTag = MechUtil.MechLaserCustomTags.DEMONICBIG
                        laser = EntityLaser.ShootAngle(LaserVariant.THICKER_BRIM_TECH, player.Position, sidewaysDir:GetAngleDegrees(), specialLaserLength, player:GetLaserOffset(LaserOffset.LASER_MOMS_EYE_OFFSET, sidewaysDir), player)
                        laser.CollisionDamage = laserDmg * 2
                    else
                        laser = EntityLaser.ShootAngle(LaserVariant.BRIM_TECH, player.Position, sidewaysDir:GetAngleDegrees(), specialLaserLength, player:GetLaserOffset(LaserOffset.LASER_MOMS_EYE_OFFSET, sidewaysDir), player)
                        laser.CollisionDamage = laserDmg
                    end
                    laser.TearFlags = laserFlags
                    laser.SpawnerEntity = player
                end
            else
                local movementInheritVect = player:GetTearMovementInheritance(player:GetAimDirection())
                for i = 1,lasersToFire do
                    local multishotPosVel = player:GetMultiShotPositionVelocity(i - 1, WeaponType.WEAPON_LASER, fireVect + (movementInheritVect / 20), player.ShotSpeed, multiShotParams)
                    local directionVect = multishotPosVel.Velocity
                    --laser = EntityLaser.ShootAngle(LaserVariant.THIN_RED, player.Position, directionVect:GetAngleDegrees(), 5, player:GetLaserOffset(laserOrigin, directionVect), player)
                    --Using this function allows laser to hit grid objects
                    laser = player:FireTechLaser(player.Position + multishotPosVel.Position, laserOrigin, directionVect, leftEye, false, player, 1)
                    if player:IsCoopGhost() then
                        laser.CollisionDamage = laserDmg / 2
                    else
                        laser.CollisionDamage = laserDmg
                    end
                    laser.TearFlags = laserFlags
                    laser.SpawnerEntity = player
                    laser:GetSprite().Color = player.LaserColor
                    laser:SetDisableFollowParent(true)
                    laser:SetOneHit(true)
                end

                --Handle lokis horns and mom's eye and eye sore
                local sidewaysAngles = {}
                if multiShotParams:IsShootingBackwards() then
                    table.insert(sidewaysAngles, 180)
                end
                if multiShotParams:IsShootingSideways() then
                    table.insert(sidewaysAngles, 90)
                    table.insert(sidewaysAngles, 270)
                end
                for i = 1, multiShotParams:GetNumRandomDirTears(), 1 do
                    table.insert(sidewaysAngles, rng:RandomInt(0, 360))
                end
                for _, sidewaysAngle in pairs(sidewaysAngles) do
                    local sidewaysDir = fireVect:Rotated(sidewaysAngle)
                    local sidewaysInher = movementInheritVect:Rotated(sidewaysAngle)
                    
                    laser = player:FireTechLaser(player.Position, LaserOffset.LASER_MOMS_EYE_OFFSET, sidewaysDir + (sidewaysInher / 20), leftEye, false, player, 1)
                    if player:IsCoopGhost() then
                        laser.CollisionDamage = laserDmg / 2
                    else
                        laser.CollisionDamage = laserDmg
                    end
                    laser.TearFlags = laserFlags
                    laser.SpawnerEntity = player
                    laser:GetSprite().Color = player.LaserColor
                    laser:SetDisableFollowParent(true)
                    laser:SetOneHit(true)
                end
            end
            
           

            mechaUnstableFired[playerDataId] = wep:GetNumFired()
            Isaac.RunCallback(MechUtil.Callbacks.POST_MECH_LASER, player, laser, multiShotParams, laserCustomTag)
        end

    end

end

function Character:CancelItemOnTransiton(collectibleType, rng, player, useFlags, slot)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return
    end

    if slot < 0 then
        return
    end

    if Character:PlayingTransitionAnim(player) then
        local charge = player:GetActiveCharge(slot)
        Isaac.CreateTimer(function ()
            player:SetActiveCharge(charge, slot)
        end, 1, 1, true)
        return true
    end

end


function Character:UseCallMech(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    --Pocket as Minisaac
    if playerUsingItem:GetPlayerType() == MechUtil.Players.MINISAAC and playerUsingItem.ControlsEnabled then
        playerUsingItem:AddEntityFlags(EntityFlag.FLAG_NO_DAMAGE_BLINK)
        playerUsingItem:SetMinDamageCooldown(90)
        --playerUsingItem.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
        playerUsingItem:AddEntityFlags(EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK)
        --Record excess charge
        local playerDataId = MechUtil.Funcs:GetPlayerID(playerUsingItem)
        overChargePercent[playerDataId] = playerUsingItem:GetBatteryCharge(activeSlot) / playerUsingItem:GetActiveMaxCharge(activeSlot)
        --prevent bug out on change room fast
        mechTransformStarted[playerDataId] = true
        mechLandingTriggered[playerDataId] = false
        playerUsingItem:PlayExtraAnimation("CallMech")
        Isaac.RunCallback(MechUtil.Callbacks.POST_CALL_MECH, playerUsingItem)
        return {Discharge = false, Remove = false, ShowAnim = false} -- Dont discharge to hopefully prevent shenanegains with items that have effects based on active charge amount (cough cough excelsior with hundreds of fireworks)
    end
end

function Character:UsePowerCore(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if playerUsingItem:GetPlayerType() ~= MechUtil.Players.MECHA and playerUsingItem:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return {Discharge = false, Remove = false, ShowAnim = false}
    end
    --Pocket as Mechasaac
    --Throwable item logic from Aeronaut
    local playerDataId = MechUtil.Funcs:GetPlayerID(playerUsingItem)
    if playerUsingItem:IsDead() or usedCard[playerDataId] or usedPill[playerDataId] or not playerUsingItem.ControlsEnabled or Character:PlayingTransitionAnim(playerUsingItem) then
        return {Discharge = false, Remove = false, ShowAnim = false}
    end

    if useFlags & UseFlag.USE_CARBATTERY == UseFlag.USE_CARBATTERY then return end

    local data = playerUsingItem:GetData()
    if not data.Mechasaac_UsingPowerCore then
        data.Mechasaac_UsingPowerCore = true -- VERY IMPORTANT! Make the name of your GetData something more specific than "usingThrowableActive" so that other mods don't overwrite it!!
        --Commenting this out for now because it bugs out the holding to charge functionality by playing the hideItem anim early and i cannot figure out why
        --playerUsingItem:SetItemState(MechUtil.Items.POWERCORE)
        data.Mechasaac_PowerCoreActiveSlot = activeSlot -- store what slot the active item was used from (primary, secondary, or pocket?)
        playerUsingItem:AnimateCollectible(Character:GetHeldCoreSprite(playerUsingItem), "LiftItem", "PlayerPickup")
        corePressedFrame[playerDataId] = Game():GetFrameCount()
        coreFirstPressed[playerDataId] = true
    else
        corePressedFrame[playerDataId] = Game():GetFrameCount()
    end
    data.Mechasaac_PowerCoreTriggeredFrame = Game():GetFrameCount()
    return {Discharge = false, Remove = false, ShowAnim = false} -- stops the item from discharging unless something actually shoots out
end

function Character:TriggerPowerCore(player, playerDataId)
    --Also from aeronaut
    local tapDir = MechUtil.Funcs:TappedShoot(player.ControllerIndex)
    if Game():GetRoom():IsMirrorWorld() then
        tapDir = MechUtil.Funcs:ReflectDirX(tapDir)
    end

    if Character:IsHoldingCore(player) and tapDir then
        
        if player:GetItemState() == MechUtil.Items.POWERCORE then
            player:ResetItemState()
        end

        Character:PowerCoreEffect(player, playerDataId, tapDir)

        local slot = player:GetData().Mechasaac_PowerCoreActiveSlot
        if slot == ActiveSlot.SLOT_PRIMARY then -- Prevent possible cheese with Schoolbag
            if player:GetActiveItem(slot) ~= MechUtil.Items.POWERCORE and player:GetActiveItem(slot) ~= MechUtil.Items.POWERCORE1 or player:GetActiveItem(slot) ~= MechUtil.Items.POWERCORE2 or player:GetActiveItem(slot) ~= MechUtil.Items.POWERCORE3 or player:GetActiveItem(slot) ~= MechUtil.Items.POWERCORE4 or player:GetActiveItem(slot) ~= MechUtil.Items.POWERCORE5 then
                slot = ActiveSlot.SLOT_SECONDARY
            else
                if player:GetActiveCharge(ActiveSlot.SLOT_PRIMARY) < Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(ActiveSlot.SLOT_PRIMARY)).MaxCharges then
                    slot = ActiveSlot.SLOT_SECONDARY
                end
            end
        end
        --player:DischargeActiveItem(slot) -- Since the item was used successfully, actually discharge the item
        Character:ReturnCore(player)
    end
end

function Character:PowerCoreEffect(player, playerDataId, aimDir)
    --Make a gfx in the aim direction, then morph items into respective chips
    --determine direction used
    local directionVect = MechUtil.Funcs:DirectionToVector(aimDir)
    if not directionVect or aimDir == Direction.NO_DIRECTION then
        directionVect = MechUtil.Funcs:GetShootingDirection(player)
    end
    
    local effectOrigin = player.Position + (directionVect * 50)
    --Create effects
    local poofEffect = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF02, 0, effectOrigin, Vector.Zero, player)
    local color = Color(1, 1, 1, 1, 0, 0, 0)
    color:SetColorize(4, 4, 2, 1)
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAPERMODULE) >= 1 then
        color:SetColorize(2, 4, 2, 1)
    end

    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.VAMPIRICMODULE) >= 1 then
        color:SetColorize(4, 0, 0, 1)
    end

    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAPERMODULE) >= 1 and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.VAMPIRICMODULE) >= 1 then
        color:SetColorize(1, 1, 1, 1)
    end

    poofEffect:GetSprite().Color = color
    SFXManager():Play(SoundEffect.SOUND_BLACK_POOF)


    --Vampiric Lvl 2
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.VAMPIRICMODULE) >= 2 then
        local affectedEnemies = Isaac.FindInRadius(effectOrigin, 40, EntityPartition.ENEMY)

        for _, entity in ipairs(affectedEnemies) do
            if entity:IsVulnerableEnemy() then
                entity:TakeDamage(MechUtil.Funcs:GetPlayerDPS(player) * .5, DamageFlag.DAMAGE_SPAWN_RED_HEART, EntityRef(player), 15)
            end
            local pushDir = (entity.Position - player.Position):Normalized()
            entity:AddKnockback(EntityRef(player), pushDir * 5, 5, false)
        end
    end

    --Morph items
    local affectedPickups = Isaac.FindInRadius(effectOrigin, 40, EntityPartition.PICKUP)
    for _, entity in ipairs(affectedPickups) do
        local pickup = entity:ToPickup()
        local pickupData = pickup:GetData()
        if (pickup and pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE and pickup.SubType ~= CollectibleType.COLLECTIBLE_NULL) then
            local config = Isaac.GetItemConfig():GetCollectible(pickup.SubType)
            local collectibleType = pickup.SubType
            if MechUtil.Funcs:CanModuleMorph(entity) then
                --Check if item got swapped, if so regenerate table
                if not MechUtil.Funcs:IsModule(collectibleType) and collectibleType ~= pickupData.Mechasaac_OriginalForm then
                    pickupData.Mechasaac_OriginalForm = nil
                end
                if pickupData.Mechasaac_OriginalForm and collectibleType == pickupData.Mechasaac_OriginalForm and pickupData.Mechasaac_PaperModLevel and pickupData.Mechasaac_PaperModLevel ~= MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAPERMODULE) then
                    pickupData.Mechasaac_OriginalForm = nil
                end

                if pickupData.Mechasaac_OriginalForm then
                    if collectibleType ~= pickupData.Mechasaac_OriginalForm then
                        local tempOrig = pickupData.Mechasaac_OriginalForm
                        local tempModTable = MechUtil.Funcs.tableShallowCopy(pickupData.Mechasaac_ModuleTable)
                        local tempModIndex = pickupData.Mechasaac_ModuleTableIndex + 1
                        local tempPaperLevel = pickupData.Mechasaac_PaperModLevel
                        if  tempModIndex > #pickupData.Mechasaac_ModuleTable then
                            pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, pickupData.Mechasaac_OriginalForm, true)
                            local newPickupData = pickup:GetData()
                            newPickupData.Mechasaac_OriginalForm = tempOrig
                            newPickupData.Mechasaac_ModuleTable = tempModTable
                            newPickupData.Mechasaac_ModuleTableIndex = tempModIndex
                            newPickupData.Mechasaac_PaperModLevel = tempPaperLevel
                        else
                            if tempModTable[tempModIndex] == "Battery" then
                                pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_LIL_BATTERY, BatterySubType.BATTERY_NORMAL, true)
                                local newPickupData = pickup:GetData()
                                newPickupData.Mechasaac_OriginalForm = tempOrig
                                newPickupData.Mechasaac_ModuleTable = tempModTable
                                newPickupData.Mechasaac_ModuleTableIndex = tempModIndex
                                newPickupData.Mechasaac_PaperModLevel = tempPaperLevel
                                --Handle edge case with sack head (There still exists and edge-edge case with morphing multiple active items with a single action but cant figure it out and i think its rare enough to not matter much unless ppl report it)
                                Isaac.CreateTimer(function ()
                                    if not(pickup:Exists()) then
                                        local nearbyPickups = Isaac.FindByType(EntityType.ENTITY_PICKUP)
                                        for _, value in pairs(nearbyPickups) do
                                            if value:Exists() and not value:GetData().Mechasaac_OriginalForm and (value.FrameCount < 2 or value.InitSeed == pickup.InitSeed) then
                                                local newPickupData = pickup:GetData()
                                                newPickupData.Mechasaac_OriginalForm = tempOrig
                                                newPickupData.Mechasaac_ModuleTable = tempModTable
                                                newPickupData.Mechasaac_ModuleTableIndex = tempModIndex
                                                newPickupData.Mechasaac_PaperModLevel = tempPaperLevel
                                                return
                                            end
                                        end
                                    end
                                end, 1, 1, false)
                            else
                                pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, tempModTable[tempModIndex], true)
                                local newPickupData = pickup:GetData()
                                newPickupData.Mechasaac_OriginalForm = tempOrig
                                newPickupData.Mechasaac_ModuleTable = tempModTable
                                newPickupData.Mechasaac_ModuleTableIndex = tempModIndex
                                newPickupData.Mechasaac_PaperModLevel = tempPaperLevel
                            end
                        end
                    else
                        local tempOrig = pickupData.Mechasaac_OriginalForm
                        local tempModTable = MechUtil.Funcs.tableShallowCopy(pickupData.Mechasaac_ModuleTable)
                        local tempModIndex = 1
                        local tempPaperLevel = pickupData.Mechasaac_PaperModLevel
                        local selectedType = pickupData.Mechasaac_OriginalForm
                        if tempModIndex <= #tempModTable then
                            selectedType = tempModTable[tempModIndex]
                        end
                        pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, selectedType, true)
                        local newPickupData = pickup:GetData()
                        newPickupData.Mechasaac_OriginalForm = tempOrig
                        newPickupData.Mechasaac_ModuleTable = tempModTable
                        newPickupData.Mechasaac_ModuleTableIndex = tempModIndex
                        newPickupData.Mechasaac_PaperModLevel = tempPaperLevel
                    end
                    
                else
                    local tempModTable = MechUtil.Funcs:GetModuleMorphList(collectibleType, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAPERMODULE))
                    if tempModTable == -1 or tempModTable[1] == "Battery" then
                        pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_LIL_BATTERY, BatterySubType.BATTERY_NORMAL, true)
                        local newPickupData = pickup:GetData()
                        newPickupData.Mechasaac_OriginalForm = collectibleType
                        newPickupData.Mechasaac_ModuleTable = {}
                        newPickupData.Mechasaac_ModuleTableIndex = 1
                        newPickupData.Mechasaac_PaperModLevel = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAPERMODULE)
                        --Handle edge case with sack head (There still exists and edge-edge case with morphing multiple active items with a single action but cant figure it out and i think its rare enough to not matter much unless ppl report it)
                        Isaac.CreateTimer(function ()
                            if not(pickup:Exists()) then
                                local nearbyPickups = Isaac.FindByType(EntityType.ENTITY_PICKUP)
                                for _, value in pairs(nearbyPickups) do
                                    local valueData = value:GetData()
                                    if value:Exists() and not valueData.Mechasaac_OriginalForm and (value.FrameCount < 2 or value.InitSeed == pickup.InitSeed) then
                                        valueData.Mechasaac_OriginalForm = collectibleType
                                        valueData.Mechasaac_ModuleTable = {}
                                        valueData.Mechasaac_ModuleTableIndex = 1
                                        valueData.Mechasaac_PaperModLevel = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAPERMODULE)
                                        return
                                    end
                                end
                            end
                        end, 1, 1, false)
                    else
                        pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, tempModTable[1], true)
                        local newPickupData = pickup:GetData()
                        newPickupData.Mechasaac_OriginalForm = collectibleType
                        newPickupData.Mechasaac_ModuleTable = tempModTable
                        newPickupData.Mechasaac_ModuleTableIndex = 1
                        newPickupData.Mechasaac_PaperModLevel = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAPERMODULE)
                    end

                end
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF01, 0, pickup.Position, Vector.Zero, nil)

                --Remove collectible Cycle if it has
                if pickup:GetCollectibleCycle() ~= nil then
                    pickup:RemoveCollectibleCycle()
                end
            end

        elseif pickup and not (pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE and pickup.SubType == CollectibleType.COLLECTIBLE_NULL) and pickupData.Mechasaac_OriginalForm then
            --Revert morphed battery to item
            local tempOrig = pickupData.Mechasaac_OriginalForm
            local tempModTable = MechUtil.Funcs.tableShallowCopy(pickupData.Mechasaac_ModuleTable)
            local tempModIndex = 1
            pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, tempOrig, true)
        elseif pickup and pickup.Variant == PickupVariant.PICKUP_HEART and pickup.Price == 0 and (pickup.SubType == HeartSubType.HEART_HALF or pickup.SubType == HeartSubType.HEART_FULL or pickup.SubType == HeartSubType.HEART_DOUBLEPACK or pickup.SubType == HeartSubType.HEART_ROTTEN or pickup.SubType == HeartSubType.HEART_SCARED) and MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.VAMPIRICMODULE) >= 1 then
            --Vampiric Conversion
            if Character:CanAddBloodCharge(player, 1) then
                if pickup.SubType == HeartSubType.HEART_HALF then
                    Character:AddBloodCharge(player, 1)
                end
                if pickup.SubType == HeartSubType.HEART_FULL or pickup.SubType == HeartSubType.HEART_SCARED then
                    Character:AddBloodCharge(player, 2)
                end
                if pickup.SubType == HeartSubType.HEART_DOUBLEPACK then
                    Character:AddBloodCharge(player, 4)
                end
                local splat = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, pickup.Position, Vector.Zero, player)
                local poofEffect = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_EXPLOSION, 0, pickup.Position, Vector.Zero, player)
                local particle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_PARTICLE, 0, pickup.Position, Vector.Zero, player)
                SFXManager():Play(SoundEffect.SOUND_MEAT_JUMPS)
                pickup:Remove()
            end
            if pickup.SubType == HeartSubType.HEART_ROTTEN and Character:CanAddRottenCharge(player, 1) then
                Character:AddRottenCharge(player, 1)
                local splat = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, pickup.Position, Vector.Zero, player)
                local poofEffect = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_EXPLOSION, 0, pickup.Position, Vector.Zero, player)
                local particle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_PARTICLE, 0, pickup.Position, Vector.Zero, player)
                SFXManager():Play(SoundEffect.SOUND_MEAT_JUMPS)
                pickup:Remove()
            end
        end
    end
end

function Character:UnmorphModules(player, newLevel)
    local affectedPickups = Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, nil, false, false)
    for _, entity in ipairs(affectedPickups) do
        local pickup = entity:ToPickup()
        if pickup == nil or pickup.SubType == CollectibleType.COLLECTIBLE_NULL then
            break
        end
        local pickupData = pickup:GetData()
        local config = Isaac.GetItemConfig():GetCollectible(pickup.SubType)
        local collectibleType = pickup.SubType
        if not config:HasTags(ItemConfig.TAG_QUEST) and (MechUtil.Funcs:IsModule(collectibleType) and pickupData.Mechasaac_OriginalForm) then
            --Unmorph this one
            pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, pickupData.Mechasaac_OriginalForm, true)
        end

    end
    --Check for batteries as well
    local affectedPickups = Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_LIL_BATTERY, nil, false, false)
    for _, entity in ipairs(affectedPickups) do
        local pickup = entity:ToPickup()
        if pickup == nil then
            break
        end
        local pickupData = pickup:GetData()
        if pickupData.Mechasaac_OriginalForm then
            --Unmorph this one
            pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, pickupData.Mechasaac_OriginalForm, true)
        end
    end

end

function Character:FloppyDiskRevive(player)
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.FLOPPYDISK) <= 0 then
        return
    end

    --Remove Floppy
    player:RemoveCollectible(MechUtil.Items.FLOPPYDISK)

    --Replace with random other module
    local picker = WeightedOutcomePicker()
    picker:AddOutcomeWeight(0, 1)
    picker:AddOutcomeWeight(1, 1)
    picker:AddOutcomeWeight(2, 1)
    picker:AddOutcomeWeight(3, 1)
    picker:AddOutcomeWeight(4, 1)
    picker:AddOutcomeWeight(5, 1)
    picker:AddOutcomeWeight(6, 1)
    picker:AddOutcomeWeight(7, 1)
    picker:AddOutcomeWeight(8, 1)
    picker:AddOutcomeWeight(9, 1)
    picker:AddOutcomeWeight(10, 1)
    picker:AddOutcomeWeight(11, 1)
    picker:AddOutcomeWeight(12, 1)
    local outcome = picker:PickOutcome(player:GetCollectibleRNG(MechUtil.Items.FLOPPYDISK))
    local modOption = CollectibleType.COLLECTIBLE_NULL
    if outcome == 0  then
        modOption = MechUtil.Items.PAINMODULE
    elseif outcome == 1 then
        modOption = MechUtil.Items.ANGELICMODULE
    elseif outcome == 2 then
        modOption = MechUtil.Items.DEMONICMODULE
    elseif outcome == 3 then
        modOption = MechUtil.Items.IMPLOSIONMODULE
    elseif outcome == 4 then
        modOption = MechUtil.Items.DICEMODULE
    elseif outcome == 5 then
        modOption = MechUtil.Items.ARCADEMODULE
    elseif outcome == 6 then
        modOption = MechUtil.Items.LOCKEDMODULE
    elseif outcome == 7 then
        modOption = MechUtil.Items.OLDDATA
    elseif outcome == 8 then
        modOption = MechUtil.Items.MIRRORMODULE
    elseif outcome == 9 then
        modOption = MechUtil.Items.PAPERMODULE
    elseif outcome == 10 then
        modOption = MechUtil.Items.VAMPIRICMODULE
    elseif outcome == 11 then
        modOption = MechUtil.Items.OVERCLOCKEDMODULE
    elseif outcome == 12 then
        modOption = MechUtil.Items.TITANIUMMODULE
    end


    player:AddCollectible(modOption)
    
    --Show module transformation effect
    local notif = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MODNOTIF, MechUtil.ModNotifTypes.FLOPPY, player.Position + Vector(30, -40), Vector.Zero, player)
    notif.Parent = player
    notif:GetSprite():ReplaceSpritesheet(1, Isaac.GetItemConfig():GetCollectible(modOption).GfxFileName, true)


    --Respawn Mech and add Charges
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    player:AddActiveCharge((player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)) * 2, ActiveSlot.SLOT_POCKET)
    lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
    Character:OverClockedCheckStats(player)
    mechaCombatFrames[playerDataId] = 0
    lastChargePercentage[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) / player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)

    Character:AddSoulCharge(player, 4)

    --Revival
    player:Revive()
    player:SetMinDamageCooldown(60)
    return false
end

function Character:DrainActiveItem(player, amount, slot, force)
    if not force then
        force = false
    end
    local totalCharge = player:GetBatteryCharge(slot) + player:GetActiveCharge(slot)
    local chargeType = Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(slot)).ChargeType
    if chargeType == 1 then
        --timed item--
        amount = amount * 150
    end
    if not force then
        if totalCharge < amount or chargeType == 2 then
            return false
        end
    end
    

    player:SetActiveCharge(player:GetActiveCharge(slot) + player:GetBatteryCharge(slot) - amount, slot)

    return totalCharge >= amount
end

function Character:ChargeActiveItem(player, amount, slot, force)
    if not force then
        force = false
    end
    local maxCharge = Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(slot)).MaxCharges
    local chargeType = Isaac.GetItemConfig():GetCollectible(player:GetActiveItem(slot)).ChargeType
    if chargeType == 1 then
        --timed item--
        amount = amount * 150
    end
    if chargeType == 2 and not force then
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
    
    if damageFlags == MechUtil.DevilPickupFlags or damageFlags == MechUtil.MasoDoorFlags then
        return nil
    end

    if player:GetPlayerType() == MechUtil.Players.MECHA then
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        if (not mechaDied[playerDataId] and damageFlags & DamageFlag.DAMAGE_RED_HEARTS ~= DamageFlag.DAMAGE_RED_HEARTS and damageFlags & DamageFlag.DAMAGE_FAKE ~=  DamageFlag.DAMAGE_FAKE and not(Game():GetRoom():GetType() == RoomType.ROOM_SACRIFICE  and damageFlags & DamageFlag.DAMAGE_SPIKES == DamageFlag.DAMAGE_SPIKES)) then
            local overheat = Character:GetMechaOverheat(player, playerDataId)
            local volume = 1
            local pitch = 1
            local dmgCooldown = 45

            --Show charge drain icons
            if amount >= 2 then
                volume = 1.5
                pitch = .5
                dmgCooldown = 60
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 3, Vector(player.Position.X + 5, player.Position.Y - 75), Vector.Zero, player)
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 3, Vector(player.Position.X - 5, player.Position.Y - 75), Vector.Zero, player)
            else
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 3, Vector(player.Position.X, player.Position.Y - 75), Vector.Zero, player)
            end
            --calculate charge drain
            local durabilityMod = 4
            if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DURABILITYMODULE) >= 4 then
                durabilityMod = 2
            end
            local chargeToAdd = -amount * durabilityMod

            -- if Character:CanSpendSoulBatteryCharge(player) then
            --     Character:SpendSoulBatteryChargeAuto(player, amount)
            --     chargeToAdd = 0
            -- end

            --Charge debt to handle pain/habit interaciton
            local chargeDebt = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) + chargeToAdd
            --Do the charge drain, set last core charge as this is internal charge change
            player:AddActiveCharge(math.floor(chargeToAdd), ActiveSlot.SLOT_POCKET, true, false, true)
            lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)

            --Pain module effect

            for i = 1, MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAINMODULE), 1 do
                player:UseActiveItem(CollectibleType.COLLECTIBLE_DULL_RAZOR, UseFlag.USE_NOANIM | UseFlag.USE_NOANNOUNCER | UseFlag.USE_MIMIC)
                SFXManager():Stop(SoundEffect.SOUND_ISAAC_HURT_GRUNT)
                player:ResetDamageCooldown()
            end

            if  MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAINMODULE) > 0 then
                --Handle debt
                if chargeDebt < 0 then
                    player:AddActiveCharge(chargeDebt, ActiveSlot.SLOT_POCKET, true, false, true)
                    lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
                end
            end

            player:SetMinDamageCooldown(dmgCooldown)

            --Activate Stored Immoral charges
            if damageFlags & DamageFlag.DAMAGE_NO_PENALTIES ~= DamageFlag.DAMAGE_NO_PENALTIES then
                Character:TriggerStoredImmoralCharage(player)
            end

            --Defense module effect
            if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DEFENSEMODULE) >= 1 or MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.TITANIUMMODULE) >= 1 then
                Character:SpawnSingleDefenseDrone(entity:ToPlayer())
            end
            

           --Die if hit 0 or lost curse otherwise do hit fx
            if player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) > 0 and not player:GetEffects():HasNullEffect(NullItemID.ID_LOST_CURSE) then
                if player:GetData().Mechasaac_UsingPowerCore then
                    Character:ReturnCore(player)
                end
                player:PlayExtraAnimation("Hit")
                Character:OverClockedCheckStats(player)
            else
                Character:StartMechDeath(player)
            end


            if (damageFlags & DamageFlag.DAMAGE_NO_PENALTIES) ~= DamageFlag.DAMAGE_NO_PENALTIES then
                 --Drop perfection if held
                if player:HasTrinket(TrinketType.TRINKET_PERFECTION) then
                    player:TryRemoveTrinket(TrinketType.TRINKET_PERFECTION)
                    local perfectionPickup = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TRINKET, TrinketType.TRINKET_PERFECTION, player.Position, Vector(4,4):Rotated(Game():GetFrameCount() % 360), player):ToPickup()
                    perfectionPickup.Timeout = 25
                    perfectionPickup.Wait = 30
                    SFXManager():Play(SoundEffect.SOUND_THUMBS_DOWN, 1)
                end
                Game():ClearStagesWithoutDamage()
            end

            SFXManager():Play(SoundEffect.SOUND_BATTERYDISCHARGE, volume , 0, false, pitch)
            SFXManager():Play(SoundEffect.SOUND_POT_BREAK, .5)
            return false
        end
    end
end

function Character:SharpPlugPocketImmunity(entity, amount, damageFlags, source, countdownframes)
    local player = entity:ToPlayer()
    if not player then
        return nil
    end

    if (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) and player:HasCollectible(CollectibleType.COLLECTIBLE_SHARP_PLUG) then
        --check exact damage flags of sharp plug
        if damageFlags == MechUtil.SharpPlugDmgFlags then
            --prob very rare cases where this will negate damage uninentionally
            if Input.IsActionTriggered(ButtonAction.ACTION_PILLCARD, player.ControllerIndex) then
                return false
            end
        end

    end
end

function Character:OverClockedCheckStats(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    local overclockLevel = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.OVERCLOCKEDMODULE)

    if not lastOverclockedCheck[playerDataId] then
        lastOverclockedCheck[playerDataId] = 0
    end

    if overclockLevel >= 1 or lastOverclockedCheck[playerDataId] >= 1 then
        player:AddCacheFlags(CacheFlag.CACHE_DAMAGE | CacheFlag.CACHE_FIREDELAY | CacheFlag.CACHE_SPEED)
        if overclockLevel >= 2 or lastOverclockedCheck[playerDataId] >= 2 then
            player:AddCacheFlags(CacheFlag.CACHE_SHOTSPEED | CacheFlag.CACHE_RANGE | CacheFlag.CACHE_SPEED | CacheFlag.CACHE_LUCK)
        end
        player:EvaluateItems()
        Game():GetRoom():GetDevilRoomChance()
        Game():GetLevel():GetPlanetariumChance()
    end
    lastOverclockedCheck[playerDataId] = overclockLevel
end

function Character:UpdateChargeTracker(player, playerDataId)
    local newCharge = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
    if not lastCoreCharge[playerDataId] then
        lastCoreCharge[playerDataId] = newCharge
    end
    if lastCoreCharge[playerDataId] ~= newCharge then
        Character:OverClockedCheckStats(player)
    end
    lastCoreCharge[playerDataId] = newCharge
end

function Character:HandleExternalChargeChanges(player, playerDataId)
    local overclockedMod = 0
    local overclockedGainMod = 0
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.OVERCLOCKEDMODULE) >= 1 then
       overclockedMod = OVERCLOCKEDCHARGEDRAINMOD
       overclockedGainMod = OVERCLOCKEDCHARGEGAINMOD
    end
    
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        --Handle external charge change (battery, room clear, etc.)
        local chargeDiff = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) - lastCoreCharge[playerDataId]
        --Handle potential percentage changes
        if math.abs(chargeDiff) > 12 then
           chargeDiff = chargeDiff // CHARGETOCOREMULT
        end
        local chargeToAdd = (chargeDiff * CHARGETOCOREMULT * (CHARGEDRAINRATE + overclockedMod) / CHARGEDRAINFRAMES) - chargeDiff
        player:AddActiveCharge(math.floor(chargeToAdd), ActiveSlot.SLOT_POCKET, true, false, true)
   end
   if player:GetPlayerType() == MechUtil.Players.MINISAAC then
       --Handle external charge change (battery, room clear, etc.)
       local chargeDiff = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) - lastCoreCharge[playerDataId]
       if math.abs(chargeDiff) > 12 then
           chargeDiff = chargeDiff // CHARGETOCALLMULT
       end
       local chargeToAdd = (chargeDiff * CHARGETOCALLMULT) - chargeDiff
       player:AddActiveCharge(math.floor(chargeToAdd), ActiveSlot.SLOT_POCKET, true, false, true)
  end

  lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
end

function Character:PreventLockAsMecha(player, playerDataId)
    if player:GetPlayerType() == MechUtil.Players.MECHA and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) == 0 and not Character:PlayingTransitionAnim(player) then
    --Prevent locking up as mecha
        if not mechaDied[playerDataId] then
            Character:StartMechDeath(player)
        end
    end
end

--Drains the Core Over time in uncleared rooms
--Checks if charge was changed by external sources, multiplies change in charge accordingly
--Charge drain increases the longer mecha form has lasted
function Character:HandleMechaCoreActiveDrain(player, playerDataId)
    if not player:GetPlayerType() == MechUtil.Players.MECHA and not player:GetPlayerType() == MechUtil.Players.MINISAAC then
        return
    end
    if player:IsCoopGhost() or mechaDied[playerDataId] or mechTransformStarted[playerDataId] then
        if mechTransformStarted[playerDataId] and transformCharge[playerDataId] ~= nil then
            player:SetActiveCharge(transformCharge[playerDataId], ActiveSlot.SLOT_POCKET)
        elseif mechTransformStarted[playerDataId] then
            player:SetActiveCharge(0, ActiveSlot.SLOT_POCKET)
        end
        return
    end
    if  lastCoreCharge[playerDataId] == nil then
        lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
    end
    if lastCoreOverheat[playerDataId] == nil then
        lastCoreOverheat[playerDataId] = Character:GetMechaOverheat(player, playerDataId)
    end
    if  mechaCombatFrames[playerDataId] == nil then
        mechaCombatFrames[playerDataId] = 0
    end
    if miniLastDmgFrame[playerDataId] == nil then
        miniLastDmgFrame[playerDataId] = Game():GetFrameCount()
    end
    if lastChargePercentage[playerDataId] == nil then
        lastChargePercentage[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) / player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)
    end

    local data = player:GetData()
    local overclockedMod = 0
    local overclockedGainMod = 0
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.OVERCLOCKEDMODULE) >= 1 then
       overclockedMod = OVERCLOCKEDCHARGEDRAINMOD
       overclockedGainMod = OVERCLOCKEDCHARGEGAINMOD
    end

    --Character:HandleExternalChargeChanges(player, playerDataId)

    if player:GetPlayerType() == MechUtil.Players.MECHA and (Game():GetFrameCount() % CHARGEDRAINFRAMES == 0) and (MechUtil.Funcs:CurrentlyInCombat()) and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) > 0 then
        local overheat = Character:GetMechaOverheat(player, playerDataId)
        local chargePercentage = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) / player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)
        --Drain charge normally
        player:AddActiveCharge(math.floor(-(CHARGEDRAINRATE + overclockedMod) + (-overheat * OVERHEATCHARGEMOD)), ActiveSlot.SLOT_POCKET, false, false, false)
        mechaCombatFrames[playerDataId] = mechaCombatFrames[playerDataId] + 1
        if lastCoreOverheat[playerDataId] ~= overheat then
            player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
            player:EvaluateItems()
        end

        lastChargePercentage[playerDataId] = chargePercentage
        --Check for out of charge, die (not during transform tho)
        if player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) <= 0 and not mechTransformStarted[playerDataId] and not (data.Mechasaac_UsingPowerCore and coreHoldPercentage[playerDataId] > 0) --[[ and not Character:SpendSoulBatteryCharge(player)]] then
            Character:StartMechDeath(player)
        end
    elseif player:GetPlayerType() == MechUtil.Players.MINISAAC and (MechUtil.Funcs:CurrentlyInCombat()) then
        --Gain charge normally removed to add dealing dmg as alternative to stalling
        if (Game():GetFrameCount() - miniLastDmgFrame[playerDataId] < MINICHARGETIMEOUT) and (Game():GetFrameCount() % CHARGEGAINFRAMES == 0) then
            player:AddActiveCharge(CHARGEGAINRATE + overclockedGainMod, ActiveSlot.SLOT_POCKET, false, false, false)
        end        
    elseif player:GetPlayerType() == MechUtil.Players.MECHA and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) == 0 and not mechTransformStarted[playerDataId] and not (data.Mechasaac_UsingPowerCore and coreHoldPercentage[playerDataId] > 0) --[[ and not Character:SpendSoulBatteryCharge(player)]] then
        --Prevent locking up as mecha
        if not mechaDied[playerDataId] then
            Character:StartMechDeath(player)
        end
       
    end

    if player:GetPlayerType() == MechUtil.Players.MECHA and mechaDied[playerDataId] and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) > 0 then
        player:DischargeActiveItem(ActiveSlot.SLOT_POCKET)
    end

    lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
end

--Resets move speed penalty from low core health after room clear
function Character:UpdateSpeed(rng, spawnPos)
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if player:GetPlayerType() == MechUtil.Players.MECHA then
            player:AddCacheFlags(CacheFlag.CACHE_SPEED)
            player:EvaluateItems()
        end
    end
end

--Beeps as health depletes
function Character:LowCoreSoundWarning(player, playerDataId)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA or mechaDied[playerDataId] then
        return nil
    end
    local curFrame = Game():GetFrameCount()
    if mechLastBeepFrame[playerDataId] == nil then
        mechLastBeepFrame[playerDataId] = curFrame
    end
    local timeSinceBeep = curFrame - mechLastBeepFrame[playerDataId]
    if not sdHoldPercentage[playerDataId] then
        sdHoldPercentage[playerDataId] = 0
    end
        
    local percentCharge = sdHoldPercentage[playerDataId]

    if percentCharge > 25 then
        if timeSinceBeep > 5 then
            Character:DoBeep(player, playerDataId)
        end
    end
end

function Character:DoBeep(player, playerDataId)
    if MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.WARNINGBEEP) then
        SFXManager():Play(MechUtil.SFX.WARNBEEP, 5, 0, false, 1)
    end
    if MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.WARNINGFLASH) then
        player:SetColor(Color(1, .6, .05, 1), 5, 1, true, false)
    end
    mechLastBeepFrame[playerDataId] = Game():GetFrameCount()
end

function Character:CallReadySoundIndicator(player, playerDataId)
    if player:GetPlayerType() ~= MechUtil.Players.MINISAAC or (not MechUtil.Funcs:CurrentlyInCombat()) then
        return nil
    end
    if lastCallMechReady[playerDataId] == nil then
        lastCallMechReady[playerDataId] = false
    end
    local isReady = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMinUsableCharge(ActiveSlot.SLOT_POCKET)
    if isReady and not lastCallMechReady[playerDataId] then
        SFXManager():Play(SoundEffect.SOUND_ITEMRECHARGE)
    end
    lastCallMechReady[playerDataId] = isReady
end

function Character:PowerCoreSoundIndicator(player, playerDataId)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA then
        return nil
    end
    if lastCoreCharge[playerDataId] == nil then
        lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
    end
    if lastCoreReady[playerDataId] == nil then
        lastCoreReady[playerDataId] = false
    end
    local isReady = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMinUsableCharge(ActiveSlot.SLOT_POCKET)
    local recharged = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) > lastCoreCharge[playerDataId]
    if recharged and isReady and not lastCoreReady[playerDataId] then
        SFXManager():Play(SoundEffect.SOUND_ITEMRECHARGE)
    elseif recharged then
        SFXManager():Play(SoundEffect.SOUND_BEEP)
    end
    lastCoreReady[playerDataId] = isReady
end

--Determines level of overheat (Higher level = faster charge drain)
function Character:GetMechaOverheat(player, playerDataId)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA then
        return 0
    end
    if mechaCombatFrames[playerDataId] == nil then
        mechaCombatFrames[playerDataId] = 0
    end

    --Slower ramp at 4 dur mods
    if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DURABILITYMODULE) >= 4 then
        return mechaCombatFrames[playerDataId] // 600
    else 
        return mechaCombatFrames[playerDataId] // 300
    end
    return 5
end

--Mini and mech gain pocket charge when dealing dmg
function Character:AddChargeVamp(entity, amount, damageFlags, source, countdownframes)
    if entity:IsEnemy() == false then
        return nil
    end
    if entity.Type == EntityType.ENTITY_FIREPLACE then
        return nil
    end
    local player = MechUtil.Funcs:GetPlayerFromSource(source)
    if player == nil or (player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC) then
       return nil 
    end
    local chargeToAdd = 0
    local voltCollMult = 1 * player:GetCollectibleNum(CollectibleType.COLLECTIBLE_4_5_VOLT)
    
    local dmgDone = amount
    if entity.HitPoints < amount then
        dmgDone = entity.HitPoints
    end
   
   
    if player:GetPlayerType() == MechUtil.Players.MECHA then
        chargeToAdd = math.ceil(Character:GetChargeVampMult() * CHARGEDMGGAINRATEMECHA * dmgDone * voltCollMult)
    end
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        chargeToAdd = math.ceil(Character:GetChargeVampMult() * CHARGEDMGGAINRATEMINI * dmgDone * voltCollMult)
    end
    player:AddActiveCharge(math.floor(chargeToAdd), ActiveSlot.SLOT_POCKET, false, false, false)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)

end

function Character:RegisterMiniDmg(entity, amount, damageFlags, source, countdownframes)
    if entity:IsEnemy() == false then
        return nil
    end
    if entity.Type == EntityType.ENTITY_FIREPLACE then
        return nil
    end
    local player = MechUtil.Funcs:GetPlayerFromSource(source)
    if player == nil or (player:GetPlayerType() ~= MechUtil.Players.MINISAAC) then
        return nil 
    end
    Character:MiniDidDmg(player)
end

function Character:MiniDidDmg(player)
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        miniLastDmgFrame[playerDataId] = Game():GetFrameCount()
    end
end

--Get multiplier to charge vamp based on stage
function Character:GetChargeVampMult()
    local stage = Game():GetLevel():GetStage()
    
    if stage == LevelStage.STAGE_NULL then
        return 5
    end

    if stage == LevelStage.STAGE1_1 or stage == LevelStage.STAGE1_GREED then
        return 8
    end
    if stage == LevelStage.STAGE1_2 then
        return 7.5
    end
    if stage == LevelStage.STAGE2_1 or stage == LevelStage.STAGE2_GREED then
        return 7
    end
    if stage == LevelStage.STAGE2_2 then
        return 6.5
    end
    if stage == LevelStage.STAGE3_1 or stage == LevelStage.STAGE3_GREED then
        return 6
    end
    if stage == LevelStage.STAGE3_2 then
        return 5.5
    end
    if stage == LevelStage.STAGE4_1 or stage == LevelStage.STAGE4_GREED then
        return 4
    end
    if stage == LevelStage.STAGE4_2 then
        return 3.5
    end
    if stage == LevelStage.STAGE5 or stage == LevelStage.STAGE5_GREED then
        return 3
    end
    if stage == LevelStage.STAGE6 or stage == LevelStage.STAGE6_GREED then
        return 3
    end
    if stage == LevelStage.STAGE7 or stage == LevelStage.STAGE8 or stage == LevelStage.STAGE7_GREED then
        return 3
    end
    return 5
end

--ThrowableItemLogic by Aeronaut
function Character:ReturnPowerCoreWhenDamaged(entity, _, _, _, _)
    local player = entity:ToPlayer()
    if not player then return end
    
    if player:GetData().Mechasaac_UsingPowerCore then
        Character:ReturnCore(player)
    end
end

--ThrowableItemLogic by Aeronaut
function Character:ReturnPowerCoreOnNewRoom()
    for i = 0, Game():GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i)
        if player:GetData().Mechasaac_UsingPowerCore then
            Character:ReturnCore(player)
        end
    end
end

function Character:ReturnPowerCoreOnCallMaxed(player)
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        if player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMinUsableCharge(ActiveSlot.SLOT_POCKET) and player:GetData().Mechasaac_UsingPowerCore then
            Character:ReturnCore(player)
        end
    end
end

--Prevents collecting cards over the maximum limit
function Character:DropExcessModules(player)
    local total = 0
    for key, value in pairs(MechUtil.SpecialMechUpgrades) do
        total = total + player:GetCollectibleNum(key, true)
        while(total > MechUtil.Funcs:GetModuleCapacity(player, key)) do 
            --Drop oldest special mod
            local oldest = Character:GetOldestSpecialUpgrade(player)
            if oldest ~= nil then
                player:RemoveCollectible(oldest, true)
                if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
                    SFXManager():Play(SoundEffect.SOUND_BOSS2INTRO_ERRORBUZZ)
                    Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, oldest, Isaac.GetFreeNearPosition(player.Position, MechUtil.GRID_TILE_SIZE), Vector.Zero, nil)
                end
            end
            total = total - 1
        end
    end
    for key, value in pairs(MechUtil.CommonMechUpgrades) do
        if player:GetCollectibleNum(key, true) > MechUtil.Funcs:GetModuleCapacity(player, key) then
            player:RemoveCollectible(key, true)
            if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
                SFXManager():Play(SoundEffect.SOUND_BOSS2INTRO_ERRORBUZZ)
                Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, key, Isaac.GetFreeNearPosition(player.Position, MechUtil.GRID_TILE_SIZE), Vector.Zero, nil)
            end
        end
    end
end

--Prevents module pickup as non mech characters
function Character:PreventModulePickup(pickup, collider, low)

    local player = collider:ToPlayer()
    if not player then
        return
    end

    -- local pickup = collider:ToPickup()
    -- if not pickup then
    --     return
    -- end

    if pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE and MechUtil.MechUpgrades[pickup.SubType] then
        if player then
            if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
                return {Collide = true, SkipCollisionEffects = true}
            end

            if MechUtil.CommonMechUpgrades[pickup.SubType] then
                if player:GetCollectibleNum(pickup.SubType, true) >= MechUtil.Funcs:GetModuleCapacity(player, pickup.SubType) then
                    return {Collide = true, SkipCollisionEffects = true}
                end

            elseif MechUtil.SpecialMechUpgrades[pickup.SubType] then
                local total = 0
                for key, value in pairs(MechUtil.SpecialMechUpgrades) do
                    if player:GetCollectibleNum(key, true) > 0 and key ~= pickup.SubType then
                        return
                    end
                    total = total + player:GetCollectibleNum(key, true)
                end
                if total >= MechUtil.Funcs:GetModuleCapacity(player, pickup.SubType) then
                    return {Collide = true, SkipCollisionEffects = true}
                end
            end
        end
    end

end

function Character:GetOldestSpecialUpgrade(player)
    local historyItems = player:GetHistory():GetCollectiblesHistory()
    local oldestID = nil
    local oldestTime = nil
    for _, value in pairs(historyItems) do
        if MechUtil.SpecialMechUpgrades[value:GetItemID()] == true then
            if oldestID == nil then           
            oldestID = value:GetItemID()
            oldestTime = value:GetTime()
            elseif oldestTime > value:GetTime() then
                oldestID = value:GetItemID()
                oldestTime = value:GetTime()
            end
        end
    end
    return oldestID
end

function Character:CheckSpawnMissileOnDmg(entity, amount, damageFlags, source, countdownframes)
    --Checks if homing missile should spawn on hit
    if not entity:IsVulnerableEnemy() or source == nil or source.Entity == nil or source.Entity:ToFamiliar() ~= nil or damageFlags & DamageFlag.DAMAGE_CLONES == DamageFlag.DAMAGE_CLONES then
        return nil
    end
    if source.Type == EntityType.ENTITY_EFFECT and source.Variant == MechUtil.EffectVariants.IMPLOSION_BLACK_HOLE then
        return nil
    end
    local player = source.Entity:ToPlayer()
    if player == nil then
        local sourceEntity = source.Entity.SpawnerEntity
        if sourceEntity ~= nil then
            player = sourceEntity:ToPlayer()
            if player == nil then
                return nil
            end
        else
            return nil
        end

        if source.Entity:ToFamiliar() ~= nil then
           return nil
        end
    end

    --bombs cant spawn more bombs
    if source.Entity:ToBomb() ~= nil or (source.Entity.SpawnerEntity ~= nil and source.Entity.SpawnerEntity:ToBomb() ~= nil) then
        return nil
    end

    --Try to make is so only big lasers directly from player trigger bombs
    if damageFlags & DamageFlag.DAMAGE_LASER == DamageFlag.DAMAGE_LASER then
        return nil
    end

    Character:MissileSpawnCheck(player, entity)
end

--Make sure only lasers directly from player spawn lasers to prevent brimstone bomb/other shenanegains
function Character:CheckSpawnMissileFromLaser(laser, collider)
    if not collider:IsVulnerableEnemy() then
        return nil
    end

    if not laser.SpawnerEntity then
        return nil
    end

    local player = laser.SpawnerEntity:ToPlayer()
    if not player or player:GetPlayerType() ~= MechUtil.Players.MECHA then
        return nil
    end

    if laser.Parent == nil or GetPtrHash(laser.Parent) ~= GetPtrHash(player) then
        return nil
    end

    Character:MissileSpawnCheck(player, collider)
end

function Character:MissileSpawnCheck(player, entity)
    if player == nil or player:GetPlayerType() ~= MechUtil.Players.MECHA  then
        return nil
    end

    local playerDataId = MechUtil.Funcs:GetPlayerID(player)

    local numModules = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MISSILEMODULE)
    local oldDataCount = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.OLDDATA)
    local implosionCount = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.IMPLOSIONMODULE)

    local hasSpecialEffect = (oldDataCount > 0 or implosionCount > 0)


    if checkMissileThisFrame[playerDataId] == true then
        return nil
    end
    
    --Had to add this flag or sad bombs/bomber boy boms/bomb items in general wouldnt stop spawning missiles
    checkMissileThisFrame[MechUtil.Funcs:GetPlayerID(player)] = true
   
    --Spawn the missile
    if (numModules > 0 or hasSpecialEffect or MechUtil.Funcs:HasBirthcake(player)) and player:GetCollectibleRNG(MechUtil.Items.MISSILEMODULE):RandomFloat() <= Character:GetMissileChance(player) then
        local missile = Isaac.Spawn(EntityType.ENTITY_BOMB, MechUtil.EntityVariants.MECHA_MISSILE, BombSubType.BOMB_NORMAL, player.Position, Vector.Zero, player)

        local missileType = MechUtil.Funcs:Clamp(numModules - 1, -1, 3)
        local bomb = missile:ToBomb()
        --Set some missile data
        lastMissileFiredFrame[playerDataId] = Game():GetFrameCount()
        
        local missileData = missile:GetData()
        missileData.Mechasaac_MechMissileLevel = missileType
        missileData.Mechasaac_MechaMissileTarget = entity
        local missileToEntityVect = (entity.Position - missile.Position):Normalized()
        missileToEntityVect = missileToEntityVect:Rotated((player:GetCollectibleRNG(MechUtil.Items.MISSILEMODULE):RandomFloat() * 90) + 135)
        missile.Velocity = missileToEntityVect * 15

        --Old data effect
        if oldDataCount > 0 then
            local glitchChance = oldDataCount * .15
            if player:GetCollectibleRNG(MechUtil.Items.MISSILEMODULE):RandomFloat() <= glitchChance then
                missileData.Mechasaac_MechaMissileGlitched = true
            end
        end

        --Implosion Effect
        if implosionCount > 0 then
            missileData.Mechasaac_MechaMissileImplosionLvl = implosionCount
        end
        
        MechMissile:InitPlayerLvl(bomb, player, missileType)
        Isaac.RunCallback(MechUtil.Callbacks.POST_MECH_MISSILE, player, missile)

    end
end

function Character:GetMissileChance(player)
    local baseChance = 0
    local luckChance = math.max(0, math.min(player.Luck, 20)) * .005
    local numModules = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.MISSILEMODULE)
    if numModules <= 0 then
        baseChance = .05
    elseif numModules == 1 then
        baseChance = .1
    elseif numModules == 2 then
        baseChance = .125
    elseif numModules == 3 then
        baseChance = .15
    elseif numModules >= 4 then
        baseChance = .175
    end
    --Chance decays immediately after firing missile
    local DECAY_DURATION = 60
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if lastMissileFiredFrame[playerDataId] == nil then
        lastMissileFiredFrame[playerDataId] = Game():GetFrameCount()
    end

    local timeSinceFire = Game():GetFrameCount() - lastMissileFiredFrame[playerDataId]
    local decayMult = MechUtil.Funcs:Clamp((timeSinceFire / DECAY_DURATION), 0, 1)
    local finalChance = (baseChance + luckChance) * decayMult
    return finalChance
end

function Character:ChargeCallOnKill(npc)
    if npc:IsEnemy() == false then
        return nil
    end
    if npc.Type == EntityType.ENTITY_FIREPLACE then
        return nil
    end

    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if player:GetPlayerType() == MechUtil.Players.MINISAAC then
            player:AddActiveCharge(CHARGEONKILLMINI, ActiveSlot.SLOT_POCKET, false, false, false)
            local playerDataId = MechUtil.Funcs:GetPlayerID(player)
            lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
        end
    end
end

function Character:CheckGreedModuleDrop(npc)
    if npc:IsEnemy() == false then
        return nil
    end
    if npc.Type == EntityType.ENTITY_FIREPLACE or npc.Type == MechUtil.EntityTypes.DECREPIT_MECH then
        return nil
    end
    --check if killed by mecha
    -- local player = MechUtil.Funcs:GetPlayerFromSource(source)
    -- if player == nil or player:GetPlayerType() ~= MechUtil.Players.MECHA then
    --     return nil
    -- end
    local moduleCount = MechUtil.Funcs:GetMaxModuleLevelValueAnyone(MechUtil.Items.GREEDMODULE, true)
    if moduleCount >= 1 or (MechUtil.Funcs:AnyMechHasBirthcake(true)) then

        --Do the check
        if moduleCount >= 0 then
            local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.GREEDMODULE)
            local outcome = rng:RandomFloat()
            local outcomeMultiplier = 1
            local willSpawnBattery = false
            local willSpawnBigBattery = false
           
            if npc.SpawnerEntity ~= nil then
                outcomeMultiplier = outcomeMultiplier * 2
            end
            if npc:ToNPC() ~= nil and npc:ToNPC():IsBoss() then
                outcomeMultiplier = outcomeMultiplier / 2
            end

            outcome = outcome * outcomeMultiplier
            if moduleCount <= 0 then
                if outcome <= .025 then
                    willSpawnBattery = true
                end
            elseif moduleCount <= 1 then
                if outcome <= .05 then
                    willSpawnBattery = true
                end
            elseif moduleCount == 2 then
                if outcome <= .1 then
                    willSpawnBattery = true
                end
            elseif moduleCount == 3 then 
                if outcome <= .15 then
                    willSpawnBattery = true
                end
            elseif moduleCount >= 4 then
                if outcome <= .05 then
                    willSpawnBigBattery = true
                elseif outcome <= .2 then
                    willSpawnBattery = true
                end
            end

            if willSpawnBigBattery then
                local battery = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_LIL_BATTERY, BatterySubType.BATTERY_NORMAL, npc.Position, rng:RandomVector() * 1.5, nil)
                local pickup = battery:ToPickup()
                pickup:AppearFast()
                pickup.Timeout = 90
            elseif willSpawnBattery then
                local battery = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_LIL_BATTERY, BatterySubType.BATTERY_MICRO, npc.Position, rng:RandomVector() * 1.5, nil)
                local pickup = battery:ToPickup()
                pickup:AppearFast()
                pickup.Timeout = 90
            end

        end

    end

end

function Character:GetSupportDrone(player)
    local familiars = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.MECHA_DRONE, -1, false, false)
    for _, entity in ipairs(familiars) do
        local familiar = entity:ToFamiliar()
        if familiar.Variant == MechUtil.FamiliarVariants.MECHA_DRONE and GetPtrHash(familiar.Player) == GetPtrHash(player) then
            return familiar
        end
    end
    return nil
end

function Character:DiceModuleEffect(pickup)
    if not pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE then
        return nil
    end
    local data = pickup:GetData()
    if data.Mechasaac_DiceOptions then
        return nil
    end
    local rng = RNG()
    rng:SetSeed(pickup.InitSeed)
    local picker = WeightedOutcomePicker()
    picker:AddOutcomeWeight(0, 1)
    picker:AddOutcomeWeight(1, 1)
    picker:AddOutcomeWeight(2, 1)
    picker:AddOutcomeWeight(3, 1)
    picker:AddOutcomeWeight(4, 1)
    picker:AddOutcomeWeight(5, 1)
    picker:AddOutcomeWeight(6, 1)
    picker:AddOutcomeWeight(7, 1)
    local counter = 0
    local modCount = 0
    --Find player with most dice mods
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        modCount = modCount + MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DICEMODULE)
    end
    while counter < modCount and picker:GetNumOutcomes() > 0 do
        counter = counter + 1
        local outcome = picker:PickOutcome(rng)
        local modOption = CollectibleType.COLLECTIBLE_NULL
        if outcome == 0  then
            modOption = MechUtil.Items.LASERMODULE
            picker:RemoveOutcome(0)
        elseif outcome == 1 then
            modOption = MechUtil.Items.MISSILEMODULE
            picker:RemoveOutcome(1)
        elseif outcome == 2 then
            modOption = MechUtil.Items.HARPOONMODULE
            picker:RemoveOutcome(2)
        elseif outcome == 3 then
            modOption = MechUtil.Items.DRONEMODULE
            picker:RemoveOutcome(3)
        elseif outcome == 4 then
            modOption = MechUtil.Items.GREEDMODULE
            picker:RemoveOutcome(4)
        elseif outcome == 5 then
            modOption = MechUtil.Items.DURABILITYMODULE
            picker:RemoveOutcome(5)
        elseif outcome == 6 then
            modOption = MechUtil.Items.CHAINSAWMODULE
            picker:RemoveOutcome(6)
        elseif outcome == 7 then
            modOption = MechUtil.Items.DEFENSEMODULE
            picker:RemoveOutcome(7)
        end
        local added = pickup:AddCollectibleCycle(modOption)
    end
    data.Mechasaac_DiceOptions = true
end

function Character:BirthrightSpawnModule(type, charge, firstTime, slot, varData, player)
    if type == CollectibleType.COLLECTIBLE_BIRTHRIGHT and (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) then
        --spawn module rotating between all normal modules
        local pedestal = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, MechUtil.Items.LASERMODULE, Isaac.GetFreeNearPosition(player.Position, MechUtil.GRID_TILE_SIZE), Vector.Zero, nil)
        local pickup = pedestal:ToPickup()
        for key, value in pairs(MechUtil.CommonMechUpgrades) do
            if key ~= MechUtil.Items.LASERMODULE then
                pickup:AddCollectibleCycle(key)
            end
        end
    end
end

function Character:ConvertBlankModules(type, charge, firstTime, slot, varData, player)
    if type == MechUtil.Items.BLANKMODULE and (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) then
        local blankCap = MechUtil.Funcs:GetModuleCapacity(player, MechUtil.Items.BLANKMODULE)
        if player:GetCollectibleNum(MechUtil.Items.BLANKMODULE, true) >= blankCap then
            for i = 1, blankCap, 1 do
                player:RemoveCollectible(MechUtil.Items.BLANKMODULE, true)
            end

            local potentialRewards = {}

            for key, value in pairs(MechUtil.CommonMechUpgrades) do
                local numOwned = player:GetCollectibleNum(key, true)
                if numOwned < MechUtil.Funcs:GetModuleCapacity(player, key) then
                    table.insert(potentialRewards, key)
                end
            end


            if #potentialRewards > 0 then
               
            else
                potentialRewards = {}

                for key, value in pairs(MechUtil.SpecialMechUpgrades) do
                    local numOwned = player:GetCollectibleNum(key, true)
                    if numOwned < MechUtil.Funcs:GetModuleCapacity(player, key) then
                        table.insert(potentialRewards, key)
                    end
                end
            end
            local outcome = player:GetCollectibleRNG(MechUtil.Items.BLANKMODULE):RandomInt(#potentialRewards) + 1
            player:AddCollectible(potentialRewards[outcome])
            player:AnimateCollectible(potentialRewards[outcome])
            SFXManager():Play(SoundEffect.SOUND_POWERUP1)
        end
    end
end

function Character:NoAbaddonDeath(type, charge, firstTime, slot, varData, player)
    if type == CollectibleType.COLLECTIBLE_ABADDON and (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC)  then
        player:AddMaxHearts(2)
        player:AddHearts(2)
    end
end

function Character:NoEsauJrDeath(player)
    local runData = MechUtil.Funcs:GetRunSaveData(player)
    if runData.EsauJrSaved then
        return
    end

    if player:GetEffects():HasNullEffect(NullItemID.ID_ESAU_JR) then
        player:AddMaxHearts(2)
        player:AddHearts(2)
        runData.EsauJrSaved = true
    end
end

function Character:NoDeathOnRevive(player)
    if (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) and player:GetMaxHearts() <= 0 then
        player:AddMaxHearts(2)
        player:AddHearts(1)
    end
end

function Character:NoCollideOnTransform(player, collider, low)
    if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
        local sprite = player:GetSprite()
        if sprite:IsPlaying("MechDeath") or sprite:IsPlaying("JumpMech") or sprite:IsPlaying("MechReturn") or sprite:IsPlaying("CallMech") then
            return true
        end
    end
end

function Character:GenerateErrorModuleTables(force)

    --Fix notif not working first room of level
    -- if(Game():GetLevel():GetStartingRoomIndex() == Game():GetLevel():GetCurrentRoomIndex() and Game():GetRoom():IsFirstVisit() and Game():GetRoom():GetFrameCount() < 3) then
    --     Isaac.CreateTimer(function() 
    --         Character:GenerateErrorModuleTables(force)
    --      end, 5, 1, false)
    --     return
    -- end

    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        Character:GenerateErrorModuleTable(player, playerDataId, force)
    end
end

function Character:GenerateErrorModuleTable(player, playerDataId, force)
    local playerDataId = playerDataId or MechUtil.Funcs:GetPlayerID(player)
    local modCount = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.ERRORMODULE)
    if modCount <= 0 then
        return
    end
    local rng = RNG()
    rng:SetSeed(Game():GetLevel():GetCurrentRoomDesc().SpawnSeed,MechUtil.RECOMMENDED_SHIFT_IDX)
    if MechUtil.errorModEffects[playerDataId] ~= nil and MechUtil.errorModEffects[playerDataId] ~= {} and not force then
        return
    end
    MechUtil.errorModEffects[playerDataId] = {}
    for i = 1,modCount do

        --Show module transformation effect
        local notifGfx = {}

        local picker = WeightedOutcomePicker()

        for index, value in ipairs(MechUtil.ErrorModOptions) do
            picker:AddOutcomeWeight(index, 1)
        end
        
        local counter = 0
        while counter < 2 and picker:GetNumOutcomes() > 0 do
            counter = counter + 1
            local outcome = picker:PickOutcome(rng)
            local modOption = CollectibleType.COLLECTIBLE_NULL
            
            modOption = MechUtil.ErrorModOptions[outcome]
            picker:RemoveOutcome(outcome)

            
            if MechUtil.errorModEffects[playerDataId][modOption] == nil then
                MechUtil.errorModEffects[playerDataId][modOption] = 1
            else
                MechUtil.errorModEffects[playerDataId][modOption] = MechUtil.errorModEffects[playerDataId][modOption] + 1
            end
            notifGfx[counter] = Isaac.GetItemConfig():GetCollectible(modOption).GfxFileName
        end

        Isaac.CreateTimer(function()
            local notif = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MODNOTIF, MechUtil.ModNotifTypes.ERROR, player.Position + Vector(0, -50 + (-20 * i)), Vector.Zero, player)
            notif.Parent = player
            for j = 1, 2, 1 do
                notif:GetSprite():ReplaceSpritesheet(j-1, notifGfx[j], true)
            end
        end, 1, 1, true)
        
    end
    player:AddCacheFlags(CacheFlag.CACHE_FAMILIARS)
    Character:OverClockedCheckStats(player)
end

function Character:GetAnimNameFromDurabilityStatus(status)
    if status == -1 then
        return "Remote"
    end
    status = math.min(5,math.max(0, status))
    return "Level"..status
end

function Character:RenderNormalBattery(offset, heartSprite, position, unknown, player, pIndex)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return nil
    end
    --Instantiate Sprites
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if nbContainerSprite[playerDataId] == nil then
        nbContainerSprite[playerDataId] = Sprite()
        nbContainerSprite[playerDataId]:Load(MechUtil.AnmPaths.SOULBATTERYCONTAINER, true)
        nbContainerSprite[playerDataId]:Play("Level1", true)
        nbChargeSprite[playerDataId] = Sprite()
        nbChargeSprite[playerDataId]:Load(MechUtil.AnmPaths.SOULBATTERYCONTAINERCHARGE, true)
        nbChargeSprite[playerDataId]:Play("Level1", true)
    end
    --Set correct animations
    local durabilityLevel = MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.DURABILITYMODULE) + 1
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        durabilityLevel = -1
    end
    local animName = Character:GetAnimNameFromDurabilityStatus(durabilityLevel)
    nbContainerSprite[playerDataId]:Play(animName, true)
    nbChargeSprite[playerDataId]:Play(animName, true)
   --Set Color
    if tabPressed and nbContainerSprite[playerDataId].Color.A - NORMALCOLOR.A < .05 then
        nbContainerSprite[playerDataId].Color = TRANSPARENTCOLOR
        nbChargeSprite[playerDataId].Color = TRANSPARENTCOLOR
    elseif not tabPressed and nbContainerSprite[playerDataId].Color.A - TRANSPARENTCOLOR.A < .05 then
        nbContainerSprite[playerDataId].Color = NORMALCOLOR
        nbChargeSprite[playerDataId].Color = NORMALCOLOR
    end 
    --Render sprites
    local containerOffset = Vector.Zero
    if pIndex == 1 then
        containerOffset = position + nbContainerP1Offset
    else 
        containerOffset = position + nbContainerPXOffset
    end
    nbContainerSprite[playerDataId]:Render(containerOffset)
    --Display charge bars according to charge amount
    local chargeAmount = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
    nbChargeSprite[playerDataId]:SetFrame(chargeAmount)
    nbChargeSprite[playerDataId]:Render(containerOffset)
end

function Character:InitSoulBattery(player)
    local runData = MechUtil.Funcs:GetRunSaveData(player)

    if not runData.sbContents then
        runData.sbContents = {}

        for i=1,SBPIPLIMIT do
            if not runData.sbContents[i] then
                runData.sbContents[i] = SOULPIP.NONE
            end
        end
    end
end

function Character:IsSoulBatteryInit(player)
    local runData = MechUtil.Funcs:GetRunSaveData(player)
    return runData.sbContents ~= nil
end

function Character:RenderSoulBattery(offset, heartSprite, position, unknown, player, pIndex)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return nil
    end
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if not SaveManager.IsLoaded() then
        return nil
    end
    local runData = MechUtil.Funcs:GetRunSaveData(player)
    if sbContainerSprite[playerDataId] == nil then
        sbContainerSprite[playerDataId] = Sprite()
        sbContainerSprite[playerDataId]:Load(MechUtil.AnmPaths.SOULBATTERYCONTAINER, true)
        sbContainerSprite[playerDataId]:Play("ContainerOn", true)
        sbPipSprites[playerDataId] = {}
        for i=1,SBPIPLIMIT do
            sbPipSprites[playerDataId][i] = Sprite()
            sbPipSprites[playerDataId][i]:Load(MechUtil.AnmPaths.SOULBATTERYPIPS, true)
            sbPipSprites[playerDataId][i]:Play("Hidden", true)
        end
    end
    --Set correct animations
    Character:InitSoulBattery(player)

    for i=1,SBPIPLIMIT do
        if not runData.sbContents[i] then
            runData.sbContents[i] = SOULPIP.NONE
            sbPipSprites[playerDataId][i]:Play("Hidden", true)
        elseif runData.sbContents[i] == SOULPIP.NONE then
            if sbPipSprites[playerDataId][i]:GetAnimation() ~= "Hidden" then
                sbPipSprites[playerDataId][i]:Play("Hidden", true)
            end
        elseif runData.sbContents[i] == SOULPIP.SOUL then
            if sbPipSprites[playerDataId][i]:GetAnimation() ~= "Soul Pip" then
                sbPipSprites[playerDataId][i]:Play("Soul Pip", true)
            end
        elseif runData.sbContents[i] == SOULPIP.IMMORAL then
            if sbPipSprites[playerDataId][i]:GetAnimation() ~= "Immoral Pip" then
                sbPipSprites[playerDataId][i]:Play("Immoral Pip", true)
            end
        elseif runData.sbContents[i] == SOULPIP.BLACK then
            if sbPipSprites[playerDataId][i]:GetAnimation() ~= "Black Pip" then
                sbPipSprites[playerDataId][i]:Play("Black Pip", true)
            end
        elseif runData.sbContents[i] == SOULPIP.ROTTEN then
            if sbPipSprites[playerDataId][i]:GetAnimation() ~= "Rotten Pip" then
                sbPipSprites[playerDataId][i]:Play("Rotten Pip", true)
            end
        elseif runData.sbContents[i] == SOULPIP.BLOOD then
            if sbPipSprites[playerDataId][i]:GetAnimation() ~= "Blood Pip" then
                sbPipSprites[playerDataId][i]:Play("Blood Pip", true)
            end
        end
    end

    if sbContainerSprite[playerDataId]:GetAnimation() == "ContainerOn" and runData.sbContents[1] == SOULPIP.NONE then
        sbContainerSprite[playerDataId]:Play("ContainerOff", true)
    elseif sbContainerSprite[playerDataId]:GetAnimation() == "ContainerOff" and runData.sbContents[1] ~= SOULPIP.NONE then
        sbContainerSprite[playerDataId]:Play("ContainerOn", true)
    elseif sbContainerSprite[playerDataId]:IsFinished("NoChargeShake") then
        sbContainerSprite[playerDataId]:Play("ContainerOff", true)
    elseif sbContainerSprite[playerDataId]:IsFinished("ChargeGainFlash") then
        sbContainerSprite[playerDataId]:Play("ContainerOn", true)
    end

    --Set Color
    if tabPressed and sbContainerSprite[playerDataId].Color.A - NORMALCOLOR.A < .05 then
        sbContainerSprite[playerDataId].Color = TRANSPARENTCOLOR
        for i=1,SBPIPLIMIT do
            sbPipSprites[playerDataId][i].Color = TRANSPARENTCOLOR
        end
    elseif not tabPressed and sbContainerSprite[playerDataId].Color.A - TRANSPARENTCOLOR.A < .05 then
        sbContainerSprite[playerDataId].Color = NORMALCOLOR
        for i=1,SBPIPLIMIT do
            sbPipSprites[playerDataId][i].Color = NORMALCOLOR
        end
    end 



    --Render sprites
    local containerOffset = Vector.Zero
    if pIndex == 1 then
        containerOffset = position + sbContainerP1Offset
    else 
        containerOffset = position + sbContainerPXOffset
    end
    sbContainerSprite[playerDataId]:Render(containerOffset)
    sbContainerSprite[playerDataId]:Update()

    for i=1,SBPIPLIMIT do
        local pipOffset = containerOffset + sbPipRootOffset + (sbPipIndexOffset * (i - 1))
        sbPipSprites[playerDataId][i]:Render(pipOffset)
        sbPipSprites[playerDataId][i]:Update()
    end
end

--I hate bulbs so much 
function Character:DisableBulbNearMechTransform(npc) 
    --Bulb variant equals 5
    if npc.Variant == 5 then
        local nearbyPlayers = Isaac.FindInRadius(npc.Position, 100, EntityPartition.PLAYER)
        for k, v in pairs(nearbyPlayers) do
            local player = v:ToPlayer()
            local playerDataId = MechUtil.Funcs:GetPlayerID(player)
            if mechTransformStarted[playerDataId] or Character:PlayingDeathAnim(player) then
                local dirToPlayer = (npc.Position - player.Position):Normalized()
                npc.Velocity = dirToPlayer * npc.Velocity:Length()
                return true --ignore AI
            end
        end
    end
end

function Character:SoulBatteryChargeGainVisuals(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)

    if sbContainerSprite[playerDataId] then
        sbContainerSprite[playerDataId]:Play("ChargeGainFlash", true)
    end
    
end

function Character:AddSoulCharge(player, amount)
    local runData = MechUtil.Funcs:GetRunSaveData(player)

    if amount == 0 then
        return 0
    end
    
    Character:InitSoulBattery(player)

    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                runData.sbContents[j] = SOULPIP.SOUL
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end
    local left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.BLOOD then
                runData.sbContents[j] = SOULPIP.SOUL
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end

    if added >= 1 then
        Character:SoulBatteryChargeGainVisuals(player)
    end
    
    return added
end

function Character:CanAddSoulCharge(player, amount)
    if amount == nil then
        amount = 1
    end

    Character:InitSoulBattery(player)

    local runData = MechUtil.Funcs:GetRunSaveData(player)
    if amount == 0 then
        return 0
    end
    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end
    local left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.BLOOD then
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end
    return added == amount
end

function Character:AddBlackCharge(player, amount)
    local runData = MechUtil.Funcs:GetRunSaveData(player)
    if amount == 0 then
        return 0
    end

    Character:InitSoulBattery(player)

    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                runData.sbContents[j] = SOULPIP.BLACK
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end
    local left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.BLOOD then
                runData.sbContents[j] = SOULPIP.BLACK
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end
    left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.SOUL or runData.sbContents[j] == SOULPIP.IMMORAL then
                runData.sbContents[j] = SOULPIP.BLACK
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end

    if added >= 1 then
        Character:SoulBatteryChargeGainVisuals(player)
    end

    return added
end

function Character:CanAddBlackCharge(player, amount)
    if amount == nil then
        amount = 1
    end
    local runData = MechUtil.Funcs:GetRunSaveData(player)
    if amount == 0 then
        return 0
    end

    Character:InitSoulBattery(player)

    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end
    local left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.BLOOD then
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end
    left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.SOUL or runData.sbContents[j] == SOULPIP.IMMORAL then
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end
    return added == amount
end

function Character:AddImmoralCharge(player, amount)
    local runData = MechUtil.Funcs:GetRunSaveData(player)
    if amount == 0 then
        return 0
    end

    Character:InitSoulBattery(player)

    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                runData.sbContents[j] = SOULPIP.IMMORAL
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end
    local left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.BLOOD then
                runData.sbContents[j] = SOULPIP.IMMORAL
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end
    left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.SOUL then
                runData.sbContents[j] = SOULPIP.IMMORAL
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end

    if added >= 1 then
        Character:SoulBatteryChargeGainVisuals(player)
    end

    return added
end

function Character:CanAddImmoralCharge(player, amount)
    if amount == nil then
        amount = 1
    end
    local runData = MechUtil.Funcs:GetRunSaveData(player)
    if amount == 0 then
        return 0
    end

    Character:InitSoulBattery(player)

    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end
    local left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.BLOOD then
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end
    left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.SOUL then
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end
    return added == amount
end

function Character:AddBloodCharge(player, amount)
    local runData = MechUtil.Funcs:GetRunSaveData(player)

    if amount == 0 then
        return 0
    end
    
    Character:InitSoulBattery(player)

    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                runData.sbContents[j] = SOULPIP.BLOOD
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end

    if added >= 1 then
        Character:SoulBatteryChargeGainVisuals(player)
    end

    return added
end

function Character:CanAddBloodCharge(player, amount)
    if amount == nil then
        amount = 1
    end
    local runData = MechUtil.Funcs:GetRunSaveData(player)
    if amount == 0 then
        return 0
    end
    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end
    return added == amount
end

function Character:AddRottenCharge(player, amount)
    local runData = MechUtil.Funcs:GetRunSaveData(player)

    if amount == 0 then
        return 0
    end
    
    Character:InitSoulBattery(player)

    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                runData.sbContents[j] = SOULPIP.ROTTEN
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end

    local left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.BLOOD then
                runData.sbContents[j] = SOULPIP.ROTTEN
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end

    if added >= 1 then
        Character:SoulBatteryChargeGainVisuals(player)
    end

    return added
end

function Character:CanAddRottenCharge(player, amount)
    local runData = MechUtil.Funcs:GetRunSaveData(player)

    if amount == 0 then
        return 0
    end
    
    Character:InitSoulBattery(player)

    local added = 0
    for i = 1,amount do
        local swapped = false
        local j = 1
        while j <= SBPIPLIMIT and not swapped do
            if runData.sbContents[j] == SOULPIP.NONE then
                added = added + 1
                swapped = true
            end
            j = j + 1
        end
    end

    local left = amount - added
    for i = 1,left do
        local swapped = false
        local j = SBPIPLIMIT
        while j >= 1 and not swapped do
            if runData.sbContents[j] == SOULPIP.BLOOD then
                added = added + 1
                swapped = true
            end
            j = j - 1
        end
    end

    return added == amount
end

function Character:HandleHeartPickup(pickup, collider, low)
    local player = collider:ToPlayer()
    if not player then
        return nil
    end

    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return nil
    end

    if pickup.SubType == HeartSubType.HEART_ETERNAL or pickup.SubType == HeartSubType.HEART_GOLDEN or pickup.SubType == HeartSubType.HEART_ROTTEN then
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
    --Allow black to go thru for battery conversion
    if pickup.SubType == HeartSubType.HEART_BLACK then
        --[[
        if not MechUtil.Funcs:IsAllOnes(numBlack, ((numSoul + 1) // 2)) then
            return nil
        end
        ]]
        if Character:CanAddBlackCharge(player) == false then
            return false
        end
        return nil
    end


    if pickup.SubType == HeartSubType.HEART_SOUL or pickup.SubType == HeartSubType.HEART_HALF_SOUL then
        if Character:CanAddSoulCharge(player) == false then
            return false   
        end
        return nil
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

function Character:HandleImmoralHeartPickup(pickup, collider, low)
    local player = collider:ToPlayer()
    if not player then
        return nil
    end

    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return nil
    end

    if Character:CanAddImmoralCharge(player) == false then
        return false
    end
    return nil

end


function Character:LimitHealth(player)
    --Limit max amount of hearts based on MAX_HEALTH
    if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
        local remainingFreeHealth = MAX_HEALTH
        --Brokenhearts have highest prio
        local numBroken = player:GetBrokenHearts() * 2
        if  numBroken > remainingFreeHealth then
            local diff = numBroken - remainingFreeHealth
            player:AddBrokenHearts(-diff // 2)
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
            local blackHearts = MechUtil.Funcs:toBits(player:GetBlackHearts(),((numSoul + 1) // 2))
            local diff = numSoul - remainingFreeHealth
            player:AddSoulHearts(-diff)
            numSoul = numSoul - diff
            --Add excess soul as soul battery charge
            for i = 1,diff do
                local isBlack = blackHearts[#blackHearts - (i - 1)] == 1
                if isBlack then
                    Character:AddBlackCharge(player, 1)
                else
                    Character:AddSoulCharge(player, 1)
                end
            end
        end
        remainingFreeHealth = remainingFreeHealth - numSoul
        --dunno how to handle customehealthAPI health rip
    end
end

function Character:ConvertSoulToBattery(player)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return nil
    end
        
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    local numSoul = player:GetSoulHearts()
    if  numSoul > 0 then
        local numBlack = MechUtil.Funcs:GetBlackHearts(player)
        player:AddSoulHearts(-numSoul)
        --Add excess soul as soul battery charge
        for i = 1,numBlack do
            Character:AddBlackCharge(player, 1)
            numSoul = numSoul - 1
        end
        for i = 1,numSoul do
            Character:AddSoulCharge(player, 1)
        end
    end
end

function Character:SpendSoulBatteryCharge(player, amount)
    if amount == nil then
        amount = 1
    end
    --Get latest charge
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    local runData = SaveManager.GetRunSave(player)
    if not runData then
        runData = {}
        runData.sbContents = {}
        runData.sbContents = {}
    end
    local latestCharge = SOULPIP.NONE
    local counter = #runData.sbContents
    local index = counter
    while latestCharge == SOULPIP.NONE and counter > 0 do
        latestCharge = runData.sbContents[counter]
        index = counter
        counter = counter - 1
    end
    local amountUsed = 0
    local chargeMaxed = false
    local pipUsed = false
    local blackPipUsed = false
    local immoralPipUsed = false
    local bloodPipUsed = false

    local chargeToAdd = SOULPIPCHARGEAMOUNTMECHA
    if player:GetPlayerType() == MechUtil.Players.MINISAAC then
        chargeToAdd = SOULPIPCHARGEAMOUNTMINI
    end
    if player:HasCollectible(CollectibleType.COLLECTIBLE_CAR_BATTERY) then
        chargeToAdd = chargeToAdd * 2
    end
    while amountUsed < amount and index > 0 and chargeMaxed == false do
        --Activate pip effect

        if latestCharge == SOULPIP.NONE then

            --Sharp plug effect
            if index == 1 and player:HasCollectible(CollectibleType.COLLECTIBLE_SHARP_PLUG) then
                local totalHearts = player:GetHearts() + player:GetRottenHearts() + player:GetBoneHearts()
                if totalHearts > 1 then
                    local added = player:AddActiveCharge(chargeToAdd, ActiveSlot.SLOT_POCKET)
                    if added > 0 then
                        pipUsed = true
                        bloodPipUsed = true
                        runData.sbContents[index] = SOULPIP.NONE
                        amountUsed = amountUsed + 1
                        --Don't Do battery overchange with mini
                         if (player:GetPlayerType() == MechUtil.Players.MINISAAC and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)) then
                            chargeMaxed = true
                        end

                        --Deal dmg
                        player:TakeDamage(1, MechUtil.SharpPlugDmgFlags, EntityRef(player), 0)
                    else
                        chargeMaxed = true
                    end
                end
            end
        elseif latestCharge == SOULPIP.BLOOD then
            local added = player:AddActiveCharge(chargeToAdd, ActiveSlot.SLOT_POCKET)
            if added > 0 then
                pipUsed = true
                bloodPipUsed = true
                runData.sbContents[index] = SOULPIP.NONE
                amountUsed = amountUsed + 1
                --Don't Do battery overchange with mini
                 if (player:GetPlayerType() == MechUtil.Players.MINISAAC and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)) then
                    chargeMaxed = true
                end
            else
                chargeMaxed = true
            end
        elseif latestCharge == SOULPIP.ROTTEN then
            local added = player:AddActiveCharge(chargeToAdd, ActiveSlot.SLOT_POCKET)
            if added > 0 then
                pipUsed = true
                bloodPipUsed = true
                runData.sbContents[index] = SOULPIP.NONE
                amountUsed = amountUsed + 1
                player:AddBlueFlies(3, player.Position, nil)
                --Don't Do battery overchange with mini
                 if (player:GetPlayerType() == MechUtil.Players.MINISAAC and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)) then
                    chargeMaxed = true
                end
            else
                chargeMaxed = true
            end
        elseif latestCharge == SOULPIP.SOUL then
            local added = player:AddActiveCharge(chargeToAdd, ActiveSlot.SLOT_POCKET)
            if added > 0 then
                pipUsed = true
                runData.sbContents[index] = SOULPIP.NONE
                amountUsed = amountUsed + 1
                --Don't Do battery overchange with mini
                if (player:GetPlayerType() == MechUtil.Players.MINISAAC and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)) then
                chargeMaxed = true
                end
            else
                chargeMaxed = true
            end
        elseif latestCharge == SOULPIP.IMMORAL then
            local added = player:AddActiveCharge(chargeToAdd, ActiveSlot.SLOT_POCKET)
            if added > 0 then
                pipUsed = true
                immoralPipUsed = true
                runData.sbContents[index] = SOULPIP.NONE
                amountUsed = amountUsed + 1
                --Don't Do battery overchange with mini
                if (player:GetPlayerType() == MechUtil.Players.MINISAAC and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)) then
                    chargeMaxed = true
                end
            else
                chargeMaxed = true
            end
        elseif latestCharge == SOULPIP.BLACK then
            local added = player:AddActiveCharge(chargeToAdd, ActiveSlot.SLOT_POCKET)
            if added > 0 then
                pipUsed = true
                blackPipUsed = true
                runData.sbContents[index] = SOULPIP.NONE
                amountUsed = amountUsed + 1
                --Don't Do battery overchange with mini
                if (player:GetPlayerType() == MechUtil.Players.MINISAAC and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)) then
                    chargeMaxed = true
                end
            else
                chargeMaxed = true
            end
        end
        index = index - 1
        latestCharge = runData.sbContents[index]
        
    end
    --Effects that shouldn't trigger twice if multiple pips used at once
    if pipUsed then
        lastCoreCharge[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET)
        mechaCombatFrames[playerDataId] = 0
        lastChargePercentage[playerDataId] = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) / player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)
        if blackPipUsed then
            --Black FX
            player:SetColor(Color(.1, .1, .1, 1), 30, -1, true, true)
            SFXManager():Play(MechUtil.SFX.USEPIP, 1, 0, false, .8)
        elseif immoralPipUsed then
            --Immoral FX
            player:SetColor(Color(.5, .3, .5, 1), 30, -1, true, true)
            SFXManager():Play(MechUtil.SFX.USEPIP, 1, 0, false, .8)
        elseif bloodPipUsed then
            --Blood FX
            player:SetColor(Color(.5, .1, .1, 1), 30, -1, true, true)
            SFXManager():Play(MechUtil.SFX.USEPIP, 1)
            local poofEffect = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_SPLAT, 0, player.Position, Vector.Zero, player)
            local particle = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_PARTICLE, 0, player.Position, Vector.Zero, player)
        else
            --Soul FX
            player:SetColor(Color(.5, .5, 1, 1), 30, -1, true, true)
            SFXManager():Play(MechUtil.SFX.USEPIP, 1)
        end
        if chargeMaxed then
            player:SetMinDamageCooldown(30)
        end
    end

    if blackPipUsed then
        player:UseActiveItem(CollectibleType.COLLECTIBLE_NECRONOMICON, UseFlag.USE_NOANIM | UseFlag.USE_NOANNOUNCER | UseFlag.USE_MIMIC)
    end

    -- if amountUsed >= 1 and chargeMaxed and player:GetPlayerType() == MechUtil.Players.MECHA then
    --     Character:SpawnDefenseDrones(player, playerDataId)
    -- end

    Character:OverClockedCheckStats(player)

    return amountUsed
end

function Character:TriggerStoredImmoralCharage(player)
    if not FiendFolio then
        return
    end

    local amountToSummon = 0
    --Get latest charge
    local runData = SaveManager.GetRunSave(player)
    if not runData then
        runData = {}
        runData.sbContents = {}
    end
    local latestCharge = SOULPIP.NONE
    local counter = #runData.sbContents
    local index = counter
    while latestCharge == SOULPIP.NONE and counter > 0 do
        latestCharge = runData.sbContents[counter]
        index = counter
        counter = counter - 1
    end

    while latestCharge == SOULPIP.IMMORAL do
        amountToSummon = amountToSummon + 1
        runData.sbContents[index] = SOULPIP.NONE
        index = index - 1
        latestCharge = runData.sbContents[index]  
    end
    --Summon minions
    while amountToSummon > 0 do
        local egg
        
        if amountToSummon >= 2 then
            egg = Isaac.Spawn(5, FiendFolio.PICKUP.VARIANT.FIEND_MINION, 2, player.Position, Vector(math.random(-5, 5), math.random(-5, 5)), player):ToPickup()
        else
            egg = Isaac.Spawn(5, FiendFolio.PICKUP.VARIANT.FIEND_MINION, 3, player.Position, Vector(math.random(-5, 5), math.random(-5, 5)), player):ToPickup()
            egg:GetData().hollowimmoral = true
        end

        egg:GetSprite():Play("Drop", true)
        if math.random(2) == 1 then
            egg:GetSprite().FlipX = true
        end

        egg.Parent = player
        egg:Update()

        amountToSummon = amountToSummon - 2
    end
end

function Character:CanSpendSoulBatteryCharge(player)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    local runData = SaveManager.GetRunSave(player)
    if not runData then
        runData = {}
        runData.sbContents = {}
    end
    local latestCharge = SOULPIP.NONE
    local counter = #runData.sbContents
    while latestCharge == SOULPIP.NONE and counter > 0 do
        latestCharge = runData.sbContents[counter]
        counter = counter - 1
    end
    --Activate pip effect
    if latestCharge == SOULPIP.NONE then
        --Sharp plug logic
        if player:HasCollectible(CollectibleType.COLLECTIBLE_SHARP_PLUG) then
            local totalHearts = player:GetHearts() + player:GetRottenHearts() + player:GetBoneHearts()
            return totalHearts > 1
        else
            return false
        end
    else
        return true
    end
end

function Character:GetSoulBatteryPips(player)
    local runData = SaveManager.GetRunSave(player)
    if not runData then
        runData = {}
        runData.sbContents = {}
    end
    local counter = 0
    for i=1,SBPIPLIMIT do
        if runData.sbContents[i] ~= SOULPIP.NONE then
            counter = counter + 1
        end
    end
    return counter
end

function Character:RemoveSoulBatteryPips(player, amount)
    if amount == nil then
        amount = 1
    end
    local runData = SaveManager.GetRunSave(player)
    if not runData then
        runData = {}
        runData.sbContents = {}
    end
    local counter = 0
    for i=SBPIPLIMIT,1,-1 do
        if counter < amount and runData.sbContents[i] ~= SOULPIP.NONE then
            counter = counter + 1
            runData.sbContents[i] = SOULPIP.NONE
        end
    end
    return counter
end

function Character:ConvertChanges(player, from, to)
    local runData = SaveManager.GetRunSave(player)
    if not runData then
        runData = {}
        runData.sbContents = {}
    end
    local counter = 0
    for i=1,SBPIPLIMIT do
        if runData.sbContents[i] == from then
            runData.sbContents[i] = to
        end
    end
end

function Character:UseConverter(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if collectibleID ~= CollectibleType.COLLECTIBLE_CONVERTER or (playerUsingItem:GetPlayerType() ~= MechUtil.Players.MECHA and playerUsingItem:GetPlayerType() ~= MechUtil.Players.MINISAAC) then
        return nil
    end
    if Character:GetSoulBatteryPips(playerUsingItem) >= 2 then
        Character:RemoveSoulBatteryPips(playerUsingItem, 2)
        playerUsingItem:AddMaxHearts(2)
        playerUsingItem:AddHearts(2)
        return {
            Discharge = true,
            Remove = false,
            ShowAnim = true
        }
    end
end

--Makes call mech get used automatically when able
function Character:AutoCallMech(player)
    if player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return
    end
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if not player:IsExtraAnimationFinished() or not player.ControlsEnabled or player:GetData().Mechasaac_UsingPowerCore then
        autoCallMechReadyLastFrame[playerDataId] = nil
        return
    end
    
    local autoReady = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) >= player:GetActiveMinUsableCharge(ActiveSlot.SLOT_POCKET)

    if autoReady then
        if autoCallMechReadyLastFrame[playerDataId] == nil then
            autoCallMechReadyLastFrame[playerDataId] = Game():GetFrameCount()
        end
        local autoReadyDur = Game():GetFrameCount() - autoCallMechReadyLastFrame[playerDataId]
        if autoReadyDur > 1 then
            player:UseActiveItem(MechUtil.Items.CALLMECH, UseFlag.USE_NOANIM & UseFlag.USE_OWNED, ActiveSlot.SLOT_POCKET)
        end
    end
   

    
end

--Handles hold input for pocket
function Character:HandlePowerCorePressHold(player, playerDataId)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return
    end
    if not Character:IsHoldingCore(player) then
        corePressedFrame[playerDataId] = nil
        coreHoldPercentage[playerDataId] = 0
        return
    end
    --If control pressed return item
    if player:IsDead() or Input.IsActionTriggered(ButtonAction.ACTION_DROP, player.ControllerIndex) or Input.IsActionTriggered(ButtonAction.ACTION_ITEM, player.ControllerIndex) then
        Character:ReturnCore(player)
        return
    end
   
    --Check for hold release
    if not Input.IsActionPressed(ButtonAction.ACTION_PILLCARD, player.ControllerIndex) and corePressedFrame[playerDataId] ~= nil then
        local heldDuration = 0
        if corePressedFrame[playerDataId] ~= nil then
            heldDuration = Game():GetFrameCount() - corePressedFrame[playerDataId]
        end
        coreHoldPercentage[playerDataId] = 0
        if heldDuration < RELEASETIMER and not coreFirstPressed[playerDataId] then
            coreConsecutiveSpent[playerDataId] = 0
            Character:ReturnCore(player)
        else
            corePressedFrame[playerDataId] = nil
            coreFirstPressed[playerDataId] = false
        end
    elseif(Input.IsActionPressed(ButtonAction.ACTION_PILLCARD, player.ControllerIndex) and Character:IsHoldingCore(player)) then
        --Do hold logic
        if corePressedFrame[playerDataId] == nil then
            corePressedFrame[playerDataId] = Game():GetFrameCount()
        end
        local heldDuration = Game():GetFrameCount() - corePressedFrame[playerDataId]
        if not coreConsecutiveSpent[playerDataId] then
            coreConsecutiveSpent[playerDataId] = 0
        end
        local maxChargeTime = CHARGETIME - math.min(12,(coreConsecutiveSpent[playerDataId] * 3))
        coreHoldPercentage[playerDataId] = (heldDuration / maxChargeTime) * 100
        local coreMaxChargeMult = 1 * (player:HasCollectible(CollectibleType.COLLECTIBLE_BATTERY) and 2 or 1)
        if heldDuration > maxChargeTime and Character:CanSpendSoulBatteryCharge(player) and player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) < player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET) * coreMaxChargeMult then
            local wasMaxed = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) == player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)
            Character:SpendSoulBatteryCharge(player, 1)
            local isMaxed = player:GetTotalActiveCharge(ActiveSlot.SLOT_POCKET) == player:GetActiveMaxCharge(ActiveSlot.SLOT_POCKET)
            corePressedFrame[playerDataId] = Game():GetFrameCount()
            coreHoldPercentage[playerDataId] = 0
            coreFirstPressed[playerDataId] = false
            if not Character:CanSpendSoulBatteryCharge(player) or (not wasMaxed and isMaxed) then
                coreConsecutiveSpent[playerDataId] = 0
                Character:ReturnCore(player)
            else
                if not coreConsecutiveSpent[playerDataId] then
                    coreConsecutiveSpent[playerDataId] = 0
                end
                coreConsecutiveSpent[playerDataId] = coreConsecutiveSpent[playerDataId] + 1
            end
        elseif heldDuration > maxChargeTime and not Character:CanSpendSoulBatteryCharge(player) then
            sbContainerSprite[playerDataId]:Play("NoChargeShake", true)
            SFXManager():Play(SoundEffect.SOUND_GOOATTACH0, .8, 5, false, 1.2)
            corePressedFrame[playerDataId] = Game():GetFrameCount()
            coreHoldPercentage[playerDataId] = 0
            coreConsecutiveSpent[playerDataId] = 0
            Character:ReturnCore(player)
        end
    end
   
end

function Character:RenderPowerCoreChargeCircle(player)

    if not (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) then
        return
    end

    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if not powerCoreChargeSpriteLoaded[playerDataId] then
        if not powerCoreChargeSprite[playerDataId] then
            powerCoreChargeSprite[playerDataId] = Sprite()
        end
        powerCoreChargeSprite[playerDataId]:Load("gfx/mechasaac_ui/chargebar_PowerCore.anm2", true)
        powerCoreChargeSpriteLoaded[playerDataId] = true
    end
    local pos = player.Position
    local offset = Vector(-20, 17.5)
    local scaleOffset = Vector(0, -13)
    local flightOffset = Vector(0, -6) * (player.CanFly and 1 or 0)
    if player:GetHeldSprite():GetLayer(1) ~= nil then
        if Game():GetRoom():IsMirrorWorld() then
            pos = MechUtil.Funcs:ScreenReflectX(Isaac.WorldToScreen(player.Position + player:GetHeldSprite():GetLayer(1):GetPos() + flightOffset + (scaleOffset * player.SpriteScale))) + offset
        else
            pos = Isaac.WorldToScreen(player.Position + player:GetHeldSprite():GetLayer(1):GetPos() + flightOffset + (scaleOffset * player.SpriteScale)) + offset
        end
    end
   
    if corePressedFrame[playerDataId] == nil or not Character:IsHoldingCore(player) then
        MechUtil.Funcs:ChargeBarRender(0, false, pos, powerCoreChargeSprite[playerDataId])
    else
        local chargeProgress = coreHoldPercentage[playerDataId]
        MechUtil.Funcs:ChargeBarRender(chargeProgress, true, pos, powerCoreChargeSprite[playerDataId])
    end
end

--Handles hold input for self destruct function
function Character:HandlePowerCoreSelfDestructPressHold(player, playerDataId)
    if player:GetPlayerType() ~= MechUtil.Players.MECHA then
        return
    end
    if not Character:IsHoldingCore(player) then
        sdPressedFrame[playerDataId] = nil
        sdHoldPercentage[playerDataId] = 0
        return
    end
   
    --Check for hold release
    if not Input.IsActionPressed(ButtonAction.ACTION_BOMB, player.ControllerIndex) and sdPressedFrame[playerDataId] ~= nil then
        sdPressedFrame[playerDataId] = nil
        sdHoldPercentage[playerDataId] = 0
    elseif(Input.IsActionPressed(ButtonAction.ACTION_BOMB, player.ControllerIndex) and Character:IsHoldingCore(player)) then
        --Do hold logic
        if sdPressedFrame[playerDataId] == nil then
            sdPressedFrame[playerDataId] = Game():GetFrameCount()
        end
        local heldDuration = Game():GetFrameCount() - sdPressedFrame[playerDataId]
        local maxChargeTime = SDCHARGETIME
        sdHoldPercentage[playerDataId] = (heldDuration / maxChargeTime) * 100
        if heldDuration > maxChargeTime then
            sdPressedFrame[playerDataId] = nil
            sdHoldPercentage[playerDataId] = 0
            sdTriggered[playerDataId] = true
            Character:StartMechDeath(player)
        end
    end
   
end

function Character:RenderPowerCoreSelfDestructChargeCircle(player)

    if not (player:GetPlayerType() == MechUtil.Players.MECHA) then
        return
    end

    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if not sdChargeSpriteLoaded[playerDataId] then
        if not sdChargeSprite[playerDataId] then
            sdChargeSprite[playerDataId] = Sprite()
        end
        sdChargeSprite[playerDataId]:Load("gfx/mechasaac_ui/chargebar_SelfDestruct.anm2", true)
        sdChargeSpriteLoaded[playerDataId] = true
    end
    local pos = player.Position
    local offset = Vector(-20, 17.5)
    local scaleOffset = Vector(0, -13)
    local flightOffset = Vector(0, -6) * (player.CanFly and 1 or 0)
    if player:GetHeldSprite():GetLayer(1) ~= nil then
        if Game():GetRoom():IsMirrorWorld() then
            pos = MechUtil.Funcs:ScreenReflectX(Isaac.WorldToScreen(player.Position + player:GetHeldSprite():GetLayer(1):GetPos() + flightOffset + (scaleOffset * player.SpriteScale))) + offset
        else
            pos = Isaac.WorldToScreen(player.Position + player:GetHeldSprite():GetLayer(1):GetPos() + flightOffset + (scaleOffset * player.SpriteScale)) + offset
        end
    end
   
    if sdPressedFrame[playerDataId] == nil or not Character:IsHoldingCore(player) then
        MechUtil.Funcs:ChargeBarRender(0, false, pos, sdChargeSprite[playerDataId])
    else
        local chargeProgress = sdHoldPercentage[playerDataId]
        MechUtil.Funcs:ChargeBarRender(chargeProgress, true, pos, sdChargeSprite[playerDataId])
    end
end

function Character:NoPocketOnTransition(entity, inputHook, buttonAction)
    if buttonAction ~= ButtonAction.ACTION_PILLCARD then
        return nil
    end
    local player = entity:ToPlayer()
    if player ~= nil and (player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC) then
        if Character:PlayingTransitionAnim(player) then
            if inputHook == InputHook.IS_ACTION_PRESSED or inputHook == InputHook.IS_ACTION_TRIGGERED then
                return false
            else
                return 0
            end
        end
    end
end

function Character:ReturnCore(player)
    if not player:IsDead() and Character:IsCoreVisible(player) then
        player:AnimateCollectible(Character:GetHeldCoreSprite(player), "HideItem", "PlayerPickup")
    end
    if player:GetItemState() == MechUtil.Items.POWERCORE then
        player:ResetItemState()
    end
    local data = player:GetData()
    data.Mechasaac_UsingPowerCore = false
    data.Mechasaac_PowerCoreTriggeredFrame = Game():GetFrameCount()
end

--Returns if player is visibly holding sphere
function Character:IsCoreVisible(player)
    local heldItemLayer = player:GetHeldSprite():GetLayer(1)
    if heldItemLayer ~= nil then
        local itemSprite = heldItemLayer:GetSpritesheetPath()
        return (itemSprite == MechUtil.ImagePaths.POWERCORE
        or itemSprite == MechUtil.ImagePaths.CALLMECH
        or string.sub(itemSprite, 1, string.len("gfx/mechasaac_items/collectibles/Power")) == "gfx/mechasaac_items/collectibles/Power")
    end
end

function Character:GetHeldCoreSprite(player)
    local pocketItem = player:GetActiveItem(ActiveSlot.SLOT_POCKET)
    if pocketItem == 0 then
        pocketItem = MechUtil.Items.POWERCORE
    end
    return pocketItem
end

--Returns if player item state is core
function Character:IsHoldingCore(player)
    return player:GetData().Mechasaac_UsingPowerCore
end


return Character