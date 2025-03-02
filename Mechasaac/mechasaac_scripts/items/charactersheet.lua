local MechUtil = require("mechasaac_scripts.common")
local Item = {}


local validMinisaacs = {
    MechUtil.CustomMinisaacSubTypes.ISAAC,
    MechUtil.CustomMinisaacSubTypes.MAGGIE,
    MechUtil.CustomMinisaacSubTypes.CAIN,
    MechUtil.CustomMinisaacSubTypes.JUDAS,
    MechUtil.CustomMinisaacSubTypes.BLUEBABY,
    MechUtil.CustomMinisaacSubTypes.EVE,
    MechUtil.CustomMinisaacSubTypes.SAMSON,
    MechUtil.CustomMinisaacSubTypes.AZAZEL,
    MechUtil.CustomMinisaacSubTypes.LAZARUS,
    MechUtil.CustomMinisaacSubTypes.EDEN,
    MechUtil.CustomMinisaacSubTypes.LOST,
    MechUtil.CustomMinisaacSubTypes.LILITH,
    MechUtil.CustomMinisaacSubTypes.GREED,
    MechUtil.CustomMinisaacSubTypes.APOLLYON,
    MechUtil.CustomMinisaacSubTypes.FORGOTTEN,
    MechUtil.CustomMinisaacSubTypes.BETHANY,
    MechUtil.CustomMinisaacSubTypes.JACOB,
}

--Callback Funcs--
function Item:PostAddCollectibleCharacterSheet(type, charge, firstTime, slot, varData, player)
    --player:AddCacheFlags(CacheFlag.CACHE_FAMILIARS)
    --player:EvaluateItems()
    Item:SpawnMinisaacs(player)
end

function Item:EvaluateCache(player, cacheFlag)
    --[[
    if cacheFlag & CacheFlag.CACHE_FAMILIARS == CacheFlag.CACHE_FAMILIARS then
        Item:SpawnMinisaacs(player)
    end
    ]]
end

function Item:PostNewRoom()
    for i = 0, Game():GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i)
        Item:SpawnMinisaacs(player)
    end
end

function Item:PostGameStarted(isContinued)
    if isContinued then
        for i = 0, Game():GetNumPlayers() - 1 do
            local player = Isaac.GetPlayer(i)
            Item:SpawnMinisaacs(player)
        end
    end
end

function Item:PostFamiliarKill(entity)
    local familiar = entity:ToFamiliar()
    if familiar and familiar.Variant == MechUtil.FamiliarVariants.CUSTOM_MINISAAC and familiar.SpawnerEntity and familiar.SpawnerEntity:ToPlayer() then
        for _, value in ipairs(validMinisaacs) do
            if value == familiar.SubType then
                local player = familiar.SpawnerEntity:ToPlayer()
                Isaac.CreateTimer(function ()
                    Item:SpawnMinisaacs(player)
                end, 150, 1, false)
            end
        end
    end
end

--Item Funcs--

function Item:SpawnMinisaacs(player)
    local existingCount = 0
    local existingMinis = {}
    local minisaacs = Isaac.FindByType(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, -1 ,false , false)
    for miniKey, minisaac in pairs(minisaacs) do
        if GetPtrHash(minisaac.SpawnerEntity) == GetPtrHash(player) then
            for typeIndex, typeVal in ipairs(validMinisaacs) do
                if minisaac.SubType == typeVal then
                    existingCount = existingCount + 1
                    table.insert(existingMinis, minisaac)
                end
                
            end
        end
    end

    local targetCount = player:GetCollectibleNum(MechUtil.Items.CHARACTERSHEET) + player:GetEffects():GetCollectibleEffectNum(MechUtil.Items.CHARACTERSHEET)


    while existingCount > targetCount do
        existingMinis[#existingMinis]:Remove() 
        table.remove(existingMinis,#existingMinis)
        existingCount = existingCount - 1
    end

    while existingCount < targetCount do
        local typeToSpawn = validMinisaacs[player:GetCollectibleRNG(MechUtil.Items.CHARACTERSHEET):RandomInt(1, #validMinisaacs)]

        local minisaac = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, typeToSpawn, player.Position, Vector.Zero, player)
        
        if typeToSpawn == MechUtil.CustomMinisaacSubTypes.JACOB then
            local minisaacBro = Isaac.Spawn(EntityType.ENTITY_FAMILIAR, MechUtil.FamiliarVariants.CUSTOM_MINISAAC, MechUtil.CustomMinisaacSubTypes.ESAU, player.Position, Vector.Zero, player)
            minisaacBro:GetData().CustomMini_Brother = minisaac
            minisaac:GetData().CustomMini_Brother = minisaacBro
        end

        existingCount = existingCount + 1
    end

end


return Item