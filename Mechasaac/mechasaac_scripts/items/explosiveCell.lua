local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local MINISAAC_LIMIT = 5
local BASE_CHANCE = .15
local CHANCE_PER_LUCK = .05
local EXPLOSION_HEAL_AMOUNT = 3

local VARIANTS_TO_OVERRIDE = {
    [BombVariant.BOMB_NORMAL] = true,
    [BombVariant.BOMB_BIG] = true,
    [BombVariant.BOMB_POISON] = true,
    [BombVariant.BOMB_POISON_BIG] = true,
    [BombVariant.BOMB_HOT] = true,
    [BombVariant.BOMB_BUTT] = true,
    [BombVariant.BOMB_MR_MEGA] = true,
    [BombVariant.BOMB_BOBBY] = true,
    [BombVariant.BOMB_GLITTER] = true,
    [BombVariant.BOMB_BRIMSTONE] = true,
}

--Callback Funcs--
function Item:EntityTakeDmg(entity, amount, damageFlags, source, countdownframes)
    if source.Type == EntityType.ENTITY_TEAR and source.Entity:GetData().Mechasaac_ExplosiveCell_BrimCurse then
        entity:AddBrimstoneMark(source, 60)
    end
end

function Item:EntityTakeDmgFamiliar(entity, amount, damageFlags, source, countdownframes)
    --Minisaacs heal from explosions
    local familiar = entity:ToFamiliar()
    if familiar and familiar.Variant == FamiliarVariant.MINISAAC and familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() then
        local player = familiar.SpawnerEntity:ToPlayer()
        if player:HasCollectible(MechUtil.Items.EXPLOSIVECELL) and damageFlags & DamageFlag.DAMAGE_EXPLOSION  ~= 0 then
            local indicator = Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.HEART, 0, Vector(familiar.Position.X, familiar.Position.Y - 30), Vector.Zero, nil)
            indicator.SpriteScale = Vector(.5, .5)
            familiar.HitPoints = math.min(familiar.MaxHitPoints, familiar.HitPoints + EXPLOSION_HEAL_AMOUNT)
            familiar:SetColor(Color(1, .2, .2), 15, 1, true, false)
            SFXManager():Play(SoundEffect.SOUND_VAMP_GULP, .8, 5, false , 1.2)
            return false
        end
    end
end


function Item:PostBombInit(bomb)

end


function Item:PostBombUpdate(bomb)
    if bomb.SpawnerEntity and bomb.SpawnerEntity:ToPlayer() then
        if bomb:IsDead() and bomb:GetData().Mechasaac_ExplosiveCell then

            local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, FamiliarVariant.MINISAAC)

            if #minisaacs < MINISAAC_LIMIT then
                local minisaac = bomb.SpawnerEntity:ToPlayer():AddMinisaac(bomb.Position, true)
                local miniData = minisaac:GetData()
                miniData.Mechasaac_ExplosiveCellFlags = bomb.Flags
                if bomb.Variant == BombVariant.BOMB_GIGA then
                    miniData.Mechasaac_ExplosiveCellGiga = true
                end
                if bomb.SpawnerEntity:ToPlayer():HasCollectible(CollectibleType.COLLECTIBLE_MR_MEGA) then
                    miniData.Mechasaac_ExplosiveCellMega = true
                end
            end

            -- --Heal all minisaacs
            -- for index, value in ipairs(minisaacs) do
            --     value.HitPoints = math.min(value.MaxHitPoints, value.HitPoints + 3)
            -- end
        end
    end
end

function Item:PostFireBomb(bomb)
    local player
    if bomb.SpawnerEntity then
        player = bomb.SpawnerEntity:ToPlayer()
    end
    if player and player:HasCollectible(MechUtil.Items.EXPLOSIVECELL) then
        local chance = BASE_CHANCE + CHANCE_PER_LUCK * player.Luck
        local outcome = player:GetCollectibleRNG(MechUtil.Items.EXPLOSIVECELL):RandomFloat()
        if outcome <= chance then
            InitExplosiveCellBomb(bomb)
        end
    end
end

function Item:PostPlayerUseBomb(player, bomb)
    if player:HasCollectible(MechUtil.Items.EXPLOSIVECELL) then
        InitExplosiveCellBomb(bomb)
    end
end

function Item:PreBombRender(bomb, renderOffset)

end

function Item:PostTearInit(tear)
    if tear.SpawnerEntity and tear.SpawnerEntity.Type == EntityType.ENTITY_FAMILIAR and tear.SpawnerEntity.Variant == FamiliarVariant.MINISAAC and tear.SpawnerEntity:GetData().Mechasaac_ExplosiveCellFlags then
        local spawnerData = tear.SpawnerEntity:GetData()
        local flags = spawnerData.Mechasaac_ExplosiveCellFlags
        local player = nil
        local collisionDmgMod = 0
        if tear.SpawnerEntity.SpawnerEntity and tear.SpawnerEntity.SpawnerEntity:ToPlayer() then
            player = tear.SpawnerEntity.SpawnerEntity:ToPlayer()
        end
        if flags & TearFlags.TEAR_BLOOD_BOMB == TearFlags.TEAR_BLOOD_BOMB then
            collisionDmgMod = collisionDmgMod + .2
            if tear.Variant == TearVariant.BLUE then
                tear:ChangeVariant(TearVariant.BLOOD)
            end
        end

        if flags & TearFlags.TEAR_SCATTER_BOMB == TearFlags.TEAR_SCATTER_BOMB then
            tear:AddTearFlags(TearFlags.TEAR_SPLIT)
        end

        if flags & TearFlags.TEAR_BUTT_BOMB == TearFlags.TEAR_BUTT_BOMB then
            if tear:GetDropRNG():RandomFloat() < .2 then
                tear:AddTearFlags(TearFlags.TEAR_CONFUSION)
                tear:SetColor(Color(0.5, 0.5, 0.5, 1, 0, 0, 0), 0, 1, false, true)
            end
            
        end

        if flags & TearFlags.TEAR_FAST_BOMB == TearFlags.TEAR_FAST_BOMB then
           tear.Velocity = tear.Velocity * 1.5
        end

        if spawnerData.Mechasaac_ExplosiveCellGiga then
            tear.Scale = tear.Scale * 2
            collisionDmgMod = collisionDmgMod + 2.5
            tear:AddTearFlags(TearFlags.TEAR_PERSISTENT)
        end

        if flags & TearFlags.TEAR_GLITTER_BOMB == TearFlags.TEAR_GLITTER_BOMB then
            tear:AddTearFlags(TearFlags.TEAR_GREED_COIN)
        end

        if flags & TearFlags.TEAR_SAD_BOMB == TearFlags.TEAR_SAD_BOMB then
            tear:AddTearFlags(TearFlags.TEAR_QUADSPLIT)
        end

        if flags & TearFlags.TEAR_CROSS_BOMB == TearFlags.TEAR_CROSS_BOMB then
            tear:AddTearFlags(TearFlags.TEAR_QUADSPLIT)
        end

        if flags & TearFlags.TEAR_GHOST_BOMB == TearFlags.TEAR_GHOST_BOMB then
            tear:AddTearFlags(TearFlags.TEAR_SPECTRAL)
        end

        if flags & TearFlags.TEAR_GHOST_BOMB == TearFlags.TEAR_GHOST_BOMB then
            tear:AddTearFlags(TearFlags.TEAR_SPECTRAL)
            tear:SetColor(Color(1.5, 2, 2, 0.5, 0, 0, 0), 0, 1, false, true)
        end

        if flags & TearFlags.TEAR_BRIMSTONE_BOMB == TearFlags.TEAR_BRIMSTONE_BOMB then
            tear:GetData().Mechasaac_ExplosiveCell_BrimCurse = true
            collisionDmgMod = collisionDmgMod + .1
            tear:SetColor(Color(0.9, 0.4, 0.4, 1, 0, -1, -1), 0, 1, false, true)
        end

        if flags & TearFlags.TEAR_STICKY == TearFlags.TEAR_STICKY then
            tear:AddTearFlags(TearFlags.TEAR_SLOW)
            tear:SetColor(Color(2, 2, 2, 1, 0.196, 0.196, 0.196), 0, 1, false, true)
        end

        if flags & TearFlags.TEAR_POISON == TearFlags.TEAR_POISON then
            tear:AddTearFlags(TearFlags.TEAR_POISON)
            tear:SetColor(Color(0.4, 0.97, 0.5, 1, 0, 0, 0), 0, 1, false, true)
        end

        if flags & TearFlags.TEAR_BURN == TearFlags.TEAR_BURN then
            tear:AddTearFlags(TearFlags.TEAR_BURN)
            tear:SetColor(Color(1, 1, 1, 1, 0.3, 0, 0), 0, 1, false, true)
        end

        if flags & TearFlags.TEAR_HOMING == TearFlags.TEAR_HOMING then
            tear:AddTearFlags(TearFlags.TEAR_HOMING)
            tear:SetColor(Color(0.4, 0.15, 0.38, 1, 0.27843, 0, 0.4549), 0, 1, false, true)
        end
        

        if spawnerData.Mechasaac_ExplosiveCellMega then
            tear.Scale = tear.Scale * 1.25
            collisionDmgMod = collisionDmgMod + .5
        end


        if collisionDmgMod > 0 then
            Isaac.CreateTimer(function ()
                tear.CollisionDamage = tear.CollisionDamage + collisionDmgMod
            end, 1, 1, false)
        end
    end
end

--Item Funcs--
function InitExplosiveCellBomb(bomb)
    bomb:GetData().Mechasaac_ExplosiveCell = true
    if VARIANTS_TO_OVERRIDE[bomb.Variant] then
        bomb.Variant = MechUtil.BombVariants.EXPLOSIVECELL
        bomb:SetLoadCostumes(true)
    end
    
end


return Item