local MechUtil = require("mechasaac_scripts.common")
local Item = {}

--Callback Funcs--
function Item:PostAddCollectibleOuterChild(type, charge, firstTime, slot, varData, player)
    Item:SpawnOuterChild(player)
    --[[
    while not Item:HasEnoughOuterChildren(player) do
        Item:SpawnOuterChild(player)
   end
   ]]
end

function Item:PostAddCollectible(type, charge, firstTime, slot, varData, player)
    Item:GiveOuterChildrenSameItems(player, type)
end

function Item:PostRemoveCollectible(player, collectible)
    Item:TakeOuterChildrenSameItems(player, collectible)
end

function Item:PostNewLevel()
    --[[
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        while not Item:HasEnoughOuterChildren(player) do
            Item:SpawnOuterChild(player)
       end
    end
    ]]
 end

 function Item:PostUseCardRDeath(card, player, useFlags)
    Item:ResurrectDeadChildren(player)
 end

 function Item:PrePickupCollision(pickup, collider, low)
    local retVal = Item:PreventItemPickup(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

function Item:UseItemBookOfTheDead(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    Item:ResurrectDeadChildren(playerUsingItem)
end

function Item:UseItemDeadChild(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)

    local rez = false

    if playerUsingItem:GetHealthType() == HealthType.NO_HEALTH then
        rez = true
    end

    if ((playerUsingItem:GetHealthType() == HealthType.RED or playerUsingItem:GetHealthType() == HealthType.COIN) and playerUsingItem:GetMaxHearts() >= 2) then
        playerUsingItem:AddMaxHearts(-2)
        rez = true
    end

    if (playerUsingItem:GetPlayerType() == PlayerType.PLAYER_BLUEBABY and playerUsingItem:GetSoulHearts() >= 2) then
        playerUsingItem:AddSoulHearts(-2)
        rez = true
    elseif (playerUsingItem:GetHealthType() == HealthType.SOUL and playerUsingItem:GetSoulHearts() >= 6) then
        playerUsingItem:AddSoulHearts(-6)
        rez = true
    end

    if (playerUsingItem:GetHealthType() == HealthType.BONE and playerUsingItem:GetBoneHearts() >= 1) then
        playerUsingItem:AddBoneHearts(-1)
        rez = true
    end

    if rez then
         if (playerUsingItem:HasCollectible(CollectibleType.COLLECTIBLE_BOOK_OF_BELIAL_PASSIVE)) then
            playerUsingItem:AddCollectibleEffect(CollectibleType.COLLECTIBLE_RAZOR_BLADE, false)
            playerUsingItem:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
            playerUsingItem:EvaluateItems()
         end


        SFXManager():Play(SoundEffect.SOUND_DEATH_BURST_LARGE)
        Item:SpawnOuterChild(playerUsingItem, true)
        return
        {
            ShowAnim = true,
            Discharge = true,
            Remove = true,
        }
    end

end

function Item:TriggerPlayerDeathPostRevive(player)
    if player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and player:GetEffects():HasNullEffect(MechUtil.NullItems.OUTERCHILDMARKER) then
       player:BloodExplode()
       Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, MechUtil.Items.DEADCHILD, player.Position, Vector.Zero, player)
       return
    end
end

--Item Funcs--

function Item:SpawnOuterChild(player, deadRez)
    --local mini = PlayerManager.SpawnCoPlayer2(MechUtil.Players.MINISAAC_PURE)
    --mini.Parent = player
    local mini = Item:CustomStrawman(MechUtil.Players.MINISAAC_PURE, player)

    if not mini then
        return
    end

    for index, value in ipairs(player:GetHistory():GetCollectiblesHistory()) do
        if value:GetItemID() == MechUtil.Items.OUTERCHILD then
            
        elseif MechUtil.MechUpgrades[value:GetItemID()] then
            
        elseif Isaac.GetItemConfig():GetCollectible(value:GetItemID()).Type == ItemType.ITEM_ACTIVE then
            
        else
            mini:AddCollectible(value:GetItemID(), 0, false)
        end
    end
    if deadRez then
        local bloodExplostion = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.BLOOD_EXPLOSION, 0, mini.Position, Vector.Zero, mini)
    end
   
    mini:GetEffects():AddNullEffect(MechUtil.NullItems.OUTERCHILDMARKER, true, 1)

    return mini
end

function Item:ResurrectDeadChildren(player)
    local items = Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, MechUtil.Items.DEADCHILD)

    for index, value in ipairs(items) do
        
        local mini = Item:SpawnOuterChild(player)
        mini.Position = value.Position
        value:Remove()
        mini:AddCollectible(CollectibleType.COLLECTIBLE_COMPOUND_FRACTURE, 0, false)
        mini:AddCollectible(CollectibleType.COLLECTIBLE_BRITTLE_BONES, 0, true)
        mini:AddBoneHearts(-2)
        mini:AddNullCostume(MechUtil.Costumes.MINIBONEHEAD)
        SFXManager():Play(SoundEffect.SOUND_DEATH_BURST_BONE)
        local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.POOF01, 0, mini.Position, Vector.Zero, mini)
    end
end

function Item:HasEnoughOuterChildren(player)
    local maxAmount = player:GetCollectibleNum(MechUtil.Items.OUTERCHILD, true)
    if maxAmount <= 0 then
        return true
    end
    local count = 0
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local otherPlayer = playerList[i]
        if otherPlayer:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and otherPlayer:GetEffects():HasNullEffect(MechUtil.NullItems.OUTERCHILDMARKER) and otherPlayer.Parent and GetPtrHash(otherPlayer.Parent) == GetPtrHash(player) then
            count = count + 1
        end
    end
    return (count >= maxAmount)
end

function Item:PreventItemPickup(pickup, collider, low)

    local player = collider:ToPlayer()
    if not player then
        return
    end

    -- local pickup = collider:ToPickup()
    -- if not pickup then
    --     return
    -- end

    if pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE then
        
        if player then
            if player:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and player:GetEffects():HasNullEffect(MechUtil.NullItems.OUTERCHILDMARKER) and player.Parent then
                return {Collide = true, SkipCollisionEffects = true}
            end
        end
    end

end

function Item:GiveOuterChildrenSameItems(player, item)

    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local otherPlayer = playerList[i]
        if otherPlayer:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and otherPlayer:GetEffects():HasNullEffect(MechUtil.NullItems.OUTERCHILDMARKER) and otherPlayer.Parent and GetPtrHash(otherPlayer.Parent) == GetPtrHash(player) then
            if item == MechUtil.Items.OUTERCHILD then
            
            elseif MechUtil.MechUpgrades[item] then
                
            elseif Isaac.GetItemConfig():GetCollectible(item).Type == ItemType.ITEM_ACTIVE then
                
            else
                otherPlayer:AddCollectible(item, 0, false)
            end
        end
    end
end

function Item:TakeOuterChildrenSameItems(player, item)

    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local otherPlayer = playerList[i]
        if otherPlayer:GetPlayerType() == MechUtil.Players.MINISAAC_PURE and otherPlayer:GetEffects():HasNullEffect(MechUtil.NullItems.OUTERCHILDMARKER) and otherPlayer.Parent and GetPtrHash(otherPlayer.Parent) == GetPtrHash(player) then
            if item == MechUtil.Items.OUTERCHILD then
            
            elseif MechUtil.MechUpgrades[item] then
                
            elseif Isaac.GetItemConfig():GetCollectible(item).Type == ItemType.ITEM_ACTIVE then
                
            else
                otherPlayer:RemoveCollectible(item)
            end
        end
    end
end

--ty for code im_tem and monwil
--This one seems to have the coplayer teleport to main player on room transitions unlike the REPENTOGON function
function Item:CustomStrawman(PlayerType, ParentPlayer)  --Changed second argument to be the player who should own it
    PlayerType=PlayerType or 0
    ParentPlayer = ParentPlayer or Isaac.GetPlayer(0)  --Handling ParentPlayer not being specified
    local ControllerIndex=ParentPlayer.ControllerIndex  --Now grabs ControllerIndex from the correct player(the name might need changing)
    local LastPlayerIndex=Game():GetNumPlayers()-1
    if LastPlayerIndex>=63 then return nil else
        Isaac.ExecuteCommand('addplayer '..PlayerType..' '..ControllerIndex)
        local Strawman=Isaac.GetPlayer(LastPlayerIndex+1)
        Strawman.Parent=ParentPlayer                  --Now sets the parent to correct player
        Game():GetHUD():AssignPlayerHUDs()
        return Strawman
    end
end

return Item