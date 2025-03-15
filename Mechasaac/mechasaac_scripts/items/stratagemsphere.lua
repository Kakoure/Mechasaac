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

local BASEOFFSET = Vector(-48, -25)

local COMMANDS = {"REINFORCE","RESUPPLY","ORBITAL","SENTRY","EAT"}

local COMMANDINPUTS = {
    REINFORCE = {ARROWDIR.UP,ARROWDIR.DOWN,ARROWDIR.RIGHT,ARROWDIR.LEFT,ARROWDIR.UP},
    RESUPPLY = {ARROWDIR.DOWN,ARROWDIR.DOWN,ARROWDIR.UP,ARROWDIR.RIGHT},
    ORBITAL = {ARROWDIR.RIGHT,ARROWDIR.RIGHT,ARROWDIR.UP},
    SENTRY = {ARROWDIR.DOWN,ARROWDIR.UP,ARROWDIR.RIGHT,ARROWDIR.LEFT},
    EAT = {ARROWDIR.DOWN,ARROWDIR.DOWN,ARROWDIR.LEFT,ARROWDIR.UP,ARROWDIR.RIGHT},
}

local COMMANDICONS = {
    REINFORCE = "gfx/mechasaac_effects/StratagemMenu/ReinforceIcon.anm2",
    RESUPPLY = "gfx/mechasaac_effects/StratagemMenu/ResupplyIcon.anm2",
    ORBITAL = "gfx/mechasaac_effects/StratagemMenu/OrbitalIcon.anm2",
    SENTRY = "gfx/mechasaac_effects/StratagemMenu/SentryIcon.anm2",
    EAT = "gfx/mechasaac_effects/StratagemMenu/EATIcon.anm2",
}

local ARROWAMN = "gfx/mechasaac_effects/StratagemMenu/Arrow.anm2"

--Callback Funcs--

function Item:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    Item:ReturnSphereWhenDamaged(entity, amount, damageFlags, source, countdownframes)
end

function Item:PostNewRoom()
    Item:ReturnSphereOnNewRoom()
end

function Item:PostPlayerRender(player, offset)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    Item:RenderMenu(player, offset, playerDataId)
end


function Item:PostPlayerUpdate(player, playerDataId)
    if not player:GetData().Mechasaac_UsingStratagemBase and playerStratagemData[playerDataId] == nil then
        return nil
    end
    if playerStratagemData[playerDataId] == nil then
        Item:InitStratagemMenuData(playerDataId)
    end

    Item:RegisterInput(player, playerDataId)
    Item:UpdatePossibleCommands(playerDataId)
    Item:CheckInputReset(player, playerDataId)
    Item:CheckInputCompleted(player, playerDataId)
    Item:UpdateIcons(player, playerDataId)
    Item:ReturnSphereOnOtherUsage(player)
    Item:ReturnSphereOnLoseCharge(player)
    Item:CheckThrowSphere(player)
end

function Item:PostTearInit(tear)
    local spawner = tear.SpawnerEntity
    if spawner and spawner.Type == EntityType.ENTITY_FAMILIAR and spawner.Variant == FamiliarVariant.WISP and spawner.SubType == MechUtil.Items.STRATAGEMSPHERE then
        tear:ChangeVariant(MechUtil.TearVariants.SENTRY_TEAR)
        tear:GetSprite():Play("RegularTear6")
        SFXManager():Play(SoundEffect.SOUND_GFUEL_GUNSHOT_SMALL)
        tear:Update()

        --Bullet casing
        -- number inside RandomInt is the max speed
        local velocity = MechUtil.GibRNG:RandomVector() * (MechUtil.GibRNG:RandomInt(2) + 2)
        local gib = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.BULLETCASING, 0,
            tear.Position, velocity, familiar):ToEffect()
        gib:GetSprite().Rotation = MechUtil.GibRNG:RandomInt(360) + 1
        gib.PositionOffset = Vector(0, -23)
        gib.FallingSpeed = MechUtil.GibRNG:RandomFloat() * -2 - 5
        gib.FallingAcceleration = 1.2
        gib.SpriteScale = Vector(.5, .5)
    end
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
    if swapCond and Item:UsingAnySphere(player) then
        Item:ReturnSphere(player)
        Item:ReturnActiveSphere(player)
    end

end

function Item:ReturnSphereOnLoseCharge(player)
   
    if Item:UsingAnySphere(player) then
        local slot = player:GetData().Mechasaac_StratSphereActiveSlot
        if slot == nil then
            return nil
        end
        local enoughCharge = player:GetActiveMinUsableCharge(slot) <= player:GetTotalActiveCharge(slot)
        if not enoughCharge then
            Item:ReturnSphere(player)
            Item:ReturnActiveSphere(player)
        end
 
    end
    

end

--ThrowableItemLogic by Aeronaut
function Item:ReturnSphereOnNewRoom()
    for i = 0, Game():GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i)
        if Item:UsingAnySphere(player) then
            Item:ReturnSphere(player)
            Item:ReturnActiveSphere(player)
        end
    end
end

--ThrowableItemLogic by Aeronaut
function Item:ReturnSphereWhenDamaged(entity, _, _, _, _)
    local player = entity:ToPlayer()
    if not player then return end

    if Item:UsingActiveSphere(player) then
        Item:ThrowSphere(player, Vector(0, 0))
        return
    end
    
    if Item:UsingAnySphere(player) then
        Item:ReturnSphere(player)
        Item:ReturnActiveSphere(player)
    end
end

function Item:OnUseStratagem(collectibleID, rngObj, playerUsingItem, useFlags, activeSlot, varData)
    local playerDataId = MechUtil.Funcs:GetPlayerID(playerUsingItem)
    if not playerUsingItem.ControlsEnabled then
        return {Discharge = false, Remove = false, ShowAnim = false}
    end

    if useFlags & UseFlag.USE_CARBATTERY == UseFlag.USE_CARBATTERY then return end
    if not Item:UsingAnySphere(playerUsingItem) then
        playerUsingItem:GetData().Mechasaac_UsingStratagemBase = true -- VERY IMPORTANT! Make the name of your GetData something more specific than "usingThrowableActive" so that other mods don't overwrite it!!
        playerUsingItem:SetItemState(MechUtil.Items.STRATAGEMSPHERE)
        playerUsingItem:AnimateCollectible(MechUtil.Items.STRATAGEMSPHERE, "LiftItem", "PlayerPickup")
        playerUsingItem:GetData().Mechasaac_StratSphereActiveSlot = activeSlot
    else
        Item:ReturnSphere(playerUsingItem)
        Item:ReturnActiveSphere(playerUsingItem)
    end
    return {Discharge = false, Remove = false, ShowAnim = false} -- stops the item from discharging unless something actually shoots out
end

function Item:UsingAnySphere(player)
    return player:GetData().Mechasaac_UsingStratagemBase or Item:UsingActiveSphere(player)
end


function Item:UsingActiveSphere(player)
    return (player:GetData().Mechasaac_UsingStratagemOrbital
    or player:GetData().Mechasaac_UsingStratagemReinforce
    or player:GetData().Mechasaac_UsingStratagemResupply
    or player:GetData().Mechasaac_UsingStratagemSentry
    or player:GetData().Mechasaac_UsingStratagemEAT)
end

function Item:ReturnSphere(player)
    player:GetData().Mechasaac_UsingStratagemBase = false
    if Item:IsHoldingSphere(player) then
        player:SetItemState(CollectibleType.COLLECTIBLE_NULL)
        player:AnimateCollectible(MechUtil.Items.STRATAGEMSPHERE, "HideItem", "PlayerPickup")
    end
end

function Item:ReturnActiveSphere(player)
    player:GetData().Mechasaac_UsingStratagemOrbital = false
    player:GetData().Mechasaac_UsingStratagemReinforce = false
    player:GetData().Mechasaac_UsingStratagemResupply = false
    player:GetData().Mechasaac_UsingStratagemSentry = false
    player:GetData().Mechasaac_UsingStratagemEAT = false
    if Item:IsHoldingSphere(player) then
        player:SetItemState(CollectibleType.COLLECTIBLE_NULL)
        player:AnimateCollectible(MechUtil.Items.STRATAGEMSPHERE, "HideItem", "PlayerPickup")
    end
end

--Returns if player is visibly holding sphere
function Item:IsHoldingSphere(player)
    -- local heldItemLayer = player:GetHeldSprite():GetLayer(1)
    -- if heldItemLayer ~= nil and 
    -- (heldItemLayer:GetSpritesheetPath() == MechUtil.ImagePaths.STRATAGEMSPHERE
    -- or heldItemLayer:GetSpritesheetPath() == MechUtil.ImagePaths.STRATAGEMSPHERERED
    -- or heldItemLayer:GetSpritesheetPath() == MechUtil.ImagePaths.STRATAGEMSPHEREBLUE
    -- or heldItemLayer:GetSpritesheetPath() == MechUtil.ImagePaths.STRATAGEMSPHEREGREEN
    -- or heldItemLayer:GetSpritesheetPath() == MechUtil.ImagePaths.STRATAGEMSPHEREYELLOW) then
    --     return true
    -- end
    -- return false

    --Rewritten with getitemState
    local heldItem = player:GetItemState()
    if heldItem == MechUtil.Items.STRATAGEMSPHERE
    or heldItem == MechUtil.Items.STRATAGEMSPHEREBLUE
    or heldItem == MechUtil.Items.STRATAGEMSPHEREGREEN
    or heldItem == MechUtil.Items.STRATAGEMSPHERERED
    or heldItem == MechUtil.Items.STRATAGEMSPHEREYELLOW then
    return true
    end
    return false
end

function Item:InitStratagemMenuData(playerDataId)
    playerStratagemData[playerDataId] = {}
    playerStratagemData[playerDataId].InputStr = ""
    Item:UpdatePossibleCommands(playerDataId)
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
    local scaleOffset = Vector(0, -13)
    local flightOffset = Vector(0, -6) * (player.CanFly and 1 or 0)
    local basePos = Isaac.WorldToScreen(player.Position + flightOffset + (scaleOffset * player.SpriteScale)) + BASEOFFSET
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

        if not iconSpr:IsPlaying("Appear") and player:GetData().Mechasaac_UsingStratagemBase then
            if playerStratagemData[playerDataId].ValidCommands[v] then
                iconSpr:Play("Idle")
            else
                iconSpr:Play("Invalid")
            end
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
            
            if not arrowSpr:IsPlaying("Appear") and player:GetData().Mechasaac_UsingStratagemBase then
                if not playerStratagemData[playerDataId].ValidCommands[v] then
                    arrowSpr:Play("Invalid")
                elseif #playerStratagemData[playerDataId].InputStr + 1 == ii then
                    arrowSpr:Play("NextPossible")
                elseif #playerStratagemData[playerDataId].InputStr >= ii then
                    arrowSpr:Play("Selected")
                else
                    arrowSpr:Play("Idle")
                end
                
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
    if Game():GetRoom():GetRenderMode() == RenderMode.RENDER_WATER_REFLECT then
        return nil
    end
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

function Item:UpdatePossibleCommands(playerDataId)
    local validCommands = {}
    for i, v in ipairs(COMMANDS) do
        validCommands[v] = true
    end
    
    for i = 1, #playerStratagemData[playerDataId].InputStr do
        local c = playerStratagemData[playerDataId].InputStr:sub(i,i)
        
        for ck, cv in pairs(validCommands) do
            if cv and COMMANDINPUTS[ck][i] == nil or COMMANDINPUTS[ck][i] ~= c then
                validCommands[ck] = false
            end
        end
    end
    
    playerStratagemData[playerDataId].ValidCommands = validCommands
end

function Item:CheckInputReset(player, playerDataId)
    if #playerStratagemData[playerDataId].InputStr == 0 then
        return
    end

    local anyValid = false
    for k, v in pairs(playerStratagemData[playerDataId].ValidCommands) do
        if v then
            anyValid = true
        end
    end

    if not player:GetData().Mechasaac_UsingStratagemBase or not anyValid then
        playerStratagemData[playerDataId].InputStr = ""
        Item:UpdatePossibleCommands(playerDataId)
    end
end

function Item:RegisterInput(player, playerDataId)
    if not player:GetData().Mechasaac_UsingStratagemBase then
        return nil
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTDOWN, player.ControllerIndex) then
        playerStratagemData[playerDataId].InputStr = playerStratagemData[playerDataId].InputStr .. ARROWDIR.DOWN
        Item:PlayInputSound()
    elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTLEFT, player.ControllerIndex) then
        playerStratagemData[playerDataId].InputStr = playerStratagemData[playerDataId].InputStr .. ARROWDIR.LEFT
        Item:PlayInputSound()
    elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTRIGHT, player.ControllerIndex) then
        playerStratagemData[playerDataId].InputStr = playerStratagemData[playerDataId].InputStr .. ARROWDIR.RIGHT
        Item:PlayInputSound()
    elseif Input.IsActionTriggered(ButtonAction.ACTION_SHOOTUP, player.ControllerIndex) then
        playerStratagemData[playerDataId].InputStr = playerStratagemData[playerDataId].InputStr .. ARROWDIR.UP
        Item:PlayInputSound()
    end
end

function Item:CheckInputCompleted(player, playerDataId)
    for k, v in pairs(playerStratagemData[playerDataId].ValidCommands) do
        if v then
            if #playerStratagemData[playerDataId].InputStr == #COMMANDINPUTS[k] then
                return Item:InputCompleted(player, playerDataId, k)
            end
        end
    end
end

function Item:InputCompleted(player, playerDataId, command)
    playerStratagemData[playerDataId].InputStr = ""
    Item:UpdatePossibleCommands(playerDataId)
    Item:ReturnSphere(player)

    if command == "ORBITAL" then
        player:GetData().Mechasaac_UsingStratagemOrbital = true
        player:SetItemState(MechUtil.Items.STRATAGEMSPHERERED)
        player:AnimateCollectible(MechUtil.Items.STRATAGEMSPHERERED, "LiftItem", "PlayerPickup")
    end

    if command == "REINFORCE" then
        player:GetData().Mechasaac_UsingStratagemReinforce = true
        player:SetItemState(MechUtil.Items.STRATAGEMSPHEREBLUE)
        player:AnimateCollectible(MechUtil.Items.STRATAGEMSPHEREBLUE, "LiftItem", "PlayerPickup")
    end

    if command == "RESUPPLY" then
        player:GetData().Mechasaac_UsingStratagemResupply = true
        player:SetItemState(MechUtil.Items.STRATAGEMSPHEREBLUE)
        player:AnimateCollectible(MechUtil.Items.STRATAGEMSPHEREBLUE, "LiftItem", "PlayerPickup")
    end

    if command == "SENTRY" then
        player:GetData().Mechasaac_UsingStratagemSentry = true
        player:SetItemState(MechUtil.Items.STRATAGEMSPHEREBLUE)
        player:AnimateCollectible(MechUtil.Items.STRATAGEMSPHEREBLUE, "LiftItem", "PlayerPickup")
    end

    if command == "EAT" then
        player:GetData().Mechasaac_UsingStratagemEAT = true
        player:SetItemState(MechUtil.Items.STRATAGEMSPHEREBLUE)
        player:AnimateCollectible(MechUtil.Items.STRATAGEMSPHEREBLUE, "LiftItem", "PlayerPickup")
    end


    player:GetData().Mechasaac_StratagemActivationFrame = Game():GetFrameCount()
    SFXManager():Play(SoundEffect.SOUND_BEEP, 1.5, 0, false, 1.5)

end

function Item:PlayInputSound()
    SFXManager():Play(SoundEffect.SOUND_BUTTON_PRESS, 1.5)
end

function Item:CheckThrowSphere(player)
    if not Item:UsingActiveSphere(player) then
        return
    end
    if Game():GetFrameCount() - player:GetData().Mechasaac_StratagemActivationFrame < 15 then
        return
    end

    local isFiring = player:GetAimDirection():Length() > 0.3
    local data =  player:GetData()
    if isFiring then
        local directionVect = MechUtil.Funcs:GetShootingDirection(player)
        local throwVel = (directionVect * 15) + player:GetTearMovementInheritance(MechUtil.Funcs:GetShootingDirection(player))
        Item:ThrowSphere(player, throwVel)
    end


end

function Item:ThrowSphere(player, velocity)
    local data =  player:GetData()
    local subType = 0
    if data.Mechasaac_UsingStratagemOrbital then
        subType = MechUtil.StratagemBallSubtypes.ORBITAL
    elseif data.Mechasaac_UsingStratagemEAT then
        subType = MechUtil.StratagemBallSubtypes.EAT
    elseif data.Mechasaac_UsingStratagemSentry then
        subType = MechUtil.StratagemBallSubtypes.SENTRY
    elseif data.Mechasaac_UsingStratagemReinforce then
        subType = MechUtil.StratagemBallSubtypes.REINFORCE
    elseif data.Mechasaac_UsingStratagemResupply then
        subType = MechUtil.StratagemBallSubtypes.RESUPPLY
    end


    local sphere = Isaac.Spawn(MechUtil.EntityTypes.STRATAGEM_BALL, MechUtil.EntityVariants.STRATAGEM_BALL, subType, player.Position, velocity, player)


    local slot = data.Mechasaac_StratSphereActiveSlot
    player:DischargeActiveItem(slot)
    Item:ReturnSphere(player)
    Item:ReturnActiveSphere(player)
    SFXManager():Play(SoundEffect.SOUND_SHELLGAME)
end


return Item