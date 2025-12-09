local MechUtil = require("mechasaac_scripts.common")
local Trinket = {}

local TEARCON_DMG_MULT = 1.15
local TEARCON_SIZE_MULT = .5

--Callback Funcs--
function Trinket:EvaluateCacheLate(player, cacheFlag)
    Trinket:TearConcentrateStats(player, cacheFlag)
end

function Trinket:PostFireBrimstone(laser)
    Trinket:ResizeMinisaacLasers(laser)
end

function Trinket:PostFireTechLaser(laser)
    Trinket:ResizeMinisaacLasers(laser)
end

function Trinket:PostTearUpdate(tear)
    Trinket:ResizeMinisaacTears(tear)
end

--Item Funcs--

function Trinket:TearConcentrateStats(player, cacheFlag)
    if (player:HasTrinket(MechUtil.Trinkets.TEARCONCENTRATE)) then
        if (cacheFlag & CacheFlag.CACHE_DAMAGE == CacheFlag.CACHE_DAMAGE) then
            player.Damage = player.Damage * TEARCON_DMG_MULT
        end
    end
end

function Trinket:ResizeMinisaacTears(tear)
    local player = tear.SpawnerEntity

    if player == nil then
        return
    end

    player = player:ToPlayer()

    if not player then
        return
    end


    if (player:HasTrinket(MechUtil.Trinkets.TEARCONCENTRATE)) and tear.FrameCount == 0 then
        tear.Scale = tear.Scale * TEARCON_SIZE_MULT
    end
end

function Trinket:ResizeMinisaacLasers(laser)
    local player = laser.SpawnerEntity

    if player == nil then
        return
    end

    player = player:ToPlayer()

    if not player then
        return
    end


    if (player:HasTrinket(MechUtil.Trinkets.TEARCONCENTRATE)) and laser.FrameCount == 0 then
        laser:SetScale(laser:GetScale() * TEARCON_SIZE_MULT)
    end
end

return Trinket
