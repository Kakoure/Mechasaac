local MechUtil = require("mechasaac_scripts.common")
local SentryTears = {}

--Callback Funcs--

function SentryTears:PostTearInit(tear)
    SentryTears:RotateTowardsDir(tear) 
end

function SentryTears:PostTearUpdate(tear)
    SentryTears:SetupFirstFrameParams(tear)
    SentryTears:RotateTowardsDir(tear) 
end

--Item Funcs--
function SentryTears:SetupFirstFrameParams(tear)
    if tear.FrameCount ~= 0 then
        return
    end
    tear.KnockbackMultiplier = tear.KnockbackMultiplier / 2
    tear:ResetSpriteScale()
end

function SentryTears:RotateTowardsDir(tear) 
    local dir
    dir = tear.Velocity:GetAngleDegrees()
    tear:GetSprite().Rotation = dir
end


return SentryTears