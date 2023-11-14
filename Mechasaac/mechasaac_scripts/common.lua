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
    [MechUtil.Items.DURABILITYMODULE] = true,
    [MechUtil.Items.LASERMODULE] = true,
    [MechUtil.Items.MISSILEMODULE] = true,
    [MechUtil.Items.DRONEMODULE] = true,
    [MechUtil.Items.HARPOONMODULE] = true,
    [MechUtil.Items.SERENDIPITYMODULE] = true,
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
    MECHA_MISSILE = Isaac.GetEntityTypeByName("Mecha Missile"),
    MECHA_HARPOON = Isaac.GetEntityTypeByName("Mecha Harpoon"),
}

--EntityVariants--
MechUtil.EntityVariants = {
    MECHA_RUBBLE = Isaac.GetEntityVariantByName("Mecha Rubble"),
    MECHA_MISSILE = Isaac.GetEntityVariantByName("Mecha Missile"),
    MECHA_HARPOON = Isaac.GetEntityVariantByName("Mecha Harpoon"),
}

MechUtil.EntitySubTypes = {
    MECHA_HARPOON_CHAIN = 565
}

--FamiliarVariants--
MechUtil.FamiliarVariants = {
    ROBOBABY3TEST = Isaac.GetEntityVariantByName("Robo-Baby 3.0?"),
    MECHA_DRONE = Isaac.GetEntityVariantByName("Mecha Support Drone"),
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
    MECHA_HARPOONBASE = "gfx/projectiles/mechaHarpoon/mechaHarpoon",
    MECHA_HARPOONROPEBASE = "gfx/projectiles/mechaHarpoon/mechaHarpoonRope",
    MECHA_DRONE_EYE = "gfx/mechaSupportDroneEye.anm2",
    MECHA_DRONEBASE = "gfx/familiars/MechaDrone/mechaSupportDrone",
    MECHA_DRONE_EYEBASE = "gfx/familiars/MechaDrone/mechaSupportDroneEye",
}

MechUtil.WhiteList = {}
MechUtil.BlackList = {}

MechUtil.WhiteList.DURABILITYMODULE = {
    [CollectibleType.COLLECTIBLE_MARROW] = true,
}

MechUtil.BlackList.DURABILITYMODULE = {}

MechUtil.WhiteList.MISSILEMODULE = {}

MechUtil.BlackList.MISSILEMODULE = {}

MechUtil.WhiteList.HARPOONMODULE = {}

MechUtil.BlackList.HARPOONMODULE = {}

MechUtil.WhiteList.DRONEMODULE = {}

MechUtil.BlackList.DRONEMODULE = {}

MechUtil.WhiteList.LASERMODULE = {}

MechUtil.BlackList.LASERMODULE = {}

MechUtil.RECOMMENDED_SHIFT_IDX = 35
MechUtil.GRID_TILE_SIZE = 40
MechUtil.HARPOON_CD = 30

MechUtil.Callbacks = {}
MechUtil.Callbacks.POST_MECH_DOUBLETAP = {}
MechUtil.Callbacks.POST_MECH_LASER = {}
MechUtil.Callbacks.POST_MECH_MISSILE = {}
MechUtil.Callbacks.POST_MECH_HARPOON = {}

--Utility Functions--
MechUtil.Funcs = {}
MechUtil.CallBackFuncs = {}


function MechUtil.Funcs:GetPocketItem(player, slot)
    local card = player:GetCard(slot)
    local pill = player:GetPill(slot)
    if card ~= 0 then return {card,'card'}
    elseif pill ~= 0 then return {pill,'pill'}
    else return end
  end

local mouseLastFrame = false
local mouseThisFrame = false
function MechUtil.Funcs:TappedShoot(controllerIndex)
    if controllerIndex == 0 and mouseThisFrame == true and mouseLastFrame == false then
        return Direction.NO_DIRECTION
    end

    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTDOWN , controllerIndex) then
        return Direction.DOWN
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTLEFT , controllerIndex) then
        return Direction.LEFT
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTUP , controllerIndex) then
        return Direction.UP
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTRIGHT , controllerIndex) then
        return Direction.RIGHT
    end
    return nil
end

function MechUtil.Funcs:toBits(num, forcedBits)
    forcedBits = forcedBits or 0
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
   return (not hasZero)
end

function MechUtil.Funcs.tableShallowCopy(t)
    local t2 = {}
    for k,v in pairs(t) do
      t2[k] = v
    end
    return t2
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

function MechUtil.Funcs:Lerpf(a, b, t)
    return a + (b - a) * t
end

function MechUtil.Funcs:Lerpv(a, b, t)
    return Vector(MechUtil.Funcs:Lerpf(a.X, b.X, t), MechUtil.Funcs:Lerpf(a.Y, b.Y, t))
end

function MechUtil.Funcs:GetAllGridEntities(room)
    local retList = {}
    for i = 0, room:GetGridSize() - 1 do
        local gridEnt = room:GetGridEntity(i)
        if gridEnt then
            retList[#retList+1] = gridEnt
        end
    end

    return retList
end

function MechUtil.Funcs:IsModule(collectibleType) 
    return MechUtil.MechUpgrades[collectibleType]
end

--Gets the modules a given collectibleType can morph into
function MechUtil.Funcs:GetModuleMorphList(collectibleType)
    local retList = {}
    local config = Isaac.GetItemConfig():GetCollectible(collectibleType)
    --Durability Module rules
    if MechUtil.WhiteList.DURABILITYMODULE[collectibleType] then
        retList[#retList+1] = MechUtil.Items.DURABILITYMODULE
    else
        if not MechUtil.BlackList.DURABILITYMODULE[collectibleType] then
            if config.AddMaxHearts > 0 or config.AddSoulHearts > 0 or config.AddBlackHearts > 0 then
                retList[#retList+1] = MechUtil.Items.DURABILITYMODULE
            end
        end
    end
    --Missile Module Rules
    if MechUtil.WhiteList.MISSILEMODULE[collectibleType] then
        retList[#retList+1] = MechUtil.Items.MISSILEMODULE
    else
        if not MechUtil.BlackList.MISSILEMODULE[collectibleType] then
            --apparently some ppl make bomb items that dont use the AddBombs value
            if config.AddBombs > 0 or string.find(config.Name, "Bombs") then
                retList[#retList+1] = MechUtil.Items.MISSILEMODULE
            end
        end
    end
    --Harpoon Module Rules
    if MechUtil.WhiteList.HARPOONMODULE[collectibleType] then
        retList[#retList+1] = MechUtil.Items.HARPOONMODULE
    else
        if not MechUtil.BlackList.HARPOONMODULE[collectibleType] then
            if config.AddKeys > 0 then
                retList[#retList+1] = MechUtil.Items.HARPOONMODULE
            end
        end
    end

    --Drone Module Rules
    if MechUtil.WhiteList.DRONEMODULE[collectibleType] then
        retList[#retList+1] = MechUtil.Items.DRONEMODULE
    else
        if not MechUtil.BlackList.DRONEMODULE[collectibleType] then
            if config.Type == ItemType.ITEM_FAMILIAR then
                retList[#retList+1] = MechUtil.Items.DRONEMODULE
            end
        end
    end

    --Laser Module Rules
    if MechUtil.WhiteList.LASERMODULE[collectibleType] then
        retList[#retList+1] = MechUtil.Items.LASERMODULE
    else
        if not MechUtil.BlackList.LASERMODULE[collectibleType] then
            if #retList <= 0 then
                retList[#retList+1] = MechUtil.Items.LASERMODULE
            end
        end
    end

    return retList
end

--Callback Funcs--
function MechUtil.CallBackFuncs:PostRender()
    mouseLastFrame = mouseThisFrame
    mouseThisFrame = Input.IsMouseBtnPressed(Mouse.MOUSE_BUTTON_1)
end

return MechUtil