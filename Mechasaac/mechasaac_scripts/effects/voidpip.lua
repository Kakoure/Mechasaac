local MechUtil = require("mechasaac_scripts.common")
local VoidPip = {}

local const FOLLOWSPEED = .2
local const MINSPEED = 10
local const COLLISIONRADIUS = 5

--Callback Funcs--
function VoidPip:PostEffectInitVoidPip(effect)
    VoidPip:SpawnTrail(effect)
end

function VoidPip:PostEffectUpdateVoidPip(effect)
    VoidPip:SeekTarget(effect)
end
--Effect Funcs--
function VoidPip:SpawnTrail(effect)
    local data = effect:GetData()
    local trail = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.SPRITE_TRAIL, 0, effect.Position, Vector.Zero, nil):ToEffect()
    trail:FollowParent(effect)
    trail:GetSprite().Color = Color(.5, .43, .51)
    trail.MinRadius = 0.05
    trail:Update()
    trail.ParentOffset = Vector(0, -8)
    data.voidpip_Trail = trail
end

function VoidPip:SeekTarget(effect)
    local data = effect:GetData()

    if data.voidpip_Target then
        local targetPos = MechUtil.Funcs:Lerpv(effect.Position, data.voidpip_Target.Position, FOLLOWSPEED)
        effect.Velocity = (targetPos - effect.Position) / 2

        if effect.Velocity:Length() < MINSPEED then
            effect.Velocity = effect.Velocity:Resized(MINSPEED)
        end

        if ((effect.Position - data.voidpip_Target.Position):Length() < COLLISIONRADIUS) then
            if data.voidpip_Trail then
                data.voidpip_Trail:Remove()
                data.voidpip_Target:SetColor(Color(.5, .43, .51), 30, 1, true, false)
                SFXManager():Play(SoundEffect.SOUND_SOUL_PICKUP, .8, 10, false, 1.2)
            end
            effect:Remove()
        end
    end
end


return VoidPip