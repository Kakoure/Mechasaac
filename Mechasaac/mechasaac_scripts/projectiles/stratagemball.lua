local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = {}

local STARTHEIGHT = 30
local COLLISIONDAMAGE = 3
local TIMERINITVAL = 75


local timerFont = Font()
timerFont:Load("font/luaminioutlined.fnt")

local playerStratagemData = {}

local TextColors = {
    WHITE = KColor(1, 1, 1, 1),
    RED = KColor(1, .8, .8, 1),
    BLUE = KColor(.8, .8, 1, 1),
    GREEN = KColor(.8, 1, .8, 1),
    YELLOW = KColor(1, 1, .8, 1),
}

--Callback Funcs--
function StratagemBall:EvaluateCache(player, cacheFlag)
    StratagemBall:CheckStratagemFamiliars(player, cacheFlag)
end

function StratagemBall:PreEffectRenderStratagemBall(effect, offset)
    StratagemBall:RenderLaser(effect, offset)
end

function StratagemBall:PostEffectInitStratagemBall(effect)
    StratagemBall:SetCorrectSprite(effect)
    StratagemBall:InitBallData(effect)
end

function StratagemBall:PostEffectUpdateStratagemBall(effect)
    StratagemBall:HitEnemies(effect)
    StratagemBall:HitWalls(effect)
    StratagemBall:CalcTimerStr(effect)
    StratagemBall:TriggerStratBallEffect(effect)
end

function StratagemBall:PostEffectRenderStratagemBall(effect)
    StratagemBall:Fall(effect)
    StratagemBall:RenderTimer(effect)
end

function StratagemBall:PostNewRoom()
    StratagemBall:DespawnSentriesOnNewRoom()
end

--Ball Funcs--
function StratagemBall:SetCorrectSprite(effect)
    local s = effect:GetSprite()
    if effect.SubType == MechUtil.StratagemBallSubtypes.ORBITAL then
        s:ReplaceSpritesheet(0, MechUtil.ImagePaths.STRATAGEMBALLRED)
    end
    if effect.SubType == MechUtil.StratagemBallSubtypes.EAT or effect.SubType == MechUtil.StratagemBallSubtypes.RESUPPLY or effect.SubType == MechUtil.StratagemBallSubtypes.REINFORCE or effect.SubType == MechUtil.StratagemBallSubtypes.SENTRY then
        s:ReplaceSpritesheet(0, MechUtil.ImagePaths.STRATAGEMBALLBLUE)
    end

    s:LoadGraphics()
end

function StratagemBall:InitBallData(effect)
    effect.SpriteOffset = Vector(0, -STARTHEIGHT)
    effect:GetData().StratBallHitSomething = false
    effect:GetData().StratBallEffectTriggered = false
    effect:GetData().StratBallTimerTriggered = false
    effect.FallingSpeed = -2
    effect.FallingAcceleration = .3
    StratagemBall:CalcTimerStr(effect)
end

function StratagemBall:TriggerStratBallEffect(effect)
    if effect:GetData().StratBallEffectTriggered  then
        return
    end
    if not effect:GetData().StratBallTimerTriggered then
        return
    end
    local framesLeft = (TIMERINITVAL - (Game():GetFrameCount() - effect:GetData().StratBallTimerTriggeredFrame))
    if framesLeft <= 0 then
        effect:GetData().StratBallEffectTriggered = true

        if effect.SubType == MechUtil.StratagemBallSubtypes.ORBITAL then
            local missile = Isaac.Spawn(MechUtil.EntityTypes.STRATAGEM_MISSILE, MechUtil.EntityVariants.STRATAGEM_MISSILE, 0, effect.Position, Vector(0, 0), effect.SpawnerEntity)
            local timer = Isaac.CreateTimer(function() effect:Remove() end, 5, 0, false)
        end

        if effect.SubType == MechUtil.StratagemBallSubtypes.SENTRY then
            local sentry = Isaac.Spawn(MechUtil.EntityTypes.STRATAGEM_SENTRY, MechUtil.FamiliarVariants.STRATAGEM_SENTRY, 0, effect.Position, Vector(0, 0), effect.SpawnerEntity)
            local timer = Isaac.CreateTimer(function() effect:Remove() end, 5, 0, false)
            sentry:GetSprite():Play("Falling", true)
            sentry:ClearEntityFlags(EntityFlag.FLAG_APPEAR)
            local player = effect.SpawnerEntity:ToPlayer()
            if player then
                local playerDataId = MechUtil.Funcs:GetPlayerID(player)
                if not playerStratagemData[playerDataId] then
                    playerStratagemData[playerDataId] = {}
                    playerStratagemData[playerDataId].Sentries = 0
                end
                playerStratagemData[playerDataId].Sentries = playerStratagemData[playerDataId].Sentries + 1
            end
            
        end

        if effect.SubType == MechUtil.StratagemBallSubtypes.RESUPPLY then
            local resupply = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.STRATAGEM_RESUPPLY, 0, effect.Position, Vector(0, 0), effect.SpawnerEntity)
            local timer = Isaac.CreateTimer(function() effect:Remove() end, 5, 0, false)
        end

        if effect.SubType == MechUtil.StratagemBallSubtypes.EAT then
            local resupply = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.EAT_SUPPLY, 0, effect.Position, Vector(0, 0), effect.SpawnerEntity)
            local timer = Isaac.CreateTimer(function() effect:Remove() end, 5, 0, false)
        end

        if effect.SubType == MechUtil.StratagemBallSubtypes.REINFORCE then
            local resupply = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.RECRUIT_SUPPLY, 0, effect.Position, Vector(0, 0), effect.SpawnerEntity)
            local timer = Isaac.CreateTimer(function() effect:Remove() end, 5, 0, false)
        end

    end
end

function StratagemBall:Fall(effect)
    if Game():IsPaused() then
        return
    end
    if Game():GetRoom():GetRenderMode() ~= RenderMode.RENDER_NORMAL and Game():GetRoom():GetRenderMode() ~= RenderMode.RENDER_WATER_ABOVE then
        return
    end

    local gridCol = Game():GetRoom():GetGridCollisionAtPos(effect.Position)
    local floorLevel = -.001
    if gridCol == GridCollisionClass.COLLISION_OBJECT or gridCol == GridCollisionClass.COLLISION_SOLID or gridCol == GridCollisionClass.COLLISION_WALL then
        floorLevel = -10
    end

    if not effect:GetData().StratBallHitFloor and effect.SpriteOffset.Y >= floorLevel then
        StratagemBall:HitFloor(effect)
    elseif not effect:GetData().StratBallHitFloor then
        local newHeight = math.min(effect.SpriteOffset.Y + effect.FallingSpeed, 0)
        effect.SpriteOffset = Vector(0, newHeight)
        effect.FallingSpeed = effect.FallingSpeed + (effect.FallingAcceleration / 2)
    elseif effect:GetData().StratBallHitFloor and effect.SpriteOffset.Y <= floorLevel then
        effect:GetSprite().PlaybackSpeed = 1
        effect:GetData().StratBallHitFloor = false
    end

end

function StratagemBall:HitEnemies(effect)
    if effect:GetData().StratBallHitSomething then
        return nil
    end

     --check for hit enemy
     local potentialTargets = Isaac.FindInRadius(effect.Position, 10, EntityPartition.ENEMY)
     local hitTarget = nil
     local closestLen = nil
     for _, entity in ipairs(potentialTargets) do
         if entity:IsVulnerableEnemy() and entity:GetEntityFlags() & EntityFlag.FLAG_FRIENDLY ~= EntityFlag.FLAG_FRIENDLY then
             if not closestLen or (entity.Position - effect.Position):LengthSquared() < closestLen then
                 closestLen = (entity.Position - effect.Position):LengthSquared()
                 hitTarget = entity
             end
         end
     end
     --Enemy hit
     if hitTarget ~= nil then
        hitTarget:TakeDamage(COLLISIONDAMAGE, 0, EntityRef(effect), 1)
        effect.Velocity = -(effect.Velocity * .1) + (hitTarget.Velocity * .1)
        effect:GetData().StratBallHitSomething = true
        effect:GetSprite().PlaybackSpeed = .5
     end

end

function StratagemBall:HitWalls(effect)
    if effect:GetData().StratBallHitSomething then
        return
    end
    local height = effect.SpriteOffset.Y
    local gridCol = Game():GetRoom():GetGridCollisionAtPos(effect.Position)

    if (height > -10 and (gridCol == GridCollisionClass.COLLISION_OBJECT or gridCol == GridCollisionClass.COLLISION_SOLID)) or gridCol == GridCollisionClass.COLLISION_WALL or gridCol == GridCollisionClass.COLLISION_WALL_EXCEPT_PLAYER then
        effect.Velocity = -(effect.Velocity * .2)
        effect:GetData().StratBallHitSomething = true
        effect:GetSprite().PlaybackSpeed = .5
    end
end

function StratagemBall:HitFloor(effect)
    effect:GetSprite().PlaybackSpeed = 0
    effect.Velocity = Vector(0, 0)
    effect:GetData().StratBallHitFloor = true
    effect:GetData().StratBallHitSomething = true
    
    if not effect:GetData().StratBallTimerTriggered then
        effect:GetData().StratBallTimerTriggered = true
        effect:GetData().StratBallTimerTriggeredFrame = Game():GetFrameCount()
        effect:GetData().StratBallLaserSprite = Sprite()
        effect:GetData().StratBallLaserSprite:Load(MechUtil.AnmPaths.STRATAGEMLASER, true)
    
        if effect.SubType == MechUtil.StratagemBallSubtypes.ORBITAL then
            effect:GetData().StratBallLaserSprite:Play("Red", true)
        else
            effect:GetData().StratBallLaserSprite:Play("Blue", true)
        end
        SFXManager():Play(SoundEffect.SOUND_REDLIGHTNING_ZAP_STRONG, 1, 0, false, 1.5)
        
    end
end

function StratagemBall:CalcTimerStr(effect)
    if not effect:GetData().StratBallTimerTriggered then
        effect:GetData().StratBallTimerStr = ""
        return
    end
    local secondsLeft = (TIMERINITVAL - (Game():GetFrameCount() - effect:GetData().StratBallTimerTriggeredFrame)) / 30
    if secondsLeft <= 0 then
        secondsLeft = 0
    end
    effect:GetData().StratBallTimerStr = string.format("%.2f", secondsLeft)
end

function StratagemBall:RenderTimer(effect)
    if Game():GetRoom():GetRenderMode() == RenderMode.RENDER_WATER_REFLECT or not effect:GetData().StratBallTimerTriggered then
        return nil
    end
    local screenPos = Isaac.WorldToScreen(effect.Position) + effect.SpriteOffset + Vector(1, -22)
    local textColor = TextColors.WHITE
    if effect.SubType == MechUtil.StratagemBallSubtypes.ORBITAL then
        textColor = TextColors.RED
    else
        textColor = TextColors.BLUE
    end

    timerFont:DrawString(effect:GetData().StratBallTimerStr, screenPos.X - 50, screenPos.Y, textColor, 100, true)
end

function StratagemBall:RenderLaser(effect, offset)
    if not effect:GetData().StratBallLaserSprite or effect:GetData().StratBallEffectTriggered then
        return nil
    end
    effect:GetData().StratBallLaserSprite:Render(Isaac.WorldToRenderPosition(effect.Position) + Vector(.5, 0) + offset) 
end

function StratagemBall:CheckStratagemFamiliars(player, cacheFlag) 
    if cacheFlag & CacheFlag.CACHE_FAMILIARS ~= CacheFlag.CACHE_FAMILIARS then
        return
    end
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if playerStratagemData[playerDataId] == nil then
        player:CheckFamiliar(MechUtil.FamiliarVariants.STRATAGEM_SENTRY, 0, player:GetCollectibleRNG(MechUtil.Items.STRATAGEMSPHEREGREEN), Isaac.GetItemConfig():GetCollectible(MechUtil.Items.STRATAGEMSPHERE))
        return
    end
    player:CheckFamiliar(MechUtil.FamiliarVariants.STRATAGEM_SENTRY, playerStratagemData[playerDataId].Sentries, player:GetCollectibleRNG(MechUtil.Items.STRATAGEMSPHEREGREEN), Isaac.GetItemConfig():GetCollectible(MechUtil.Items.STRATAGEMSPHERE))
end

function StratagemBall:DespawnSentriesOnNewRoom()
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        local playerDataId = MechUtil.Funcs:GetPlayerID(player)
        if playerStratagemData[playerDataId] == nil or playerStratagemData[playerDataId].Sentries == nil then
            return
        end
        local sentryAmount = playerStratagemData[playerDataId].Sentries
        playerStratagemData[playerDataId].Sentries = 0
        if sentryAmount ~= 0 then
            player:AddCacheFlags(CacheFlag.CACHE_FAMILIARS)
        end
    end
end

return StratagemBall