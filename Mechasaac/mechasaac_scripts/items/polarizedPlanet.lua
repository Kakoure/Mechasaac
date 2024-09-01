local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local const TRANSITIONSTEP = 1 / 30
local const MINDURATIONROOMS = 5
local const MAXDURATIONROOMS = 10

local const WEATHERS = {
    NONE = 0,
    HEAT = 1,
    SNOW = 2,
}

local const possibleWeathers = {
    WEATHERS.HEAT,
    WEATHERS.SNOW,
}

local remainingDur = 0

local targetHeat = 0
local currHeat = 0
local heatEnabled = false

local targetSnow = 0
local currSnow = 0
local snowEnabled = false

local weatherInit = false

--Callback Funcs--
function Item:GetShaderParams(shaderName)
    if shaderName == 'PolarizedSunlight' then
        local params = {
            Time = Isaac.GetFrameCount(),
            Enabled = (heatEnabled and 1 or 0),
            Intensity = currHeat
        }
        return params;
    end

    if shaderName == 'PolarizedSnow' then
        local params = {
            Time = Isaac.GetFrameCount(),
            Enabled = (snowEnabled and 1 or 0),
            Intensity = currSnow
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

function Item:PostRemoveCollectible(player, collectible)
    Item:CheckStopWeather()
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

    if Item:DistFromSnowSlowFrame(true) < 10 then
        trueTargetSnow = trueTargetSnow * 1.5
    end

    if Game():IsPauseMenuOpen() then
        trueTargetHeat = 0
        trueTargetSnow = 0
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
    
end

function Item:PostUpdate()
    if not weatherInit then
        Item:UpdateFromWeather()
    end
    Item:SpawnSnowRipples()
    Item:SnowSlowEffect()
    Item:SpawnHeatFires()
    Item:HeatBurnEffect()
    Item:HeatRemoveDarkness()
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

function Item:UpdateFromWeather()
    local runData = MechUtil.Funcs:GetRunSaveData()
    SFXManager():Stop(MechUtil.SFX.WINDLOOP)
    if not runData.MechWeather then
        runData.MechWeather = WEATHERS.NONE
    end
    
    if runData.MechWeather == WEATHERS.NONE then
        targetHeat = 0
        targetSnow = 0
    elseif runData.MechWeather == WEATHERS.HEAT then
        targetHeat = 1
        targetSnow = 0
        heatEnabled = true
    elseif runData.MechWeather == WEATHERS.SNOW then
        targetHeat = 0
        targetSnow = 1
        snowEnabled = true
        SFXManager():Play(MechUtil.SFX.WINDLOOP, 1, 0, true)
    end
    weatherInit = true
end

function Item:CheckStopWeather()
    if not PlayerManager.AnyoneHasCollectible(MechUtil.Items.CLIMATECHANGE) then
        local runData = MechUtil.Funcs:GetRunSaveData()
        runData.MechWeather = WEATHERS.NONE
    end
end

function Item:SelectNewWeather()
    local runData = MechUtil.Funcs:GetRunSaveData()
    local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.CHARACTERSHEET)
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

function Item:SnowSlowEffect()
    if snowEnabled then
        if Item:DistFromSnowSlowFrame() == 0 then
           
            for index, entity in ipairs(Isaac.GetRoomEntities()) do
                if entity:IsActiveEnemy() then
                    local source = EntityRef(PlayerManager.FirstCollectibleOwner(MechUtil.Items.CLIMATECHANGE))
                    local slowColor = Color(1, 1, 1, 1, .25, .4, .5)
                    entity:AddSlowing(source, 90, .5, slowColor)
                    entity:AddIce(source, 90)
                end
            end
        elseif 300 - Item:DistFromSnowSlowFrame() == 15 then
            SFXManager():Play(MechUtil.SFX.WINDFREEZE, .8)
        end
    end
end

function Item:DistFromSnowSlowFrame(loop)
    loop = loop or false
    local ret = (Game():GetRoom():GetFrameCount() - 60) % 300
    if loop then
        return math.min(ret, 300 - ret)
    end
    return ret
end

function Item:SpawnHeatFires()
    if heatEnabled then
        local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.CHARACTERSHEET)
        if rng:RandomFloat() < .01 then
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
        if Game():GetRoom():GetFrameCount() % 30 == 1 then
            local rng = Isaac.GetPlayer(0):GetCollectibleRNG(MechUtil.Items.CHARACTERSHEET)
            for index, entity in ipairs(Isaac.GetRoomEntities()) do
                if rng:RandomFloat() < .05 then
                    if entity:IsVulnerableEnemy() then
                        local source = EntityRef(PlayerManager.FirstCollectibleOwner(MechUtil.Items.CLIMATECHANGE))
                        entity:AddBurn(source, 90, 5)
                    end
                end
            end
        end
    end
end

function Item:HeatRemoveDarkness()
    if Game():GetLevel():GetCurses() & LevelCurse.CURSE_OF_DARKNESS == LevelCurse.CURSE_OF_DARKNESS then
        Game():GetLevel():RemoveCurses(LevelCurse.CURSE_OF_DARKNESS)
    end
end

return Item