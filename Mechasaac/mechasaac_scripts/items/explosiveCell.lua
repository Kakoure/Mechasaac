local MechUtil = require("mechasaac_scripts.common")
local Item = {}

local MINISAAC_LIMIT = 5
local BASE_CHANCE = .15
local CHANCE_PER_LUCK = .05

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
function Item:PostBombInit(bomb)
   
end


function Item:PostBombUpdate(bomb)
    if bomb.SpawnerEntity and bomb.SpawnerEntity:ToPlayer() then
        if bomb:IsDead() and bomb:GetData().Mechasaac_ExplosiveCell then

            local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, FamiliarVariant.MINISAAC)

            if #minisaacs < MINISAAC_LIMIT then
                local minisaac = bomb.SpawnerEntity:ToPlayer():AddMinisaac(bomb.Position, true)
            end

            --Heal all minisaacs
            for index, value in ipairs(minisaacs) do
                value.HitPoints = math.min(value.MaxHitPoints, value.HitPoints + 3)
            end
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

--Item Funcs--
function InitExplosiveCellBomb(bomb)
    bomb:GetData().Mechasaac_ExplosiveCell = true
    if VARIANTS_TO_OVERRIDE[bomb.Variant] then
        bomb.Variant = MechUtil.BombVariants.EXPLOSIVECELL
        bomb:SetLoadCostumes(true)
    end
    
end


return Item