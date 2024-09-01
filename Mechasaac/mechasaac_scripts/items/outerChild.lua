local MechUtil = require("mechasaac_scripts.common")
local Item = {}


--Callback Funcs--
function Item:PostAddCollectibleOuterChild(type, charge, firstTime, slot, varData, player)
    while not Item:HasEnoughOuterChildren(player) do
        Item:SpawnOuterChild(player)
   end
end

function Item:PostAddCollectible(type, charge, firstTime, slot, varData, player)
    Item:GiveOuterChildrenSameItems(player, type)
end

function Item:PostRemoveCollectible(player, collectible)
    Item:TakeOuterChildrenSameItems(player, collectible)
end

function Item:PostNewLevel()
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        while not Item:HasEnoughOuterChildren(player) do
            Item:SpawnOuterChild(player)
       end
    end
 end

 function Item:PrePickupCollision(pickup, collider, low)
    local retVal = Item:PreventItemPickup(pickup, collider, low)
    if retVal ~= nil then
        return retVal
    end
end

--Item Funcs--

function Item:SpawnOuterChild(player)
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

    mini:GetEffects():AddNullEffect(MechUtil.NullItems.OUTERCHILDMARKER, true, 1)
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