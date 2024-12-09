local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local const TRANSITIONSTEP = 1 / 30
local const MINDURATIONROOMS = 5
local const MAXDURATIONROOMS = 10

local const RAINAPLHAMOD = .5
local const DROPLETALPHAMOD = 1.6


local const WEATHERS = {
    NONE = 0,
    HEAT = 1,
    SNOW = 2,
    RAIN = 3,
}

local const possibleWeathers = {
    WEATHERS.HEAT,
    WEATHERS.SNOW,
    WEATHERS.RAIN,
}

local remainingDur = 0

local targetHeat = 0
local currHeat = 0
local heatEnabled = false

local targetSnow = 0
local currSnow = 0
local snowEnabled = false

local targetRain = 0
local currRain = 0
local lastRainStrength = 0
local lastDropletStrength = 0
local rainEnabled = false
local currLightning = 0

local lastBurnFrame = 0
local lastFireFrame = 0
local lastThunderFrame = 0
local lastLightningFrame = 0

local weatherInit = false

local polarizedRainOverlays = {}
local polarizedDropletOverlays = {}
local dropletEffect;

--Implementation for rain/droplet effects stolen from The Future/StageAPI mostly
for i = 1, 12 do
    if i < 10 then

        local angle, off
        if i < 3 then
            angle = 120 + (i * 5)
            off = Vector.Zero
        else
            angle = 120 + (math.random(5, 15))
            off = Vector(math.random(0, 511), math.random(0, 511))
        end

        local rainOverlay = {}
        rainOverlay.Sprite = Sprite()
        rainOverlay.Sprite:Load("gfx/backdrop/mecha/rain.anm2", true)
        rainOverlay.Sprite:Play("Idle", true)
        rainOverlay.Position = Vector.Zero
        rainOverlay.Size = Vector(512, 512)
        rainOverlay.Sprite.Rotation = angle - 90
        rainOverlay.Velocity = Vector.FromAngle(angle) * 15
        rainOverlay.Offset = Vector(math.random(0, 511), math.random(0, 511))
        polarizedRainOverlays[#polarizedRainOverlays + 1] = rainOverlay
    end

    local dropOverlay = {}
    dropOverlay.Sprite = Sprite()
    dropOverlay.Sprite:Load("gfx/backdrop/mecha/droplets.anm2", true)
    dropOverlay.Sprite:Play("Idle", true)
    dropOverlay.Position = Vector.Zero
    dropOverlay.Size = Vector(512, 512)
    dropOverlay.Offset = Vector(math.random(0, 511), math.random(0, 511))
    polarizedDropletOverlays[#polarizedDropletOverlays + 1] = dropOverlay
end

--Callback Funcs--
function Item:GetShaderParams(shaderName)
    if shaderName == 'PolarizedSunlight' then
        local params = {
            Time = Isaac.GetFrameCount(),
            Enabled = (heatEnabled and 1 or 0),
            Intensity = currHeat * MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.CLIMATEINTENSITY)
        }
        return params;
    end

    if shaderName == 'PolarizedSnow' then
        local params = {
            Time = Isaac.GetFrameCount(),
            Enabled = (snowEnabled and 1 or 0),
            Intensity = currSnow * MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.CLIMATEINTENSITY)
        }
        return params;
    end

    if shaderName == 'PolarizedRain' then
        local params = {
            Time = Isaac.GetFrameCount(),
            Enabled = (rainEnabled and 1 or 0),
            Intensity = currRain * MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.CLIMATEINTENSITY),
            IntensityL = currLightning * MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.CLIMATEINTENSITY),
        }
        return params;
    end
end

function Item:PostAddCollectiblePolarizedPlanet(type, charge, firstTime, slot, varData, player)
    local runData = MechUtil.Funcs:GetRunSaveData()
    if not runData.MechWeather or runData.MechWeather == WEATHERS.NONE then
        Item:SelectNewWeather()
    end
end

function Item:PostEffectRenderCreepRed(effect)
    Item:RenderDroplets(effect, currRain)
end

function Item:PostNewRoom()
    Item:SpawnDropletEffect()
end

function Item:PreNewRoom(room, descriptor)
    if rainEnabled then
        if descriptor.Data.Type == RoomType.ROOM_DUNGEON then
            return
        end
        if PlayerManager.AnyoneHasCollectible(MechUtil.Items.CLIMATECHANGE) == false then
            return
        end
        descriptor.HasWater = true
        descriptor.Flags = descriptor.Flags | RoomDescriptor.FLAG_FLOODED
    end

end

function Item:PostRemoveCollectible(player, collectible)
    --Item:CheckStopWeather()
end

function Item:PreSpawnCleanAward(rng, spawnPos)
    local runData = MechUtil.Funcs:GetRunSaveData()
    if runData.MechWeather and runData.MechWeather ~= WEATHERS.NONE then
       if not runData.MechWeaterLength or runData.MechWeaterLength == 0 then
        Item:SelectNewWeather()
       else
        runData.MechWeaterLength = runData.MechWeaterLength - 1
       end
    end
end

function Item:PostRender()

    local trueTargetHeat = targetHeat
    local trueTargetSnow = targetSnow
    local trueTargetRain = targetRain

    if Item:DistFromSnowSlowFrame(true) < 10 then
        trueTargetSnow = trueTargetSnow * 1.5
    end

    if Game():IsPauseMenuOpen() then
        trueTargetHeat = 0
        trueTargetSnow = 0
        trueTargetRain = 0
    end

    if heatEnabled then
        if currHeat < trueTargetHeat then
            currHeat = math.min(currHeat + TRANSITIONSTEP, trueTargetHeat)
        elseif currHeat > trueTargetHeat then
            currHeat = math.max(currHeat - TRANSITIONSTEP, trueTargetHeat)
        end

        if currHeat == 0 and targetHeat == 0 then
            heatEnabled = false
        end
    end

    if snowEnabled then
        if currSnow < trueTargetSnow then
            currSnow = math.min(currSnow + TRANSITIONSTEP, trueTargetSnow)
        elseif currSnow > trueTargetSnow then
            currSnow = math.max(currSnow - TRANSITIONSTEP, trueTargetSnow)
        end

        if currSnow == 0 and targetSnow == 0 then
            snowEnabled = false
        end
    end

    if rainEnabled then
        if currRain < trueTargetRain then
            currRain = math.min(currRain + TRANSITIONSTEP, trueTargetRain)
        elseif currRain > trueTargetRain then
            currRain = math.max(currRain - TRANSITIONSTEP, trueTargetRain)
        end

        if currRain == 0 and targetRain == 0 then
            rainEnabled = false
        end
    end

    currLightning = math.max(currLightning - TRANSITIONSTEP, 0)

    Item:RenderRain(currRain)
    
end

function Item:PostUpdate()
    if not weatherInit then
        Item:UpdateFromWeather()
    end
    Item:SpawnSnowRipples()
    Item:SnowSlowEffect()
    Item:SpawnHeatFires()
    Item:HeatBurnEffect()
    Item:RainLightningEffect()
    Item:HeatRemoveDarkness()
    Item:HandleSnowSound()
    Item:HandleRainSound()
    Item:HandleThunderSound()
    Item:CheckStopWeather()
    Item:SetRainWaterLevel(currRain)
end

function Item:PostGameStarted(isContinued)
    if not isContinued then
        local runData = MechUtil.Funcs:GetRunSaveData()
        runData.MechWeather = WEATHERS.NONE
        Item:UpdateFromWeather()
    else
        Item:UpdateFromWeather()
    end
end


--Item Funcs--
function Item:SetLightningIntensity(val)
    currLightning = val
end

function Item:UpdateFromWeather()
    local runData = MechUtil.Funcs:GetRunSaveData()
    SFXManager():Stop(MechUtil.SFX.WINDLOOP)
    if not runData.MechWeather then
        runData.MechWeather = WEATHERS.NONE
    end
    
    if runData.MechWeather == WEATHERS.NONE then
        targetHeat = 0
        targetSnow = 0
        targetRain = 0
    elseif runData.MechWeather == WEATHERS.HEAT then
        targetHeat = 1
        targetSnow = 0
        targetRain = 0
        heatEnabled = true
        lastBurnFrame = Game():GetFrameCount()
        lastFireFrame = Game():GetFrameCount()
    elseif runData.MechWeather == WEATHERS.SNOW then
        targetHeat = 0
        targetSnow = 1
        targetRain = 0
        snowEnabled = true
        SFXManager():Play(MechUtil.SFX.WINDLOOP, 1, 0, true)
    elseif runData.MechWeather == WEATHERS.RAIN then
        targetHeat = 0
        targetSnow = 0
        targetRain = 1
        rainEnabled = true
        SFXManager():Play(MechUtil.SFX.RAINLOOP, 1, 0, true)
        if Game():GetRoom():GetType() ~= RoomType.ROOM_DUNGEON and Game():GetRoom():GetWaterAmount() < .5 then
            Game():GetRoom():SetWaterAmount(.01)
        end
        lastLightningFrame = Game():GetFrameCount()
        lastThunderFrame = Game():GetFrameCount()
        Item:SpawnDropletEffect()
    end
    weatherInit = true
end

function Item:CheckStopWeather()
    if PlayerManager.AnyoneHasCollectible(MechUtil.Items.CLIMATECHANGE) == false then
        local runData = MechUtil.Funcs:GetRunSaveData()
        runData.MechWeather = WEATHERS.NONE
        Item:UpdateFromWeather()
    end
end

function Item:SelectNewWeather()
    local runData = MechUtil.Funcs:GetRunSaveData()
    local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.CLIMATECHANGE)
    local type = possibleWeathers[rng:RandomInt(1, #possibleWeathers)]
    local counter = 0
    while (runData.MechWeather and type == runData.MechWeather) and counter < 10 do
        type = possibleWeathers[rng:RandomInt(1, #possibleWeathers)]
        counter = counter + 1
    end
    runData.MechWeather = type
    runData.MechWeaterLength = rng:RandomInt(MINDURATIONROOMS, MAXDURATIONROOMS)
    Item:UpdateFromWeather()
end


function Item:SpawnSnowRipples()
    if snowEnabled and currSnow > .5 then
        for i = 1, 2, 1 do
            local pos = Game():GetRoom():GetRandomPosition(4)
            if Game():GetRoom():GetGridCollisionAtPos(pos) == GridCollisionClass.COLLISION_NONE then
                local ripple = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.SNOWDROP, 0, pos, Vector.Zero, nil)
            end
        end 
    end
   
end

function Item:HandleSnowSound()
    if snowEnabled and not SFXManager():IsPlaying(MechUtil.SFX.WINDLOOP) then
        SFXManager():Play(MechUtil.SFX.WINDLOOP, 1, 0, true)
    elseif not snowEnabled and SFXManager():IsPlaying(MechUtil.SFX.WINDLOOP) then
        SFXManager():Stop(MechUtil.SFX.WINDLOOP)
    end
    
end

function Item:HandleRainSound()
    if rainEnabled and not SFXManager():IsPlaying(MechUtil.SFX.RAINLOOP) then
        SFXManager():Play(MechUtil.SFX.RAINLOOP, 1, 0, true)
    elseif not rainEnabled and SFXManager():IsPlaying(MechUtil.SFX.RAINLOOP) then
        SFXManager():Stop(MechUtil.SFX.RAINLOOP)
    end
    
end

function Item:HandleThunderSound()
    if rainEnabled then
        if Game():GetFrameCount() - lastThunderFrame > 1000 then
            if math.random() < .01 then
                SFXManager():Play(SoundEffect.SOUND_THUNDER)
                lastThunderFrame = Game():GetFrameCount()
            end
        end
    
    end
    
end

function Item:SnowSlowEffect()
    if snowEnabled then
        if Item:DistFromSnowSlowFrame() == 0 then
           
            for index, entity in ipairs(Isaac.GetRoomEntities()) do
                if entity:IsActiveEnemy() then
                    local source = EntityRef(PlayerManager.FirstCollectibleOwner(MechUtil.Items.CLIMATECHANGE))
                    local slowColor = Color(1, 1, 1, 1, .25, .4, .5)
                    entity:AddSlowing(source, 75, .8, slowColor)
                    entity:AddIce(source, 75)
                end
            end
        elseif 300 - Item:DistFromSnowSlowFrame() == 15 then
            SFXManager():Play(MechUtil.SFX.WINDFREEZE, .8)
        end
    end
end

function Item:DistFromSnowSlowFrame(loop)
    if Game():GetRoom():IsClear() and not Game():GetRoom():IsAmbushActive() then
        return 300
    end
    loop = loop or false
    local ret = (Game():GetRoom():GetFrameCount() - 60) % 300
    if loop then
        return math.min(ret, 300 - ret)
    end
    return ret
end

function Item:SpawnHeatFires()
    if heatEnabled then
        local timeSinceFire = Game():GetFrameCount() - lastFireFrame

        if timeSinceFire < 30 then
            return
        end

        local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.STRATAGEMSPHEREBLUE)
        local fireChance = .005 + ((timeSinceFire - 30) * .0005)
        if rng:RandomFloat() < fireChance then
            lastFireFrame = Game():GetFrameCount()
            local pos = Game():GetRoom():GetRandomPosition(20)
            if Game():GetRoom():GetGridCollisionAtPos(pos) == GridCollisionClass.COLLISION_NONE then
                local source = PlayerManager.FirstCollectibleOwner(MechUtil.Items.CLIMATECHANGE)
                local fire = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HOT_BOMB_FIRE, 0, pos, Vector.Zero, source)
                local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.FIRE_JET, 0, pos, Vector.Zero, source)
                poof.CollisionDamage = 0
            end
        end
        
    end
   
end

function Item:HeatBurnEffect()
    if heatEnabled then
        local timeSinceBurn = Game():GetFrameCount() - lastBurnFrame
        if Game():GetRoom():GetFrameCount() % 30 == 1 and timeSinceBurn > 30 then
            local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.STRATAGEMSPHEREBLUE)
            
            local entityList = Isaac.GetRoomEntities()
                local enemyList = {}
                for index, entity in ipairs(entityList) do
                    if (entity:IsVulnerableEnemy() and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) then
                        table.insert(enemyList, entity)
                    end
                end
    
                if #enemyList <= 0 then
                    lastBurnFrame = Game():GetFrameCount()
                    return
                end
            
            local burnChance = (.001 + ((timeSinceBurn - 30) * .0005)) * (math.max(1,#enemyList / 2))

            if rng:RandomFloat() < burnChance then
                lastBurnFrame = Game():GetFrameCount()
                
    
                local entity = enemyList[rng:RandomInt(1, #enemyList)]
               
                local source = EntityRef(PlayerManager.FirstCollectibleOwner(MechUtil.Items.CLIMATECHANGE))
                entity:AddBurn(source, 90, 5)
    
                if entity:GetBurnCountdown() == 90 then
                    local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.FIRE_JET, 0, entity.Position, Vector.Zero, source.Entity)
                    poof.CollisionDamage = 0
                end
            end
        end
    end
end

function Item:RainLightningEffect()
    if rainEnabled then
        local timeSinceLightning = Game():GetFrameCount() - lastLightningFrame
        if Game():GetRoom():GetFrameCount() > 30 and timeSinceLightning > 200  then
            local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.STRATAGEMSPHEREBLUE)

            local lightningChance = .005 + ((timeSinceLightning - 30) * .0005)

            if rng:RandomFloat() < lightningChance then
                lastLightningFrame = Game():GetFrameCount()
                local entityList = Isaac.GetRoomEntities()
                local enemyList = {}
                for index, entity in ipairs(entityList) do
                    if (entity:IsVulnerableEnemy() and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY) then
                        table.insert(enemyList, entity)
                    end
                end

                if #enemyList <= 0 then
                    return
                end

                local entity = enemyList[rng:RandomInt(1, #enemyList)]
              
                local source = EntityRef(PlayerManager.FirstCollectibleOwner(MechUtil.Items.CLIMATECHANGE))
                local poof = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.CLIMATELIGHTNING, 0, entity.Position, Vector.Zero, source.Entity)
            end

        end
    end
end

function Item:HeatRemoveDarkness()
    if heatEnabled then
        if Game():GetLevel():GetCurses() & LevelCurse.CURSE_OF_DARKNESS == LevelCurse.CURSE_OF_DARKNESS then
            Game():GetLevel():RemoveCurses(LevelCurse.CURSE_OF_DARKNESS)
        end
    end
end

function Item:RenderRain(intensity)
    --Dont do stuff if not needed
    if intensity == 0 and lastRainStrength == 0 then
        return
    end
    local currAlpha = (intensity*RAINAPLHAMOD*MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.CLIMATEINTENSITY))
    --Move rain
    for index, value in ipairs(polarizedRainOverlays) do
        if value.Velocity then
            value.Position = value.Position + value.Velocity
    
            value.Position = value.Position:Rotated(-value.Sprite.Rotation)
    
            if value.Position.X >= value.Size.X then
                value.Position = Vector(value.Position.X - value.Size.X, value.Position.Y)
            end
    
            if value.Position.Y >= value.Size.Y then
                value.Position = Vector(value.Position.X, value.Position.Y - value.Size.Y)
            end
    
            if value.Position.X < 0 then
                value.Position = Vector(value.Position.X + value.Size.X, value.Position.Y)
            end
    
            if value.Position.Y < 0 then
                value.Position = Vector(value.Position.X, value.Position.Y + value.Size.Y)
            end
    
            value.Position = value.Position:Rotated(value.Sprite.Rotation)
        end

        if currAlpha ~= lastRainStrength then
            value.Sprite.Color = Color(value.Sprite.Color.R, value.Sprite.Color.G, value.Sprite.Color.B, currAlpha, value.Sprite.Color.RO, value.Sprite.Color.GO, value.Sprite.Color.BO)
        end

        MechUtil.Funcs.RenderSpriteTiled(value.Sprite, value.Position + (value.Offset or Vector.Zero) + Game():GetRoom():GetRenderScrollOffset(), value.Size, false)
    end
    

    lastRainStrength = currAlpha
end

function Item:RenderDroplets(effect, intensity)
    if not effect or not effect:GetData().Mechasaac_Droplets then
        return
    end
    if effect.Timeout < 10 then
        effect.Timeout = 10
    end
    if effect.LifeSpan < 10 then
        effect.LifeSpan = 10
    end
    --Dont do stuff if not needed
    if intensity == 0 and lastDropletStrength == 0 then
        return
    end
    local currAlpha = (intensity*DROPLETALPHAMOD*MechUtil.Funcs:GetSettingsVarValue(MechUtil.SettingsInfo.CLIMATEINTENSITY))
    for index, value in ipairs(polarizedDropletOverlays) do
        
        
        if currAlpha ~= lastDropletStrength then
            value.Sprite.Color = Color(value.Sprite.Color.R, value.Sprite.Color.G, value.Sprite.Color.B, currAlpha, value.Sprite.Color.RO, value.Sprite.Color.GO, value.Sprite.Color.BO)
        end

        local nextFrame = value.Sprite:GetFrame() + 1
        if nextFrame >= 4 then
            value.Offset = Vector(math.random(0, 511), math.random(0, 511))
            nextFrame = 0
        end

        value.Sprite:SetFrame("Idle", nextFrame)


        MechUtil.Funcs.RenderSpriteTiled(value.Sprite, value.Position + (value.Offset or Vector.Zero) + Game():GetRoom():GetRenderScrollOffset(), value.Size, false)
    end

    lastDropletStrength = currAlpha
end

function Item:SetRainWaterLevel(intensity)
    if not rainEnabled or Game():GetRoom():GetType() == RoomType.ROOM_DUNGEON then
        return
    end
    if Game():GetRoom():GetWaterAmount() ~= 0 and Game():GetRoom():GetWaterAmount() < intensity then
        Game():GetRoom():SetWaterAmount(intensity)
    end

end

function Item:SpawnDropletEffect()
    dropletEffect = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.PLAYER_CREEP_RED, 5555, Vector.Zero, Vector.Zero, Isaac.GetPlayer()):ToEffect()
    dropletEffect:GetData().Mechasaac_Droplets = true
    dropletEffect.Timeout = -1
    dropletEffect.LifeSpan = -1
    dropletEffect.CollisionDamage = 0
end

return Item