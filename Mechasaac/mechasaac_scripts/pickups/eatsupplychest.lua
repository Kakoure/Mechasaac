local MechUtil = require("mechasaac_scripts.common")
local EATSupply = {}

local dropInfo = {}


--Callback Funcs--
function EATSupply:PostPickupInitEATChest(pickup)
    EATSupply:InitDrops(pickup)
    if pickup.SubType == ChestSubType.CHEST_OPENED then
        pickup:Remove()
    end
    
end

function EATSupply:PostPickupUpdateEATChest(pickup)
    EATSupply:HandleAnimation(pickup)
end

function EATSupply:PostPickupSelectionEATChest(pickup, variant, subtype)

end

function EATSupply:PrePickupCollisionEATChest(pickup, collider, low)
    EATSupply:CheckPlayerOpenChest(pickup, collider, low)
end

function EATSupply:PostPickupRenderEATChest(pickup, offset)
    EATSupply:RenderGuppyPreview(pickup, offset)
end

--Pickup Funcs--
function EATSupply:HandleAnimation(pickup)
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


function EATSupply:InitDropInfo()
    if not dropInfo.Init then
        dropInfo = {
            EAT = {Type="Pickup", Id=EntityType.ENTITY_PICKUP, Variant=MechUtil.PickupVariants.EAT_17, SubType=MechUtil.CardSubTypes.EAT_17, Anm2="EAT-17"},
            FLY = {Type="Enemy", Id=EntityType.ENTITY_ATTACKFLY, Variant=0, SubType=0, Anm2="018.000_attack fly", Animation = "Fly" },
        }
        dropInfo.Init = true
    end
end


function EATSupply:InitDrops(pickup)
    EATSupply:InitDropInfo()
    pickup:GetData().StratSupplyDrops = {}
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
            table.insert(pickup:GetData().StratSupplyDrops, dropInfo.FLY)
            return
        else
            dropCountMult = dropCountMult * 2
        end
    end

    if PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_MOMS_KEY) then
        dropCountMult = dropCountMult * 2
    end

    local dropCount = 2 * dropCountMult
    for i=1,dropCount do
        table.insert(pickup:GetData().StratSupplyDrops, EATSupply:GetPickupData())
    end

end

function EATSupply:GetPickupData()
    local selectedInfo = dropInfo.EAT
    return selectedInfo
end

function EATSupply:OpenChest(pickup)
    if not pickup:GetData().StratSupplyDrops then
        EATSupply:InitDrops(pickup)
    end

    local drops = pickup:GetData().StratSupplyDrops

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

    pickup:GetSprite():Play("Open", true)
    SFXManager():Play(MechUtil.SFX.GUNLOAD, 1.3)
    pickup.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
    pickup.SubType = ChestSubType.CHEST_OPENED
end

function EATSupply:CheckPlayerOpenChest(pickup, collider, low)
    if collider.Type ~= EntityType.ENTITY_PLAYER then
        return
    end

    collider = collider:ToPlayer()
   
    if pickup.SubType == ChestSubType.CHEST_OPENED or not pickup:GetSprite():IsPlaying("Idle") or pickup.FrameCount < 20 then
        return
    end

    EATSupply:OpenChest(pickup)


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

function EATSupply:RenderGuppyPreview(pickup, offset)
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
        EATSupply:InitDrops(pickup)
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

function EATSupply:RegnerateMechChests()
    for index, value in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP, -1, ChestSubType.CHEST_CLOSED, false, false)) do
        if value.Variant == MechUtil.PickupVariants.EAT_SUPPLY_CHEST then
            EATSupply:InitDrops(value:ToPickup())
        end
    end

end


return EATSupply