local MechUtil = require("mechasaac_scripts.common")
local Resupply = {}

local dropCountPicker = WeightedOutcomePicker()
dropCountPicker:AddOutcomeWeight(2, 30)
dropCountPicker:AddOutcomeWeight(3, 50)
dropCountPicker:AddOutcomeWeight(4, 30)

local dropPicker = WeightedOutcomePicker()

dropPicker:AddOutcomeWeight(1, 96) --Key
dropPicker:AddOutcomeWeight(2, 2) --Gold Key
dropPicker:AddOutcomeWeight(3, 2) --Charged Key
dropPicker:AddOutcomeWeight(4, 40) --heart
dropPicker:AddOutcomeWeight(5, 40) --half heart
dropPicker:AddOutcomeWeight(6, 7) --soul heart
dropPicker:AddOutcomeWeight(7, 2) -- eternal heart
dropPicker:AddOutcomeWeight(8, 4) -- double heart
dropPicker:AddOutcomeWeight(9, 1) -- black heart
dropPicker:AddOutcomeWeight(10, 1) -- gold heart
dropPicker:AddOutcomeWeight(11, 2) -- half soul heart
dropPicker:AddOutcomeWeight(12, 1) -- scared heart
dropPicker:AddOutcomeWeight(13, 1) -- blended heart
dropPicker:AddOutcomeWeight(14, 1) -- bone heart
dropPicker:AddOutcomeWeight(15, 1) -- rotten heart
dropPicker:AddOutcomeWeight(16, 74) --bomb
dropPicker:AddOutcomeWeight(17, 12) --double bomb
dropPicker:AddOutcomeWeight(18, 1) --golden bomb


local dropInfo = {}


--Callback Funcs--
function Resupply:PostPickupInitStratChest(pickup)
    Resupply:InitDrops(pickup)
    if pickup.SubType == ChestSubType.CHEST_OPENED then
        pickup:Remove()
    end
    
end

function Resupply:PostPickupUpdateStratChest(pickup)
    Resupply:HandleAnimation(pickup)
end

function Resupply:PostPickupSelectionStratChest(pickup, variant, subtype)

end

function Resupply:PrePickupCollisionStratChest(pickup, collider, low)
    Resupply:CheckPlayerOpenChest(pickup, collider, low)
end

function Resupply:PostPickupRenderStratChest(pickup, offset)
    Resupply:RenderGuppyPreview(pickup, offset)
end

function Resupply:PrePickupGetLootList(pickup)
    if pickup.Variant == MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST then
        return Resupply:GetLootList(pickup)
    end
end

--Pickup Funcs--
function Resupply:HandleAnimation(pickup)
    local s = pickup:GetSprite()
    if pickup.SubType == ChestSubType.CHEST_OPENED and s:IsPlaying("Idle") then
        s:Play("Opened", true)
    end
    if s:IsFinished("Open") then
        s:Play("Opened", true)
    end
    if pickup.SubType == ChestSubType.CHEST_CLOSED and s:IsPlaying("Opened") then
        s:Play("Appear", true)
    end
    if s:IsFinished("Appear") then
        s:Play("Idle", true)
    end
end


function Resupply:InitDropInfo()
    if not dropInfo.Init then
        dropInfo = {
            KEY = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_KEY, SubType=KeySubType.KEY_NORMAL, Anm2="005.031_key"},
            DOUBLEKEY = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_KEY, SubType=KeySubType.KEY_DOUBLEPACK, Anm2="005.033_keyring"},
            GOLDKEY = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_KEY, SubType=KeySubType.KEY_GOLDEN, Anm2="005.032_golden key"},
            CHARGEDKEY = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_KEY, SubType=KeySubType.KEY_CHARGED, Anm2="005.034_chargedkey",AnimationFrame = 14, Unlocked=Isaac.GetPersistentGameData():Unlocked(Achievement.CHARGED_KEY), Replacement="KEY"},
            HEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_FULL, Anm2="005.011_heart"},
            HALFHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_HALF, Anm2="005.012_heart (half)"},
            SOULHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_SOUL, Anm2="005.013_heart (soul)"},
            ETERNALHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_ETERNAL, Anm2="005.014_heart (eternal)"},
            DOUBLEHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_DOUBLEPACK, Anm2="005.015_double heart"},
            BLACKHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_BLACK, Anm2="005.016_black heart"},
            GOLDHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_GOLDEN, Anm2="005.017_goldheart", Unlocked=Isaac.GetPersistentGameData():Unlocked(Achievement.GOLDEN_HEARTS), Replacement="SOULHEART"},
            HALFSOULHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_HALF_SOUL, Anm2="005.018_heart (halfsoul)", Unlocked=Isaac.GetPersistentGameData():Unlocked(Achievement.EVERYTHING_IS_TERRIBLE), Replacement="SOULHEART"},
            SCAREDHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_SCARED, Anm2="005.020_scared heart", Unlocked=Isaac.GetPersistentGameData():Unlocked(Achievement.SCARED_HEART), Replacement="HEART"},
            BLENDEDHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_BLENDED, Anm2="005.019_blended heart"},
            BONEHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_BONE, Anm2="005.01a_bone heart", Unlocked=Isaac.GetPersistentGameData():Unlocked(Achievement.BONE_HEARTS), Replacement="HEART"},
            ROTTENHEART = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_HEART, SubType=HeartSubType.HEART_BONE, Anm2="005.01b_rotten heart", Unlocked=Isaac.GetPersistentGameData():Unlocked(Achievement.ROTTEN_HEARTS), Replacement="HEART"},
            BOMB = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_BOMB, SubType=BombSubType.BOMB_NORMAL, Anm2="005.041_bomb"},
            DOUBLEBOMB = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_BOMB, SubType=BombSubType.BOMB_DOUBLEPACK, Anm2="005.042_double bomb"},
            GOLDBOMB = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_BOMB, SubType=BombSubType.BOMB_GOLDEN, Anm2="005.043_golden bomb", Unlocked=Isaac.GetPersistentGameData():Unlocked(Achievement.GOLDEN_BOMBS), Replacement="BOMB"},
            FLY = {Type="Enemy", Id=EntityType.ENTITY_ATTACKFLY, Variant=0, SubType=0, Anm2="018.000_attack fly", Animation = "Fly" },
        }
        dropInfo.Init = true
    end
end


function Resupply:InitDrops(pickup)
    Resupply:InitDropInfo()
    local data = pickup:GetData()
    data.StratSupplyDrops = {}
    local dropRNG = RNG()
    local phantomRNG = RNG()
    dropRNG:SetSeed(pickup.InitSeed, MechUtil.RECOMMENDED_SHIFT_IDX)
    local dropCountMult = 1

    local phantomSeed1
    if pickup.InitSeed > 1 then
        phantomSeed1 = pickup.InitSeed - 1
    else 
        phantomSeed1 = pickup.InitSeed + 1
    end
    if PlayerManager.AnyoneHasTrinket(TrinketType.TRINKET_POKER_CHIP) then
        phantomRNG:SetSeed(phantomSeed1, MechUtil.RECOMMENDED_SHIFT_IDX)
        if phantomRNG:RandomInt(2) == 1 then
            table.insert(data.StratSupplyDrops, dropInfo.FLY)
            return
        else
            dropCountMult = dropCountMult * 2
        end
    end

    if PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_MOMS_KEY) then
        dropCountMult = dropCountMult * 2
    end

    local dropCount = dropCountPicker:PickOutcome(dropRNG) * dropCountMult
    for i=1,dropCount do
        table.insert(data.StratSupplyDrops, Resupply:GetPickupData(dropRNG))
    end

end

function Resupply:GetPickupData(rng)
    local outcome = dropPicker:PickOutcome(rng)
    local selectedInfo = {}
    if outcome == 1 then
        selectedInfo = dropInfo.KEY
        if PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_HUMBLEING_BUNDLE) and rng:PhantomFloat() < .5 then
            selectedInfo = dropInfo.DOUBLEKEY
        end
    elseif outcome == 2 then
        selectedInfo = dropInfo.GOLDKEY
    elseif outcome == 3 then
        selectedInfo = dropInfo.CHARGEDKEY
    elseif outcome == 4 then
        selectedInfo = dropInfo.HEART
        if PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_HUMBLEING_BUNDLE) and rng:PhantomFloat() < .5 then
            selectedInfo = dropInfo.DOUBLEHEART
        end
    elseif outcome == 5 then
        selectedInfo = dropInfo.HALFHEART
    elseif outcome == 6 then
        selectedInfo = dropInfo.SOULHEART
    elseif outcome == 7 then
        selectedInfo = dropInfo.ETERNALHEART
    elseif outcome == 8 then
        selectedInfo = dropInfo.DOUBLEHEART
    elseif outcome == 9 then
        selectedInfo = dropInfo.BLACKHEART
    elseif outcome == 10 then
        selectedInfo = dropInfo.GOLDHEART
    elseif outcome == 11 then
        selectedInfo = dropInfo.HALFSOULHEART
    elseif outcome == 12 then
        selectedInfo = dropInfo.SCAREDHEART
    elseif outcome == 13 then
        selectedInfo = dropInfo.BLENDEDHEART
    elseif outcome == 14 then
        selectedInfo = dropInfo.BONEHEART
    elseif outcome == 15 then
        selectedInfo = dropInfo.ROTTENHEART
    elseif outcome == 16 then
        selectedInfo = dropInfo.BOMB
        if PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_BOGO_BOMBS) then
            selectedInfo = dropInfo.DOUBLEBOMB
        elseif PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_HUMBLEING_BUNDLE) and rng:PhantomFloat() < .5 then
            selectedInfo = dropInfo.DOUBLEBOMB
        end
    elseif outcome == 17 then
        selectedInfo = dropInfo.DOUBLEBOMB
    elseif outcome == 18 then
        selectedInfo = dropInfo.GOLDBOMB
    end

    if selectedInfo.Unlocked ~= nil and not selectedInfo.Unlocked then
        selectedInfo = dropInfo[selectedInfo.Replacement]
    end

    return selectedInfo
end

function Resupply:OpenChest(pickup)
    if not pickup:GetData().StratSupplyDrops then
        Resupply:InitDrops(pickup)
    end

    local drops = pickup:GetData().StratSupplyDrops

    --Spawn drops
    for index, value in ipairs(drops) do
        
        local vel = pickup:GetDropRNG():RandomVector():Rotated((index / #drops * 360) + (-90 + math.random(90))):Resized(math.random(3,6))
        local IType, IVar, ISub = 5, 0, 0
        local SpawnPos = pickup.Position
        if drops[index].Type == "Pickup" then
            IType, IVar, ISub = drops[index].Id, drops[index].Variant, drops[index].SubType
        elseif drops[index].Type == "Enemy" then
            IType, IVar, ISub = drops[index].Id, drops[index].Variant or IVar, drops[index].SubType or ISub
            local player = Game():GetNearestPlayer(pickup.Position)
            SpawnPos = SpawnPos + (pickup.Position - player.Position):Resized(10)
        end
        local pickup = Isaac.Spawn(IType, IVar, ISub, SpawnPos, vel, Isaac.GetPlayer(0))

    end

    --Heal existing helldivers
    local existingRecruits = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, MechUtil.CustomMinisaacSubTypes.HELLDIVER)
    for index, minisaac in ipairs(existingRecruits) do
        local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 0, Vector(minisaac.Position.X, minisaac.Position.Y - 30), Vector.Zero, nil)
        indicator.SpriteScale = Vector(.5, .5)
        minisaac.HitPoints = minisaac.MaxHitPoints
        minisaac:SetColor(Color(1, .2, .2), 15, 1, true, false)
        SFXManager():Play(SoundEffect.SOUND_VAMP_GULP, .8, 5, false , 1.2)
    end

    pickup:GetSprite():Play("Open", true)
    SFXManager():Play(MechUtil.SFX.GUNLOAD, 1.3)
    pickup.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
    pickup.SubType = ChestSubType.CHEST_OPENED
end

function Resupply:CheckPlayerOpenChest(pickup, collider, low)
    if collider.Type ~= EntityType.ENTITY_PLAYER then
        return
    end

    collider = collider:ToPlayer()
   
    if pickup.SubType == ChestSubType.CHEST_OPENED or not pickup:GetSprite():IsPlaying("Idle") or pickup.FrameCount < 20 then
        return
    end

    Resupply:OpenChest(pickup)


    if pickup.OptionsPickupIndex ~= 0 then
        local pickups = Isaac.FindByType(EntityType.ENTITY_PICKUP)
        for _, entity in ipairs(pickups) do
            if entity:ToPickup().OptionsPickupIndex == pickup.OptionsPickupIndex and
               (entity.Index ~= pickup.Index or entity.InitSeed ~= pickup.InitSeed)
            then
                Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF01, 0, entity.Position, Vector.Zero, nil)
                entity:Remove()
            end
        end

        pickup.OptionsPickupIndex = 0
    end
end

function Resupply:GetLootList(pickup)
    local data = pickup:GetData()
    if not data.StratSupplyDrops then
        Resupply:InitDrops(pickup)
    end

    local lootList = LootList()

    for index, value in ipairs(data.StratSupplyDrops) do
        lootList:PushEntry(value.Id, value.Variant, value.SubType)
    end

    return lootList
end

function Resupply:RenderGuppyPreview(pickup, offset)
    if pickup.SubType == ChestSubType.CHEST_OPENED then return end

    if not PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_GUPPYS_EYE) then
        return
    end

	local icon = Sprite()
	icon.Color = Color(icon.Color.R, icon.Color.G, icon.Color.B, 0.8, icon.Color.RO, icon.Color.GO, icon.Color.BO)


	icon:Load("gfx/005.011_heart.anm2", true)
	icon:SetFrame("Idle", 0)
	local baseOffset = Vector.Zero

    if not pickup:GetData().StratSupplyDrops then
        Resupply:InitDrops(pickup)
    end

    local drops = pickup:GetData().StratSupplyDrops

	if drops and #drops > 0 then
		local count = math.min(#drops, 16)
		for i = 1, #MechUtil.GuppyEyeOffsets[count] do
			baseOffset = Vector.Zero
			icon.Scale = Vector(0.5, 0.5)
			if drops[i].Type then
				if drops[i].Type == "Pickup" then
					icon:Load("gfx/" .. drops[i].Anm2 .. ".anm2", true)
					icon:SetFrame("Idle", drops[i].AnimationFrame or 0)
					baseOffset = drops[i].Offset or  Vector(0, 5)
				elseif drops[i].Type == "Enemy" then
					icon:Load("gfx/" .. drops[i].Anm2 .. ".anm2", true)
					icon:SetFrame(drops[i].Animation or "Idle", drops[i].AnimationFrame or 0)
					if drops[i].Overlay then
						icon:SetOverlayFrame(drops[i].Overlay or "Idle", drops[i].OverlayFrame or 0)
					end
					baseOffset = drops[i].Offset or  Vector(0, 5)
					if drops[i].Scale then
						icon.Scale = Vector(drops[i].Scale, drops[i].Scale)
					end
				end
			end
			local renderPos = pickup.Position + baseOffset - MechUtil.GuppyEyeOffsets[count][i]
			renderPos = Isaac.WorldToScreen(renderPos)
			icon:Render(renderPos, Vector.Zero, Vector.Zero)
		end
	end

end

function Resupply:RegnerateMechChests()
    for index, value in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP, -1, ChestSubType.CHEST_CLOSED, false, false)) do
        if value.Variant == MechUtil.PickupVariants.STRATAGEM_RESUPPLY_CHEST then
            Resupply:InitDrops(value:ToPickup())
        end
    end

end


return Resupply