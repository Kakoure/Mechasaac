local MechUtil = {}

--Players--
MechUtil.Players = {
    MECHA = Isaac.GetPlayerTypeByName("Mechasaac"),
    MINISAAC = Isaac.GetPlayerTypeByName("Minisaac"),
}
--Items--
MechUtil.Items = {
    CALLMECH = Isaac.GetItemIdByName("Call Mech"),
    POWERCORE = Isaac.GetItemIdByName("Power Core"),
    POWERCORE1 = Isaac.GetItemIdByName("Power Core Mk I"),
    POWERCORE2 = Isaac.GetItemIdByName("Power Core Mk II"),
    POWERCORE3 = Isaac.GetItemIdByName("Power Core Mk III"),
    POWERCORE4 = Isaac.GetItemIdByName("Power Core Mk IV"),
    POWERCORE5 = Isaac.GetItemIdByName("Power Core Mk V"),
    ROBOBABY3TEST = Isaac.GetItemIdByName("Robo-Baby 3.0?"),
    DURABILITYMODULE = Isaac.GetItemIdByName("Durability Module"),
    LASERMODULE = Isaac.GetItemIdByName("Laser Module"),
    MISSILEMODULE = Isaac.GetItemIdByName("Missile Module"),
    HARPOONMODULE = Isaac.GetItemIdByName("Harpoon Module"),
    SERENDIPITYMODULE = Isaac.GetItemIdByName("Serendipity Module"),
    DRONEMODULE = Isaac.GetItemIdByName("Drone Module"),
}

--Mech Card Upgrade Items--
MechUtil.MechUpgrades = {
    DURABILITYMODULE = MechUtil.Items.DURABILITYMODULE,
    LASERMODULE = MechUtil.Items.LASERMODULE,
    MISSILEMODULE = MechUtil.Items.MISSILEMODULE,
    DRONEMODULE = MechUtil.Items.DRONEMODULE,
    HARPOONMODULE = MechUtil.Items.HARPOONMODULE,
    SERENDIPITYMODULE = MechUtil.Items.SERENDIPITYMODULE,
}


--Costumes--
MechUtil.Costumes = {
    ATTENAE = Isaac.GetItemIdByName("MechAttenae"),
    COCKPIT = Isaac.GetCostumeIdByPath("gfx/characters/mechasaac_cockpit.anm2"),
    MINIHEADOFFSET = Isaac.GetItemIdByName("MinisaacBody"),
}

--EntityTypes--
MechUtil.EnityTypes = {
    MECHA_RUBBLE = Isaac.GetEntityTypeByName("Mecha Rubble"),
}

--EntityVariants--
MechUtil.EntityVariants = {
    MECHA_RUBBLE = Isaac.GetEntityVariantByName("Mecha Rubble"),
    MECHA_MISSILE = Isaac.GetEntityVariantByName("Mecha Missile"),
}

--FamiliarVariants--
MechUtil.FamiliarVariants = {
    ROBOBABY3TEST = Isaac.GetEntityVariantByName("Robo-Baby 3.0?"),
}

--SFX--
MechUtil.SFX = {
    DISCORDPING = Isaac.GetSoundIdByName("discord_ping"),
}

--anm2Paths--
MechUtil.AnmPaths = {
    MECHA = "gfx/characters/character_mechasaac.anm2",
    MINISAAC = "gfx/characters/character_Minisaac.anm2",
    MECHA_MISSILE = "gfx/mechaMissile.anm2",
    MECHA_MISSILEBASE = "gfx/items/pick ups/bombs/mechaMissile",
}


MechUtil.RECOMMENDED_SHIFT_IDX = 35
MechUtil.GRID_TILE_SIZE = 40

--Utility Functions--
MechUtil.Funcs = {}

function MechUtil.Funcs:GetPocketItem(player, slot)
    local card = player:GetCard(slot)
    local pill = player:GetPill(slot)
    if card ~= 0 then return {card,'card'}
    elseif pill ~= 0 then return {pill,'pill'}
    else return end
  end

function MechUtil.Funcs:toBits(num, forcedBits)
    forcedBits = forcedBits or 0
    print("-")
    -- returns a table of bits, least significant first.
    local bits={}
    while num>0 do
        local rest=math.fmod(num,2)
        bits[#bits+1]=rest
        num=(num-rest)/2
    end
    while #bits<forcedBits do
        bits[#bits+1]=0
    end
    return bits
end

function MechUtil.Funcs:IsAllOnes(number, bitCount)
    local hasZero = false
    local bits = MechUtil.Funcs:toBits(number, bitCount)
    for _, v in pairs(bits) do
        if v == 0 then
            hasZero = true
        end
    end
    print(not hasZero)
   return (not hasZero)
end

function MechUtil.Funcs:GetPlayerID(player)
    local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()
    return playerDataId
end

function MechUtil.Funcs:GetPlayerList()
    local count = Game():GetNumPlayers()
    local playerList = {}
    for  i = 0, count - 1 do
        playerList[i] = Isaac.GetPlayer(i)
    end
    return playerList
end

function MechUtil.Funcs:Clamp(value, min, max)
    return math.min(math.max(value, min), max)
end

return MechUtil