local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local playerStratagemData = {}

local ARROWDIR = {
    RIGHT = "R",
    LEFT = "L",
    UP = "U",
    DOWN = "D"
}

local ICONDIMS = Vector(16, 16)

local ICONPADDING = Vector(4, 4)

local BASEOFFSET = Vector(-55, -35)

local COMMANDS = {"REINFORCE","ORBITAL","SENTRY","ROVER"}

local COMMANDINPUTS = {
    REINFORCE = {ARROWDIR.UP,ARROWDIR.DOWN,ARROWDIR.RIGHT,ARROWDIR.LEFT,ARROWDIR.UP},
    ORBITAL = {ARROWDIR.RIGHT,ARROWDIR.RIGHT,ARROWDIR.UP},
    SENTRY = {ARROWDIR.DOWN,ARROWDIR.UP,ARROWDIR.RIGHT,ARROWDIR.RIGHT,ARROWDIR.UP},
    ROVER = {ARROWDIR.DOWN,ARROWDIR.UP,ARROWDIR.LEFT,ARROWDIR.UP,ARROWDIR.RIGHT,ARROWDIR.RIGHT},
}

local COMMANDICONS = {
    REINFORCE = "gfx/effects/StratagemMenu/ReinforceIcon.anm2",
    ORBITAL = "gfx/effects/StratagemMenu/OrbitalIcon.anm2",
    SENTRY = "gfx/effects/StratagemMenu/SentryIcon.anm2",
    ROVER = "gfx/effects/StratagemMenu/RoverIcon.anm2",
}

local ARROWAMN = "gfx/effects/StratagemMenu/Arrow.anm2"

--Callback Funcs--

function Item:PostNewRoom()
    Item:ReturnSphereOnNewRoom()
end

function Item:PostPlayerRender(player, offset)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Item:RenderMenu(player, offset, playerDataId)
end


function Item:PostPlayerUpdate(player, playerDataId)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Item:UpdateIcons(player, playerDataId)
    Item:ReturnSphereOnOtherUsage(player)
end

function Item:UseItemStratagem(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local retVal = Item:OnUseStratagem(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    if retVal ~= nil then
        return retVal
    end
end


--Item Funcs--
function Item:ReturnSphereOnOtherUsage(player)
    local swapCond = Input.IsActionTriggered(ButtonAction.ACTION_PILLCARD, player.ControllerIndex) or Input.IsActionTriggered(ButtonAction.ACTION_DROP, player.ControllerIndex)
    if swapCond and player:GetData().Mechasaac_UsingStratagemBase then
        Item:ReturnSphere(player)
    end
    

end

--ThrowableItemLogic by Aeronaut
function Item:ReturnSphereOnNewRoom()
    for i = 0, Game():GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i)
        if player:GetData().Mechasaac_UsingStratagemBase then
            Item:ReturnSphere(player)
        end
    end
end

--ThrowableItemLogic by Aeronaut
function Item:ReturnSphereWhenDamaged(entity, _, _, _, _)
    local player = entity:ToPlayer()
    if not player then return end
    
    if player:GetData().Mechasaac_UsingStratagemBase then
        Item:ReturnSphere(player)
    end
end

function Item:OnUseStratagem(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local playerDataId = MechUtil.Funcs:GetPlayerID(playerUsingItem)
    if not playerUsingItem.ControlsEnabled then
        return {Discharge = false, Remove = false, ShowAnim = false}
    end

    if useFlags & UseFlag.USE_CARBATTERY == UseFlag.USE_CARBATTERY then return end
    if not playerUsingItem:GetData().Mechasaac_UsingStratagemBase then
        playerUsingItem:GetData().Mechasaac_UsingStratagemBase = true -- VERY IMPORTANT! Make the name of your GetData something more specific than "usingThrowableActive" so that other mods don't overwrite it!!
        playerUsingItem:GetData().Mechasaac_StratagemActiveSlot = activeSlot -- store what slot the active item was used from (primary, secondary, or pocket?)
        playerUsingItem:AnimateCollectible(MechUtil.Items.STRATAGEMSPHERE, "LiftItem", "PlayerPickup")
        playerUsingItem:GetData().Mechasaac_StratagemUseFrame = Game():GetFrameCount()
    else
        Item:ReturnSphere(playerUsingItem)
    end
    return {Discharge = false, Remove = false, ShowAnim = false} -- stops the item from discharging unless something actually shoots out
end

function Item:ReturnSphere(player)
    player:GetData().Mechasaac_UsingStratagemBase = false
    if Item:IsHoldingSphere(player) then
        player:AnimateCollectible(MechUtil.Items.STRATAGEMSPHERE, "HideItem", "PlayerPickup")
    end
end

--Returns if player is visibly holding sphere
function Item:IsHoldingSphere(player)
    local heldItemLayer = player:GetHeldSprite():GetLayer(1)
    if heldItemLayer ~= nil and heldItemLayer:GetSpritesheetPath() == MechUtil.ImagePaths.STRATAGEMSPHERE then
        return true
    end
end

function Item:InitStratagemMenuData(playerDataId)
    playerStratagemData[playerDataId] = {}
    playerStratagemData[playerDataId].InputIndex = 1
    for i, v in ipairs(COMMANDS) do
        playerStratagemData[playerDataId][v] = {}
        playerStratagemData[playerDataId][v].IconSprite = Sprite()
        playerStratagemData[playerDataId][v].IconSprite:Load(COMMANDICONS[v], true)
        playerStratagemData[playerDataId][v].IconSprite:Play("Hidden", true)
        playerStratagemData[playerDataId][v].ArrowSprites = {}
        playerStratagemData[playerDataId][v].ArrowDirs = {}
        playerStratagemData[playerDataId][v].IconPos = {}
        playerStratagemData[playerDataId][v].ArrowPos = {}
        for ii, iv in ipairs(COMMANDINPUTS[v]) do 
            playerStratagemData[playerDataId][v].ArrowSprites[ii] = Sprite()
            playerStratagemData[playerDataId][v].ArrowSprites[ii]:Load(ARROWAMN, true)
            playerStratagemData[playerDataId][v].ArrowSprites[ii]:Play("Hidden", true)
            playerStratagemData[playerDataId][v].ArrowDirs[ii] = iv
            playerStratagemData[playerDataId][v].ArrowPos[ii] = {}
           
            if iv == ARROWDIR.UP then
                
            elseif iv == ARROWDIR.RIGHT then
                playerStratagemData[playerDataId][v].ArrowSprites[ii]:GetLayer("body"):SetRotation(90)
            elseif iv == ARROWDIR.DOWN then
                playerStratagemData[playerDataId][v].ArrowSprites[ii]:GetLayer("body"):SetRotation(180)
            elseif iv == ARROWDIR.LEFT then
                playerStratagemData[playerDataId][v].ArrowSprites[ii]:GetLayer("body"):SetRotation(270)
            end
        end
    end
end

function Item:SetIconPositions(player, offset, playerDataId)
    local basePos = Isaac.WorldToScreen(player.Position) + offset + BASEOFFSET
    local numRow = #COMMANDS
    local totalYLength = (numRow * ICONDIMS.Y) + ((numRow - 1) * ICONPADDING.Y)
    local startYPos = basePos.Y - totalYLength

    for i, v in ipairs(COMMANDS) do
        local rowYPos = startYPos + ((i-1) * (totalYLength / numRow))
        local numCol = 1 + #COMMANDINPUTS[v]
        local totalXLength = (numCol * ICONDIMS.X) + ((numCol - 1) * ICONPADDING.X)
        local startXPos = basePos.X 
        playerStratagemData[playerDataId][v].IconPos.X = startXPos
        playerStratagemData[playerDataId][v].IconPos.Y = rowYPos
        for ii, iv in ipairs(COMMANDINPUTS[v]) do 
            local colXPos = startXPos + ((ii) * (totalYLength / numRow))
            playerStratagemData[playerDataId][v].ArrowPos[ii].X = colXPos
            playerStratagemData[playerDataId][v].ArrowPos[ii].Y = rowYPos
        end
    end

end

function Item:SetIconAnimations(player, offset, playerDataId)
    for i, v in ipairs(COMMANDS) do
        local iconSpr = playerStratagemData[playerDataId][v].IconSprite
        if player:GetData().Mechasaac_UsingStratagemBase and iconSpr:IsPlaying("Hidden") then
            iconSpr:Play("Appear", true)
        elseif not player:GetData().Mechasaac_UsingStratagemBase and not iconSpr:IsPlaying("Hidden") and not iconSpr:IsPlaying("Disappear") and not iconSpr:IsFinished("Disappear")  then
            iconSpr:Play("Disappear", true)
        end

        if iconSpr:IsFinished("Appear") then
            iconSpr:Play("Idle")
        elseif iconSpr:IsFinished("Disappear") then
            iconSpr:Play("Hidden")
        end
        
        for ii, iv in ipairs(COMMANDINPUTS[v]) do 
            local arrowSpr = playerStratagemData[playerDataId][v].ArrowSprites[ii]
            if player:GetData().Mechasaac_UsingStratagemBase and arrowSpr:IsPlaying("Hidden") then
                arrowSpr:Play("Appear", true)
            elseif not player:GetData().Mechasaac_UsingStratagemBase and not arrowSpr:IsPlaying("Hidden") and not arrowSpr:IsPlaying("Disappear") and not arrowSpr:IsFinished("Disappear") then
                arrowSpr:Play("Disappear", true)
            end

            if arrowSpr:IsFinished("Appear") then
                arrowSpr:Play("Idle")
            elseif arrowSpr:IsFinished("Disappear") then
                arrowSpr:Play("Hidden")
            end
            
            if not arrowSpr:IsPlaying("Appear") and player:GetData().Mechasaac_UsingStratagemBase and playerStratagemData[playerDataId].InputIndex == ii then
                arrowSpr:Play("NextPossible")
            end
        end
    end
end

function Item:RenderIcons(player, offset, playerDataId)
    for i, v in ipairs(COMMANDS) do
        local iconSpr = playerStratagemData[playerDataId][v].IconSprite
        local iconPos = playerStratagemData[playerDataId][v].IconPos
        iconSpr:Render(Vector(iconPos.X, iconPos.Y))
        for ii, iv in ipairs(COMMANDINPUTS[v]) do 
            local arrowSpr = playerStratagemData[playerDataId][v].ArrowSprites[ii]
            local arrowPos = playerStratagemData[playerDataId][v].ArrowPos[ii]
            arrowSpr:Render(Vector(arrowPos.X, arrowPos.Y))
        end
    end
end

function Item:UpdateIcons(player, playerDataId)
    if not playerStratagemData[playerDataId] then
        return
    end

    for i, v in ipairs(COMMANDS) do
        local iconSpr = playerStratagemData[playerDataId][v].IconSprite
        iconSpr:Update()
        for ii, iv in ipairs(COMMANDINPUTS[v]) do 
            local arrowSpr = playerStratagemData[playerDataId][v].ArrowSprites[ii]
            arrowSpr:Update()
        end
    end
end

function Item:RenderMenu(player, offset, playerDataId)
    if not player:GetData().Mechasaac_UsingStratagemBase and playerStratagemData[playerDataId] == nil then
        return nil
    end

    if  playerStratagemData[playerDataId] == nil then
        Item:InitStratagemMenuData(playerDataId)
    end
    Item:SetIconPositions(player, offset, playerDataId)
    Item:SetIconAnimations(player, offset, playerDataId)
    Item:RenderIcons(player, offset, playerDataId)

end

return Item