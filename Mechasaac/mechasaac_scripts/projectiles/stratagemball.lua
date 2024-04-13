local MechUtil = require("mechasaac_scripts.common")
local StratagemBall = {}

local STARTHEIGHT = 30
local COLLISIONDAMAGE = 3
local TIMERINITVAL = 90


local timerFont = Font()
timerFont:Load("font/luaminioutlined.fnt")


local TextColors = {
    WHITE = KColor(1, 1, 1, 1),
    RED = KColor(1, .8, .8, 1),
    BLUE = KColor(.8, .8, 1, 1),
    GREEN = KColor(.8, 1, .8, 1),
    YELLOW = KColor(1, 1, .8, 1),
}

--Callback Funcs--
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

--Ball Funcs--
function StratagemBall:SetCorrectSprite(effect)
    local s = effect:GetSprite()
    if effect.SubType == MechUtil.StratagemBallSubtypes.RED then
        s:ReplaceSpritesheet(0, MechUtil.ImagePaths.STRATAGEMBALLRED)
    end
    if effect.SubType == MechUtil.StratagemBallSubtypes.BLUE then
        s:ReplaceSpritesheet(0, MechUtil.ImagePaths.STRATAGEMBALLBLUE)
    end
    if effect.SubType == MechUtil.StratagemBallSubtypes.GREEN then
        s:ReplaceSpritesheet(0, MechUtil.ImagePaths.STRATAGEMBALLGREEN)
    end
    if effect.SubType == MechUtil.StratagemBallSubtypes.YELLOW then
        s:ReplaceSpritesheet(0, MechUtil.ImagePaths.STRATAGEMBALLYELLOW)
    end
    s:LoadGraphics()
end

function StratagemBall:InitBallData(effect)
    effect.SpriteOffset = Vector(0, -STARTHEIGHT)
    effect:GetData().StratBallHitSomething = false
    effect:GetData().StratBallEffectTriggered = false
    effect.FallingSpeed = -2
    effect.FallingAcceleration = .3
    StratagemBall:CalcTimerStr(effect)
end

function StratagemBall:TriggerStratBallEffect(effect)
    if effect:GetData().StratBallEffectTriggered  then
        return
    end
    local framesLeft = (TIMERINITVAL - effect.FrameCount)
    if framesLeft <= 0 then
        effect:GetData().StratBallEffectTriggered = true

        if effect.SubType == MechUtil.StratagemBallSubtypes.RED then
            local missile = Isaac.Spawn(MechUtil.EntityTypes.STRATAGEM_MISSILE, MechUtil.EntityVariants.STRATAGEM_MISSILE, 0, effect.Position, Vector(0, 0), effect.SpawnerEntity)
            local timer = Isaac.CreateTimer(function() effect:Remove() end, 5, 0, false)
        end

    end
end

function StratagemBall:Fall(effect)
    if Game():IsPaused() then
        return
    end

    local gridCol = Game():GetRoom():GetGridCollisionAtPos(effect.Position)
    local floorLevel = -.001
    if gridCol == GridCollisionClass.COLLISION_OBJECT or gridCol == GridCollisionClass.COLLISION_SOLID then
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
end

function StratagemBall:CalcTimerStr(effect)
    local secondsLeft = (TIMERINITVAL - effect.FrameCount) / 30
    if secondsLeft <= 0 then
        secondsLeft = 0
    end
    effect:GetData().StratBallTimerStr = string.format("%.2f", secondsLeft)
end

function StratagemBall:RenderTimer(effect)
    local screenPos = Isaac.WorldToScreen(effect.Position) + effect.SpriteOffset + Vector(1, -22)
    local textColor = TextColors.WHITE
    if effect.SubType == MechUtil.StratagemBallSubtypes.RED then
        textColor = TextColors.RED
    elseif effect.SubType == MechUtil.StratagemBallSubtypes.BLUE then
        textColor = TextColors.BLUE
    elseif effect.SubType == MechUtil.StratagemBallSubtypes.GREEN then
        textColor = TextColors.GREEN
    elseif effect.SubType == MechUtil.StratagemBallSubtypes.YELLOW then
        textColor = TextColors.YELLOW
    end

    timerFont:DrawString(effect:GetData().StratBallTimerStr, screenPos.X - 50, screenPos.Y, textColor, 100, true)
end


return StratagemBall