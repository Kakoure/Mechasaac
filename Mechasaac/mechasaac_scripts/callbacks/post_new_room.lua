local PostNewRoom = {}
local MechUtil = require("mechasaac_scripts.common")
local Mechasaac = require("mechasaac_scripts.characters.mechasaac")
local MechaDrone = require("mechasaac_scripts.familiars.mechasupportdrone")
local StratagemSphere = require("mechasaac_scripts.items.stratagemsphere")
local StratagemBall = require("mechasaac_scripts.projectiles.stratagemball")
local EATMissile = require("mechasaac_scripts.projectiles.eatmissile")
local EAT17 = require("mechasaac_scripts.pickups.eat17")
local CharacterSheet = require("mechasaac_scripts.items.charactersheet")
local CustomMini = require("mechasaac_scripts.familiars.customMinisaac")
local MiniDeadBird = require("mechasaac_scripts.familiars.miniDeadBird")
local MiniIncubus = require("mechasaac_scripts.familiars.miniIncubus")
local WorkSuit = require("mechasaac_scripts.items.worksuit")
local DimRift = require("mechasaac_scripts.items.dimensionalrift")
local PolarizedPlanet = require("mechasaac_scripts.items.polarizedPlanet")
local BreachingBombs = require("mechasaac_scripts.items.breachingBombs")
local MedicalDrone = require("mechasaac_scripts.familiars.medicalDrone")
local DecrepitMech = require("mechasaac_scripts.npcs.decrepitMech")
local LethalDropshipChest = require("mechasaac_scripts.pickups.lethalDropshipChest")


function PostNewRoom:init(mod)
    mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, PostNewRoom.main)
end


function PostNewRoom:main()
    MechUtil.CallBackFuncs:PostNewRoom()
    Mechasaac:PostNewRoom()
    MechaDrone:PostNewRoom()
    StratagemSphere:PostNewRoom()
    StratagemBall:PostNewRoom()
    EATMissile:PostNewRoom()
    EAT17:PostNewRoom()
    CharacterSheet:PostNewRoom()
    MiniDeadBird:PostNewRoom()
    MiniIncubus:PostNewRoom()
    CustomMini:PostNewRoom()
    WorkSuit:PostNewRoom()
    DimRift:PostNewRoom()
    PolarizedPlanet:PostNewRoom()
    BreachingBombs:PostNewRoom()
    MedicalDrone:PostNewRoom()
    DecrepitMech:PostNewRoom()
    LethalDropshipChest:PostNewRoom()
end


return PostNewRoom