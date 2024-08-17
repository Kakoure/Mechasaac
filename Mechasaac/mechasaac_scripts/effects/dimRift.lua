local MechUtil = require("mechasaac_scripts.common")
local DimRift = {}


--Callback Funcs--
function DimRift:PostEffectInitDimRift(effect)
    DimRift:GiveShader(effect)
    effect.ParentOffset = Vector(0, -20)
    effect.SpriteScale = Vector(1.2, 1.2)
end

function DimRift:PostEffectUpdateDimRift(effect)
end

function DimRift:PostEffectRenderDimRift(effect)
    DimRift:FollowParent(effect)
end
--Effect Funcs--
function DimRift:GiveShader(effect)
    local s = effect:GetSprite()
    s:SetCustomShader(MechUtil.ShaderPaths.DIMRIFT)
end

function DimRift:FollowParent(effect)
    if effect.Parent then
        effect.Position = effect.Parent.Position + effect.ParentOffset
    end
end


return DimRift