local MechUtil = require("mechasaac_scripts.common")
local DavidB = require("mechasaac_scripts.characters.davidb")
local Sling = {}

local slingData = {}
local slingsLoaded = false

local SLINGSHOT_AIM_OFFSET = 8
local SLINGSHOT_AIM_SCALE = Vector(1, .5)
local SLINGSHOT_SPRITE_OFFSET = Vector(0, -6)
local SLINGSHOT_ANGLE_OFFSET = 90


--RNG obj--
local seeds = Game():GetSeeds()
local startSeed = seeds:GetStartSeed()
local rng = RNG()

local SLINGSHOTANIMS = {
    HIDDEN = "Hidden",
    SPIN = "Spin",
    SPINLARGE = "SpinLarge"
}

--Callback Funcs--

function Sling:PreEffectRenderSling(effect, renderOffset)
    if Game():GetRoom():GetRenderMode() == RenderMode.RENDER_WATER_REFLECT then
        --Cant figure this out agh
        return false
    end
end

function Sling:PostEffectUpdateSling(effect)

end

function Sling:PostPEffectUpdate(player, playerDataId)
    Sling:SetupPlayerLevel(player,playerDataId)
end

function Sling:PostPlayerUpdate(player, playerDataId)
    Sling:UpdateSlingPosRot(player, playerDataId)
end


--Effect Funcs--

function Sling:ClearSlings()
    if slingsLoaded == false then
        for index, value in ipairs(Isaac.FindByType(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.SLING)) do
            value:Remove()
        end
        slingsLoaded = true
    end
end

function Sling:UpdateSlingPosRot(player, playerDataId)
    if slingData[playerDataId] and slingData[playerDataId].Sling then

        local aimDir = MechUtil.Funcs:GetShootingDirection(player)
        local rawAimDir = player:GetAimDirection()
        local targetAnim = SLINGSHOTANIMS.SPIN
        if DavidB:GetSlingChargePercentage(playerDataId) > MechUtil.EPSILON and rawAimDir:LengthSquared() > MechUtil.EPSILON then
            
        else
            aimDir = MechUtil.Funcs:DirectionToVector(player:GetHeadDirection())
            targetAnim = SLINGSHOTANIMS.HIDDEN
        end

        local aimDirEnum = MechUtil.Funcs:GetDirectionFromVector(aimDir)
        

        local aimDegrees = aimDir:GetAngleDegrees()
        if not slingData[playerDataId].CurrAim then
            slingData[playerDataId].CurrAim = aimDegrees
        else
            local diff = MechUtil.Funcs:GetAngleDifference(slingData[playerDataId].CurrAim, aimDegrees)
            local targetAngle = slingData[playerDataId].CurrAim + diff
            slingData[playerDataId].CurrAim = MechUtil.Funcs:Lerpf(slingData[playerDataId].CurrAim, targetAngle, .6)
        end
        aimDegrees = slingData[playerDataId].CurrAim
       
        local sling =  slingData[playerDataId].Sling
        local sprite = sling:GetSprite()
        local currAnim = sprite:GetAnimation()
        

        if targetAnim == SLINGSHOTANIMS.SPIN then
            if aimDirEnum == Direction.LEFT then
                targetAnim = targetAnim .. "Left"
            elseif aimDirEnum == Direction.RIGHT then
                targetAnim = targetAnim .. "Right"
            elseif aimDirEnum == Direction.UP then
                targetAnim = targetAnim .. "Up"
            elseif aimDirEnum == Direction.DOWN then
                targetAnim = targetAnim .. "Down"
            end
        end

        if DavidB:GetSlingChargePercentage(playerDataId) < 1 then
            sprite.PlaybackSpeed = .5
        else
            sprite.PlaybackSpeed = 1
        end

        if currAnim ~= targetAnim then
            sprite:Play(targetAnim, true)
        end

        
        local posOffset = (Vector(1, 0):Rotated(aimDegrees + SLINGSHOT_ANGLE_OFFSET) * SLINGSHOT_AIM_OFFSET)
        posOffset.X = posOffset.X * SLINGSHOT_AIM_SCALE.X
        posOffset.Y = posOffset.Y * SLINGSHOT_AIM_SCALE.Y
        sling.Position = player.Position + posOffset
        sling.Velocity = Vector.Zero
    end
end

function Sling:SetupPlayerLevel(player,playerDataId)
    Sling:ClearSlings()
    if not slingData[playerDataId] then
        slingData[playerDataId] = {}
    end

    if player:GetPlayerType() ~= MechUtil.Players.DAVID then
        return
    end

    --Load sling if needed
    if (slingData[playerDataId].Loaded) and (slingData[playerDataId].Sling:Exists()) then
        --Sling exists already, no need to load
    else
        slingData[playerDataId].Loaded = true
        
    
        local aimDir = MechUtil.Funcs:GetShootingDirection(player)
        local sling = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVariants.SLING, 0, player.Position + (aimDir * SLINGSHOT_AIM_OFFSET), Vector.Zero, player)
        local sprite = sling:GetSprite()
        sling.DepthOffset = 1
        sling.SpriteOffset = SLINGSHOT_SPRITE_OFFSET
        sprite:Play("SpinHori", true)
        slingData[playerDataId].Sling = sling
    end
end

return Sling