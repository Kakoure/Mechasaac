local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")

local CustomMini = {}

local ANIMATE_SPEED_SQRED = .5
local DISTANCE_BEFORE_FOLLOW = 80
local DISTANCE_STOP_FOLLOW = 40
local PUSH_POWER = 1
local PUSH_RADIUS = 13
local GLOBAL_SPEED_MOD = 1.5
local AGGRO_RADIUS = 200
local STRAFE_MIN_DISTANCE = 80
local STRAFE_MIN_DISTANCE_MELEE = 20
local STRAFE_RANGE = 20
local STRAFE_SPEED = .25
local IFRAMES = 15


local STRAFE_MIN_DISTANCE_AZAZEL = 40
local STRAFE_RANGE_AZAZEL = 5

local BLOODYLUSTINC = .2
local BLOODYLUSTTINTINC = .15
local SAMSONBASEDMG = 2

local ANEMIC_DELAY_MIN = 2
local ANEMIC_DELAY_MAX = 20


local CHAIN_RANGE = 60
local CHAIN_PULL = .075

local WISP_FIREDELAY = 25


local STATES = {
    SPAWN = "Spawning",
    IDLE = "Idle",
    AGGRO = "Aggro",
    INTERACT = "Interact"
}

local TEAREFFECTS = {
    TearFlags.TEAR_NORMAL,
    TearFlags.TEAR_SPECTRAL,
    TearFlags.TEAR_PIERCING,
    TearFlags.TEAR_HOMING,
    TearFlags.TEAR_SLOW,
    TearFlags.TEAR_POISON,
    TearFlags.TEAR_FREEZE,
    TearFlags.TEAR_CHARM,
    TearFlags.TEAR_CONFUSION,
    TearFlags.TEAR_FEAR,
    TearFlags.TEAR_GODS_FLESH,
    TearFlags.TEAR_ATTRACTOR,
    TearFlags.TEAR_SHIELDED,
    TearFlags.TEAR_LIGHT_FROM_HEAVEN,
    TearFlags.TEAR_PUNCH,
    TearFlags.TEAR_ROCK,
}

local TEARTRAILS = {
    TearFlags.TEAR_NORMAL,
    TearFlags.TEAR_NORMAL,
    TearFlags.TEAR_WIGGLE,
    TearFlags.TEAR_BOOMERANG,
    TearFlags.TEAR_ORBIT,
    TearFlags.TEAR_SQUARE,
    TearFlags.TEAR_BIG_SPIRAL,
    TearFlags.TEAR_TURN_HORIZONTAL,
}

local possibleTearEffects = nil
local possibleTearTrails = nil

function CustomMini:LoadWeightedOutcomes()
    possibleTearEffects = WeightedOutcomePicker()
    possibleTearEffects:AddOutcomeWeight(1, 5)
    possibleTearEffects:AddOutcomeWeight(2, 5)
    possibleTearEffects:AddOutcomeWeight(3, 5)
    possibleTearEffects:AddOutcomeWeight(4, 1)
    possibleTearEffects:AddOutcomeWeight(5, 5)
    possibleTearEffects:AddOutcomeWeight(6, 5)
    possibleTearEffects:AddOutcomeWeight(7, 1)
    possibleTearEffects:AddOutcomeWeight(8, 5)
    possibleTearEffects:AddOutcomeWeight(9, 1)
    possibleTearEffects:AddOutcomeWeight(10, 5)
    possibleTearEffects:AddOutcomeWeight(11, 1)
    possibleTearEffects:AddOutcomeWeight(12, 5)
    possibleTearEffects:AddOutcomeWeight(13, 5)
    possibleTearEffects:AddOutcomeWeight(14, 1)
    possibleTearEffects:AddOutcomeWeight(15, 1)
    possibleTearEffects:AddOutcomeWeight(16, 1)
    
    possibleTearTrails = WeightedOutcomePicker()
    possibleTearTrails:AddOutcomeWeight(1, 5)
    possibleTearTrails:AddOutcomeWeight(2, 5)
    possibleTearTrails:AddOutcomeWeight(3, 2)
    possibleTearTrails:AddOutcomeWeight(4, 2)
    possibleTearTrails:AddOutcomeWeight(5, 2)
    possibleTearEffects:AddOutcomeWeight(6, 2)
    possibleTearEffects:AddOutcomeWeight(7, 1)
    possibleTearEffects:AddOutcomeWeight(8, 1)
end

function CustomMini:HealableBaby(type)
    if type == MechUtil.CustomMinisaacSubTypes.BLUEBABY or type == MechUtil.CustomMinisaacSubTypes.AZAZEL or type == MechUtil.CustomMinisaacSubTypes.LILITH or type == MechUtil.CustomMinisaacSubTypes.GREED or type == MechUtil.CustomMinisaacSubTypes.FORGOTTENSOUL or type == MechUtil.CustomMinisaacSubTypes.LOST then
        return false
    end

    return true
end

--Callback Funcs--

function CustomMini:EntityTakeDmgFamiliar(entity, amount, damageFlags, source, countdownframes)
    local minisaac = entity:ToFamiliar()
    if minisaac == nil or entity.Variant ~= MechUtil.FamiliarVariants.CUSTOM_MINISAAC then
        return nil
    end

    if amount <= 0 then
        return nil
    end

    --Minisaacs heal from explosions
    local familiar = entity:ToFamiliar()
    if familiar and familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() then
        local player = familiar.SpawnerEntity:ToPlayer()
        if player:HasCollectible(MechUtil.Items.EXPLOSIVECELL) and damageFlags & DamageFlag.DAMAGE_EXPLOSION ~= 0 then
            if CustomMini:HealableBaby(familiar.SubType) then
                local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 0, Vector(familiar.Position.X, familiar.Position.Y - 30), Vector.Zero, nil)
                indicator.SpriteScale = Vector(.5, .5)
                familiar.HitPoints = math.min(familiar.MaxHitPoints, familiar.HitPoints + 1)
                familiar:SetColor(Color(1, .2, .2), 15, 1, true, false)
                SFXManager():Play(SoundEffect.SOUND_VAMP_GULP, .8, 5, false , 1.2)
            end
            return false
        end
    end

    local data = minisaac:GetData()
    local s = minisaac:GetSprite()
    if data.CustonmMini_LastDamaged == nil then
        data.CustonmMini_LastDamaged = 0
    end

    if Game():GetFrameCount() - data.CustonmMini_LastDamaged < IFRAMES or (s:GetAnimation() == "ExitBody" and damageFlags & DamageFlag.DAMAGE_IGNORE_ARMOR ~= DamageFlag.DAMAGE_IGNORE_ARMOR) then
        return false
    end

    if CustomMini:MantleCheck(minisaac) then
        SFXManager():Play(SoundEffect.SOUND_HOLY_MANTLE, .8, 5, false , 1.2)
        data.CustonmMini_LastDamaged = Game():GetFrameCount()
        s:GetLayer("Mantle"):SetVisible(false)
        return false
    end

    if data.CustomMini_Body and data.CustomMini_Body:Exists() then
        data.CustomMini_Body:TakeDamage(amount,  DamageFlag.DAMAGE_IGNORE_ARMOR, EntityRef(minisaac), 10)
    end

    data.CustonmMini_LastDamaged = Game():GetFrameCount()
    CustomMini:DeadBirdCheck(minisaac)
    CustomMini:BloodyLustCheck(minisaac)
    CustomMini:AnemicCheck(minisaac)
 
    if entity.HitPoints <= amount then
        SFXManager():Play(SoundEffect.SOUND_BABY_HURT, .6, 5, false , 1.2)
        if data.CustomMini_ChainEffects then
            for key, value in pairs(data.CustomMini_ChainEffects) do
                value:GetSprite():Play("Disappear", true)
                value:Remove()
            end
        end
    else
        SFXManager():Play(SoundEffect.SOUND_BABY_HURT, .6, 5, false , 1.5)
    end
   
end

function CustomMini:FamiliarInitCustomMini(familiar)
    CustomMini:SetupMinisaacAnim(familiar)
    CustomMini:SetUpSpawnParams(familiar)
end

function CustomMini:FamiliarUpdateCustomMini(familiar)
    CustomMini:BrotherCheck(familiar)
    CustomMini:CheckHasBody(familiar)
    CustomMini:RecordSpeed(familiar)
    familiar:ClearEntityFlags(EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK)
    CustomMini:HandleState(familiar)
    CustomMini:HeadTowardsTargetPos(familiar)
    CustomMini:HandleAnimationEvents(familiar)
    CustomMini:HandleAnimationTransitions(familiar)
    CustomMini:HandleBodyAnimation(familiar)
    CustomMini:HandleHeadAnimation(familiar)
    CustomMini:HandleExtraAnimations(familiar)
    CustomMini:PreventOverlap(familiar)
    CustomMini:ChainPull(familiar)
    CustomMini:UpdateSpeed(familiar)
    CustomMini:WhoreCheck(familiar)
    CustomMini:BloodyLustTint(familiar)
    CustomMini:AnemicLeak(familiar)
    CustomMini:LazResCheck(familiar)
    CustomMini:DeathCheck(familiar)
    CustomMini:RenderChain(familiar)
end

function  CustomMini:FamiliarRenderCustomMini(familiar, renderOffset)
    CustomMini:CheckReturnBody(familiar)
    CustomMini:CheckExitBody(familiar)
end

function CustomMini:PostNewRoom()
    local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, -1, false, false)
    for key, value in pairs(minisaacs) do
        local minisaac = value:ToFamiliar()
        CustomMini:OnRoomEnter(minisaac)
    end
end

function CustomMini:PostNewLevel()
    local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, -1, false, false)
    for key, value in pairs(minisaacs) do
        local minisaac = value:ToFamiliar()
        CustomMini:OnLevelEnter(minisaac)
    end
end

function CustomMini:PreFamiliarRenderCustomMini(familiar, renderOffset)
    local data = familiar:GetData()
    if not data.CustonmMini_LastDamaged then
        data.CustonmMini_LastDamaged = 0
    end
    if not data.CustomMini_PlayingExtraAnim and Game():GetFrameCount() - data.CustonmMini_LastDamaged < IFRAMES and Game():GetFrameCount() % 2 == 0 then
        return false
    end

end


function CustomMini:PreSpawnCleanAward(rng, spawnPos)
    local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, -1, false, false)
    local room = Game():GetRoom()
    for key, value in pairs(minisaacs) do
        local minisaac = value:ToFamiliar()
        if room:GetType() == RoomType.ROOM_BOSS and minisaac and (minisaac.SubType == MechUtil.CustomMinisaacSubTypes.ISAAC or minisaac.SubType == MechUtil.CustomMinisaacSubTypes.LOST) then
            Isaac.CreateTimer(function() CustomMini:DiceCheck(minisaac) end, 5, 1, false)
        end

        if room:GetType() == RoomType.ROOM_BOSS and minisaac and (minisaac.SubType == MechUtil.CustomMinisaacSubTypes.APOLLYON) then
            Isaac.CreateTimer(function()  CustomMini:VoidCheck(minisaac) end, 5, 1, false)
        end

        CustomMini:PoopCheck(minisaac)
        CustomMini:NickelCheck(minisaac)
        CustomMini:YumCheck(minisaac)
        CustomMini:VirtueCheck(minisaac)
        
    end
end

function CustomMini:PostLaserUpdate(laser)
    if laser.FrameCount < 3 and laser:GetData().CustomMini_SmallLaser then
        laser.Size = 3
        laser.SpriteScale = Vector(.5, .5)
        laser.Visible = true
    end
end

function CustomMini:UseItemYumHeart(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    --Heal 1 on yum heart usage
    local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, -1 ,false , false)
    for miniKey, minisaac in pairs(minisaacs) do
        if CustomMini:HealableBaby(minisaac.SubType) then
            local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 0, Vector(minisaac.Position.X, minisaac.Position.Y - 30), Vector.Zero, nil)
            indicator.SpriteScale = Vector(.5, .5)
            minisaac:AddHealth(1)
            minisaac:SetColor(Color(1, .2, .2), 15, 1, true, false)
        end
    end
end

--Familiar Funcs--

function CustomMini:SetupMinisaacAnim(familiar)
    local s = familiar:GetSprite()
    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.HELLDIVER then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_HELLDIVER, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.ISAAC then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_ISAAC, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.MAGGIE then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_MAGGIE, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.CAIN then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_CAIN, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.JUDAS then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_JUDAS, true)
        s:GetLayer("Costume"):SetVisible(false)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.BLUEBABY then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_BLUEBABY, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.EVE then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_EVE, true)
        s:GetLayer("CostumeDevilHorns"):SetVisible(false)
        s:GetLayer("CostumeDevilFace"):SetVisible(false)
        s:GetLayer("CostumeDevilBody"):SetVisible(false)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.SAMSON then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_SAMSON, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.AZAZEL then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_AZAZEL, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LAZARUS then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_LAZARUS, true)
        s:GetLayer("CostumeBlood"):SetVisible(false)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.EDEN then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_EDEN, true)
        local hairNum = familiar:GetDropRNG():RandomInt(1, MechUtil.CustomMiniEdenHairCount)
        s:ReplaceSpritesheet(3, MechUtil.CustomMiniEdenHairPrefix .. hairNum .. ".png", true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LOST then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_LOST, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LILITH then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_LILITH, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.GREED then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_GREED, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.APOLLYON then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_APOLLYON, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTEN then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_FORGOTTEN, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTENSOUL then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_FORGOTTENSOUL, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.BETHANY then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_BETHANY, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.JACOB then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_JACOB, true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.ESAU then
        s:Load(MechUtil.AnmPaths.CUSTOM_MINISAAC_ESAU, true)
    end

end

function CustomMini:SetUpSpawnParams(familiar)
    familiar:SetInvincible(true)
    familiar.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_GROUND
    local s = familiar:GetSprite()
    s:Play("Appear", true)
    local data = familiar:GetData()
    data.CustomMini_PlayingExtraAnim = true
    data.CustomMini_LastFiredFrame = 0
    data.CustomMini_MaxFireDelay = 12
    data.CustomMini_Speed = 1
    data.CustomMini_Damage = 2
    data.CustomMini_State = STATES.SPAWN
    data.CustomMini_Target = nil
    data.CustomMini_TargetPos = nil
    data.CustonmMini_AddedSpeed = Vector.Zero
    data.CustonmMini_LastDamaged = Game():GetFrameCount()

    if familiar.SpawnerEntity then
        local spawnPlayer = familiar.SpawnerEntity:ToPlayer()
        if spawnPlayer and spawnPlayer:IsFlying() then
            data.CustomMini_Flying = true
            familiar.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
            familiar.SpriteOffset = Vector(0, -5)
        end
    end
    

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.HELLDIVER then
        familiar.MaxHitPoints = familiar.MaxHitPoints + 1
        familiar.HitPoints = familiar.MaxHitPoints
        data.CustomMini_Damage = 1.2
        data.CustomMini_MaxFireDelay = 4
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.MAGGIE then
        familiar.MaxHitPoints = familiar.MaxHitPoints + 2
        familiar.HitPoints = familiar.MaxHitPoints

        data.CustomMini_Speed = .85
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.CAIN then
        familiar.MaxHitPoints = familiar.MaxHitPoints - 2
        familiar.HitPoints = familiar.MaxHitPoints

        data.CustomMini_Damage = 2.4
        data.CustomMini_Speed = 1.3
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.JUDAS then
        familiar.MaxHitPoints = familiar.MaxHitPoints - 4
        familiar.HitPoints = familiar.MaxHitPoints

        data.CustomMini_Damage = 2.7
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.BLUEBABY then
        data.CustomMini_Damage = 2.1
        data.CustomMini_Speed = 1.1
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.EVE then
        familiar.MaxHitPoints = familiar.MaxHitPoints - 2
        familiar.HitPoints = familiar.MaxHitPoints

        data.CustomMini_WhoreActive = false

        data.CustomMini_Damage = 1.5
        data.CustomMini_Speed = 1.23
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.SAMSON then
        data.CustomMini_MaxFireDelay = 13
        data.CustomMini_Damage = SAMSONBASEDMG
        data.CustomMini_Speed = 1.1
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.AZAZEL then
        data.CustomMini_MaxFireDelay = 75
        data.CustomMini_Speed = 1.25
        data.CustomMini_Damage = 1.5
        data.CustomMini_Flying = true
        familiar.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
        familiar.SpriteOffset = Vector(0, -5)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.EDEN then
        if possibleTearEffects == nil then
            CustomMini:LoadWeightedOutcomes()
        end

        local healthMod = familiar:GetDropRNG():RandomInt(-2, 1) * 2
        familiar.MaxHitPoints = familiar.MaxHitPoints + healthMod
        familiar.HitPoints = familiar.MaxHitPoints

        local damageMod = familiar:GetDropRNG():RandomFloat() * .75
        data.CustomMini_Damage = 2 + damageMod

        local fireMod = familiar:GetDropRNG():RandomInt(-4, 2)
        data.CustomMini_MaxFireDelay = 12 + fireMod

       

        local effectNum = 0
        local trailNum = 0

        effectNum = familiar:GetDropRNG():RandomInt(1, 3)
        trailNum = 2
        data.CustomMini_EffectChance = .1 + familiar:GetDropRNG():RandomFloat() * .2

        local tearFlags = TearFlags.TEAR_NORMAL
        if possibleTearEffects then
            for i = 1,effectNum do
                local newFlag = TEAREFFECTS[possibleTearEffects:PickOutcome(familiar:GetDropRNG())]
                tearFlags = tearFlags | newFlag
            end
        end
        if possibleTearTrails then
            for i = 1,trailNum do
                local newFlag = TEARTRAILS[possibleTearTrails:PickOutcome(familiar:GetDropRNG())]
                tearFlags = tearFlags | newFlag
            end
        end
        
        data.CustomMini_EffectFlags = tearFlags
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LOST then
        data.CustomMini_Flying = true
        familiar.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
        familiar.SpriteOffset = Vector(0, -5)
        familiar.SplatColor = Color(1, 1, 1, 0)
        familiar.MaxHitPoints = 1
        familiar.HitPoints = 1
        familiar:AddEntityFlags(EntityFlag.FLAG_NO_BLOOD_SPLASH)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LILITH then
        CustomMini:SpawnIncubus(familiar)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.GREED then
        data.CustomMini_Speed = .9
        data.CustomMini_Damage = 2.4
        data.CustomMini_MaxFireDelay = 40
        familiar.MaxHitPoints = familiar.MaxHitPoints - 3
        familiar.HitPoints = familiar.MaxHitPoints
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.APOLLYON then
        familiar.MaxHitPoints = familiar.MaxHitPoints - 2
        familiar.HitPoints = familiar.MaxHitPoints
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTEN then
        data.CustomMini_Damage = 6
        data.CustomMini_MaxFireDelay = 24
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTENSOUL then
        data.CustomMini_Flying = true
        familiar.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_WALLS
        familiar.SpriteOffset = Vector(0, -5)
        familiar.SplatColor = Color(1, 1, 1, 0)
        data.CustomMini_Speed = 1.3
        familiar.MaxHitPoints = 6
        familiar.HitPoints = 6
        familiar:AddEntityFlags(EntityFlag.FLAG_NO_BLOOD_SPLASH)
        data.CustonmMini_LastDamaged = 0
    end

    
    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.JACOB then
        data.CustomMini_Damage = 1.75
        data.CustomMini_MaxFireDelay = 10
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.ESAU then
        data.CustomMini_Damage = 2.2
        data.CustomMini_MaxFireDelay = 13
    end

end

function CustomMini:HandleAnimationEvents(familiar)
    local s = familiar:GetSprite()
    local data = familiar:GetData()
    if s:IsEventTriggered("Land") then
        SFXManager():Play(SoundEffect.SOUND_MEAT_JUMPS)
    end
end

function CustomMini:HandleAnimationTransitions(familiar)
    local s = familiar:GetSprite()
    local data = familiar:GetData()
    if s:IsFinished("Appear") then
        if data.CustomMini_Flying then
            s:Play("TransformFlying", true)
        else
            s:Play("Transform", true)
        end
        
    end

    if s:IsFinished("Transform") or s:IsFinished("TransformFlying") then
        data.CustomMini_PlayingExtraAnim = false
        familiar:SetInvincible(false)
        data.CustomMini_State = STATES.IDLE
        if data.CustomMini_Flying then
            s:Play("FlyDown", true)
        else
            s:Play("WalkDown", true)
        end
        s:PlayOverlay("HeadDown", true)
    end

    if s:IsFinished("UseItem") then
        data.CustomMini_PlayingExtraAnim = false
    end
end

function CustomMini:HandleExtraAnimations(familiar)
    local s = familiar:GetSprite()
    local data = familiar:GetData()

    if data.CustomMini_PlayingExtraAnim and s:IsOverlayPlaying() then
        s:RemoveOverlay()
    end
end

function CustomMini:HandleBodyAnimation(familiar)
    local s = familiar:GetSprite()
    local data = familiar:GetData()
    local currentAnim = s:GetAnimation()
    if not s:IsPlaying() then
        currentAnim = nil
    end

    if data.CustomMini_PlayingExtraAnim then
        return
    end


    if familiar.Velocity:LengthSquared() < ANIMATE_SPEED_SQRED then
        if data.CustomMini_Flying then
            if currentAnim == "FlyDown" then

            else 
                s:Play("FlyDown", true)
            end
        else
            if currentAnim == "WalkDown" then

            else 
                s:Play("WalkDown", true)
            end
        end 

       
        if not data.CustomMini_Flying then
            s:SetFrame(0)
            s:Stop(false)
        end
        return
    end

    local dir = MechUtil.Funcs:GetDirectionFromVector(familiar.Velocity)
    

    if dir == Direction.DOWN then
        if data.CustomMini_Flying then
            if currentAnim == "FlyDown" then
                return
            else 
                s:Play("FlyDown", true)
            end
        else
            if currentAnim == "WalkDown" then
                return
            else 
                s:Play("WalkDown", true)
            end
        end 
    end

    if dir == Direction.LEFT then
        if data.CustomMini_Flying then
            if currentAnim == "FlyLeft" then
                return
            else 
                s:Play("FlyLeft", true)
            end
        else
            if currentAnim == "WalkLeft" then
                return
            else 
                s:Play("WalkLeft", true)
            end
        end 
    end

    if dir == Direction.RIGHT then
        if data.CustomMini_Flying then
            if currentAnim == "FlyRight" then
                return
            else 
                s:Play("FlyRight", true)
            end
        else
            if currentAnim == "WalkRight" then
                return
            else 
                s:Play("WalkRight", true)
            end
        end 
    end

    if dir == Direction.UP then
        if data.CustomMini_Flying then
            if currentAnim == "FlyUp" then
                return
            else 
                s:Play("FlyUp", true)
            end
        else
            if currentAnim == "WalkUp" then
                return
            else 
                s:Play("WalkUp", true)
            end
        end 
    end

end

function CustomMini:HandleHeadAnimation(familiar)
    local s = familiar:GetSprite()
    local data = familiar:GetData()
    local currentAnim = s:GetOverlayAnimation()

    if data.CustomMini_PlayingExtraAnim then
        s:RemoveOverlay()
        return
    end

    local targetDir = familiar.Velocity
    if data.CustomMini_Target ~= nil then
        targetDir = data.CustomMini_Target.Position - familiar.Position
    end

    if not(familiar.Velocity:LengthSquared() < ANIMATE_SPEED_SQRED and data.CustomMini_Target == nil) then
        local dir = MechUtil.Funcs:GetDirectionFromVector(targetDir)

        if dir == Direction.DOWN then
            if currentAnim == "HeadDown" then

            else 
                s:PlayOverlay("HeadDown", true)
            end
        end
    
        if dir == Direction.LEFT then
            if currentAnim == "HeadLeft" then

            else 
                s:PlayOverlay("HeadLeft", true)
            end
        end
    
        if dir == Direction.RIGHT then
            if currentAnim == "HeadRight" then

            else 
                s:PlayOverlay("HeadRight", true)
            end
        end
    
        if dir == Direction.UP then
            if currentAnim == "HeadUp" then
     
            else 
                s:PlayOverlay("HeadUp", true)
            end
        end
    else
        if currentAnim == "HeadDown" then
       
        else 
            s:PlayOverlay("HeadDown", true)
        end
    end

    if not data.CustomMini_LastFiredFrame then
        data.CustomMini_LastFiredFrame = 0
    end

    if (familiar.SubType == MechUtil.CustomMinisaacSubTypes.AZAZEL and Game():GetFrameCount() - data.CustomMini_LastFiredFrame < 15) or (familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LILITH and Game():GetFrameCount() - data.CustomMini_LastFiredFrame < 2) then
        s:SetOverlayFrame(1)
        s:StopOverlay()
    else
        s:SetOverlayFrame(0)
        s:StopOverlay()
    end
end

function CustomMini:HandleState(familiar)

   

    local data = familiar:GetData()
    local state = data.CustomMini_State
    local player = nil
    local s = familiar:GetSprite()

    if data.CustomMini_PlayingExtraAnim then
        return
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTEN and s:GetAnimation() == "ExitBody" then
        return
    end


    data.CustomMini_TargetPos = nil
    if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() then
        player = familiar.SpawnerEntity:ToPlayer()
    end


    if state == STATES.SPAWN then
        return
    end

    if state == STATES.IDLE then
        --Follow player
        if player then
            local distance = (player.Position - familiar.Position):Length()
            if distance > DISTANCE_BEFORE_FOLLOW then
                data.CustomMini_FollowPlayer = true
            end
            if distance < DISTANCE_STOP_FOLLOW then
                data.CustomMini_FollowPlayer = false
            end

            if data.CustomMini_FollowPlayer then
                data.CustomMini_TargetPos = player.Position
            else

            end
           
        end

        --Check for enemies
        if familiar.FrameCount % 10 == 0 then
            CustomMini:UpdateTarget(familiar)
        end
        


        --Check for interactables
        if familiar.SubType == MechUtil.CustomMinisaacSubTypes.CAIN then

            local potentialTargets = Isaac.FindInRadius(familiar.Position, 1000, EntityPartition.PICKUP)
            local chosenTarget = nil
            local closestLen = nil
            for _, entity in ipairs(potentialTargets) do
                local pickup = entity:ToPickup()
                if pickup and pickup.Variant == PickupVariant.PICKUP_LOCKEDCHEST and pickup.SubType == ChestSubType.CHEST_CLOSED then

                    local pathFind = familiar:GetPathFinder()
                    if pathFind:HasPathToPos(entity.Position) then
                        if not closestLen or (entity.Position - familiar.Position):LengthSquared() < closestLen then
                            closestLen = (entity.Position - familiar.Position):LengthSquared()
                            chosenTarget = entity
                        end
                    end

                    
                end
            end

            if chosenTarget then
                data.CustomMini_State = STATES.INTERACT
                data.CustomMini_Target = chosenTarget
                data.CustomMini_TargetedTS = Game():GetFrameCount()
            end

        end


        return
    end

    if state == STATES.AGGRO then

        --Check for enemies
        if familiar.FrameCount % 10 == 0 then
            CustomMini:UpdateTarget(familiar)
        end

        --Check target validity
        if not data.CustomMini_Target or not data.CustomMini_Target:IsActiveEnemy() or not data.CustomMini_Target:IsVulnerableEnemy() then
            data.CustomMini_State = STATES.IDLE
            data.CustomMini_Target = nil
            return
        end


        --Strafe
        local dirFromTarget = familiar.Position - data.CustomMini_Target.Position
        local dirVect = MechUtil.Funcs:GetAimBoundedVector(dirFromTarget):Normalized()
        local timePassed = Game():GetFrameCount() - data.CustomMini_TargetedTS

        local rangeToUse = STRAFE_RANGE
        if familiar.SubType == MechUtil.CustomMinisaacSubTypes.AZAZEL then
            rangeToUse = STRAFE_RANGE_AZAZEL
        end

        local distToUse = STRAFE_MIN_DISTANCE
        if familiar.SubType == MechUtil.CustomMinisaacSubTypes.AZAZEL then
            distToUse = STRAFE_MIN_DISTANCE_AZAZEL
        elseif familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTEN then
            distToUse = STRAFE_MIN_DISTANCE_MELEE
        end


        data.CustomMini_TargetPos = data.CustomMini_Target.Position + (dirVect * (data.CustomMini_Target.Size + distToUse + (math.sin(timePassed * STRAFE_SPEED) * rangeToUse)))
        

        local forgottenLullaby = false
        if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasTrinket(TrinketType.TRINKET_FORGOTTEN_LULLABY) then
            forgottenLullaby = true
        end

        --Shoot
        local timePassedShoot = Game():GetFrameCount() - data.CustomMini_LastFiredFrame
        local shootCd = data.CustomMini_MaxFireDelay
        if forgottenLullaby then
            shootCd = shootCd // 2
        end
        if timePassedShoot >= shootCd then
            --local shootVect = -dirFromTarget:Normalized()
            local shootVect = -dirVect
            CustomMini:ShootTear(familiar, shootVect)
        end

        --WispShoot
        if familiar.SubType == MechUtil.CustomMinisaacSubTypes.BETHANY then
            if not  data.CustomMini_LastWispFiredFrame then
                data.CustomMini_LastWispFiredFrame = Game():GetFrameCount()
            end
    
            timePassedShoot = Game():GetFrameCount() - data.CustomMini_LastWispFiredFrame
            local wispShootCd = WISP_FIREDELAY
            if forgottenLullaby then
                wispShootCd = wispShootCd // 2
            end
            if timePassedShoot >= wispShootCd then
                --local shootVect = -dirFromTarget:Normalized()
                local shootVect = -dirVect
                CustomMini:ShootWisp(familiar, shootVect)
                data.CustomMini_LastWispFiredFrame = Game():GetFrameCount()
            end
        end

    end

    if state == STATES.INTERACT then
        --Check target validity
        if not data.CustomMini_Target or not data.CustomMini_Target:Exists() or not data.CustomMini_Target:ToPickup() or not data.CustomMini_Target:ToPickup().Variant == PickupVariant.PICKUP_LOCKEDCHEST or not data.CustomMini_Target:ToPickup().SubType == ChestSubType.CHEST_OPENED then
            data.CustomMini_State = STATES.IDLE
            data.CustomMini_Target = nil
            return
        end

        local pathFind = familiar:GetPathFinder()
        if not pathFind:HasPathToPos(data.CustomMini_Target.Position) then
            data.CustomMini_State = STATES.IDLE
            data.CustomMini_Target = nil
            return
        end

        data.CustomMini_TargetPos = data.CustomMini_Target.Position
        CustomMini:PaperClipCheck(familiar)
        
    end

end

function CustomMini:UpdateTarget(familiar)
    local data = familiar:GetData()
    local potentialTargets = Isaac.FindInRadius(familiar.Position, AGGRO_RADIUS, EntityPartition.ENEMY)
    local chosenTarget = nil
    local closestLen = nil
    local room = Game():GetRoom()

    for _, entity in ipairs(potentialTargets) do
        if entity:IsVulnerableEnemy() then
            if not closestLen or (entity.Position - familiar.Position):LengthSquared() < closestLen then
                local line = room:CheckLine(familiar.Position, entity.Position, LineCheckMode.PROJECTILE, 0, true)
                if data.CustomMini_Flying or line then
                    closestLen = (entity.Position - familiar.Position):LengthSquared()
                    chosenTarget = entity
                end
                
            end
        end
    end

    if chosenTarget then
        data.CustomMini_State = STATES.AGGRO
        data.CustomMini_Target = chosenTarget
        data.CustomMini_TargetedTS = Game():GetFrameCount()
    else
        data.CustomMini_Target = nil
        data.CustomMini_State = STATES.IDLE
    end
end

function CustomMini:ShootTear(familiar, dir)
    local data = familiar:GetData()
    data.CustomMini_LastFiredFrame = Game():GetFrameCount()
    data.CustomMini_LastFiredDir = dir
    local babyBender = false
    if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasTrinket(TrinketType.TRINKET_BABY_BENDER) then
        babyBender = true
    end
    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.HELLDIVER then
        SFXManager():Play(SoundEffect.SOUND_GFUEL_GUNSHOT_SMALL)
        local tear = Isaac.Spawn(MechUtil.EntityTypes.SENTRY_TEAR, MechUtil.TearVariants.SENTRY_TEAR, 0, familiar.Position, (dir * 15) + (familiar.Velocity * .25), familiar):ToTear()
        if tear == nil then
            return
        end
    
        local tearDamage = data.CustomMini_Damage + (data.CustomMini_Damage * .1 * Game():GetLevel():GetAbsoluteStage())
        if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
            tear.CollisionDamage = tearDamage * 2
        else
            tear.CollisionDamage = tearDamage
        end
        local tearFlags = TearFlags.TEAR_PIERCING
        if babyBender then
            tearFlags = tearFlags | TearFlags.TEAR_HOMING
            tear.Color = Color(0.4, 0.15, 0.38, 1, 0.27843, 0, 0.4549)
        end
        tear:AddTearFlags(tearFlags)
        tear.Scale = 0.5
        tear.Height = -6
        tear.FallingSpeed = tear.FallingSpeed - .6
        tear:GetSprite():Play("RegularTear6")
        tear:GetData().CustomMini_FiredThis = true

        --Bullet casing
        -- number inside RandomInt is the max speed
        local velocity = MechUtil.GibRNG:RandomVector() * (MechUtil.GibRNG:RandomInt(2) + 2)
        local gib = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.BULLETCASING, 0,
            tear.Position, velocity, familiar):ToEffect()
        gib:GetSprite().Rotation = MechUtil.GibRNG:RandomInt(360) + 1
        gib.PositionOffset = Vector(0, -23)
        gib.FallingSpeed = MechUtil.GibRNG:RandomFloat() * -2 - 5
        gib.FallingAcceleration = 1.2
        gib.SpriteScale = Vector(.5, .5)

    elseif (familiar.SubType == MechUtil.CustomMinisaacSubTypes.JUDAS and data.CustomMini_UsingBelial) or (familiar.SubType == MechUtil.CustomMinisaacSubTypes.EVE and data.CustomMini_WhoreActive) or familiar.SubType == MechUtil.CustomMinisaacSubTypes.ESAU then
        local tear = Isaac.Spawn(EntityType.ENTITY_TEAR, TearVariant.BLOOD, 0, familiar.Position, (dir * 15) + (familiar.Velocity * .25), familiar):ToTear()
        if tear == nil then
            return
        end
    
        local tearDamage = data.CustomMini_Damage + (data.CustomMini_Damage * .1 * Game():GetLevel():GetAbsoluteStage())
        if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
            tear.CollisionDamage = tearDamage * 2
        else
            tear.CollisionDamage = tearDamage
        end
        tear.Scale = 0.5
        tear.Height = -6
        tear.FallingSpeed = tear.FallingSpeed - .4
        tear:GetData().CustomMini_FiredThis = true

        local tearFlags = TearFlags.TEAR_NORMAL
        if babyBender then
            tearFlags = tearFlags | TearFlags.TEAR_HOMING
            tear.Color = Color(0.4, 0.15, 0.38, 1, 0.27843, 0, 0.4549)
        end
        tear:AddTearFlags(tearFlags)
    elseif familiar.SubType == MechUtil.CustomMinisaacSubTypes.AZAZEL then
        local laser = EntityLaser.ShootAngle(LaserVariant.THICK_RED, familiar.Position, dir:GetAngleDegrees(), 15, Vector(0, -16), familiar)
        laser.CollisionDamage = data.CustomMini_Damage
        laser.MaxDistance = 80
        laser:GetData().CustomMini_SmallLaser = true
        laser.Visible = false
        SFXManager():Stop(SoundEffect.SOUND_BLOOD_LASER)
        SFXManager():Play(SoundEffect.SOUND_BLOOD_LASER_SMALL, .8, 5, false , 1.2)
        if babyBender then
            laser:AddTearFlags(TearFlags.TEAR_HOMING)
            laser.Color = Color(0.4, 0.15, 0.38, .8, 0.27843, 0, 0.4549)
        end
        data.CustomMini_FiredLaser = laser
    elseif familiar.SubType == MechUtil.CustomMinisaacSubTypes.LOST or familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTENSOUL then
        local tear = Isaac.Spawn(EntityType.ENTITY_TEAR, TearVariant.BLUE, 0, familiar.Position, (dir * 15) + (familiar.Velocity * .25), familiar):ToTear()
        if tear == nil then
            return
        end
    
        local tearDamage = data.CustomMini_Damage + (data.CustomMini_Damage * .1 * Game():GetLevel():GetAbsoluteStage())
        if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
            tear.CollisionDamage = tearDamage * 2
        else
            tear.CollisionDamage = tearDamage
        end
        tear.Scale = 0.5
        tear.Height = -6
        tear.FallingSpeed = tear.FallingSpeed - .4
        tear:GetData().CustomMini_FiredThis = true
        tear.Color = Color(.8, .8, .8, .5)
        local tearFlags = TearFlags.TEAR_SPECTRAL
        if babyBender then
            tearFlags = tearFlags | TearFlags.TEAR_HOMING
            tear.Color = Color(0.4, 0.15, 0.38, .8, 0.27843, 0, 0.4549)
        end
        tear:AddTearFlags(tearFlags)

    elseif familiar.SubType == MechUtil.CustomMinisaacSubTypes.EDEN then
        local tearFlags = TearFlags.TEAR_NORMAL
        local tearVar = TearVariant.BLUE
        local roll = familiar:GetDropRNG():RandomFloat()
        if data.CustomMini_EffectChance and  roll < data.CustomMini_EffectChance then
            tearFlags = data.CustomMini_EffectFlags
            tearVar = TearVariant.METALLIC
        end


        local tear = Isaac.Spawn(EntityType.ENTITY_TEAR, tearVar, 0, familiar.Position, (dir * 15) + (familiar.Velocity * .25), familiar):ToTear()
        if tear == nil then
            return
        end
    
        local tearDamage = data.CustomMini_Damage + (data.CustomMini_Damage * .1 * Game():GetLevel():GetAbsoluteStage())
        if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
            tear.CollisionDamage = tearDamage * 2
        else
            tear.CollisionDamage = tearDamage
        end
        if babyBender then
            tearFlags = tearFlags | TearFlags.TEAR_HOMING
            tear.Color = Color(0.4, 0.15, 0.38, 1, 0.27843, 0, 0.4549)
        end
        tear:AddTearFlags(tearFlags)
        tear.Scale = 0.5
        tear.Height = -6
        tear.FallingSpeed = tear.FallingSpeed - .4
        tear:GetData().CustomMini_FiredThis = true
        
    elseif familiar.SubType == MechUtil.CustomMinisaacSubTypes.LILITH then


    elseif familiar.SubType == MechUtil.CustomMinisaacSubTypes.GREED then
        local tearFlags = TearFlags.TEAR_NORMAL
        if babyBender then
            tearFlags = tearFlags | TearFlags.TEAR_HOMING
        end
        for i = 1, 3, 1 do
            local dirMod = dir:Rotated(-10 + (5*i))

            local tear = Isaac.Spawn(EntityType.ENTITY_TEAR, TearVariant.BLUE, 0, familiar.Position, (dirMod * 15) + (familiar.Velocity * .25), familiar):ToTear()
            if tear == nil then
                return
            end
        
            local tearDamage = data.CustomMini_Damage + (data.CustomMini_Damage * .1 * Game():GetLevel():GetAbsoluteStage())
            if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
                tear.CollisionDamage = tearDamage * 2
            else
                tear.CollisionDamage = tearDamage
            end
            tear.Scale = 0.5
            tear.Height = -6
            tear.FallingSpeed = tear.FallingSpeed - .4
            tear:GetData().CustomMini_FiredThis = true
            if babyBender then
                tear:AddTearFlags(tearFlags)
                tear.Color = Color(0.4, 0.15, 0.38, 1, 0.27843, 0, 0.4549)
            end
        end
    elseif familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTEN then
        local tearDamage = data.CustomMini_Damage + (data.CustomMini_Damage * .1 * Game():GetLevel():GetAbsoluteStage())
        local offset = (dir * 20)
        local swing = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MINI_SWING, 0, familiar.Position + offset, Vector.Zero, familiar):ToEffect()
        swing:GetData().MiniSwingDamage = tearDamage
        swing:GetSprite().Rotation = dir:GetAngleDegrees()
        swing.Parent = familiar
        swing.ParentOffset = offset
        swing:FollowParent(familiar)
        SFXManager():Play(SoundEffect.SOUND_SHELLGAME, .8, 5, false , 1.4)
    else
        local tear = Isaac.Spawn(EntityType.ENTITY_TEAR, TearVariant.BLUE, 0, familiar.Position, (dir * 15) + (familiar.Velocity * .25), familiar):ToTear()
        if tear == nil then
            return
        end
    
        local tearDamage = data.CustomMini_Damage + (data.CustomMini_Damage * .1 * Game():GetLevel():GetAbsoluteStage())
        if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and familiar.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_BFFS) then
            tear.CollisionDamage = tearDamage * 2
        else
            tear.CollisionDamage = tearDamage
        end
        tear.Scale = 0.5
        tear.Height = -6
        tear.FallingSpeed = tear.FallingSpeed - .4
        tear:GetData().CustomMini_FiredThis = true
        local tearFlags = TearFlags.TEAR_NORMAL
        if babyBender then
            tearFlags = tearFlags | TearFlags.TEAR_HOMING
            tear.Color = Color(0.4, 0.15, 0.38, 1, 0.27843, 0, 0.4549)
        end
        tear:AddTearFlags(tearFlags)
    end


end

function CustomMini:ShootWisp(familiar, dir)
    local wisps = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, FamiliarVariant.WISP, MechUtil.Items.CHARACTERSHEET, false, false)


    for key, value in pairs(wisps) do
        if value.SpawnerEntity and value.SpawnerEntity:ToFamiliar() and GetPtrHash(value.SpawnerEntity:ToFamiliar()) == GetPtrHash(familiar) then
            local wisp = value:ToFamiliar()
            if wisp then
                local babyBender = false
                if wisp.SpawnerEntity and wisp.SpawnerEntity:ToPlayer() and wisp.SpawnerEntity:ToPlayer():HasTrinket(TrinketType.TRINKET_BABY_BENDER) then
                    babyBender = true
                end
                local tear =  wisp:FireProjectile(dir)
                tear.Velocity = (dir * 15) + (familiar.Velocity * .25)
                tear.Scale = 0.5
                tear.Height = -6
                tear.FallingSpeed = tear.FallingSpeed - .4
                tear:GetData().CustomMini_FiredThis = true
                wisp:GetData().MiniWisp_LastFiredFrame = Game():GetFrameCount()
                wisp:PlayShootAnim(Direction.RIGHT)
                local tearFlags = TearFlags.TEAR_NORMAL
                if babyBender then
                    tearFlags = tearFlags | TearFlags.TEAR_HOMING
                    tear.Color = Color(0.4, 0.15, 0.38, 1, 0.27843, 0, 0.4549)
                end
                tear:AddTearFlags(tearFlags)
            end
        end
    end


end

function CustomMini:HeadTowardsTargetPos(familiar)
    local data = familiar:GetData()
    local s = familiar:GetSprite()
    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTEN and s:GetAnimation() == "ExitBody" then
        return
    end

    if data.CustomMini_TargetPos then
        local pathFind = familiar:GetPathFinder()
        
        pathFind:FindGridPath(data.CustomMini_TargetPos, data.CustomMini_Speed, 1, true)
        data.CustonmMini_AddedSpeed = data.CustonmMini_AddedSpeed + (familiar.Velocity * GLOBAL_SPEED_MOD)
       
    end
end

function CustomMini:PreventOverlap(familiar)
    local data = familiar:GetData()
    local s = familiar:GetSprite()

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTEN and s:GetAnimation() == "ExitBody" then
        return
    end

    local otherMinis = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, -1, false, false)

    for key, value in pairs(otherMinis) do
        
        

        local diffVect = value.Position - familiar.Position
        local distance = diffVect:Length()
        local dir = diffVect:Normalized()
        if distance < PUSH_RADIUS then
            local pushDist = PUSH_RADIUS - distance

            if not data.CustonmMini_AddedSpeed then
                data.CustonmMini_AddedSpeed = Vector.Zero
            end

            data.CustonmMini_AddedSpeed = data.CustonmMini_AddedSpeed - (PUSH_POWER * pushDist * dir)
        end
        
    end

end

function CustomMini:RecordSpeed(familiar)
    local data = familiar:GetData()
    data.CustomMini_CurrentSpeed = familiar.Velocity
end

function CustomMini:UpdateSpeed(familiar)
    local data = familiar:GetData()
    if not data.CustonmMini_AddedSpeed then
        data.CustonmMini_AddedSpeed = Vector.Zero
    end
    familiar.Velocity = MechUtil.Funcs:Lerpv(data.CustomMini_CurrentSpeed, data.CustonmMini_AddedSpeed, .4)
    data.CustonmMini_AddedSpeed = Vector.Zero
end

function CustomMini:PostTearUpdateCustomMini(tear)
    CustomMini:SetupFirstFrameParamsCustomMiniTear(tear)
end

function CustomMini:SetupFirstFrameParamsCustomMiniTear(tear)
    if tear.FrameCount ~= 0 or not tear:GetData().CustomMini_FiredThis then
        return
    end
    tear:ResetSpriteScale()
end

function CustomMini:OnRoomEnter(familiar)

    local data = familiar:GetData()
    data.CustomMini_State = STATES.IDLE
    data.CustomMini_Target = nil

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.ISAAC or familiar.SubType == MechUtil.CustomMinisaacSubTypes.LOST then
       if Game():GetRoom():GetType() == RoomType.ROOM_TREASURE or Game():GetRoom():GetType() == RoomType.ROOM_LIBRARY or Game():GetRoom():GetType() == RoomType.ROOM_PLANETARIUM or Game():GetRoom():GetType() == RoomType.ROOM_DEVIL or Game():GetRoom():GetType() == RoomType.ROOM_ANGEL then
        CustomMini:DiceCheck(familiar)
       end
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.APOLLYON then
        if Game():GetRoom():GetType() == RoomType.ROOM_TREASURE or Game():GetRoom():GetType() == RoomType.ROOM_LIBRARY or Game():GetRoom():GetType() == RoomType.ROOM_PLANETARIUM or Game():GetRoom():GetType() == RoomType.ROOM_DEVIL or Game():GetRoom():GetType() == RoomType.ROOM_ANGEL then
            CustomMini:VoidCheck(familiar)
        end
     end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.JUDAS then
        CustomMini:BelialCheck(familiar)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.EVE then
        familiar:GetSprite():GetLayer("CostumeBird"):SetVisible(true)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LAZARUS then
       data.CustomMini_AnemicActive = false
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LOST then
        CustomMini:RespawnMantle(familiar)
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LILITH then
        data.CustomMini_LastIncubus = nil
        CustomMini:SpawnIncubus(familiar)
        CustomMini:FriendBoxCheck(familiar)
    end

end

function CustomMini:OnLevelEnter(familiar)
    local data = familiar:GetData()
    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.SAMSON then
        data.CustomMini_Damage = SAMSONBASEDMG
    end

    if familiar.SubType == MechUtil.CustomMinisaacSubTypes.LAZARUS then
        if familiar:GetSprite():GetLayer("CostumeBlood"):IsVisible() then
            familiar:GetData().CustomMini_Damage = familiar:GetData().CustomMini_Damage - .5
            familiar:GetSprite():GetLayer("CostumeBlood"):SetVisible(false)
        end
        
    end
    
end

function CustomMini:DiceCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.ISAAC and familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LOST then
        return
    end
    local data = familiar:GetData()

    if data.CustomMini_PlayingExtraAnim then
        return
    end


    local level = Game():GetLevel()
    local player = familiar.SpawnerEntity:ToPlayer()
    local floorData = SaveManager.GetFloorSave()
    if not floorData then
        floorData = {}
    end
    if not floorData.minisaacDiceCheckedRooms then
        floorData.minisaacDiceCheckedRooms = {}
    end


    for index, value in ipairs(floorData.minisaacDiceCheckedRooms) do
        if level:GetCurrentRoomIndex() == value then
            return
        end
    end

    table.insert(floorData.minisaacDiceCheckedRooms, level:GetCurrentRoomIndex())

    if familiar:GetDropRNG():RandomFloat() > .5 then
        data.CustomMini_PlayingExtraAnim = true
        familiar:GetSprite():Play("UseItem")
        player:UseCard(Card.CARD_SOUL_ISAAC, UseFlag.USE_NOANIM | UseFlag.USE_NOANNOUNCER | UseFlag.USE_MIMIC)
        SFXManager():Play(SoundEffect.SOUND_SHELLGAME, .8, 5, false , 1.2)
    end

end

function CustomMini:YumCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.MAGGIE then
        return
    end

    local data = familiar:GetData()

    if data.CustomMini_PlayingExtraAnim then
        return
    end

    if familiar:GetDropRNG():RandomFloat() < .25 then
        data.CustomMini_PlayingExtraAnim = true
        familiar:GetSprite():Play("UseItem")
        familiar:AddHealth(2)

        local playerList = MechUtil.Funcs:GetPlayerList()
        for i = 0, #playerList do
            local player = playerList[i]
            player:AddHearts(1)
        end

        local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, -1 ,false , false)
        for miniKey, minisaac in pairs(minisaacs) do
            if GetPtrHash(minisaac) ~= GetPtrHash(familiar) then
                if CustomMini:HealableBaby(minisaac.SubType) then
                    local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 0, Vector(minisaac.Position.X, minisaac.Position.Y - 30), Vector.Zero, nil)
                    indicator.SpriteScale = Vector(.5, .5)
                    minisaac:AddHealth(1)
                    minisaac:SetColor(Color(1, .2, .2), 15, 1, true, false)
                end
            end
        end

        SFXManager():Play(SoundEffect.SOUND_VAMP_GULP, .8, 5, false , 1.2)
    end

end

function CustomMini:PaperClipCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.CAIN then
        return
    end
  

    local data = familiar:GetData()

    if not data.CustomMini_Target then
        return
    end

    local pickup = data.CustomMini_Target:ToPickup()

    if not pickup or not pickup.Variant == PickupVariant.PICKUP_LOCKEDCHEST or not pickup.SubType == ChestSubType.CHEST_CLOSED then
        data.CustomMini_State = STATES.IDLE
        data.CustomMini_Target = nil
        return
    end


    local distance = (familiar.Position - data.CustomMini_Target.Position):Length()

    if distance < PUSH_RADIUS then
        local player = familiar.SpawnerEntity:ToPlayer()
        pickup:TryOpenChest(player)
        data.CustomMini_State = STATES.IDLE
        data.CustomMini_Target = nil


        local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, -1 ,false , false)
        for miniKey, minisaac in pairs(minisaacs) do
            if GetPtrHash(minisaac) ~= GetPtrHash(familiar) then
                if minisaac.SubType == MechUtil.CustomMinisaacSubTypes.CAIN and minisaac:GetData().CustomMini_State == STATES.INTERACT then
                    minisaac:GetData().CustomMini_State = STATES.IDLE
                    minisaac:GetData().CustomMini_Target = nil
                end
            end
        end

    end
    
end

function CustomMini:BelialCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.JUDAS then
        return
    end

    local data = familiar:GetData()
    local s = familiar:GetSprite()
    if familiar:GetDropRNG():RandomFloat() > .5 and not Game():GetRoom():IsClear() then
        data.CustomMini_PlayingExtraAnim = true
        data.CustomMini_UsingBelial = true
        familiar:GetSprite():Play("UseItem")
        SFXManager():Play(SoundEffect.SOUND_DEVIL_CARD, .8, 5, false , 1.2)
        s:GetLayer("Costume"):SetVisible(true)
        data.CustomMini_Damage = 3.7
    else
        data.CustomMini_Damage = 2.7
        data.CustomMini_UsingBelial = false
        s:GetLayer("Costume"):SetVisible(false)
    end

end

function CustomMini:PoopCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.BLUEBABY then
        return
    end

    local data = familiar:GetData()
    local s = familiar:GetSprite()
    data.CustomMini_PlayingExtraAnim = true
    familiar:GetSprite():Play("UseItem")
    SFXManager():Play(SoundEffect.SOUND_FART, .8, 5, false , 1.2)

    local poop = Isaac.Spawn(EntityType.ENTITY_POOP, EntityPoopVariant.NORMAL, -1, familiar.Position, Vector.Zero, familiar)
    poop.SizeMulti = Vector(.5, .5)
    poop.SpriteScale = Vector(.5, .5)
end

function CustomMini:WhoreCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.EVE then
        return
    end
    local data = familiar:GetData()
    local s = familiar:GetSprite()

    if not data.CustomMini_WhoreActive and  familiar.HitPoints <= 2 then

        SFXManager():Play(SoundEffect.SOUND_BLACK_POOF, .8, 5, false , 1.2)

        local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF04, -1, familiar.Position, Vector.Zero, familiar)
        poof:SetColor(Color(.1, .1, .1, 1, 0, 0, 0), 30, 1, false, false)

        data.CustomMini_WhoreActive = true
        data.CustomMini_Damage = 2.75
        data.CustomMini_Speed = 1.53
        s:GetLayer("CostumeDevilHorns"):SetVisible(true)
        s:GetLayer("CostumeDevilFace"):SetVisible(true)
        s:GetLayer("CostumeDevilBody"):SetVisible(true)
    elseif data.CustomMini_WhoreActive and familiar.HitPoints > 2 then
        data.CustomMini_WhoreActive = false
        data.CustomMini_Damage = 1.5
        data.CustomMini_Speed = 1.23
        s:GetLayer("CostumeDevilHorns"):SetVisible(false)
        s:GetLayer("CostumeDevilFace"):SetVisible(false)
        s:GetLayer("CostumeDevilBody"):SetVisible(false)
    end

end

function CustomMini:DeadBirdCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.EVE then
        return
    end

    local s = familiar:GetSprite()
    local birdPresent = s:GetLayer("CostumeBird"):IsVisible()

    if birdPresent ~= true then
        return
    end

    s:GetLayer("CostumeBird"):SetVisible(false)
    local bird = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC_DEADBIRD, -1, familiar.Position, Vector.Zero, familiar)

end

function CustomMini:BloodyLustCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.SAMSON then
        return
    end

    local data = familiar:GetData()

    local color = familiar:GetSprite().Color

   
    data.CustomMini_Damage = data.CustomMini_Damage + BLOODYLUSTINC

end

function CustomMini:BloodyLustTint(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.SAMSON then
        return
    end

    local data = familiar:GetData()
    local s = familiar:GetSprite()


    local tintAmt = BLOODYLUSTTINTINC * (data.CustomMini_Damage - SAMSONBASEDMG) / BLOODYLUSTINC

    s.Color:SetColorize(1, 0, 0, tintAmt)
end

function CustomMini:AnemicCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LAZARUS then
        return
    end

    local data = familiar:GetData()

    data.CustomMini_AnemicActive = true

end

function CustomMini:AnemicLeak(familiar)
    local data = familiar:GetData()

    if not data.CustomMini_AnemicActive then
        if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LAZARUS or not familiar:GetSprite():GetLayer("CostumeBlood"):IsVisible() then
            return
        end
    end

    if not data.CustomMini_AnemicNextLeakTS or Game():GetFrameCount() >= data.CustomMini_AnemicNextLeakTS then
        local blood = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.PLAYER_CREEP_RED, 0, familiar.Position, Vector.Zero, familiar):ToEffect()
        if blood then
            blood.Size = blood.Size * .5
            blood.SpriteScale = blood.SpriteScale * .5
            blood.CollisionDamage = 1.5
            blood:Update()
        end

        data.CustomMini_AnemicNextLeakTS = Game():GetFrameCount() + familiar:GetDropRNG():RandomInt(ANEMIC_DELAY_MIN, ANEMIC_DELAY_MAX)
    end

end

function CustomMini:LazResCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LAZARUS then
        return
    end
    local data = familiar:GetData()
    local s = familiar:GetSprite()
    if familiar:HasMortalDamage() and not s:GetLayer("CostumeBlood"):IsVisible() then
        
        

        SFXManager():Play(SoundEffect.SOUND_DEATH_BURST_LARGE, .8, 5, false , 1.2)

        local bloodExplode = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF02, 5, familiar.Position, Vector.Zero, familiar):ToEffect()
        if bloodExplode then
            bloodExplode.Size = bloodExplode.Size * .5
            bloodExplode.SpriteScale = bloodExplode.SpriteScale * .5
            bloodExplode:Update()
        end
       

        local minisaac = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, MechUtil.CustomMinisaacSubTypes.LAZARUS, familiar.Position, Vector.Zero, familiar.SpawnerEntity):ToFamiliar()
        if minisaac then
            minisaac.HitPoints = 2
            minisaac.MaxHitPoints = math.max(familiar.MaxHitPoints - 2, 2)
            minisaac:GetSprite():GetLayer("CostumeBlood"):SetVisible(true)
            minisaac:GetData().CustomMini_Damage = data.CustomMini_Damage + .8
        end
        
    end
    
end

function CustomMini:MantleCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LOST then
        return false
    end
    local s = familiar:GetSprite()
    if s:GetLayer("Mantle"):IsVisible() then
        return true
    end

    return false
end

function CustomMini:RespawnMantle(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LOST then
        return
    end
    local s = familiar:GetSprite()
    s:GetLayer("Mantle"):SetVisible(true)
end

function CustomMini:SpawnIncubus(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LILITH then
        return
    end
    local data = familiar:GetData()
    local incubus = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC_INCUBUS, -1, familiar.Position, Vector.Zero, familiar)
    data.CustomMini_LastIncubus = incubus
    incubus:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
end

function CustomMini:FriendBoxCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.LILITH then
        return
    end

    local data = familiar:GetData()
    if familiar:GetDropRNG():RandomFloat() < .33 and not Game():GetRoom():IsClear() then
        data.CustomMini_PlayingExtraAnim = true
        familiar:GetSprite():Play("UseItem")
        CustomMini:SpawnIncubus(familiar)
        SFXManager():Play(SoundEffect.SOUND_SHELLGAME, .8, 5, false , 1.2)
    end

end

function CustomMini:NickelCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.GREED then
        return
    end

    local data = familiar:GetData()

    if data.CustomMini_PlayingExtraAnim then
        return
    end

    data.CustomMini_PlayingExtraAnim = true
    familiar:GetSprite():Play("UseItem")
    
    if familiar:GetDropRNG():RandomFloat() < .5 then
        local spawnPos = Game():GetRoom():FindFreePickupSpawnPosition(familiar.Position)
        local penny = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_PENNY, spawnPos, Vector.Zero, familiar)
    end

    SFXManager():Play(SoundEffect.SOUND_SHELLGAME, .8, 5, false , 1.2)

    

end


function CustomMini:VoidCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.APOLLYON then
        return
    end
    local data = familiar:GetData()

    if data.CustomMini_PlayingExtraAnim then
        return
    end


    local level = Game():GetLevel()
    local player = familiar.SpawnerEntity:ToPlayer()
    local floorData = SaveManager.GetFloorSave()
    if not floorData then
        floorData = {}
    end
    if not floorData.minisaacVoidCheckedRooms then
        floorData.minisaacVoidCheckedRooms = {}
    end


    for index, value in ipairs(floorData.minisaacVoidCheckedRooms) do
        if level:GetCurrentRoomIndex() == value then
            return
        end
    end

    table.insert(floorData.minisaacVoidCheckedRooms, level:GetCurrentRoomIndex())

    data.CustomMini_PlayingExtraAnim = true
    familiar:GetSprite():Play("UseItem")
    SFXManager():Play(SoundEffect.SOUND_SHELLGAME, .8, 5, false , 1.2)

    local items = Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE)

    for index, value in ipairs(items) do
        local randOutcome = familiar:GetDropRNG():RandomInt(0, 2)
        if randOutcome == 0 then
            data.CustomMini_Speed = data.CustomMini_Speed + .2
        elseif randOutcome == 1 then
            data.CustomMini_MaxFireDelay = data.CustomMini_MaxFireDelay - 1
        else
            data.CustomMini_Damage = data.CustomMini_Damage + .5
        end


        local voidPip = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.VOID_PIP, 0, value.Position, Vector.Zero, nil)
        voidPip:GetData().voidpip_Target = familiar
    end

end

function CustomMini:CheckExitBody(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.FORGOTTEN or Game():IsPaused() then
        return
    end

    if familiar:GetSprite():GetAnimation() == "ExitBody" then
        return
    end

    if not (familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and Input.IsActionTriggered(ButtonAction.ACTION_DROP, familiar.SpawnerEntity:ToPlayer().ControllerIndex)) then
        return
    end

    local data = familiar:GetData()

    if data.CustomMini_PlayingExtraAnim then
        return
    end

    data.CustomMini_PlayingExtraAnim = true
    familiar:GetSprite():Play("ExitBody", true)
    data.CustomMini_TargetPos = nil
    local soul = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, MechUtil.CustomMinisaacSubTypes.FORGOTTENSOUL, familiar.Position, Vector.Zero, familiar.SpawnerEntity)
    soul:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
    data.CustomMini_Soul = soul
    soul:GetData().CustomMini_Body = familiar
    soul:SetColor(Color(1, 1, 1), 30, 1, true, false)
    data.CustomMini_ExitBodyFrame = Game():GetFrameCount()

end

function CustomMini:CheckReturnBody(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.FORGOTTEN or Game():IsPaused() then
        return
    end
    if familiar:GetSprite():GetAnimation() ~= "ExitBody" then
        return
    end

    local data = familiar:GetData()

    if data.CustomMini_ExitBodyFrame and Game():GetFrameCount() - data.CustomMini_ExitBodyFrame < IFRAMES then
        return
    end

    if not data.CustomMini_Soul:Exists() or (familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() and Input.IsActionTriggered(ButtonAction.ACTION_DROP, familiar.SpawnerEntity:ToPlayer().ControllerIndex)) then
        if data.CustomMini_Soul:Exists() then
            data.CustomMini_Soul:Remove()
            local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MINI_DISAPPEAR, 0, data.CustomMini_Soul.Position, Vector.Zero, nil)
            poof:GetSprite().Offset = Vector(0, -8)
        end
        data.CustomMini_PlayingExtraAnim = false
        familiar:SetColor(Color(1, 1, 1), 30, 1, true, false)
        --data.CustonmMini_LastDamaged = Game():GetFrameCount()
    end
end

function CustomMini:CheckHasBody(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.FORGOTTENSOUL then
        return
    end
    local data = familiar:GetData()
    if not data.CustomMini_Body or not data.CustomMini_Body:Exists() then
        familiar:Remove()
    end
end

function CustomMini:RenderChain(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.FORGOTTEN or familiar:HasMortalDamage() then
        return
    end

    local data = familiar:GetData()

    if familiar:GetSprite():GetAnimation() ~= "ExitBody" then
        if data.CustomMini_ChainEffects then
            for key, value in pairs(data.CustomMini_ChainEffects) do
                if value and value:Exists() and value:GetSprite():GetAnimation() ~= "Disappear" then
                    value:GetSprite():Play("Disappear", true)
                end
                if not value:GetSprite():IsFinished("Disappear") then
                    data.CustomMini_ChainEffects[key].Velocity = (familiar.Position - data.CustomMini_ChainEffects[key].Position) / 2
                elseif data.CustomMini_ChainEffects[key].Velocity ~= Vector.Zero then
                    data.CustomMini_ChainEffects[key].Velocity = Vector.Zero 
                end
            end
        end
        return
    else
        if not data.CustomMini_ChainEffects then
            data.CustomMini_ChainEffects = {}
            for i = 1, 5, 1 do
                data.CustomMini_ChainEffects[i] = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MINI_CHAIN, 0, familiar.Position, Vector.Zero, familiar)
                data.CustomMini_ChainEffects[i]:GetSprite().Offset = Vector(0, -6)
            end
        else
            local offset = nil
            if data.CustomMini_Soul:Exists() then
                local distToSoul = data.CustomMini_Soul.Position - familiar.Position
                offset = distToSoul / 6
            end

            for i = 1, 5, 1 do
                if not data.CustomMini_ChainEffects[i]:Exists() then
                    data.CustomMini_ChainEffects[i] = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MINI_CHAIN, 0, familiar.Position, Vector.Zero, familiar)
                    data.CustomMini_ChainEffects[i]:GetSprite().Offset = Vector(0, -6)
                end
                if data.CustomMini_ChainEffects[i]:GetSprite():GetAnimation() ~= "Idle" then
                    data.CustomMini_ChainEffects[i]:GetSprite():Play("Idle", true)
                    data.CustomMini_ChainEffects[i].Position = familiar.Position
                end

                if offset then
                    local targetPos = familiar.Position + (offset * (i))
                    data.CustomMini_ChainEffects[i].Velocity = (targetPos - data.CustomMini_ChainEffects[i].Position) / 2
                end
                
            end

        end
    end

end

function CustomMini:DeathCheck(familiar)
    if familiar:HasMortalDamage() then
        SFXManager():Stop(SoundEffect.SOUND_BABY_HURT)
        SFXManager():Play(SoundEffect.SOUND_BABY_HURT, .6, 5, false , 1.4)

        if familiar.SubType == MechUtil.CustomMinisaacSubTypes.FORGOTTENSOUL then
            local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.MINI_DISAPPEAR, 0, familiar.Position, Vector.Zero, nil)
            poof:GetSprite().Offset = Vector(0, -8)
        end

        local data = familiar:GetData()
        if data.CustomMini_ChainEffects then
            for key, value in pairs(data.CustomMini_ChainEffects) do
                value:Remove()
            end
        end
    end
end

function CustomMini:ChainPull(familiar)


    local data = familiar:GetData()
    local s = familiar:GetSprite()

    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.FORGOTTENSOUL then
        return
    end

    if not data.CustomMini_Body or not data.CustomMini_Body:Exists() then
        return
    end

    local diffVect = data.CustomMini_Body.Position - familiar.Position
    local distance = diffVect:Length()
    local dir = diffVect:Normalized()
    if distance > CHAIN_RANGE then

        local pullVel = dir * ((distance - CHAIN_RANGE) * CHAIN_PULL)

        if not data.CustonmMini_AddedSpeed then
            data.CustonmMini_AddedSpeed = Vector.Zero
        end

        data.CustonmMini_AddedSpeed = data.CustonmMini_AddedSpeed + pullVel
    end

   
end

function CustomMini:VirtueCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.BETHANY then
        return
    end

    local data = familiar:GetData()

    if data.CustomMini_PlayingExtraAnim then
        return
    end

    if familiar:GetDropRNG():RandomFloat() < .25 then
        data.CustomMini_PlayingExtraAnim = true
        familiar:GetSprite():Play("UseItem")
       
        if familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() then
            local player = familiar.SpawnerEntity:ToPlayer()
            local wisp = player:AddWisp(MechUtil.Items.CHARACTERSHEET, familiar.Position, false, false)
            wisp:RemoveFromOrbit()
            wisp:AddToOrbit(8)
            wisp.SpawnerEntity = familiar
        end
        SFXManager():Play(SoundEffect.SOUND_SHELLGAME, .8, 5, false , 1.2)
    end

end

function CustomMini:BrotherCheck(familiar)
    if familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.JACOB and familiar.SubType ~= MechUtil.CustomMinisaacSubTypes.ESAU then
        return
    end

    local data = familiar:GetData()

    if not data.CustomMini_Brother then
        local potentialBroSubType = MechUtil.CustomMinisaacSubTypes.ESAU
        if familiar.SubType == MechUtil.CustomMinisaacSubTypes.ESAU then
            potentialBroSubType = MechUtil.CustomMinisaacSubTypes.JACOB
        end

        local potentialBros = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, potentialBroSubType)
        for index, value in ipairs(potentialBros) do
            if not value:GetData().CustomMini_Brother then
                data.CustomMini_Brother = value
                value:GetData().CustomMini_Brother = familiar
                return
            end
        end

    elseif not data.CustomMini_Brother:Exists() then
        familiar:Die()
    end


    if not data.CustomMini_Brother then
        familiar:Remove()
    end
end

return CustomMini