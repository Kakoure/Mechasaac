local MechUtil = require("mechasaac_scripts.common")
local Item = {}


local spawnedDimRftfFx = {}
local ambushCheck = {}

--Callback Funcs--
function Item:PostPEffectUpdate(player, playerDataId)
    if not player:HasCollectible(MechUtil.Items.DIMENSIONALRIFT) then
        return
    end
    PhaseThroughWalls(player, playerDataId)
end

function Item:PostNewRoom()
    spawnedDimRftfFx = {}
    ambushCheck = {}
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if not player:HasCollectible(MechUtil.Items.DIMENSIONALRIFT) then
            return
        end
        Item:ResetPhasing(player)
    end
end

--Item Funcs--
function PhaseThroughWalls(player, playerDataId)
    if (Game():GetRoom():IsClear() and not Game():GetRoom():IsAmbushActive()) and (not spawnedDimRftfFx[playerDataId] or not spawnedDimRftfFx[playerDataId]:Exists()) then
        local rift = Isaac.Spawn(EntityType.ENTITY_EFFECT, MechUtil.EffectVarants.DIM_RIFT, 0, player.Position, Vector.Zero, player)
        rift.Parent = player
        spawnedDimRftfFx[playerDataId] = rift
    elseif (not Game():GetRoom():IsClear() or Game():GetRoom():IsAmbushActive()) and spawnedDimRftfFx[playerDataId] then
        spawnedDimRftfFx[playerDataId]:Remove()
    end

    if (Game():GetRoom():IsClear() and not Game():GetRoom():IsAmbushActive()) and player.GridCollisionClass ~= EntityGridCollisionClass.GRIDCOLL_NONE then
        player.GridCollisionClass = EntityGridCollisionClass.GRIDCOLL_NONE
    elseif Game():GetRoom():IsAmbushActive() and player.GridCollisionClass == EntityGridCollisionClass.GRIDCOLL_NONE and not ambushCheck[playerDataId] then
        player:AddCacheFlags(CacheFlag.CACHE_FLYING)
        player:EvaluateItems()
        ambushCheck[playerDataId] = true
    end

    if player.GridCollisionClass == EntityGridCollisionClass.GRIDCOLL_NONE and not Game():GetRoom():IsPositionInRoom(player.Position, -100) then
        Game():StartRoomTransition(MechUtil.Funcs:GetNextRoomWrapped(MechUtil.Funcs:GetTrueCurrentRoomIndex(player.Position), MechUtil.Funcs:GetDirectionFromVector(player.Velocity)), Direction.NO_DIRECTION, RoomTransitionAnim.WALK)
    end
end

function Item:ResetPhasing(player)
    player:AddCacheFlags(CacheFlag.CACHE_FLYING)
    player:EvaluateItems()
end






return Item