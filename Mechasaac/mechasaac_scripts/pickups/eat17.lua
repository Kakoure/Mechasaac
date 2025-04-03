local MechUtil = require("mechasaac_scripts.common")
local EATMissile = require("mechasaac_scripts.projectiles.eatmissile")
local EAT17 = {}


--Callback Funcs--
function EAT17:PostPickupUpdateEAT17(pickup)
    if pickup.SubType == MechUtil.CardSubTypes.EAT_17 or pickup.SubType == MechUtil.CardSubTypes.EXAT_17 then
        EAT17:ReplaceLandingSound(pickup)
    end
end

function EAT17:PostUseCardEAT17(card, player, useFlags)
    EAT17:UseEAT(player)
end

function EAT17:PostPlayerUpdate(player, playerDataId)
    EAT17:ReturnEATOnOtherUsage(player)
    EAT17:CheckFireMissile(player)
end

function EAT17:PostNewRoom()
    EAT17:ReturnEATOnNewRoom()
end

function EAT17:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    EAT17:ReturnEATWhenDamaged(entity, amount, damageFlags, source, countdownframes)
end

--Pickup Funcs--

function EAT17:UsingEAT(player)
    return (player:GetData().Mechasaac_UsingEAT)
end

function EAT17:UseEAT(player)
    if not EAT17:UsingEAT(player) then
        local data = player:GetData()
        data.Mechasaac_UsingEAT = true -- VERY IMPORTANT! Make the name of your GetData something more specific than "usingThrowableActive" so that other mods don't overwrite it!!
        player:SetItemState(MechUtil.Items.EAT_17_ITEM)
        player:AnimateCollectible(MechUtil.Items.EAT_17_ITEM, "LiftItem", "PlayerPickup")
        data.Mechasaac_UsingEATFrame = Game():GetFrameCount()
    else
        EAT17:ReturnEAT(player)
    end
end

function EAT17:ReturnEAT(player)
    if EAT17:UsingEAT(player) then
        EAT17:ReturnToPocket(player)
    end
    player:GetData().Mechasaac_UsingEAT = false
    if EAT17:IsHoldingEAT(player) then
        if player:GetItemState() == MechUtil.Items.EAT_17_ITEM then
            player:ResetItemState()
        end
        player:AnimateCollectible(MechUtil.Items.EAT_17_ITEM, "HideItem", "PlayerPickup")
    end
end

function EAT17:ShotEAT(player)
    player:GetData().Mechasaac_UsingEAT = false
    player:AnimateSad()
    player:StopExtraAnimation()
    SFXManager():Stop(SoundEffect.SOUND_THUMBS_DOWN)
end

--Returns if player is visibly holding eat
function EAT17:IsHoldingEAT(player)
    local heldItemLayer = player:GetHeldSprite():GetLayer(1)
    if heldItemLayer ~= nil and 
    (heldItemLayer:GetSpritesheetPath() == MechUtil.ImagePaths.EAT_17_ITEM) then
        return true
    end
    return false
end

function EAT17:ReturnEATOnOtherUsage(player)
    local swapCond = Input.IsActionTriggered(ButtonAction.ACTION_DROP, player.ControllerIndex) or Input.IsActionTriggered(ButtonAction.ACTION_ITEM, player.ControllerIndex) or (Input.IsActionTriggered(ButtonAction.ACTION_PILLCARD, player.ControllerIndex) and (player:GetData().Mechasaac_UsingEATFrame ~= Game():GetFrameCount()))
    if swapCond and EAT17:UsingEAT(player) then
        EAT17:ReturnEAT(player)
    end

end

--ThrowableItemLogic by Aeronaut
function EAT17:ReturnEATOnNewRoom()
    for i = 0, Game():GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i)
        if EAT17:UsingEAT(player) then
            EAT17:ReturnEAT(player)
        end
    end
end

--ThrowableItemLogic by Aeronaut
function EAT17:ReturnEATWhenDamaged(entity, _, _, _, _)
    local player = entity:ToPlayer()
    if not player then return end
    if EAT17:UsingEAT(player) then
        EAT17:ReturnEAT(player)
    end
end

function EAT17:ReplaceLandingSound(pickup)
    if pickup:GetSprite():IsEventTriggered("DropSound") then
        SFXManager():Stop(SoundEffect.SOUND_SCAMPER)
        SFXManager():Play(SoundEffect.SOUND_SCYTHE_BREAK, .8, 0,  false, .6)
    end
end


function EAT17:updateMissileDir(bomb)
    local data = bomb:GetData()
    if not data.isEATRocket then
        return
    end
    bomb.Velocity = data.EATVel
    bomb.SpriteRotation = bomb.Velocity:GetAngleDegrees()

end

function EAT17:CheckFireMissile(player)
    if not EAT17:UsingEAT(player) then
        return
    end

    local isFiring = player:GetAimDirection():Length() > 0.3
    local data =  player:GetData()
    if isFiring then
        SFXManager():Play(SoundEffect.SOUND_ROCKET_LAUNCH_SHORT)
        EAT17:FireMissile(player)
        local gib = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.STRATAGEM_LID, 0, player.Position, player:GetCardRNG(MechUtil.CardSubTypes.EAT_17):RandomVector() * 3, player):ToEffect()
        gib:GetSprite():ReplaceSpritesheet(0, MechUtil.ImagePaths.EATGIB, true)
        EAT17:ShotEAT(player)
        if player:GetItemState() == MechUtil.Items.EAT_17_ITEM then
            player:ResetItemState()
        end
    end
    

end

function EAT17:FireMissile(player)
    local dir = MechUtil.Funcs:GetShootingDirection(player)
    local bomb = Isaac.Spawn(EntityType.ENTITY_BOMB, MechUtil.BombVariants.EAT_MISSILE, 0, player.Position + (dir * 10), dir * 50, player):ToBomb()
    EATMissile:InitFromPlayer(bomb, player)
    
end

function EAT17:ReturnToPocket(player)
    local slots = {PillCardSlot.PRIMARY, PillCardSlot.SECONDARY, PillCardSlot.TERTIARY, PillCardSlot.QUATERNARY}

    for key, value in ipairs(slots) do
       
        local pocket = player:GetPocketItem(value)
        if pocket:GetSlot() == 0 then
            player:SetCard(value, MechUtil.CardSubTypes.EAT_17)
            return
        end

    end
   
    --No room, drop on floor
    local card = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_TAROTCARD, MechUtil.CardSubTypes.EAT_17, player.Position, Vector.Zero, player)
end


return EAT17