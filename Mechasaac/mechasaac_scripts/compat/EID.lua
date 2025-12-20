local EIDCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = Mechasaac

local MechBirthrightDesc = {
    [MechUtil.Items.DURABILITYMODULE] = "Lvl 4: Lose 2 less charges when hit",
    [MechUtil.Items.LASERMODULE] = "Lvl 4: 1/1 fire rate",
    [MechUtil.Items.MISSILEMODULE] = "Lvl 4: 17.5% chance, 3x damage",
    [MechUtil.Items.DRONEMODULE] = "Lvl 4: All previous effects enhanced",
    [MechUtil.Items.HARPOONMODULE] = "Lvl 4: Harpoon causes {{Weakness}} weakness",
    [MechUtil.Items.GREEDMODULE] = "Lvl 4: +5% chance for {{Battery}} lil batteries",
    [MechUtil.Items.CHAINSAWMODULE] = "Lvl 4: 90% damage per second, size further increased",
    [MechUtil.Items.PAINMODULE] = "Lvl 2: Triggers an additional time",
    [MechUtil.Items.ANGELICMODULE] = "Lvl 2: Every 4th laser",
    [MechUtil.Items.DEMONICMODULE] = "Lvl 2: Brimstone laser is larger and does more damage",
    [MechUtil.Items.IMPLOSIONMODULE] = "Lvl 2: Black hole damage and duration is increased by 100%, additional missiles increase the black hole's damage further",
    [MechUtil.Items.DICEMODULE] = "Lvl 2: An additional module is added to the cycle",
    [MechUtil.Items.ARCADEMODULE] = "Lvl 2: Harpoon duration is multiplied further",
    [MechUtil.Items.ERRORMODULE] = "Lvl 2: Copies an additional 2 special modules",
    [MechUtil.Items.OLDDATA] = "Lvl 2: 30% chance for corrupted missiles",
    [MechUtil.Items.LOCKEDMODULE] = "Lvl 2: Harpoons chain an additional time",
    [MechUtil.Items.DEFENSEMODULE] = "Lvl 4: 8 max orbitals, increased orbital size, contact damage, and health",
    [MechUtil.Items.MIRRORMODULE] = "Lvl 2: Copies do 100% damage",
    [MechUtil.Items.PAPERMODULE] = "Lvl 2: Active items can also be recycled into random standard and special modules",
    [MechUtil.Items.OVERCLOCKEDMODULE] = "Lvl 2: Mech gains additional all stats up based on how much charge it has",
    [MechUtil.Items.VAMPIRICMODULE] = "Lvl 2: Recycling damages enemies, and causes them to drop a heart if killed",
    [MechUtil.Items.TITANIUMMODULE] = "Lvl 2: Shields from defense drones last 2x longer and attract bullets/enemies#Challenges/bosses give two black charges",
    [MechUtil.Items.DECREPITMODULE] = "Lvl 2: Mechasaacs are resurrected as champions",
    [MechUtil.Items.FLOPPYDISK] = "Lvl 2: +1 Revive",
}


function EIDCompat:init()
    if not EID then
        return
    end
    --Icons n stuff
    local mechasaacIcon, minisaacIcon = Sprite(), Sprite()
	mechasaacIcon:Load("gfx/mechasaac_compat/eid_mechasaac_icon.anm2", true)
	minisaacIcon:Load("gfx/mechasaac_compat/eid_minisaac_icon.anm2", true)
	
	EID:addIcon("Player" .. MechUtil.Players.MECHA, "Icon", 0, 8, 8, -1, 2, mechasaacIcon)
	EID:addIcon("Player" .. MechUtil.Players.MINISAAC, "Icon", 0, 8, 8, -1, 2, minisaacIcon)
    EID:addIcon("Player" .. MechUtil.Players.MINISAAC_PURE, "Icon", 0, 8, 8, -1, 2, minisaacIcon)

    EID:setModIndicatorName("Mechasaac")
    EID:setModIndicatorIcon("Player" .. MechUtil.Players.MECHA)

    EID:addBirthright(MechUtil.Players.MECHA, "One additional copy of each standard module can be held#One additional special module can be held#Spawns a pedestal rotating between all standard module types")
    EID:addBirthright(MechUtil.Players.MINISAAC, "One additional copy of each standard module can be held#One additional special module can be held#Spawns a pedestal rotating between all standard module types")
    EID:addBirthright(MechUtil.Players.MINISAAC_PURE, "Removes the damage, tear size, and range penalties innate to Minisaac")
    --Collectibles(Modules)
    EID:addCollectible(MechUtil.Items.LASERMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Lvl 0: Fire lasers with 50% damage at 1/5 fire rate#Lvl 1: 1/4 fire rate#Lvl 2: 1/3 fire rate#Lvl 3: 1/2 fire rate")
    EID:addCollectible(MechUtil.Items.DURABILITYMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Lvl 1: Mech survives +1 additional point of damage#Lvl 2: Survives +2 dmg#Lvl 3: Survives +3 dmg")
    EID:addCollectible(MechUtil.Items.MISSILEMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Lvl 1: 10% chance on hit to spawn missile with 1x Issac's tear damage#{{Luck}} +10% chance at 20 luck#Lvl 2: 12.5% chance, 1.5x damage#Lvl 3: 15% chance, 2x damage")
    EID:addCollectible(MechUtil.Items.DRONEMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Lvl 1: Spawns a drone mimicking {{Collectible"..MechUtil.Items.LASERMODULE.."}}{{Collectible"..MechUtil.Items.DEFENSEMODULE.."}} effects with reduced power#Lvl 2: Drone reveals adjacent secret rooms and tinted/crawlspace rocks, mimics {{Collectible"..MechUtil.Items.MISSILEMODULE.."}}{{Collectible"..MechUtil.Items.HARPOONMODULE.."}}{{Collectible"..MechUtil.Items.CHAINSAWMODULE.."}}#Lvl 3: Drone occasionally fires lasers intercepting projectiles, mimics special module effects")
    EID:addCollectible(MechUtil.Items.HARPOONMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Lvl 1: Double-tapping the fire key fires a harpoon dealing damage on impact and while stuck#Lvl 2: Double-tapping again pulls out the harpoon for bonus damage#Lvl 3: Pulling the harpoon out causes {{BleedingOut}} bleed")
    EID:addCollectible(MechUtil.Items.GREEDMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Lvl 1: Killing enemies has a 5% chance to drop a {{Battery}} micro battery that disappears after a few seconds#Lvl 2: 10% chance#Lvl 3: 15% chance")
    EID:addCollectible(MechUtil.Items.CHAINSAWMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Lvl 1: Mecha has two sawblades that each do 30% damage per second on contact#Has a chance to trigger contact-related effects#Lvl 2: Size increased, 40% damage per second#Lvl 3: Size further increased, 60% damage per second")
    EID:addCollectible(MechUtil.Items.DEFENSEMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Lvl 1: Taking damage as Mechasaac spawns two orbitals that reflect projectiles and push enemies away#Lvl 2: 4 max orbitals at once#Lvl 3: 6 max orbitals")
    EID:addCollectible(MechUtil.Items.PAINMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Taking damage as Mechasaac triggers any on-damaged effects")
    EID:addCollectible(MechUtil.Items.ANGELICMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Every 8th {{Collectible"..MechUtil.Items.LASERMODULE.."}} laser becomes a {{Collectible"..CollectibleType.COLLECTIBLE_REVELATION.."}} revelation laser")
    EID:addCollectible(MechUtil.Items.DEMONICMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Every 8th {{Collectible"..MechUtil.Items.LASERMODULE.."}} laser becomes a {{Collectible"..CollectibleType.COLLECTIBLE_BRIMSTONE.."}} brimstone laser")
    EID:addCollectible(MechUtil.Items.IMPLOSIONMODULE, "{{Player"..MechUtil.Players.MECHA.."}} {{Collectible"..MechUtil.Items.MISSILEMODULE.."}} Missles spawn a black hole that pull nearby entities and deal half of Isaac's tear damage 2x a second#Explosions in the same area increase black hole's duration")
    EID:addCollectible(MechUtil.Items.DICEMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Items cycle between the original item and a random standard module")
    EID:addCollectible(MechUtil.Items.ARCADEMODULE, "{{Player"..MechUtil.Players.MECHA.."}} {{Collectible"..MechUtil.Items.HARPOONMODULE.."}} Harpoons push enemies in a given direction when the fire key is double-tapped, harpoon stick duration increased")
    EID:addCollectible(MechUtil.Items.ERRORMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Mimics the effects of two different special modules, which changes every room")
    EID:addCollectible(MechUtil.Items.OLDDATA, "{{Player"..MechUtil.Players.MECHA.."}} {{Collectible"..MechUtil.Items.MISSILEMODULE.."}} Missiles have a 15% to be corrupted, instantly killing normal enemies and transforming them into {{Card}} cards.#Bosses take 3x missile damage instead")
    EID:addCollectible(MechUtil.Items.LOCKEDMODULE, "{{Player"..MechUtil.Players.MECHA.."}} {{Collectible"..MechUtil.Items.HARPOONMODULE.."}} Harpoons launch 2 additional harpoons at nearby enemies on hit")
    EID:addCollectible(MechUtil.Items.MIRRORMODULE, "{{Player"..MechUtil.Players.MECHA.."}} {{Collectible"..MechUtil.Items.DRONEMODULE.."}} Drones are followed by spectral clones#Clones do 50% damage")
    EID:addCollectible(MechUtil.Items.PAPERMODULE, "{{Player"..MechUtil.Players.MECHA.."}} {{Collectible"..MechUtil.Items.POWERCORE.."}} Active items can be recycled into {{Collectible"..MechUtil.Items.BLANKMODULE.."}} blank modules#One less blank module needed to obtain a standard module")
    EID:addCollectible(MechUtil.Items.OVERCLOCKEDMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Mech gains additional damage, tears, and speed when at full charge")
    EID:addCollectible(MechUtil.Items.VAMPIRICMODULE, "{{Player"..MechUtil.Players.MECHA.."}} {{Collectible"..MechUtil.Items.POWERCORE.."}} Red hearts can be recycled into blood charges which function like soul charges")
    EID:addCollectible(MechUtil.Items.TITANIUMMODULE, "{{Player"..MechUtil.Players.MECHA.."}} {{Collectible"..MechUtil.Items.DEFENSEMODULE.."}} Defense drones spawn a temporary shield when destroyed#Beginning challenges and boss fights restores the mech, spawns defense drones, and gives two soul charges")
    EID:addCollectible(MechUtil.Items.DECREPITMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Mechasaac's remains will be reanimated after a short period of time and fight for Isaac#The mech is strengthened based on Isaac's owned standard modules")
    EID:addCollectible(MechUtil.Items.FLOPPYDISK, "{{Player"..MechUtil.Players.MECHA.."}} Revives Isaac on death, recharging the mech and giving 4 soul charges#Replaces itself with another random special module on activation")
    EID:addCollectible(MechUtil.Items.BLANKMODULE, "{{Player"..MechUtil.Players.MECHA.."}} Collecting the max amount of blank modules consumes them to provide the mech a random unmaxed standard module")
    --Collectibles(Normal)
    EID:addCollectible(MechUtil.Items.MEDIAPLAYER, "Slow floating familiar that changes color when hitting the wall#Applies status effects based on color#Deals 4 damage per tick")
    EID:addCollectible(MechUtil.Items.POWERCOREITEM, "When taking damage, consumes 3 bars of charge to prevent it")
    EID:addCollectible(MechUtil.Items.STRATAGEMSPHERE, "Shows a command menu#Multiple effects when thrown based on the selected command")
    EID:addCollectible(MechUtil.Items.CHARACTERSHEET, "Spawns a Minisaac resembling one of the playable characters#Another one spawns 5 seconds after it dies")
    EID:addCollectible(MechUtil.Items.WORKSUIT, "Trinkets will appear on the floor in unvisited rooms#Pickups can be sold in the starting room#Excess trinkets are shipped to the starting room")
    EID:addCollectible(MechUtil.Items.WARPCAP, "Triple-tapping a movement key in a cleared room teleports you to the next room in that direction#The warp can pass through gaps in the map")
    EID:addCollectible(MechUtil.Items.ATGMISSILES, "10% chance on hit to fire a homing missile dealing 3x the dealt damage#{{Luck}} 30% chance at 20 luck")
    EID:addCollectible(MechUtil.Items.EXPLOSIVECELL, "{{Bomb}} +5 Bombs#Bombs spawn a Minisaac when they explode#Minisaacs chase and shoot nearby enemies#Minisaacs spawned by this item will have tears influenced by bomb synergies")
    EID:addCollectible(MechUtil.Items.OUTERCHILD, "{{Player"..MechUtil.Players.MINISAAC.."}} Spawns a controllable Minisaac as a second character#Minisaac has the effects of all items in the inventory#{{Warning}} Costs 1 max health to revive if it dies")
    EID:addCollectible(MechUtil.Items.WEATHERMACHINE, "Causes various weather conditions which swap every few rooms#{{Burning}} Droughts sporadically spawn fires and ignite enemies#{{Freezing}} Blizzards occasionally slow all enemies#{{TearsizeSmall}} Storms periodically cause lightning to strike a random enemy")
    EID:addCollectible(MechUtil.Items.DEADCHILD, "{{Player"..MechUtil.Players.MINISAAC.."}} Respawns the outer child#{{Warning}} Consumes one heart container")
    EID:addCollectible(MechUtil.Items.BREACHINGBOMBS, "{{Bomb}} +5 Bombs#Placing a bomb near a doorway plants a breaching charge#Entering a doorway with a breaching charge starts the next room with a large explosion")
    EID:addCollectible(MechUtil.Items.MEDICALDRONE, "During combat, perodically poisons enemies or buffs Isaac's damage#Once per floor, heals Isaac if he is at one or less total hearts")
    EID:addCollectible(MechUtil.Items.LIGHTNINGBUGS, "Spawns 3 blue flies#Blue flies release chain lighting when hitting enemies#Comsuming charge from active items, excluding pocket items, spawns blue flies")
    --Trinkets
    EID:addTrinket(MechUtil.Trinkets.TEARCONCENTRATE, "↑ x1.15 Damage multiplier#↓ x0.5 Tear size")
    
    --Pickups
    local eatIcon = Sprite()
	eatIcon:Load("gfx/mechasaac_items/pick ups/EAT-17.anm2", true)
	EID:addIcon("Card"..MechUtil.CardSubTypes.EAT_17, "EID", 0, 8, 8, 0, 2, eatIcon)
    EID:addCard(MechUtil.CardSubTypes.EAT_17, "Holds out the EAT, causing the next shot to be a high-speed missile")

    
    --Modifiers
    local function ModInventoryCondition(descObj)
        if descObj.ObjType == EntityType.ENTITY_PICKUP and descObj.ObjVariant == PickupVariant.PICKUP_COLLECTIBLE and MechUtil.MechUpgrades[descObj.ObjSubType] then 
            return true 
        end
    end
    
    local function ModInventoryModifier(descObj)
        if descObj.Entity then
            local nearPlayer = MechUtil.Funcs:GetNearestPlayer(descObj.Entity.Position)
            descObj.Description = EIDCompat:GetModuleCapacityString(nearPlayer, descObj.ObjSubType).."#"..descObj.Description
        end
        return descObj
    end
    EID:addDescriptionModifier("ModuleInventoryModifier", ModInventoryCondition, ModInventoryModifier)

    local function ModBirthrightCondition(descObj)
        if descObj.Entity and descObj.ObjType == EntityType.ENTITY_PICKUP and descObj.ObjVariant == PickupVariant.PICKUP_COLLECTIBLE and MechBirthrightDesc[descObj.ObjSubType] then 
            local nearPlayer = MechUtil.Funcs:GetNearestPlayer(descObj.Entity.Position)
            if nearPlayer and (nearPlayer:GetPlayerType() == MechUtil.Players.MECHA or nearPlayer:GetPlayerType() == MechUtil.Players.MINISAAC) and nearPlayer:GetCollectibleNum(CollectibleType.COLLECTIBLE_BIRTHRIGHT) >= 1 then
                return true 
            end
        end
    end

    local function ModBirthrightModifier(descObj)
        if descObj.Entity then
            descObj.Description = descObj.Description.."#{{Collectible"..CollectibleType.COLLECTIBLE_BIRTHRIGHT.."}} "..MechBirthrightDesc[descObj.ObjSubType]
        end
        return descObj
    end
    EID:addDescriptionModifier("ModuleBirthrightModifier", ModBirthrightCondition, ModBirthrightModifier)

    local function ModMorphCondition(descObj)
        if descObj.ObjType == EntityType.ENTITY_PICKUP and descObj.ObjVariant == PickupVariant.PICKUP_COLLECTIBLE then
            if descObj.Entity and MechUtil.Funcs:MechaCharPresent() and MechUtil.Funcs:CanModuleMorph(descObj.Entity) then
                return true
            end
        end
    end
    
    local function ModMorphModifier(descObj)
        if descObj.Entity then
            local nearPlayer = MechUtil.Funcs:GetNearestPlayer(descObj.Entity.Position)
            local paperLevel = 0
            if nearPlayer then
                paperLevel = MechUtil.Funcs:GetModuleLevelValue(nearPlayer, MechUtil.Items.PAPERMODULE)
            end
            descObj.Description = descObj.Description.."#"..EIDCompat:GetModuleMorphString(descObj, paperLevel)
        end
        
        return descObj
    end
    EID:addDescriptionModifier("ModuleMorphModifier", ModMorphCondition, ModMorphModifier)

end

function EIDCompat:GetModuleCapacityString(player, itemID)
    local capacity = MechUtil.Funcs:GetModuleCapacity(player, itemID)
    if capacity == 0 then
        return "{{Warning}} {{ColorRed}}Can only be held by {{Player"..MechUtil.Players.MECHA.."}} Mechasaac and {{Player"..MechUtil.Players.MINISAAC.."}} Minisaac!"
    else
        local contentString = ""
        local numHeld = 0
        if MechUtil.SpecialMechUpgrades[itemID] then
            local modList = MechUtil.Funcs:GetSpecialModuleList(player)
            numHeld = #modList
            for i=1,capacity do
                if modList[i] then
                    contentString = contentString.."{{Collectible"..modList[i]:GetItemID().."}}"
                else
                    contentString = contentString.."{{EmptyCoinHeart}}"
                end
            end
        else
            numHeld = player:GetCollectibleNum(itemID)
            for i=1,capacity do
                if i <= numHeld then
                    contentString = contentString.."{{Collectible"..itemID.."}}"
                else
                    contentString = contentString.."{{EmptyCoinHeart}}"
                end
            end
            
        end
        if numHeld < capacity then
            contentString = "Held: ("..contentString..")"
        else
            contentString = "{{Warning}} {{ColorRed}}Held: ("..contentString..") Maxed out!"
        end
        return contentString
    end
end

function EIDCompat:GetModuleMorphString(descObj, paperModLevel)
    local objData = descObj.Entity:GetData()
    local modList = objData.Mechasaac_ModuleTable
    if not modList then
        modList = MechUtil.Funcs:GetModuleMorphList(descObj.ObjSubType, paperModLevel)
    end
    local contentString = "{{Collectible"..MechUtil.Items.POWERCORE.."}} :"
    local orig = objData.Mechasaac_OriginalForm
    if orig then
        contentString = contentString.."{{Collectible"..orig.."}}->"
    else
        contentString = contentString.."{{Collectible"..descObj.ObjSubType.."}}->"
    end
    if modList == -1 then
        contentString = contentString.."{{Battery}}"
    else
        for i=1,#modList do
            if modList[i] == "Battery" then
                contentString = contentString.."{{Battery}}"
            else
                contentString = contentString.."{{Collectible"..modList[i].."}}"
            end
            if i ~= #modList then
                contentString = contentString.."->"
            end
        end
    end
    
    return contentString
end


return EIDCompat