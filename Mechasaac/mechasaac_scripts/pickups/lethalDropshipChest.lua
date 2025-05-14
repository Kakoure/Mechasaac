local MechUtil = require("mechasaac_scripts.common")
local SaveManager = require("mechasaac_scripts.util.save_manager")
local Dropship = {}

local LIFETIME = 600

--Callback Funcs--
function Dropship:PostNewRoom()
    -- local chests = Isaac.FindByType(EntityType.ENTITY_PICKUP, MechUtil.PickupVariants.LETHAL_DROPSHIP_CHEST)
    -- for index, value in ipairs(chests) do
    --     value:Remove()
    -- end
end

function Dropship:PostPickupInitLethalDropshipChest(pickup)
    Dropship:InitDrops(pickup)
    if pickup.SubType == ChestSubType.CHEST_OPENED then
        pickup:Remove()
    end
end

function Dropship:PostPickupUpdateLethalDropshipChest(pickup)
    Dropship:HandleAnimation(pickup)
    if not SFXManager():IsPlaying(MechUtil.SFX.LETHALDROPSHIP) then
        SFXManager():Play(MechUtil.SFX.LETHALDROPSHIP, 2, 0, true)
    end
    Dropship:HandleLeave(pickup)
end


function Dropship:PrePickupCollisionLethalDropshipChest(pickup, collider, low)
    Dropship:CheckPlayerOpenChest(pickup, collider, low)
end

function Dropship:PostPickupRenderLethalDropshipChest(pickup, offset)
    Dropship:RenderGuppyPreview(pickup, offset)
end

--Pickup Funcs--
function Dropship:HandleAnimation(pickup)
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

function Dropship:HandleLeave(pickup)
    if pickup.FrameCount > LIFETIME then
        SFXManager():Stop(MechUtil.SFX.LETHALDROPSHIP)
        local departing = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.LETHAL_DROPSHIP, MechUtil.LethalDropshipTypes.DEPARTING, pickup.Position, Vector.Zero, nil)
        pickup:Remove()
    end

end


function Dropship:InitDrops(pickup)
    local data = pickup:GetData()
    data.StratSupplyDrops = {}

    local runData = SaveManager.GetRunSave()
    if not runData then
        return false
    end
    if not runData.WorksuitSavedTrinkets then
        runData.WorksuitSavedTrinkets = {}
    end

    for i=1,#runData.WorksuitSavedTrinkets do
        table.insert(data.StratSupplyDrops, {Type="Trinket", Id=EntityType.ENTITY_PICKUP, Variant=PickupVariant.PICKUP_TRINKET, SubType=runData.WorksuitSavedTrinkets[i]})
    end

end

function Dropship:OpenChest(pickup)
    if not pickup:GetData().StratSupplyDrops then
        Dropship:InitDrops(pickup)
    end

    local drops = pickup:GetData().StratSupplyDrops

    for index, value in ipairs(drops) do
        
        local vel = pickup:GetDropRNG():RandomVector():Rotated((index / #drops * 360) + (-90 + math.random(90))):Resized(math.random(3,6))
        local IType, IVar, ISub = 5, 0, 0
        local SpawnPos = pickup.Position
        if drops[index].Type == "Pickup" then
            IType, IVar, ISub = drops[index].Id, drops[index].Variant, drops[index].SubType
        elseif drops[index].Type == "Trinket" then
            IType, IVar, ISub = drops[index].Id, drops[index].Variant, drops[index].SubType
        elseif drops[index].Type == "Enemy" then
            IType, IVar, ISub = drops[index].Id, drops[index].Variant or IVar, drops[index].SubType or ISub
            local player = Game():GetNearestPlayer(pickup.Position)
            SpawnPos = SpawnPos + (pickup.Position - player.Position):Resized(10)
        end
        local pickup = Isaac.Spawn(IType, IVar, ISub, SpawnPos, vel, Isaac.GetPlayer(0))

    end

    local runData = SaveManager.GetRunSave()
    if not runData then
        return false
    end
    runData.WorksuitSavedTrinkets = {}

    pickup:GetSprite():Play("Open", true)
    SFXManager():Play(MechUtil.SFX.GUNLOAD, 1.3)
    pickup.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
    pickup.SubType = ChestSubType.CHEST_OPENED
end

function Dropship:CheckPlayerOpenChest(pickup, collider, low)
    if collider.Type ~= EntityType.ENTITY_PLAYER then
        return
    end

    collider = collider:ToPlayer()
   
    if pickup.SubType == ChestSubType.CHEST_OPENED or not pickup:GetSprite():IsPlaying("Idle") or pickup.FrameCount < 20 then
        return
    end

    Dropship:OpenChest(pickup)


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

function Dropship:RenderGuppyPreview(pickup, offset)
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
        Dropship:InitDrops(pickup)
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
                elseif drops[i].Type == "Trinket" then
					icon:Load("gfx/005.350_trinket.anm2", true)
					icon:SetFrame("Idle", 0)
					icon:ReplaceSpritesheet(0, Isaac.GetItemConfig():GetTrinket(drops[i].SubType).GfxFileName)
					icon:LoadGraphics()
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

function Dropship:RegnerateMechChests()
    for index, value in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP, -1, ChestSubType.CHEST_CLOSED, false, false)) do
        if value.Variant == MechUtil.PickupVariants.EAT_SUPPLY_CHEST then
            Dropship:InitDrops(value:ToPickup())
        end
    end

end


return Dropship