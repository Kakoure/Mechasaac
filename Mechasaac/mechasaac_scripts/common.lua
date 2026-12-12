local SaveManager = require("mechasaac_scripts.util.save_manager")

local MechUtil = {}

Mechasaac.MechUtil = MechUtil

--PersistentData--
local persistentData = {

}

MechUtil.errorModEffects = {}

--Config Info--

MechUtil.SettingsInfo = {
    DEATHBUZZ = { ParentElement = "Mechasaac_GeneralTab", ElementType = "Checkbox", Name = "Mecha Eject Buzzer", DefaultValue = true, Helpmarker = "Mechasaac will play a buzzer sound when out of charge." },
    WARNINGBEEP = { ParentElement = "Mechasaac_GeneralTab", ElementType = "Checkbox", Name = "Mecha Warning Beep", DefaultValue = true, Helpmarker = "Mechasaac will play a beeping sound when self-destructing." },
    WARNINGFLASH = { ParentElement = "Mechasaac_GeneralTab", ElementType = "Checkbox", Name = "Mecha Warning Flash", DefaultValue = true, Helpmarker = "Mechasaac will flash in an orange color when self-destructing." },
    CLIMATEINTENSITY = { ParentElement = "Mechasaac_GeneralTab", ElementType = "FloatSlider", Name = "Weather Machine Shader Intensity", DefaultValue = .2, Helpmarker = "Adjusts the strength of the visual effects of the weather machine item." },
    ENABLEUNLOCKS = { ParentElement = "Mechasaac_UnlocksTab", ElementType = "Checkbox", Name = "Enable Mark Unlocks", DefaultValue = true, Helpmarker = "Getting completion marks as Mechasaac will unlock the corresponding achievements." },
    FAVORITECOLOR = { ParentElement = "Mechasaac_GeneralTab", ElementType = "RGB", Name = "Favorite Color", DefaultValue = {R = 1, G = 1, B = 1, A = 1}, Helpmarker = "Your favorite color." },
}

--Order in which configs are loaded into imgui screens
MechUtil.SettingsOrdered = {
    MechUtil.SettingsInfo.DEATHBUZZ,
    MechUtil.SettingsInfo.WARNINGBEEP,
    MechUtil.SettingsInfo.WARNINGFLASH,
    MechUtil.SettingsInfo.CLIMATEINTENSITY,
    MechUtil.SettingsInfo.ENABLEUNLOCKS,
    MechUtil.SettingsInfo.FAVORITECOLOR,
}

--RNG-- (Init post game started)
MechUtil.GibRNG = RNG()

--Players--
MechUtil.Players = {
    MECHA = Isaac.GetPlayerTypeByName("Mechasaac"),
    MINISAAC = Isaac.GetPlayerTypeByName("Minisaac"),
    MINISAAC_PURE = Isaac.GetPlayerTypeByName("Minisaac-Plain"),
}
--Items--
MechUtil.Items = {
    CALLMECH = Isaac.GetItemIdByName("Mecha Remote"),
    POWERCORE = Isaac.GetItemIdByName("Power Core Mk 0"),
    POWERCORE1 = Isaac.GetItemIdByName("Power Core Mk I"),
    POWERCORE2 = Isaac.GetItemIdByName("Power Core Mk II"),
    POWERCORE3 = Isaac.GetItemIdByName("Power Core Mk III"),
    POWERCORE4 = Isaac.GetItemIdByName("Power Core Mk IV"),
    POWERCORE5 = Isaac.GetItemIdByName("Power Core Mk V"),
    DURABILITYMODULE = Isaac.GetItemIdByName("Durability Module"),
    LASERMODULE = Isaac.GetItemIdByName("Laser Module"),
    MISSILEMODULE = Isaac.GetItemIdByName("Missile Module"),
    HARPOONMODULE = Isaac.GetItemIdByName("Harpoon Module"),
    GREEDMODULE = Isaac.GetItemIdByName("Greed Module"),
    DRONEMODULE = Isaac.GetItemIdByName("Drone Module"),
    CHAINSAWMODULE = Isaac.GetItemIdByName("Chainsaw Module"),
    PAINMODULE = Isaac.GetItemIdByName("Pain Module"),
    ANGELICMODULE = Isaac.GetItemIdByName("Angelic Module"),
    DEMONICMODULE = Isaac.GetItemIdByName("Demonic Module"),
    IMPLOSIONMODULE = Isaac.GetItemIdByName("Implosion Module"),
    DICEMODULE = Isaac.GetItemIdByName("Dice Module"),
    ARCADEMODULE = Isaac.GetItemIdByName("Arcade Module"),
    ERRORMODULE = Isaac.GetItemIdByName("ErRor_M0dule"),
    OLDDATA = Isaac.GetItemIdByName("OLD_DATA"),
    LOCKEDMODULE = Isaac.GetItemIdByName("Locked Module"),
    DEFENSEMODULE = Isaac.GetItemIdByName("Defense Module"),
    MIRRORMODULE = Isaac.GetItemIdByName("Mirror Module"),
    PAPERMODULE = Isaac.GetItemIdByName("Paper Module"),
    OVERCLOCKEDMODULE = Isaac.GetItemIdByName("Overclocked Module"),
    TITANIUMMODULE = Isaac.GetItemIdByName("Titanium Module"),
    VAMPIRICMODULE = Isaac.GetItemIdByName("Vampiric Module"),
    DECREPITMODULE = Isaac.GetItemIdByName("Decrepit Module"),
    BLANKMODULE = Isaac.GetItemIdByName("Blank Module"),
    FLOPPYDISK = Isaac.GetItemIdByName("Floppy Disk"),
    MEDIAPLAYER = Isaac.GetItemIdByName("Media Player"),
    POWERCOREITEM = Isaac.GetItemIdByName("Power Core"),
    STRATAGEMSPHERE = Isaac.GetItemIdByName("Stratagem Sphere"),
    STRATAGEMSPHERERED = Isaac.GetItemIdByName("Stratagem Sphere (Red)"),
    STRATAGEMSPHEREBLUE = Isaac.GetItemIdByName("Stratagem Sphere (Blue)"),
    STRATAGEMSPHEREYELLOW = Isaac.GetItemIdByName("Stratagem Sphere (Yellow)"),
    STRATAGEMSPHEREGREEN = Isaac.GetItemIdByName("Stratagem Sphere (Green)"),
    EAT_17_ITEM = Isaac.GetItemIdByName("EATItem"),
    CHARACTERSHEET = Isaac.GetItemIdByName("Character Sheet"),
    WORKSUIT = Isaac.GetItemIdByName("Work Suit"),
    WARPCAP = Isaac.GetItemIdByName("WARP Cap"),
    ATGMISSILES = Isaac.GetItemIdByName("Missile Attachment"),
    EXPLOSIVECELL = Isaac.GetItemIdByName("Explosive Cell"),
    OUTERCHILD = Isaac.GetItemIdByName("Outer Child"),
    WEATHERMACHINE = Isaac.GetItemIdByName("Weather Machine"),
    DEADCHILD = Isaac.GetItemIdByName("Dead Child"),
    BREACHINGBOMBS = Isaac.GetItemIdByName("Breaching Bombs"),
    MEDICALDRONE = Isaac.GetItemIdByName("Medical Drone"),
    LIGHTNINGBUGS = Isaac.GetItemIdByName("Lightning Bugs"),
}

MechUtil.Trinkets = {
    TEARCONCENTRATE = Isaac.GetTrinketIdByName("Tear Concentrate"),
}

MechUtil.NullItems = {
    OUTERCHILDMARKER = Isaac.GetNullItemIdByName("Outer Child Marker"),
}

MechUtil.Challenges = {
    SMALLWORLD = Isaac.GetChallengeIdByName("[Mechasaac] Small World"),
}

MechUtil.Achievements = {
    EXPLOSIVECELL = Isaac.GetAchievementIdByName("Explosive Cell"),
    MEDIAPLAYER = Isaac.GetAchievementIdByName("Media Player"),
    BREACHINGBOMBS = Isaac.GetAchievementIdByName("Breaching Bombs"),
    CHARACTERSHEET = Isaac.GetAchievementIdByName("Character Sheet"),
    ATGMISSILES = Isaac.GetAchievementIdByName("Missile Attachment"),
    WARPCAP = Isaac.GetAchievementIdByName("WARP Cap"),
    LIGHTNINGBUGS = Isaac.GetAchievementIdByName("Lightning Bugs"),
    WORKSUIT = Isaac.GetAchievementIdByName("Work Suit"),
    POWERCORE = Isaac.GetAchievementIdByName("Power Core"),
    OUTERCHILD = Isaac.GetAchievementIdByName("Outer Child"),
    MEDICALDRONE = Isaac.GetAchievementIdByName("Medical Drone"),
    STRATAGEMSPHERE = Isaac.GetAchievementIdByName("Stratagem Sphere"),
    WEATHERMACHINE = Isaac.GetAchievementIdByName("Weather Machine"),
    TEARCONCENTRATE = Isaac.GetAchievementIdByName("Tear Concentrate"),
}

MechUtil.AchievementNames = {
    [MechUtil.Achievements.EXPLOSIVECELL] = "Explosive Cell",
    [MechUtil.Achievements.MEDIAPLAYER] = "Media Player",
    [MechUtil.Achievements.BREACHINGBOMBS] = "Breaching Bombs",
    [MechUtil.Achievements.CHARACTERSHEET] = "Character Sheet",
    [MechUtil.Achievements.ATGMISSILES] = "ATG Missile Launcher",
    [MechUtil.Achievements.WARPCAP] = "WARP Cap",
    [MechUtil.Achievements.LIGHTNINGBUGS] = "Lightning Bugs",
    [MechUtil.Achievements.WORKSUIT] = "Work Suit",
    [MechUtil.Achievements.POWERCORE] = "Power Core",
    [MechUtil.Achievements.OUTERCHILD] = "Outer Child",
    [MechUtil.Achievements.MEDICALDRONE] = "Medical Drone",
    [MechUtil.Achievements.STRATAGEMSPHERE] = "Stratagem Sphere",
    [MechUtil.Achievements.WEATHERMACHINE] = "Weather Machine",
    [MechUtil.Achievements.TEARCONCENTRATE] = "Tear Concentrate",
}


--Mech Card Upgrade Items--
MechUtil.MechUpgrades = {
    [MechUtil.Items.DURABILITYMODULE] = true,
    [MechUtil.Items.LASERMODULE] = true,
    [MechUtil.Items.MISSILEMODULE] = true,
    [MechUtil.Items.DRONEMODULE] = true,
    [MechUtil.Items.HARPOONMODULE] = true,
    [MechUtil.Items.GREEDMODULE] = true,
    [MechUtil.Items.CHAINSAWMODULE] = true,
    [MechUtil.Items.PAINMODULE] = true,
    [MechUtil.Items.ANGELICMODULE] = true,
    [MechUtil.Items.DEMONICMODULE] = true,
    [MechUtil.Items.IMPLOSIONMODULE] = true,
    [MechUtil.Items.DICEMODULE] = true,
    [MechUtil.Items.ARCADEMODULE] = true,
    [MechUtil.Items.ERRORMODULE] = true,
    [MechUtil.Items.OLDDATA] = true,
    [MechUtil.Items.LOCKEDMODULE] = true,
    [MechUtil.Items.DEFENSEMODULE] = true,
    [MechUtil.Items.MIRRORMODULE] = true,
    [MechUtil.Items.PAPERMODULE] = true,
    [MechUtil.Items.OVERCLOCKEDMODULE] = true,
    [MechUtil.Items.TITANIUMMODULE] = true,
    [MechUtil.Items.DECREPITMODULE] = true,
    [MechUtil.Items.VAMPIRICMODULE] = true,
    [MechUtil.Items.FLOPPYDISK] = true,
    [MechUtil.Items.BLANKMODULE] = true,
}

MechUtil.CommonMechUpgrades = {
    [MechUtil.Items.DURABILITYMODULE] = true,
    [MechUtil.Items.LASERMODULE] = true,
    [MechUtil.Items.MISSILEMODULE] = true,
    [MechUtil.Items.DRONEMODULE] = true,
    [MechUtil.Items.HARPOONMODULE] = true,
    [MechUtil.Items.GREEDMODULE] = true,
    [MechUtil.Items.CHAINSAWMODULE] = true,
    [MechUtil.Items.DEFENSEMODULE] = true,
}

MechUtil.SpecialMechUpgrades = {
    [MechUtil.Items.PAINMODULE] = true,
    [MechUtil.Items.ANGELICMODULE] = true,
    [MechUtil.Items.DEMONICMODULE] = true,
    [MechUtil.Items.IMPLOSIONMODULE] = true,
    [MechUtil.Items.DICEMODULE] = true,
    [MechUtil.Items.ARCADEMODULE] = true,
    [MechUtil.Items.ERRORMODULE] = true,
    [MechUtil.Items.OLDDATA] = true,
    [MechUtil.Items.LOCKEDMODULE] = true,
    [MechUtil.Items.MIRRORMODULE] = true,
    [MechUtil.Items.PAPERMODULE] = true,
    [MechUtil.Items.OVERCLOCKEDMODULE] = true,
    [MechUtil.Items.TITANIUMMODULE] = true,
    [MechUtil.Items.DECREPITMODULE] = true,
    [MechUtil.Items.VAMPIRICMODULE] = true,
    [MechUtil.Items.FLOPPYDISK] = true,
}

MechUtil.BLANKMODULECAP = 3

MechUtil.ErrorModOptions = {
    MechUtil.Items.PAINMODULE,
    MechUtil.Items.ANGELICMODULE,
    MechUtil.Items.DEMONICMODULE,
    MechUtil.Items.IMPLOSIONMODULE,
    MechUtil.Items.DICEMODULE,
    MechUtil.Items.ARCADEMODULE,
    MechUtil.Items.OLDDATA,
    MechUtil.Items.LOCKEDMODULE,
    MechUtil.Items.MIRRORMODULE,
    MechUtil.Items.PAPERMODULE,
    MechUtil.Items.OVERCLOCKEDMODULE,
    MechUtil.Items.TITANIUMMODULE,
    MechUtil.Items.DECREPITMODULE,
    MechUtil.Items.VAMPIRICMODULE,
}

--Costumes--
MechUtil.Costumes = {
    ATTENAE = Isaac.GetItemIdByName("MechAttenae"),
    COCKPIT = Isaac.GetCostumeIdByPath("gfx/characters/mechasaac_cockpit.anm2"),
    MINIBONEHEAD = Isaac.GetCostumeIdByPath("gfx/characters/mechasaac_minisaac_boneHead.anm2"),
    MINIHEADOFFSET = Isaac.GetItemIdByName("MinisaacBody"),
}

--EntityTypes--
MechUtil.EntityTypes = {
    DECREPIT_MECH = Isaac.GetEntityTypeByName("Decrepit Mech"),
    MECHA_RUBBLE = Isaac.GetEntityTypeByName("Mecha Rubble"),
    MECHA_MISSILE = Isaac.GetEntityTypeByName("Mecha Missile"),
    MECHA_HARPOON = Isaac.GetEntityTypeByName("Mecha Harpoon"),
    MEDICAL_HARPOON = Isaac.GetEntityTypeByName("Medical Harpoon"),
    STRATAGEM_BALL = Isaac.GetEntityTypeByName("Stratagem Ball"),
    STRATAGEM_MISSILE = Isaac.GetEntityTypeByName("Stratagem Missile"),
    STRATAGEM_SENTRY = Isaac.GetEntityTypeByName("Stratagem Sentry"),
    SENTRY_TEAR = Isaac.GetEntityTypeByName("Sentry Tear"),
}

--EntityVariants--
MechUtil.EntityVariants = {
    MECHA_RUBBLE = Isaac.GetEntityVariantByName("Mecha Rubble"),
    MECHA_MISSILE = Isaac.GetEntityVariantByName("Mecha Missile"),
    MECHA_HARPOON = Isaac.GetEntityVariantByName("Mecha Harpoon"),
    MEDICAL_HARPOON = Isaac.GetEntityVariantByName("Medical Harpoon"),
    STRATAGEM_BALL = Isaac.GetEntityVariantByName("Stratagem Ball"),
    STRATAGEM_MISSILE = Isaac.GetEntityVariantByName("Stratagem Missile"),
}

--EffectVariants--
MechUtil.EffectVariants = {
    MECHA_MISSILE_GTRAIL = Isaac.GetEntityVariantByName("Mecha Missile Glitched Trail Particle"),
    MECHA_MISSILE_GEXP = Isaac.GetEntityVariantByName("Mecha Missile Glitched Explosion"),
    STRATAGEM_LID = Isaac.GetEntityVariantByName("Stratagem Lid"),
    STRATAGEM_RESUPPLY = Isaac.GetEntityVariantByName("Stratagem Resupply"),
    EAT_SUPPLY = Isaac.GetEntityVariantByName("EAT Supply"),
    RECRUIT_SUPPLY = Isaac.GetEntityVariantByName("Recruit Supply"),
    VOID_PIP = Isaac.GetEntityVariantByName("Void Pip"),
    MINI_SWING = Isaac.GetEntityVariantByName("Mini Swing"),
    MINI_CHAIN = Isaac.GetEntityVariantByName("Mini Forgotten Chain"),
    MINI_DISAPPEAR = Isaac.GetEntityVariantByName("Mini Forgotten Disappear"),
    LETHAL_DOOR = Isaac.GetEntityVariantByName("Lethal Door"),
    BELL_DINGER = Isaac.GetEntityVariantByName("Bell Dinger"),
    DIM_RIFT = Isaac.GetEntityVariantByName("Dim Rift Effect"),
    DIMESNIONAL_RIFT = Isaac.GetEntityVariantByName("Dimensional Rift Effect"),
    SNOWDROP = Isaac.GetEntityVariantByName("Snow Drop Effect"),
    CLIMATELIGHTNING = Isaac.GetEntityVariantByName("Climate Change Lightning"),
    BREACHBOMBPLANTED = Isaac.GetEntityVariantByName("Breach Bomb Planted"),
    BREACHEXPLOSION = Isaac.GetEntityVariantByName("Breach Explosion"),
    MODNOTIF = Isaac.GetEntityVariantByName("Module Notif Effect"),
    BULLETCASING = Isaac.GetEntityVariantByName("Bullet Casing (Mechasaac)"),
    MECHA_CHAINSAW = Isaac.GetEntityVariantByName("Mecha Chainsaw"),
    IMPLOSION_BLACK_HOLE = Isaac.GetEntityVariantByName("Implosion Module Black Hole"),
    LETHAL_DROPSHIP = Isaac.GetEntityVariantByName("Lethal Dropship"),
}

MechUtil.EntitySubTypes = {
    MECHA_HARPOON_CHAIN = 565
}

MechUtil.BombVariants = {
    MECHA_MISSILE = Isaac.GetEntityVariantByName("Mecha Missile"),
    EAT_MISSILE = Isaac.GetEntityVariantByName("EAT Missile"),
    EXPLOSIVECELL = Isaac.GetEntityVariantByName("Explosive Cell Bomb"),
}

MechUtil.PickupVariants = {
    MECHA_RUBBLE = Isaac.GetEntityVariantByName("Mecha Rubble"),
    STRATAGEM_RESUPPLY_CHEST = Isaac.GetEntityVariantByName("Stratagem Resupply Chest"),
    EAT_SUPPLY_CHEST = Isaac.GetEntityVariantByName("EAT Supply Chest"),
    EAT_17 = Isaac.GetEntityVariantByName("EAT-17"),
    LETHAL_DROPSHIP_CHEST = Isaac.GetEntityVariantByName("Lethal Dropship Chest"),
}

MechUtil.CardSubTypes = {
    EAT_17 = Isaac.GetCardIdByName("EAT-17"),
    EXAT_17 = Isaac.GetCardIdByName("ExAT-17"),
}

--For unique pickup sound
MechUtil.CardObjects = {
    EAT_17 = Isaac.GetCardIdByName("EAT-17"),
    EXAT_17 = Isaac.GetCardIdByName("ExAT-17"),
}

--FamiliarVariants--
MechUtil.FamiliarVariants = {
    MECHA_DRONE = Isaac.GetEntityVariantByName("Mecha Support Drone"),
    MECHA_DEFENSE_DRONE = Isaac.GetEntityVariantByName("Mecha Defense Drone"),
    MECHA_RUBBLE = Isaac.GetEntityVariantByName("Mecha Rubble"),
    MEDIA_PLAYER = Isaac.GetEntityVariantByName("DVD Logo Familiar"),
    STRATAGEM_SENTRY = Isaac.GetEntityVariantByName("Stratagem Sentry"),
    CUSTOM_MINISAAC = Isaac.GetEntityVariantByName("Minisaac (MechasaacCustom)"),
    CUSTOM_MINISAAC_DEADBIRD = Isaac.GetEntityVariantByName("Minisaac (MechasaacCustom) - Dead Bird"),
    CUSTOM_MINISAAC_INCUBUS = Isaac.GetEntityVariantByName("Minisaac (MechasaacCustom) - Incubus"),
    MEDICAL_DRONE = Isaac.GetEntityVariantByName("Medical Drone"),
}

MechUtil.TearVariants = {
    SENTRY_TEAR = Isaac.GetEntityVariantByName("Sentry Tear"),
}

MechUtil.StratagemBallSubtypes = {
    ORBITAL = 1,
    EAT = 2,
    SENTRY = 3,
    REINFORCE = 4,
    RESUPPLY = 5
}

MechUtil.CustomMinisaacSubTypes = {
    HELLDIVER = 1,
    ISAAC = 2,
    MAGGIE = 3,
    CAIN = 4,
    JUDAS = 5,
    BLUEBABY = 6,
    EVE = 7,
    SAMSON = 8,
    AZAZEL = 9,
    LAZARUS = 10,
    EDEN = 11,
    LOST = 12,
    LILITH = 13,
    GREED = 14,
    APOLLYON = 15,
    FORGOTTEN = 16,
    FORGOTTENSOUL = 17,
    BETHANY = 18,
    JACOB = 19,
    ESAU = 20,
}

MechUtil.SupportDroneTypes = {
    NORMAL = 0,
    MIRROR = 1
}

MechUtil.DefenseDroneTypes = {
    WEAK = 0,
    NORMAL = 1,
    STRONG = 2,
    DRONE = 10,
    DRONESTRONG = 11
}

MechUtil.DefenseDroneOrbits = {
    NONE = -1,
    DRONE = 7,
    PLAYER = 6,
    DECREPIT = 8,
}

MechUtil.ModNotifTypes = {
    FLOPPY = 0,
    ERROR = 1,
    TELE  = 2,
}

MechUtil.LethalDropshipTypes = {
    FALLING = 0,
    DEPARTING = 1,
}

MechUtil.CustomMiniEdenHairPrefix = "gfx/mechasaac_familiars/customMinisaac/EdenHair/minisaacEdenHair_"
MechUtil.CustomMiniEdenHairCount = 40

MechUtil.MechLaserCustomTags = {
    ANGELIC = "angelic",
    DEMONIC = "demonic",
    DEMONICBIG = "demonic2",
    DOGMA = "dogma",
    DOGMABIG = "dogma2",
}

MechUtil.MechMissileCustomTags = {
    GLITCH = "glitch",
    IMPLOSION = "implosion",
}

--SFX--
MechUtil.SFX = {
    DISCORDPING = Isaac.GetSoundIdByName("discord_ping"),
    WARNBEEP = Isaac.GetSoundIdByName("mech_warn_beep"),
    WARNDING = Isaac.GetSoundIdByName("mech_warn_ding"),
    ARCADEBEEP = Isaac.GetSoundIdByName("mech_arcade_beep"),
    USEPIP = Isaac.GetSoundIdByName("mech_use_pip"),
    MINIJUMP = Isaac.GetSoundIdByName("mech_mini_jump"),
    MINILAND = Isaac.GetSoundIdByName("mech_mini_land"),
    INSCRYPTGLITCH = Isaac.GetSoundIdByName("mech_inscrypt_glitch"),
    INSCRYPTGLITCHFIRE = Isaac.GetSoundIdByName("mech_inscrypt_glitch_fire"),
    GUNLOAD = Isaac.GetSoundIdByName("mech_gun_load"),
    BELLDING = Isaac.GetSoundIdByName("mech_bell_ding"),
    WINDLOOP = Isaac.GetSoundIdByName("mech_snow_loop"),
    WINDFREEZE = Isaac.GetSoundIdByName("mech_snow_freeze"),
    RAINLOOP = Isaac.GetSoundIdByName("mech_rain_loop"),
    LIGHTNING = Isaac.GetSoundIdByName("mech_lightning_strike"),
    LETHALROAR = Isaac.GetSoundIdByName("lethal_roar"),
    LETHALREWARD = Isaac.GetSoundIdByName("lethal_reward"),
    LETHALMIC = Isaac.GetSoundIdByName("lethal_mic"),
    MECHSAW = Isaac.GetSoundIdByName("mech_saw"),
    MECHSAWEND = Isaac.GetSoundIdByName("mech_saw_end"),
    LETHALDROPSHIP = Isaac.GetSoundIdByName("lethal_dropship"),
    LETHALTHRUSTER = Isaac.GetSoundIdByName("lethal_thruster"),
}

--anm2Paths--
MechUtil.AnmPaths = {
    MECHA = "gfx/characters/character_mechasaac.anm2",
    MINISAAC = "gfx/characters/character_minisaac.anm2",
    MECHA_MISSILE = "gfx/mechasaac_items/pick ups/bombs/mechaMissile.anm2",
    MECHA_MISSILEBASE = "gfx/mechasaac_items/pick ups/bombs/mechaMissile",
    MECHA_HARPOONBASE = "gfx/mechasaac_projectiles/mechaHarpoon/mechaHarpoon",
    MECHA_HARPOONROPEBASE = "gfx/mechasaac_projectiles/mechaHarpoon/mechaHarpoonRope",
    MECHA_CHAINSAWBASE = "gfx/mechasaac_effects/mechaChainsaw/mechaChainsaw",
    MECHA_DRONE_EYE = "gfx/mechasaac_familiars/mechaDrone/mechaSupportDroneEye.anm2",
    MECHA_DRONEBASE = "gfx/mechasaac_familiars/mechaDrone/mechaSupportDrone",
    MECHA_DEFENSE_DRONE_EYE = "gfx/mechaDefenseDroneEye.anm2",
    MECHA_DRONE_EYEBASE = "gfx/mechasaac_familiars/mechaDrone/mechaSupportDroneEye",
    MECHA_DEFENSE_DRONEBASE = "gfx/mechasaac_familiars/MechaDefenseDrone/mechaDefenseDrone",
    MECHA_DEFENSE_DRONE_EYEBASE = "gfx/mechasaac_familiars/MechaDefenseDrone/mechaDefenseDroneEye",
    STATICLASER = "gfx/mechasaac_effects/mechaStaticLaser.anm2",
    STATICLASERLARGE = "gfx/mechasaac_effects/mechaStaticLaserLarge.anm2",
    STRATAGEMBALL = "gfx/mechasaac_effects/StratagemBall/stratagem ball.anm2",
    SOULBATTERYCONTAINER = "gfx/mechasaac_ui/mechasaac_soulBatteryContainer.anm2",
    SOULBATTERYCONTAINERCHARGE = "gfx/mechasaac_ui/mechasaac_soulBatteryContainerCharge.anm2",
    SOULBATTERYPIPS = "gfx/mechasaac_ui/mechasaac_soulBatteryPips.anm2",
    STRATAGEMLASER = "gfx/mechasaac_effects/stratagemLaser.anm2",
    STRATAGEMRESUPPLYCHEST = "gfx/mechasaac_effects/stratagemResupply_chest.anm2",
    CUSTOM_MINISAAC_DEADBIRD = "gfx/mechasaac_familiars/customMinisaac/minisaac_deadbird.anm2",
    CUSTOM_MINISAAC_INCUBUS = "gfx/mechasaac_familiars/customMinisaac/minisaac_incubus.anm2",
    CUSTOM_MINISAAC_HELLDIVER = "gfx/mechasaac_familiars/customMinisaac/minisaacHelldiver.anm2",
    CUSTOM_MINISAAC_ISAAC = "gfx/mechasaac_familiars/customMinisaac/minisaacIsaac.anm2",
    CUSTOM_MINISAAC_MAGGIE = "gfx/mechasaac_familiars/customMinisaac/minisaacMaggie.anm2",
    CUSTOM_MINISAAC_CAIN = "gfx/mechasaac_familiars/customMinisaac/minisaacCain.anm2",
    CUSTOM_MINISAAC_JUDAS = "gfx/mechasaac_familiars/customMinisaac/minisaacJudas.anm2",
    CUSTOM_MINISAAC_BLUEBABY = "gfx/mechasaac_familiars/customMinisaac/minisaacBlueBaby.anm2",
    CUSTOM_MINISAAC_EVE = "gfx/mechasaac_familiars/customMinisaac/minisaacEve.anm2",
    CUSTOM_MINISAAC_SAMSON = "gfx/mechasaac_familiars/customMinisaac/minisaacSamson.anm2",
    CUSTOM_MINISAAC_AZAZEL = "gfx/mechasaac_familiars/customMinisaac/minisaacAzazel.anm2",
    CUSTOM_MINISAAC_LAZARUS = "gfx/mechasaac_familiars/customMinisaac/minisaacLazarus.anm2",
    CUSTOM_MINISAAC_EDEN = "gfx/mechasaac_familiars/customMinisaac/minisaacEden.anm2",
    CUSTOM_MINISAAC_LOST = "gfx/mechasaac_familiars/customMinisaac/minisaacLost.anm2",
    CUSTOM_MINISAAC_LILITH = "gfx/mechasaac_familiars/customMinisaac/minisaacLilith.anm2",
    CUSTOM_MINISAAC_GREED = "gfx/mechasaac_familiars/customMinisaac/minisaacGreed.anm2",
    CUSTOM_MINISAAC_APOLLYON = "gfx/mechasaac_familiars/customMinisaac/minisaacApollyon.anm2",
    CUSTOM_MINISAAC_FORGOTTEN = "gfx/mechasaac_familiars/customMinisaac/minisaacForgotten.anm2",
    CUSTOM_MINISAAC_FORGOTTENSOUL = "gfx/mechasaac_familiars/customMinisaac/minisaacForgottenSoul.anm2",
    CUSTOM_MINISAAC_FORGOTTEN_CHAIN = "gfx/mechasaac_familiars/customMinisaac/miniForgottenChain.anm2",
    CUSTOM_MINISAAC_BETHANY = "gfx/mechasaac_familiars/customMinisaac/minisaacBethany.anm2",
    CUSTOM_MINISAAC_JACOB = "gfx/mechasaac_familiars/customMinisaac/minisaacJacob.anm2",
    CUSTOM_MINISAAC_ESAU = "gfx/mechasaac_familiars/customMinisaac/minisaacEsau.anm2",
    MEDICAL_DRONE_EYE = "gfx/mechasaac_familiars/healingDroneEye.anm2",
    MEDICAL_HARPOONROPE = "gfx/mechasaac_projectiles/medicalHarpoonRope.anm2",
    MEDICAL_HARPOONROPE_HEAL = "gfx/mechasaac_projectiles/medicalHarpoonRopeHealing.anm2",
    DRONE_RETICLE = "gfx/mechasaac_familiars/mechaDrone/mechaSupportDroneReticle.anm2",
}

--PngPaths--
MechUtil.ImagePaths = {
    MECHASPRITEBASE = "gfx/characters/costumes/character_mechasaac",
    MINISPRITEBASE = "gfx/characters/costumes/character_minisaac",
    MECHACHAINSAWBASE = "gfx/mechasaac_effects/mechaChainsaw/mecha_chainsaw",
    DRONELASER = "gfx/mechasaac_effects/mechaDroneSlowLaser.png",
    DRONELASERIMPACT = "gfx/mechasaac_effects/mechaDroneSlowLaserImpact.png",
    STATICLASER = "gfx/mechasaac_effects/mechaStaticLaser.png",
    STATICLASERLARGE = "gfx/mechasaac_effects/mechaStaticBigLaser.png",
    MECHALOCALGHOST = "gfx/mechasaac_extra/mechaCoopGhost.png",
    MECHALOCALGHOSTMINI = "gfx/mechasaac_extra/mechaCoopGhost_Mini.png",
    MECHRUBBLEGIBS = "gfx/mechasaac_effects/mechRubbleGibs.png",
    STRATAGEMSPHERE = "gfx/mechasaac_items/collectibles/Stratagem Sphere.png",
    STRATAGEMSPHERERED = "gfx/mechasaac_items/collectibles/Stratagem Sphere Red.png",
    STRATAGEMSPHEREBLUE = "gfx/mechasaac_items/collectibles/Stratagem Sphere Blue.png",
    STRATAGEMSPHEREGREEN = "gfx/mechasaac_items/collectibles/Stratagem Sphere Green.png",
    STRATAGEMSPHEREYELLOW = "gfx/mechasaac_items/collectibles/Stratagem Sphere Yellow.png",
    STRATAGEMBALL = "gfx/mechasaac_effects/StratagemBall/stratagemball.png",
    STRATAGEMBALLRED = "gfx/mechasaac_effects/StratagemBall/stratagemball red.png",
    STRATAGEMBALLBLUE = "gfx/mechasaac_effects/StratagemBall/stratagemball blue.png",
    STRATAGEMBALLGREEN = "gfx/mechasaac_effects/StratagemBall/stratagemball green.png",
    STRATAGEMBALLYELLOW = "gfx/mechasaac_effects/StratagemBall/stratagemball yellow.png",
    CALLMECH = "gfx/mechasaac_items/collectibles/Call Mech.png",
    POWERCORE = "gfx/mechasaac_items/collectibles/power_core.png",
    SENTRYTEAR = "gfx/sentry_tears.png",
    EAT_17_ITEM = "gfx/mechasaac_items/collectibles/EAT-17.png",
    EATGIB = "gfx/mechasaac_effects/EatGib.png",
    DEFENSEDRONEINTERVENTION = "gfx/mechasaac_effects/defensedrone_intervention.png",
    MISSILEIMPLOSIONSKIN = "gfx/mechasaac_items/pick ups/bombs/costumes/mecha_missile_implosion.png",
    MISSILEIMPLOSIONSKIN_EXHAUST = "gfx/mechasaac_items/pick ups/bombs/costumes/mecha_missile_exhaust_implosion.png"
}

--ShaderPaths--
MechUtil.ShaderPaths = {
    DIMRIFT = "gfx/mechasaac_shaders/coloroffset_rift"
}

MechUtil.WhiteList = {}
MechUtil.BlackList = {}

--For morphing into batteries
MechUtil.BlackList.BATTERY = {}
MechUtil.WhiteList.BATTERY = {}

--Should be health related things
MechUtil.WhiteList.DURABILITYMODULE = {
    [CollectibleType.COLLECTIBLE_MARROW] = true,
}

MechUtil.BlackList.DURABILITYMODULE = {}

--Should be bomb related items
MechUtil.WhiteList.MISSILEMODULE = {
    [CollectibleType.COLLECTIBLE_BOGO_BOMBS] = true,
    [CollectibleType.COLLECTIBLE_BOMB_BAG] = true,
    [CollectibleType.COLLECTIBLE_DR_FETUS] = true,
    [CollectibleType.COLLECTIBLE_EPIC_FETUS] = true,
    [CollectibleType.COLLECTIBLE_MATCH_BOOK] = true,


    [MechUtil.Items.ATGMISSILES] = true,
}

MechUtil.BlackList.MISSILEMODULE = {}

--Should be metal/sharp things or double-tap items
MechUtil.WhiteList.HARPOONMODULE = {
    [CollectibleType.COLLECTIBLE_CAT_O_NINE_TAILS] = true,
    [CollectibleType.COLLECTIBLE_CUPIDS_ARROW] = true,
    [CollectibleType.COLLECTIBLE_DEATHS_TOUCH] = true,
    [CollectibleType.COLLECTIBLE_IRON_BAR] = true,
    [CollectibleType.COLLECTIBLE_LATCH_KEY] = true,
    [CollectibleType.COLLECTIBLE_SAFETY_PIN] = true,
    [CollectibleType.COLLECTIBLE_SAGITTARIUS] = true,
    [CollectibleType.COLLECTIBLE_SAMSONS_CHAINS] = true,
    [CollectibleType.COLLECTIBLE_SCREW] = true,
    [CollectibleType.COLLECTIBLE_SHARP_PLUG] = true,
    [CollectibleType.COLLECTIBLE_WIRE_COAT_HANGER] = true,
    [CollectibleType.COLLECTIBLE_8_INCH_NAILS] = true,
    [CollectibleType.COLLECTIBLE_SPEAR_OF_DESTINY] = true,
    [CollectibleType.COLLECTIBLE_APPLE] = true,
    [CollectibleType.COLLECTIBLE_BACKSTABBER] = true,
    [CollectibleType.COLLECTIBLE_DOG_TOOTH] = true,
    [CollectibleType.COLLECTIBLE_LEAD_PENCIL] = true,
    [CollectibleType.COLLECTIBLE_MOMS_RAZOR] = true,
    [CollectibleType.COLLECTIBLE_SHARD_OF_GLASS] = true,
    [CollectibleType.COLLECTIBLE_STAPLER] = true,

    --Double Tap
    [CollectibleType.COLLECTIBLE_DIVINE_INTERVENTION] = true,
    [CollectibleType.COLLECTIBLE_MARS] = true,
    [CollectibleType.COLLECTIBLE_HEMOPTYSIS] = true,
    [MechUtil.Items.WARPCAP] = true,

    --Picks up stuff
    [CollectibleType.COLLECTIBLE_JAW_BONE] = true,
}

MechUtil.BlackList.HARPOONMODULE = {}

--Should be wealth/greed related items
MechUtil.WhiteList.GREEDMODULE = {
    [CollectibleType.COLLECTIBLE_BOX] = true,
    [CollectibleType.COLLECTIBLE_MOMS_COIN_PURSE] = true,
    [CollectibleType.COLLECTIBLE_HUMBLEING_BUNDLE] = true,
    [CollectibleType.COLLECTIBLE_LUCKY_FOOT] = true,
    [CollectibleType.COLLECTIBLE_MIDAS_TOUCH] = true,
    [CollectibleType.COLLECTIBLE_MONEY_EQUALS_POWER] = true,
    [CollectibleType.COLLECTIBLE_PAGEANT_BOY] = true,
    [CollectibleType.COLLECTIBLE_PIGGY_BANK] = true,
    [CollectibleType.COLLECTIBLE_SACK_OF_PENNIES] = true,
    [CollectibleType.COLLECTIBLE_STEAM_SALE] = true,
    [CollectibleType.COLLECTIBLE_DEEP_POCKETS] = true,
    [CollectibleType.COLLECTIBLE_HEAD_OF_THE_KEEPER] = true,
    [CollectibleType.COLLECTIBLE_RESTOCK] = true,
    [CollectibleType.COLLECTIBLE_SACK_HEAD] = true,
    [CollectibleType.COLLECTIBLE_DADS_LOST_COIN] = true,
    [CollectibleType.COLLECTIBLE_EYE_OF_GREED] = true,
    [CollectibleType.COLLECTIBLE_GREEDS_GULLET] = true,
    [CollectibleType.COLLECTIBLE_SACK_OF_SACKS] = true,
    [CollectibleType.COLLECTIBLE_STRAW_MAN] = true,
    [CollectibleType.COLLECTIBLE_FANNY_PACK] = true,
    [CollectibleType.COLLECTIBLE_KEEPERS_SACK] = true,
    [CollectibleType.COLLECTIBLE_KEEPERS_KIN] = true,
    [CollectibleType.COLLECTIBLE_MEMBER_CARD] = true,

    [MechUtil.Items.WORKSUIT] = true,
}

MechUtil.BlackList.GREEDMODULE = {}

--Should be on damaged on on contact related items, or kamikaze thingies
MechUtil.WhiteList.CHAINSAWMODULE = {
    --On damaged
    [CollectibleType.COLLECTIBLE_ANEMIC] = true,
    [CollectibleType.COLLECTIBLE_BEST_BUD] = true,
    [CollectibleType.COLLECTIBLE_BLOODY_LUST] = true,
    [CollectibleType.COLLECTIBLE_DEAD_BIRD] = true,
    [CollectibleType.COLLECTIBLE_FANNY_PACK] = true,
    [CollectibleType.COLLECTIBLE_GIMPY] = true,
    [CollectibleType.COLLECTIBLE_HABIT] = true,
    [CollectibleType.COLLECTIBLE_INFESTATION] = true,
    [CollectibleType.COLLECTIBLE_MISSING_PAGE_2] = true,
    [CollectibleType.COLLECTIBLE_OLD_BANDAGE] = true,
    [CollectibleType.COLLECTIBLE_PIGGY_BANK] = true,
    [CollectibleType.COLLECTIBLE_SPIDERBABY] = true,
    [CollectibleType.COLLECTIBLE_BLACK_BEAN] = true,
    [CollectibleType.COLLECTIBLE_CURSE_OF_THE_TOWER] = true,
    [CollectibleType.COLLECTIBLE_MILK] = true,
    [CollectibleType.COLLECTIBLE_HALLOWED_GROUND] = true,
    [CollectibleType.COLLECTIBLE_LEPROSY] = true,
    [CollectibleType.COLLECTIBLE_MARBLES] = true,
    [CollectibleType.COLLECTIBLE_MYSTERY_EGG] = true,
    [CollectibleType.COLLECTIBLE_SHARD_OF_GLASS] = true,
    [CollectibleType.COLLECTIBLE_VARICOSE_VEINS] = true,
    [CollectibleType.COLLECTIBLE_ASTRAL_PROJECTION] = true,
    [CollectibleType.COLLECTIBLE_BIRD_CAGE] = true,
    [CollectibleType.COLLECTIBLE_BLOODY_GUST] = true,
    [CollectibleType.COLLECTIBLE_CRACKED_ORB] = true,
    [CollectibleType.COLLECTIBLE_GIANT_CELL] = true,
    [CollectibleType.COLLECTIBLE_HYPERCOAGULATION] = true,
    [CollectibleType.COLLECTIBLE_IT_HURTS] = true,
    [CollectibleType.COLLECTIBLE_SALVATION] = true,
    [CollectibleType.COLLECTIBLE_VENGEFUL_SPIRIT] = true,
    [CollectibleType.COLLECTIBLE_CELTIC_CROSS] = true,
    [CollectibleType.COLLECTIBLE_VIRGO] = true,
    [CollectibleType.COLLECTIBLE_CAMBION_CONCEPTION] = true,
    [CollectibleType.COLLECTIBLE_IMMACULATE_CONCEPTION] = true,
    [CollectibleType.COLLECTIBLE_CANCER] = true,
    [CollectibleType.COLLECTIBLE_SALVATION] = true,
    [CollectibleType.COLLECTIBLE_BOZO] = true,

    --On contact
    [CollectibleType.COLLECTIBLE_VIRUS] = true,
    [CollectibleType.COLLECTIBLE_SERPENTS_KISS] = true,
    [CollectibleType.COLLECTIBLE_MOMS_HEELS] = true,
    [CollectibleType.COLLECTIBLE_MIDAS_TOUCH] = true,
    [CollectibleType.COLLECTIBLE_E_COLI] = true,
    [CollectibleType.COLLECTIBLE_TOOTH_AND_NAIL] = true,
    [CollectibleType.COLLECTIBLE_ISAACS_HEART] = true,
    [CollectibleType.COLLECTIBLE_LITTLE_HORN] = true,
    [CollectibleType.COLLECTIBLE_ARIES] = true,
    [CollectibleType.COLLECTIBLE_TAURUS] = true,

    --Melee-Related
    [CollectibleType.COLLECTIBLE_SPIRIT_SWORD] = true,
    [CollectibleType.COLLECTIBLE_POINTY_RIB] = true,
    [CollectibleType.COLLECTIBLE_TRINITY_SHIELD] = true,
    [CollectibleType.COLLECTIBLE_SPEAR_OF_DESTINY] = true,
    [CollectibleType.COLLECTIBLE_PROPTOSIS] = true,
    [CollectibleType.COLLECTIBLE_MOMS_KNIFE] = true,
    [CollectibleType.COLLECTIBLE_SACRIFICIAL_DAGGER] = true,
}

MechUtil.BlackList.CHAINSAWMODULE = {}

MechUtil.WhiteList.DRONEMODULE = {
    [CollectibleType.COLLECTIBLE_BFFS] = true,
    [CollectibleType.COLLECTIBLE_HIVE_MIND] = true,

    [MechUtil.Items.CHARACTERSHEET] = true,
}

MechUtil.BlackList.DRONEMODULE = {}

MechUtil.WhiteList.LASERMODULE = {}

MechUtil.BlackList.LASERMODULE = {}

MechUtil.WhiteList.DEFENSEMODULE = {
    [CollectibleType.COLLECTIBLE_BOZO] = true,
    [CollectibleType.COLLECTIBLE_CANCER] = true,

    [CollectibleType.COLLECTIBLE_1UP] = true,
    [CollectibleType.COLLECTIBLE_DEAD_CAT] = true,
}

MechUtil.BlackList.DEFENSEMODULE = {}

MechUtil.EPSILON = .001
MechUtil.RECOMMENDED_SHIFT_IDX = 35
MechUtil.GRID_TILE_SIZE = 40
MechUtil.HARPOON_CD = 30
MechUtil.SHOTSPEEDVELMULT = 7.5

MechUtil.Callbacks = {}
MechUtil.Callbacks.POST_CALL_MECH = {}
MechUtil.Callbacks.POST_MECH_DOUBLETAP = {}
MechUtil.Callbacks.POST_MECH_LASER = {}
MechUtil.Callbacks.POST_MECH_MISSILE = {}
MechUtil.Callbacks.POST_MECH_HARPOON = {}
MechUtil.Callbacks.POST_MECH_SELF_DESTRUCT = {}

--Stolen from FF
MechUtil.GuppyEyeOffsets = {
    [1] = { Vector(0, 4) },
    [2] = { Vector(8, 4), Vector(-8, 4) },
    [3] = { Vector(0, 8), Vector(-12, 0), Vector(12, 0) },
    [4] = { Vector(0, 12), Vector(-12, 6), Vector(12, 6), Vector(0, 0) },
    [5] = { Vector(0, 16), Vector(-9, 9), Vector(9, 9), Vector(-6, 0), Vector(6, 0) },
    [6] = { Vector(-6, 16), Vector(6, 16), Vector(-9, 8), Vector(9, 8), Vector(-6, 0), Vector(6, 0) },
    [7] = { Vector(-6, 16), Vector(6, 16), Vector(-12, 8), Vector(0, 8), Vector(12, 8), Vector(-6, 0), Vector(6, 0) },
    [8] = { Vector(0, 16), Vector(9, 14), Vector(-9, 14), Vector(12, 8), Vector(-12, 8), Vector(9, 2), Vector(-9, 2), Vector(0, 0) },
    [9] = { Vector(-12, 16), Vector(0, 16), Vector(12, 16), Vector(-12, 8), Vector(0, 8), Vector(12, 8), Vector(-12, 0), Vector(0, 0), Vector(12, 0) },
    [10] = { Vector(-8, 16), Vector(0, 16), Vector(8, 16), Vector(-12, 8), Vector(-4, 8), Vector(4, 8), Vector(12, 8), Vector(-8, 0), Vector(0, 0), Vector(8, 0), },
    [11] = { Vector(-12, 16), Vector(-4, 16), Vector(4, 16), Vector(12, 16), Vector(-8, 8), Vector(0, 8), Vector(8, 8), Vector(-12, 0), Vector(-4, 0), Vector(4, 0), Vector(12, 0) },
    [12] = { Vector(-12, 12), Vector(-4, 12), Vector(4, 12), Vector(12, 12), Vector(-12, 6), Vector(-4, 6), Vector(4, 6), Vector(12, 6), Vector(-12, 0), Vector(-4, 0), Vector(4, 0), Vector(12, 0) },
    [13] = { Vector(-6, 15), Vector(6, 15), Vector(-12, 10), Vector(-4, 10), Vector(4, 10), Vector(12, 10), Vector(-12, 5), Vector(-4, 5), Vector(4, 5), Vector(12, 5), Vector(-8, 0), Vector(0, 0), Vector(8, 0) },
    [14] = { Vector(-8, 15), Vector(0, 15), Vector(8, 15), Vector(-12, 10), Vector(-4, 10), Vector(4, 10), Vector(12, 10), Vector(-12, 5), Vector(-4, 5), Vector(4, 5), Vector(12, 5), Vector(-8, 0), Vector(0, 0), Vector(8, 0) },
    [15] = { Vector(-8, 15), Vector(0, 15), Vector(8, 15), Vector(-12, 10), Vector(-4, 10), Vector(4, 10), Vector(12, 10), Vector(-12, 5), Vector(-4, 5), Vector(4, 5), Vector(12, 5), Vector(-12, 0), Vector(-4, 0), Vector(4, 0), Vector(12, 0) },
    [16] = { Vector(-12, 15), Vector(-4, 15), Vector(4, 15), Vector(12, 15), Vector(-12, 10), Vector(-4, 10), Vector(4, 10), Vector(12, 10), Vector(-12, 5), Vector(-4, 5), Vector(4, 5), Vector(12, 5), Vector(-12, 0), Vector(-4, 0), Vector(4, 0), Vector(12, 0) },
}

MechUtil.SharpPlugDmgFlags =  (DamageFlag.DAMAGE_RED_HEARTS | DamageFlag.DAMAGE_INVINCIBLE | DamageFlag.DAMAGE_IV_BAG | DamageFlag.DAMAGE_NOKILL | DamageFlag.DAMAGE_ISSAC_HEART | DamageFlag.DAMAGE_NO_MODIFIERS)
MechUtil.DevilPickupFlags =  (DamageFlag.DAMAGE_SPIKES | DamageFlag.DAMAGE_INVINCIBLE | DamageFlag.DAMAGE_NO_PENALTIES)
MechUtil.MasoDoorFlags =  (DamageFlag.DAMAGE_SPIKES | DamageFlag.DAMAGE_INVINCIBLE | DamageFlag.DAMAGE_NO_PENALTIES | DamageFlag.DAMAGE_NO_MODIFIERS)


--Utility Functions--
MechUtil.Funcs = {}
MechUtil.CallBackFuncs = {}

function MechUtil.Funcs:GetSettingsVarName(setting, element)
    local varName = string.gsub(setting.Name, " ", "")
    if element then
        varName = "Mechasaac_" .. varName
    end
    return varName
end

function MechUtil.Funcs:GetSettingsVarValue(setting)
    local settingData = SaveManager.GetSettingsSave()
    if not settingData then
        return
    end

    local varName = MechUtil.Funcs:GetSettingsVarName(setting)

    if settingData[varName] == nil then
        settingData[varName] = setting.DefaultValue
    end

    return settingData[varName]
end

function MechUtil.Funcs:ModuleWhitelistItem(moduleType, itemID)
    if not itemID then
        return
    end

    local selectedList = nil

    if moduleType == MechUtil.Items.LASERMODULE then
        selectedList = MechUtil.WhiteList.LASERMODULE
    elseif moduleType == MechUtil.Items.DEFENSEMODULE then
        selectedList = MechUtil.WhiteList.DEFENSEMODULE
    elseif moduleType == MechUtil.Items.HARPOONMODULE then
        selectedList = MechUtil.WhiteList.HARPOONMODULE
    elseif moduleType == MechUtil.Items.MISSILEMODULE then
        selectedList = MechUtil.WhiteList.MISSILEMODULE
    elseif moduleType == MechUtil.Items.CHAINSAWMODULE then
        selectedList = MechUtil.WhiteList.CHAINSAWMODULE
    elseif moduleType == MechUtil.Items.DURABILITYMODULE then
        selectedList = MechUtil.WhiteList.DURABILITYMODULE
    elseif moduleType == MechUtil.Items.DRONEMODULE then
        selectedList = MechUtil.WhiteList.DRONEMODULE
    elseif moduleType == MechUtil.Items.GREEDMODULE then
        selectedList = MechUtil.WhiteList.GREEDMODULE
    elseif moduleType == "battery" then
        selectedList = MechUtil.WhiteList.BATTERY
    end

    if selectedList then
        selectedList[itemID] = true
    end
end

function MechUtil.Funcs:ModuleBlacklistItem(moduleType, itemID)
    if not itemID then
        return
    end

    local selectedList = nil

    if moduleType == MechUtil.Items.LASERMODULE then
        selectedList = MechUtil.BlackList.LASERMODULE
    elseif moduleType == MechUtil.Items.DEFENSEMODULE then
        selectedList = MechUtil.BlackList.DEFENSEMODULE
    elseif moduleType == MechUtil.Items.HARPOONMODULE then
        selectedList = MechUtil.BlackList.HARPOONMODULE
    elseif moduleType == MechUtil.Items.MISSILEMODULE then
        selectedList = MechUtil.BlackList.MISSILEMODULE
    elseif moduleType == MechUtil.Items.CHAINSAWMODULE then
        selectedList = MechUtil.BlackList.CHAINSAWMODULE
    elseif moduleType == MechUtil.Items.DURABILITYMODULE then
        selectedList = MechUtil.BlackList.DURABILITYMODULE
    elseif moduleType == MechUtil.Items.DRONEMODULE then
        selectedList = MechUtil.BlackList.DRONEMODULE
    elseif moduleType == MechUtil.Items.GREEDMODULE then
        selectedList = MechUtil.BlackList.GREEDMODULE
    elseif moduleType == "battery" then
        selectedList = MechUtil.BlackList.BATTERY
    end

    if selectedList then
        table.insert(selectedList, itemID, true)
    end
end

function MechUtil.Funcs:GetRunSaveData(player)
    if not SaveManager.IsLoaded() then
        return {}
    end
    if not player then
        player = Isaac.GetPlayer()
    end
    local runData = SaveManager.GetRunSave(player)
    if not runData then
        runData = {}
    end

    return runData
end

function MechUtil.Funcs:GetSkinColorName(skinColor)
    if skinColor == SkinColor.SKIN_PINK then
        return nil
    end

    if skinColor == SkinColor.SKIN_WHITE then
        return "white"
    end

    if skinColor == SkinColor.SKIN_BLACK then
        return "black"
    end

    if skinColor == SkinColor.SKIN_BLUE then
        return "blue"
    end

    if skinColor == SkinColor.SKIN_RED then
        return "red"
    end

    if skinColor == SkinColor.SKIN_GREEN then
        return "green"
    end

    if skinColor == SkinColor.SKIN_GREY then
        return "grey"
    end

    if skinColor == SkinColor.SKIN_SHADOW then
        return nil
    end
    return nil
end

function MechUtil.Funcs:GetPocketItem(player, slot)
    local card = player:GetCard(slot)
    local pill = player:GetPill(slot)
    if card ~= 0 then
        return { card, 'card' }
    elseif pill ~= 0 then
        return { pill, 'pill' }
    else
        return
    end
end

local mouseLastFrame = false
local mouseThisFrame = false
function MechUtil.Funcs:TappedShoot(controllerIndex)
    if controllerIndex == 0 and mouseThisFrame == true and mouseLastFrame == false then
        local playerList = MechUtil.Funcs:GetPlayerList()
        for i = 0, #playerList do
            local player = playerList[i]
            if player.ControllerIndex == 0 then
               local dirToPlayer = Input.GetMousePosition(true) - player.Position
                return MechUtil.Funcs:GetDirectionFromVector(dirToPlayer)
            end
        end
        return Direction.NO_DIRECTION
    end

    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTDOWN, controllerIndex) then
        return Direction.DOWN
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTLEFT, controllerIndex) then
        return Direction.LEFT
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTUP, controllerIndex) then
        return Direction.UP
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_SHOOTRIGHT, controllerIndex) then
        return Direction.RIGHT
    end
    return nil
end

function MechUtil.Funcs:TappedMove(controllerIndex)
    if Input.IsActionTriggered(ButtonAction.ACTION_DOWN, controllerIndex) then
        return Direction.DOWN
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_LEFT, controllerIndex) then
        return Direction.LEFT
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_UP, controllerIndex) then
        return Direction.UP
    end
    if Input.IsActionTriggered(ButtonAction.ACTION_RIGHT, controllerIndex) then
        return Direction.RIGHT
    end
    return nil
end

function MechUtil.Funcs:ReflectDirX(direction)
    if direction == Direction.LEFT then
        direction = Direction.RIGHT
    elseif direction == Direction.RIGHT then
        direction = Direction.LEFT
    end
    return direction
end

function MechUtil.Funcs:toBits(num, forcedBits)
    forcedBits = forcedBits or 0
    -- returns a table of bits, least significant first.
    local bits = {}
    while num > 0 do
        local rest = math.fmod(num, 2)
        bits[#bits + 1] = rest
        num = (num - rest) / 2
    end
    while #bits < forcedBits do
        bits[#bits + 1] = 0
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
    for k, v in pairs(t) do
        t2[k] = v
    end
    return t2
end

function MechUtil.Funcs.spairs(t, order)
    -- collect the keys
    local keys = {}
    for k in pairs(t) do keys[#keys + 1] = k end

    -- if order function given, sort by it by passing the table and keys a, b,
    -- otherwise just sort the keys
    if order then
        table.sort(keys, function(a, b) return order(t, a, b) end)
    else
        table.sort(keys)
    end

    -- return the iterator function
    local i = 0
    return function()
        i = i + 1
        if keys[i] then
            return keys[i], t[keys[i]]
        end
    end
end

function MechUtil.Funcs:GetBlackHearts(player)
    local black_count = 0
    local soul_hearts = player:GetSoulHearts()
    local black_mask = player:GetBlackHearts()

    for i = 1, soul_hearts do
        local bit = 2 ^ math.floor((i - 1) / 2)
        if black_mask | bit == black_mask then
            black_count = black_count + 1
        end
    end

    return black_count
end

function MechUtil.Funcs:GetPlayerID(player)
    local playerDataId = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION):GetSeed()
    return playerDataId
end

function MechUtil.Funcs:GetTearsPerSecond(maxFireDelay)
    return 30 / (maxFireDelay + 1)
end

function MechUtil.Funcs:GetPlayerList()
    local count = Game():GetNumPlayers()
    local playerList = {}
    for i = 0, count - 1 do
        playerList[i] = Isaac.GetPlayer(i)
    end
    return playerList
end

function MechUtil.Funcs:MechaCharPresent()
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if player:GetPlayerType() == MechUtil.Players.MECHA or player:GetPlayerType() == MechUtil.Players.MINISAAC then
            return true
        end
    end
    return false
end

function MechUtil.Funcs:GetPlayerFromSource(source)
    --check if entity is in some way related to player
    local player = nil
    if source.Entity == nil then
        return nil
    end

    if source.Type == EntityType.ENTITY_PLAYER then
        player = source.Entity:ToPlayer()
    elseif source.Entity.SpawnerEntity ~= nil and source.Entity.SpawnerEntity:ToPlayer() then
        player = source.Entity.SpawnerEntity:ToPlayer()
    elseif source.Entity:GetLastParent() ~= nil and source.Entity:GetLastParent():ToPlayer() then
        player = source.Entity:GetLastParent():ToPlayer()
    elseif source.Entity.SpawnerEntity ~= nil and source.Entity.SpawnerEntity:GetLastParent() ~= nil and source.Entity.SpawnerEntity:GetLastParent():ToPlayer() then
        player = source.Entity.SpawnerEntity:GetLastParent():ToPlayer()
    end

    return player
end

function MechUtil.Funcs:GetNearestPlayer(position)
    local playerList = MechUtil.Funcs:GetPlayerList()
    local minDist = nil
    local closePlayer = nil
    for i = 0, #playerList do
        local player = playerList[i]
        if not minDist then
            minDist = (player.Position - position):LengthSquared()
            closePlayer = player
        else
            local dist = (player.Position - position):LengthSquared()
            if dist < minDist then
                minDist = (player.Position - position):LengthSquared()
                closePlayer = player
            end
        end
    end
    return closePlayer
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

function MechUtil.Funcs:TabPressed()
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if Input.IsActionPressed(ButtonAction.ACTION_MAP, player.ControllerIndex) then
            return true
        end
    end
    return false
end

function MechUtil.Funcs:ShootActionPressed(player)
    local controller = player.ControllerIndex
    if not player.ControlsEnabled then
        return false
    end
    if Input.IsActionPressed(ButtonAction.ACTION_SHOOTDOWN, controller) or Input.IsActionPressed(ButtonAction.ACTION_SHOOTLEFT, controller) or Input.IsActionPressed(ButtonAction.ACTION_SHOOTRIGHT, controller) or Input.IsActionPressed(ButtonAction.ACTION_SHOOTUP, controller) then
        return true
    end
    if(controller == 0 and mouseThisFrame == true) then
        return true
    end
    return false
end

function MechUtil.Funcs:GetShootingDirection(player)
    local mark = player:GetMarkedTarget()
    if mark then
        return (mark.Position - player.Position):Normalized()
    end

    if player:GetAimDirection():LengthSquared() < MechUtil.EPSILON then
        return MechUtil.Funcs:DirectionToVector(player:GetHeadDirection())
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_MARKED)
        or player:HasCollectible(CollectibleType.COLLECTIBLE_ANALOG_STICK)
        or player:HasCollectible(CollectibleType.COLLECTIBLE_EYE_OF_THE_OCCULT)
        or player:HasCollectible(CollectibleType.COLLECTIBLE_LUDOVICO_TECHNIQUE)
        or player:HasWeaponType(WeaponType.WEAPON_LUDOVICO_TECHNIQUE)
    then
        return player:GetAimDirection()
    end
    return MechUtil.Funcs:GetAimBoundedVector(player:GetAimDirection())
end

function MechUtil.Funcs:GetAimBoundedVector(dirVector)
    local angle = dirVector:GetAngleDegrees()
    local directionVect
    --[[ F made this for analog stick only to find out it allows more than 8 directions
    if player:HasCollectible(CollectibleType.COLLECTIBLE_ANALOG_STICK) then
        if angle >= -157.5 and angle <= -112.5 then
            directionVect = Vector.FromAngle(-135) --Up-Left
        elseif angle >= -112.5 and angle <= -67.5 then
            directionVect = Vector.FromAngle(-90) --Up
        elseif angle >= -67.5 and angle <= -22.5 then
            directionVect = Vector.FromAngle(-45) --Up-Right
        elseif angle >= -22.5 and angle <= 22.5 then
            directionVect = Vector.FromAngle(0) --Right
        elseif angle >= 22.5 and angle <= 67.5 then
            directionVect = Vector.FromAngle(45) --Down-Right
        elseif angle >= 67.5 and angle <=112.5 then
            directionVect = Vector.FromAngle(90) --Down
        elseif angle >= 112.5 and angle <= 157.5 then
            directionVect = Vector.FromAngle(135) --Down-Left
        elseif angle >= 157.5 or angle <= -157.5 then
            directionVect = Vector.FromAngle(180) --Left
        end
    else]]

    if angle >= -135 and angle <= -45 then
        directionVect = Vector(0, -1) --Up
    elseif angle > -45 and angle < 45 then
        directionVect = Vector(1, 0)  --Right
    elseif angle >= 45 and angle <= 135 then
        directionVect = Vector(0, 1)  --Down
    else
        directionVect = Vector(-1, 0) --Left
    end
    return directionVect
end

function MechUtil.Funcs:GetDirectionFromVector(dirVector)
    local angle = dirVector:GetAngleDegrees()

    if angle >= -135 and angle <= -45 then
        return Direction.UP
    elseif angle > -45 and angle < 45 then
        return Direction.RIGHT
    elseif angle >= 45 and angle <= 135 then
        return Direction.DOWN
    else
        return Direction.LEFT
    end
end

function MechUtil.Funcs:DirectionToVector(direction)
    if direction == Direction.RIGHT then
        return Vector(1, 0)
    elseif direction == Direction.LEFT then
        return Vector(-1, 0)
    elseif direction == Direction.DOWN then
        return Vector(0, 1)
    elseif direction == Direction.UP then
        return Vector(0, -1)
    end
    return Vector.Zero
end

function MechUtil.Funcs:GetAllGridEntities(room)
    local retList = {}
    for i = 0, room:GetGridSize() - 1 do
        local gridEnt = room:GetGridEntity(i)
        if gridEnt then
            retList[#retList + 1] = gridEnt
        end
    end

    return retList
end

--hook em longhorns
function MechUtil.Funcs:IsHarpoonablePickup(pickup)
    if pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE or pickup.Variant == PickupVariant.PICKUP_BIGCHEST or pickup.Variant == PickupVariant.PICKUP_BED or pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE or pickup.Variant == PickupVariant.PICKUP_SHOPITEM or pickup.Variant == PickupVariant.PICKUP_TROPHY or pickup.Variant == MechUtil.EntityVariants.MECHA_RUBBLE then
        return false
    end


    return true
end

function MechUtil.Funcs:IsChestPickup(pickup)
    if pickup.Variant == PickupVariant.PICKUP_CHEST or pickup.Variant == PickupVariant.PICKUP_BOMBCHEST or pickup.Variant == PickupVariant.PICKUP_SPIKEDCHEST or pickup.Variant == PickupVariant.PICKUP_ETERNALCHEST or pickup.Variant == PickupVariant.PICKUP_MIMICCHEST or pickup.Variant == PickupVariant.PICKUP_OLDCHEST or pickup.Variant == PickupVariant.PICKUP_WOODENCHEST or pickup.Variant == PickupVariant.PICKUP_MEGACHEST or pickup.Variant == PickupVariant.PICKUP_HAUNTEDCHEST or pickup.Variant == PickupVariant.PICKUP_LOCKEDCHEST or pickup.Variant == PickupVariant.PICKUP_MOMSCHEST or pickup.Variant == PickupVariant.PICKUP_REDCHEST then
        return true
    end


    return false
end

function MechUtil.Funcs:IsSmallChestPickup(pickup)
    if pickup.Variant == PickupVariant.PICKUP_CHEST or pickup.Variant == PickupVariant.PICKUP_BOMBCHEST or pickup.Variant == PickupVariant.PICKUP_SPIKEDCHEST or pickup.Variant == PickupVariant.PICKUP_ETERNALCHEST or pickup.Variant == PickupVariant.PICKUP_MIMICCHEST or pickup.Variant == PickupVariant.PICKUP_OLDCHEST or pickup.Variant == PickupVariant.PICKUP_WOODENCHEST or pickup.Variant == PickupVariant.PICKUP_HAUNTEDCHEST or pickup.Variant == PickupVariant.PICKUP_LOCKEDCHEST or pickup.Variant == PickupVariant.PICKUP_REDCHEST then
        return true
    end
end

function MechUtil.Funcs:IsFreeChestPickup(pickup)
    if pickup.Variant == PickupVariant.PICKUP_CHEST or pickup.Variant == PickupVariant.PICKUP_SPIKEDCHEST or pickup.Variant == PickupVariant.PICKUP_MIMICCHEST or pickup.Variant == PickupVariant.PICKUP_WOODENCHEST or pickup.Variant == PickupVariant.PICKUP_HAUNTEDCHEST or pickup.Variant == PickupVariant.PICKUP_MOMSCHEST or pickup.Variant == PickupVariant.PICKUP_REDCHEST then
        return true
    end


    return false
end

function MechUtil.Funcs:IsModule(collectibleType)
    return MechUtil.MechUpgrades[collectibleType]
end

--Indicates the capacity for the given cards
function MechUtil.Funcs:GetModuleCapacity(player, collectibleType)
    --return 0 by default

    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return 0
    end

    local capacity = 0

    if collectibleType == MechUtil.Items.BLANKMODULE then
        if MechUtil.Funcs:GetModuleLevelValue(player, MechUtil.Items.PAPERMODULE) >= 1 then
            return MechUtil.BLANKMODULECAP - 1
        end
        return MechUtil.BLANKMODULECAP
    end

    if (MechUtil.SpecialMechUpgrades[collectibleType] == true) then
        capacity = 1
        if (player:GetCollectibleNum(CollectibleType.COLLECTIBLE_BIRTHRIGHT) >= 1) then
            capacity = capacity + 1
        end
    end

    if (MechUtil.CommonMechUpgrades[collectibleType] == true) then
        capacity = 3
        if (player:GetCollectibleNum(CollectibleType.COLLECTIBLE_BIRTHRIGHT) >= 1) then
            capacity = capacity + 1
        end
    end

    return capacity
end

function MechUtil.Funcs:GetHeldSpecialModules(player)
    local total = 0
    for key, value in pairs(MechUtil.SpecialMechUpgrades) do
        total = total + player:GetCollectibleNum(key, true)
    end
    return total
end

function MechUtil.Funcs:GetSpecialModuleList(player)
    local historyItems = player:GetHistory():GetCollectiblesHistory()
    local modList = {}
    for _, value in pairs(historyItems) do
        if MechUtil.SpecialMechUpgrades[value:GetItemID()] == true then
            table.insert(modList, value)
        end
    end
    table.sort(modList, function(mod1, mod2) return mod1:GetTime() < mod2:GetTime() end)
    return modList
end

function MechUtil.Funcs:GetModuleLevelValue(player, moduleType)
    local playerDataId = MechUtil.Funcs:GetPlayerID(player)
    if MechUtil.errorModEffects[playerDataId] == nil then
        MechUtil.errorModEffects[playerDataId] = {}
    end
    local errorModBonus = 0
    if MechUtil.errorModEffects[playerDataId][moduleType] then
        errorModBonus = MechUtil.errorModEffects[playerDataId][moduleType]
    end
    return player:GetCollectibleNum(moduleType) + errorModBonus
end

function MechUtil.Funcs:GetMaxModuleLevelValueAnyone(moduleType, requiresMech)
    requiresMech = requiresMech or false
    local ret = 0
    local playerList = MechUtil.Funcs:GetPlayerList()
    for i = 0, #playerList do
        local player = playerList[i]
        if((requiresMech and player:GetPlayerType() == MechUtil.Players.MECHA) or not requiresMech) then
            local playerModLevel = MechUtil.Funcs:GetModuleLevelValue(player, moduleType)
            if playerModLevel > ret then
                ret = playerModLevel
            end
        end
    end
    return ret
end

function MechUtil.Funcs:CanModuleMorph(entity)
    local pickup = entity:ToPickup()
    if (pickup and pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE and pickup.SubType ~= CollectibleType.COLLECTIBLE_NULL) then
        local config = Isaac.GetItemConfig():GetCollectible(pickup.SubType)
        local collectibleType = pickup.SubType
        if not config:HasTags(ItemConfig.TAG_QUEST) and not (MechUtil.Items.BLANKMODULE == collectibleType and not pickup:GetData().Mechasaac_OriginalForm) then
            return true
        end
    end
end

--Gets the modules a given collectibleType can morph into, returns -1 if morphs into battery
function MechUtil.Funcs:GetModuleMorphList(collectibleType, paperModLevel)
    paperModLevel = paperModLevel or 0
    local retList = {}
    local config = Isaac.GetItemConfig():GetCollectible(collectibleType)
    local curRoomType = Game():GetRoom():GetType()
    local curRoom = Game():GetRoom()
    local normalModAdded = false
    local potentialBattery = false

    --Module Recycling
    if MechUtil.SpecialMechUpgrades[collectibleType] or MechUtil.CommonMechUpgrades[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.BLANKMODULE
        return retList
    end

    --Battery Rules
    if MechUtil.WhiteList.BATTERY[collectibleType] then
        potentialBattery = true
    else
        if not MechUtil.BlackList.BATTERY[collectibleType] then
            if config.Type == ItemType.ITEM_ACTIVE then
                potentialBattery = true
            end
        end
    end

    if potentialBattery and paperModLevel <= 0 then
        return -1
    elseif potentialBattery then
        --Paper Module Effect
        local seed = math.abs(Game():GetSeeds():GetStartSeed() + collectibleType)
        if seed == 0 then
            seed = 1
        end
        local rng = RNG()
        rng:SetSeed(seed, MechUtil.RECOMMENDED_SHIFT_IDX)
        if paperModLevel >= 2 then
            local keysetCommon = {}
            for k in pairs(MechUtil.CommonMechUpgrades) do
                table.insert(keysetCommon, k)
            end

            local randomCommonMod = keysetCommon[rng:RandomInt(1, #keysetCommon)]
            table.insert(retList, randomCommonMod)
        end

        if paperModLevel >= 2 then
            local keysetRare = {}
            for k in pairs(MechUtil.SpecialMechUpgrades) do
                table.insert(keysetRare, k)
            end

            local randomRareMod = keysetRare[rng:RandomInt(1, #keysetRare)]
            table.insert(retList, randomRareMod)
        end

        if paperModLevel >= 1 then
            table.insert(retList, MechUtil.Items.BLANKMODULE)
        end

        table.insert(retList, "Battery")


        return retList
    end

    --Mirror module rules
    if curRoom:IsMirrorWorld() then
        retList[#retList + 1] = MechUtil.Items.MIRRORMODULE
    end

    --Error module rules
    if curRoomType == RoomType.ROOM_ERROR then
        retList[#retList + 1] = MechUtil.Items.ERRORMODULE
    end

    --Pain module rules
    if curRoomType == RoomType.ROOM_SACRIFICE or curRoomType == RoomType.ROOM_CURSE then
        retList[#retList + 1] = MechUtil.Items.PAINMODULE
    end

    --OLD data rules
    if curRoomType == RoomType.ROOM_ULTRASECRET or Game():GetLevel():GetCurrentRoomDesc().Flags & RoomDescriptor.FLAG_RED_ROOM == RoomDescriptor.FLAG_RED_ROOM then
        retList[#retList + 1] = MechUtil.Items.OLDDATA
    end

    --Arcade module rules
    if curRoomType == RoomType.ROOM_ARCADE then
        retList[#retList + 1] = MechUtil.Items.ARCADEMODULE
    end

    --Titanium module rules
    if curRoomType == RoomType.ROOM_CHALLENGE or curRoomType == RoomType.ROOM_MINIBOSS then
        retList[#retList + 1] = MechUtil.Items.TITANIUMMODULE
    end

    --Paper module rules
    if curRoomType == RoomType.ROOM_LIBRARY then
        retList[#retList + 1] = MechUtil.Items.PAPERMODULE
    end

    --Dice module rules
    if curRoomType == RoomType.ROOM_DICE then
        retList[#retList + 1] = MechUtil.Items.DICEMODULE
    end

    --Locked module rules
    if curRoomType == RoomType.ROOM_CHEST then
        retList[#retList + 1] = MechUtil.Items.LOCKEDMODULE
    end

    --Vampiric module rules
    if curRoomType == RoomType.ROOM_BLACK_MARKET then
        retList[#retList + 1] = MechUtil.Items.VAMPIRICMODULE
    end

    --Overclocked module rules
    if curRoomType == RoomType.ROOM_BOSSRUSH or Game():GetLevel():GetStage() == LevelStage.STAGE4_3 then
        retList[#retList + 1] = MechUtil.Items.OVERCLOCKEDMODULE
    end

    --Decrepit module rules
    if curRoomType == RoomType.ROOM_SECRET or curRoomType == RoomType.ROOM_SUPERSECRET then
        retList[#retList + 1] = MechUtil.Items.DECREPITMODULE
    end

    --Floppy disk rules
    if curRoomType == RoomType.ROOM_ISAACS or curRoomType == RoomType.ROOM_BARREN or Game():GetLevel():GetStage() == LevelStage.STAGE8 then
        retList[#retList + 1] = MechUtil.Items.FLOPPYDISK
    end

    --Implosion module rules
    if curRoomType == RoomType.ROOM_PLANETARIUM then
        retList[#retList + 1] = MechUtil.Items.IMPLOSIONMODULE
    end

    --Angelic module rules
    if curRoomType == RoomType.ROOM_ANGEL then
        retList[#retList + 1] = MechUtil.Items.ANGELICMODULE
    end

    --Demonic module rules
    if curRoomType == RoomType.ROOM_DEVIL then
        retList[#retList + 1] = MechUtil.Items.DEMONICMODULE
    end

    --Durability Module rules
    if MechUtil.WhiteList.DURABILITYMODULE[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.DURABILITYMODULE
        normalModAdded = true
    else
        if not MechUtil.BlackList.DURABILITYMODULE[collectibleType] then
            if config.AddMaxHearts > 0 then
                retList[#retList + 1] = MechUtil.Items.DURABILITYMODULE
                normalModAdded = true
            end
        end
    end

    --Drone Module Rules
    if MechUtil.WhiteList.DRONEMODULE[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.DRONEMODULE
        normalModAdded = true
    else
        if not MechUtil.BlackList.DRONEMODULE[collectibleType] then
            if config.Type == ItemType.ITEM_FAMILIAR then
                retList[#retList + 1] = MechUtil.Items.DRONEMODULE
                normalModAdded = true
            end
        end
    end

    --Missile Module Rules
    if MechUtil.WhiteList.MISSILEMODULE[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.MISSILEMODULE
        normalModAdded = true
    else
        if not MechUtil.BlackList.MISSILEMODULE[collectibleType] then
            --apparently some ppl make bomb items that dont use the AddBombs value
            --allcap for vanilla (blood bombs falls under this category and uses localized thing for string)
            if config.AddBombs > 0 or string.find(string.lower(config.Name), "bombs") then
                retList[#retList + 1] = MechUtil.Items.MISSILEMODULE
                normalModAdded = true
            end
        end
    end

    --Harpoon Module Rules
    if MechUtil.WhiteList.HARPOONMODULE[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.HARPOONMODULE
        normalModAdded = true
    else
        if not MechUtil.BlackList.HARPOONMODULE[collectibleType] then
            if config.AddKeys > 0 or string.find(config.Name, "Key") or string.find(config.Name, "Sharp") then
                retList[#retList + 1] = MechUtil.Items.HARPOONMODULE
                normalModAdded = true
            end
        end
    end

    --Greed Module Rules
    if MechUtil.WhiteList.GREEDMODULE[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.GREEDMODULE
        normalModAdded = true
    else
        if not MechUtil.BlackList.GREEDMODULE[collectibleType] then
            if config.AddCoins > 0 or string.find(config.Name, "Greed") or string.find(config.Name, "Coin") then
                retList[#retList + 1] = MechUtil.Items.GREEDMODULE
                normalModAdded = true
            end
        end
    end

    --Chainsaw Module Rules
    if MechUtil.WhiteList.CHAINSAWMODULE[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.CHAINSAWMODULE
        normalModAdded = true
    else
        if not MechUtil.BlackList.CHAINSAWMODULE[collectibleType] then
            --No idea how to make a general condition for this one folks
        end
    end

    --Laser Module Rules
    if MechUtil.WhiteList.LASERMODULE[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.LASERMODULE
    else
        if not MechUtil.BlackList.LASERMODULE[collectibleType] then
            if normalModAdded == false and config:HasTags(ItemConfig.TAG_OFFENSIVE) then
                retList[#retList + 1] = MechUtil.Items.LASERMODULE
                normalModAdded = true
            end
        end
    end

    --Defense Module Rules
    if MechUtil.WhiteList.DEFENSEMODULE[collectibleType] then
        retList[#retList + 1] = MechUtil.Items.DEFENSEMODULE
    else
        if not MechUtil.BlackList.DEFENSEMODULE[collectibleType] then
            if normalModAdded == false or config.AddSoulHearts > 0 or config.AddBlackHearts > 0 then
                retList[#retList + 1] = MechUtil.Items.DEFENSEMODULE
            end
        end
    end

    --Blank Module Rules
    retList[#retList + 1] = MechUtil.Items.BLANKMODULE

    return retList
end

function MechUtil.Funcs:ChargeBarRender(Meter, IsCharging, pos, Sprite) --Function credit: Ginger
    if not Game():GetHUD():IsVisible() then return end
    if Meter == nil then Meter = 0 end
    local charge_percentage = Meter
    local render_pos = pos
    if IsCharging == true then
        if charge_percentage < 99 then
            Sprite:SetFrame("Charging", math.floor(charge_percentage))
        elseif Sprite:IsFinished("Charged") or Sprite:IsFinished("StartCharged") then
            if not Sprite:IsPlaying("Charged") then
                Sprite:Play("Charged", true)
            end
        elseif not Sprite:IsPlaying("Charged") then
            if not Sprite:IsPlaying("StartCharged") then
                Sprite:Play("Charged", true)
            end
        end
    elseif not Sprite:IsPlaying("Disappear") and not Sprite:IsFinished("Disappear") then
        Sprite:Play("Disappear", true)
    end
    Sprite:Render(render_pos + Vector(20, -30), Vector.Zero, Vector.Zero)
    Sprite:Update()
end

function MechUtil.Funcs:ScreenReflectX(screenPos)
    local width = Isaac.GetScreenWidth()

    local midDiff = screenPos.X - (width / 2)

    local newPos = Vector(screenPos.X - (2 * midDiff), screenPos.Y)
    return newPos
end

--Returns + or - depending on which direction is closer for rotation to
function MechUtil.Funcs:GetAngleDifference(fromAngle, toAngle)
    local naiveDiff = toAngle - fromAngle

    while naiveDiff < 0 do
        naiveDiff = naiveDiff + 360
    end

    while naiveDiff > 360 do
        naiveDiff = naiveDiff - 360
    end
    --account from wrap around
    if math.abs(naiveDiff) > 180 then
        local actualDiff = (360 - math.abs(naiveDiff)) * -1 * MechUtil.Funcs:Sign(naiveDiff)
        if actualDiff > 200 then
        end
        return actualDiff
    else
        return naiveDiff
    end
end

function MechUtil.Funcs:Sign(x)
    if x < 0 then
        return -1
    elseif x > 0 then
        return 1
    else
        return 0
    end
end

function MechUtil.Funcs:LineSegmentCircleIntersetctionCheck(pointA, pointB, circleCenter, circleRadius)
    local xIntersect = (math.abs(pointA.X - circleCenter.X) < circleRadius) or
    (math.abs(pointB.X - circleCenter.X) < circleRadius) or
    ((pointA.X - circleCenter.X) * (pointB.X - circleCenter.X) < 0)
    local yIntersect = (math.abs(pointA.Y - circleCenter.Y) < circleRadius) or
    (math.abs(pointB.Y - circleCenter.Y) < circleRadius) or
    ((pointA.Y - circleCenter.Y) * (pointB.Y - circleCenter.Y) < 0)

    if xIntersect or yIntersect then
        --Algo Ref: https://stackoverflow.com/questions/1073336/circle-line-segment-collision-detection-algorithm
        local d = pointB - pointA
        local f = pointA - circleCenter
        local a = d:Dot(d)
        local b = 2 * f:Dot(d)
        local c = f:Dot(f) - circleRadius * circleRadius
        local discriminant = b * b - 4 * a * c
        if discriminant >= 0 then
            discriminant = math.sqrt(discriminant);
            local t1 = (-b - discriminant) / (2 * a)
            local t2 = (-b + discriminant) / (2 * a)
            if (t1 >= 0 and t1 <= 1) or (t2 >= 0 and t1 <= 1) or (t1 < 0 and t2 > 1) then
                return true
            end
        end
    end
    return false
end

function MechUtil.Funcs:GetGridCoords(gridIndex)
    local coords = {}
    coords.X = gridIndex % Game():GetRoom():GetGridWidth()
    coords.Y = gridIndex // Game():GetRoom():GetGridWidth()
    return coords
end

function MechUtil.Funcs:GetGridIndexFromCoord(x, y)
    return (y * Game():GetRoom():GetGridWidth()) + x
end

--Uses Bresenham's line algorithm cus I ain't doing my own math
function MechUtil.Funcs:GetGridsInPath(startIndex, endIndex)
    local gridsInLine = {}
    local startCoords = MechUtil.Funcs:GetGridCoords(startIndex)
    local endCoords = MechUtil.Funcs:GetGridCoords(endIndex)

    local x0 = startCoords.X
    local x1 = endCoords.X
    local y0 = startCoords.Y
    local y1 = endCoords.Y

    local dx = math.abs(x1 - x0)
    local sx = (x0 < x1 and 1 or -1)
    local dy = -math.abs(y1 - y0)
    local sy = (y0 < y1 and 1 or -1)
    local error = dx + dy


    while true do
        local xInc = false
        local yInc = false
        local nextGrid = Game():GetRoom():GetGridEntity(MechUtil.Funcs:GetGridIndexFromCoord(x0, y0))
        if nextGrid then
            table.insert(gridsInLine, nextGrid)
        end
        if x0 == x1 and y0 == y1 then
            break
        end
        local e2 = 2 * error
        if e2 >= dy then
            if x0 == x1 then
                break
            end
            error = error + dy
            x0 = x0 + sx
            xInc = true
        end
        if e2 <= dx then
            if y0 == y1 then
                break
            end
            error = error + dx
            y0 = y0 + sy
            yInc = true
        end

        --prevent diagonals without thickness
        if xInc and yInc then
            nextGrid = Game():GetRoom():GetGridEntity(MechUtil.Funcs:GetGridIndexFromCoord(x0 - sx, y0))
            if nextGrid then
                table.insert(gridsInLine, nextGrid)
            end

            nextGrid = Game():GetRoom():GetGridEntity(MechUtil.Funcs:GetGridIndexFromCoord(x0, y0 - sy))
            if nextGrid then
                table.insert(gridsInLine, nextGrid)
            end
        end
    end

    return gridsInLine
end

function MechUtil.Funcs:IsSolidGrid(gridEntity)
    if (gridEntity:GetType() == GridEntityType.GRID_ROCK and gridEntity.State ~= 2)
        or (gridEntity:GetType() == GridEntityType.GRID_ROCKB and gridEntity.State ~= 2)
        or (gridEntity:GetType() == GridEntityType.GRID_ROCKT and gridEntity.State ~= 2)
        or (gridEntity:GetType() == GridEntityType.GRID_ROCK_BOMB and gridEntity.State ~= 2)
        or (gridEntity:GetType() == GridEntityType.GRID_ROCK_ALT and gridEntity.State ~= 2)
        or (gridEntity:GetType() == GridEntityType.GRID_LOCK and gridEntity.State ~= 2)
        or gridEntity:GetType() == GridEntityType.GRID_WALL
        or gridEntity:GetType() == GridEntityType.GRID_STATUE
        or (gridEntity:GetType() == GridEntityType.GRID_ROCK_SS and gridEntity.State ~= 2)
        or gridEntity:GetType() == GridEntityType.GRID_PILLAR
        or (gridEntity:GetType() == GridEntityType.GRID_ROCK_SPIKED and gridEntity.State ~= 2)
        or (gridEntity:GetType() == GridEntityType.GRID_ROCK_ALT2 and gridEntity.State ~= 2)
        or (gridEntity:GetType() == GridEntityType.GRID_ROCK_GOLD and gridEntity.State ~= 2) then
        return true
    end
    return false
end

function MechUtil.Funcs:Contains(table, item)
    for key, value in pairs(table) do
        if value == item then
            return true
        end
    end
    return false
end

function MechUtil.Funcs:QueueObjectPickupSoundReplacement(pickup, collider, low)
    if collider.Type == 1 and MechUtil.Funcs:Contains(MechUtil.CardObjects, pickup.SubType) then
        if collider:ToPlayer():CanPickupItem() and not collider:ToPlayer():IsHoldingItem() then
            MechUtil.ReplaceObjectPickupSound = true
        end
    end
end

function MechUtil.Funcs:ReplaceObjectPickupSound()
    if MechUtil.ReplaceObjectPickupSound then
        MechUtil.ReplaceObjectPickupSound = false
        if SFXManager():IsPlaying(SoundEffect.SOUND_BOOK_PAGE_TURN_12) then
            SFXManager():Play(SoundEffect.SOUND_SHELLGAME, 1, 0, false, 1)
            SFXManager():Stop(SoundEffect.SOUND_BOOK_PAGE_TURN_12)
        end
    end
end

function MechUtil.Funcs:IsOffScreen(position)
    local screenPos = Isaac.WorldToScreen(position)
    if screenPos.X < 0 or screenPos.Y < 0 or screenPos.X > Isaac.GetScreenWidth() or screenPos.Y > Isaac.GetScreenHeight() then
        return true
    end
    return false
end

local ROOM_ROW_COUNT = 13
local ROOM_COL_COUNT = 13

local ROOM_WIDTH = 520
local ROOM_HEIGHT = 280

local ROOM_LEFT_OFFSET = 60
local ROOM_DOWN_OFFSET = 141.5

function MechUtil.Funcs:GetTrueCurrentRoomIndex(position)
    local currIndex = Game():GetLevel():GetCurrentRoomIndex()

    local room = Game():GetLevel():GetCurrentRoomDesc().Data
    if not room then
        return currIndex
    end
    local shape = room.Shape
    local index = Game():GetLevel():GetRoomByIdx(currIndex).GridIndex



    if shape == RoomShape.ROOMSHAPE_1x1 or shape == RoomShape.ROOMSHAPE_IH or shape == RoomShape.ROOMSHAPE_IV then
        return currIndex
    end


    local roomBasedPos = Game():GetRoom():GetClampedPosition(position, 10) - Vector(ROOM_LEFT_OFFSET, ROOM_DOWN_OFFSET)

    if shape == RoomShape.ROOMSHAPE_1x2 or shape == RoomShape.ROOMSHAPE_IIV then
        --Vertical offset only
        if roomBasedPos.Y <= ROOM_HEIGHT then
            return index
        elseif roomBasedPos.Y > ROOM_HEIGHT then
            return index + 13
        end
    end

    if shape == RoomShape.ROOMSHAPE_2x1 or shape == RoomShape.ROOMSHAPE_IIH then
        --Horizontal offset only
        if roomBasedPos.X <= ROOM_WIDTH then
            return index
        elseif roomBasedPos.X > ROOM_WIDTH then
            return index + 1
        end
    end





    if roomBasedPos.X <= ROOM_WIDTH and roomBasedPos.Y <= ROOM_HEIGHT then
        return index
    elseif roomBasedPos.X > ROOM_WIDTH and roomBasedPos.Y > ROOM_HEIGHT then
        return index + 14
    elseif roomBasedPos.X > ROOM_WIDTH then
        return index + 1
    elseif roomBasedPos.Y > ROOM_HEIGHT then
        return index + 13
    end
end

function MechUtil.Funcs:GetNextRoomWrapped(currIndex, direction)
    local safeIndex = Game():GetLevel():GetRoomByIdx(currIndex).SafeGridIndex

    if direction == Direction.NO_DIRECTION then
        return currIndex
    end

    local step = 0
    if direction == Direction.RIGHT then
        step = 1
    end

    if direction == Direction.LEFT then
        step = -1
    end

    if direction == Direction.UP then
        step = -13
    end

    if direction == Direction.DOWN then
        step = 13
    end

    if math.abs(step) < 2 then
        local currRow = currIndex // ROOM_COL_COUNT

        for i = 1, ROOM_COL_COUNT, 1 do
            local testIndex = ((currIndex + step * i) % ROOM_COL_COUNT) + (currRow * ROOM_COL_COUNT)
            local desc = Game():GetLevel():GetRoomByIdx(testIndex)
            if desc.Data and desc.SafeGridIndex ~= safeIndex then
                local wrapped = (direction == Direction.RIGHT and testIndex < currIndex) or
                (direction == Direction.LEFT and testIndex > currIndex)
                return testIndex, wrapped
            end
        end
    elseif math.abs(step) > 12 then
        for i = 1, ROOM_ROW_COUNT, 1 do
            local testIndex = (currIndex + step * i) % (ROOM_COL_COUNT * ROOM_COL_COUNT)
            local desc = Game():GetLevel():GetRoomByIdx(testIndex)
            if desc.Data and desc.SafeGridIndex ~= safeIndex then
                local wrapped = (direction == Direction.DOWN and testIndex < currIndex) or
                (direction == Direction.UP and testIndex > currIndex)
                return testIndex, wrapped
            end
        end
    end
    return currIndex
end

--Shamelessly Stolen from StageAPI cause I needed some of the overlay stuff but not everything else
function MechUtil.Funcs.GetScreenBottomRight()
    return Game():GetRoom():GetRenderSurfaceTopLeft() * 2 + Vector(442, 286)
end

function MechUtil.Funcs.RenderSpriteTiled(sprite, position, size, centerCorrect)
    local screenBottomRight = MechUtil.Funcs.GetScreenBottomRight()
    local screenFitX = screenBottomRight.X / size.X
    local screenFitY = screenBottomRight.Y / size.Y
    local timesRendered = 0
    for x = -1, math.ceil(screenFitX) do
        for y = -1, math.ceil(screenFitY) do
            local pos = position + Vector(size.X * x, size.Y * y):Rotated(sprite.Rotation)
            if centerCorrect then
                pos = pos + Vector(
                    size.X * x,
                    size.Y * y
                ):Rotated(sprite.Rotation)
            end

            sprite:Render(pos, Vector.Zero, Vector.Zero)
        end
    end
end

function MechUtil.Funcs:GetRoomTransitionDoorSlots()
    local currentRoomIndex = Game():GetLevel():GetCurrentRoomIndex()
    local previousRoomIndex = Game():GetLevel():GetPreviousRoomIndex()

    local currRoomDesc = Game():GetLevel():GetCurrentRoomDesc()
    local prevRoomDesc = Game():GetLevel():GetLastRoomDesc()

    local diff = currentRoomIndex - previousRoomIndex
    local diffX = math.fmod(diff, ROOM_COL_COUNT)
    local diffYInt = diff / 13
    local diffY
    if diffYInt < 0 then
        diffY = math.ceil(diffYInt)
    else
        diffY = math.floor(diffYInt)
    end

    local ret = {}
    ret.DoorSlotCurrent = DoorSlot.NO_DOOR_SLOT
    ret.DoorSlotPrevious = DoorSlot.NO_DOOR_SLOT

    if diffX == 0 and diffY == 1 then
        --Current room below previous room
        ret.DoorSlotCurrent = MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(currRoomDesc, currentRoomIndex,
            Direction.UP)
        ret.DoorSlotPrevious = MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(prevRoomDesc, previousRoomIndex,
            Direction.DOWN)
    elseif diffX == 0 and diffY == -1 then
        --Current room above previous room
        ret.DoorSlotCurrent = MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(currRoomDesc, currentRoomIndex,
            Direction.DOWN)
        ret.DoorSlotPrevious = MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(prevRoomDesc, previousRoomIndex,
            Direction.UP)
    elseif diffX == 1 and diffY == 0 then
        --Current room right of previous room
        ret.DoorSlotCurrent = MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(currRoomDesc, currentRoomIndex,
            Direction.LEFT)
        ret.DoorSlotPrevious = MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(prevRoomDesc, previousRoomIndex,
            Direction.RIGHT)
    elseif diffX == -1 and diffY == 0 then
        --Current room left of previous room
        ret.DoorSlotCurrent = MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(currRoomDesc, currentRoomIndex,
            Direction.RIGHT)
        ret.DoorSlotPrevious = MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(prevRoomDesc, previousRoomIndex,
            Direction.LEFT)
    end

    return ret
end

function MechUtil.Funcs:GetDoorSlotForSpecificSquareAndDirection(roomDesc, roomIndex, dir)
    local shape = roomDesc.Data.Shape
    local indexDiff = roomIndex - roomDesc.GridIndex
    --indexDiff = 0 - same as top left
    --indexDiff = 1 - one block to the right
    --indexDiff = 13 - one block to the bottom
    --indexDiff = 14 - one block to the right and one to the bottom
    if dir == Direction.DOWN then
        if indexDiff == 0 then
            if shape == RoomShape.ROOMSHAPE_1x1 or shape == RoomShape.ROOMSHAPE_IV or shape == RoomShape.ROOMSHAPE_2x1 or shape == RoomShape.ROOMSHAPE_LBL then
                return DoorSlot.DOWN0
            end
        end
        if indexDiff == 1 then
            if shape == RoomShape.ROOMSHAPE_2x1 or shape == RoomShape.ROOMSHAPE_LBR then
                return DoorSlot.DOWN1
            end
        end
        if indexDiff == ROOM_COL_COUNT then
            if shape == RoomShape.ROOMSHAPE_1x2 or shape == RoomShape.ROOMSHAPE_IIV or shape == RoomShape.ROOMSHAPE_2x2 or shape == RoomShape.ROOMSHAPE_LTL or shape == RoomShape.ROOMSHAPE_LTR or shape == RoomShape.ROOMSHAPE_LBR then
                return DoorSlot.DOWN0
            end
        end
        if indexDiff == ROOM_COL_COUNT + 1 then
            if shape == RoomShape.ROOMSHAPE_2x2 or shape == RoomShape.ROOMSHAPE_LTL or shape == RoomShape.ROOMSHAPE_LTR or shape == RoomShape.ROOMSHAPE_LBL then
                return DoorSlot.DOWN1
            end
        end
    end


    if dir == Direction.UP then
        if indexDiff == 0 then
            if shape == RoomShape.ROOMSHAPE_1x1 or shape == RoomShape.ROOMSHAPE_IV or shape == RoomShape.ROOMSHAPE_1x2 or shape == RoomShape.ROOMSHAPE_IIV or shape == RoomShape.ROOMSHAPE_2x1 or shape == RoomShape.ROOMSHAPE_2x2 or shape == RoomShape.ROOMSHAPE_LTR or shape == RoomShape.ROOMSHAPE_LBL or shape == RoomShape.ROOMSHAPE_LBR then
                return DoorSlot.UP0
            end
        end
        if indexDiff == 1 then
            if shape == RoomShape.ROOMSHAPE_2x1 or shape == RoomShape.ROOMSHAPE_2x2 or shape == RoomShape.ROOMSHAPE_LTL or shape == RoomShape.ROOMSHAPE_LBL or shape == RoomShape.ROOMSHAPE_LBR then
                return DoorSlot.UP1
            end
        end
        if indexDiff == ROOM_COL_COUNT then
            if shape == RoomShape.ROOMSHAPE_LTL then
                return DoorSlot.UP0
            end
        end
        if indexDiff == ROOM_COL_COUNT + 1 then
            if shape == RoomShape.ROOMSHAPE_LTR then
                return DoorSlot.UP1
            end
        end
    end

    if dir == Direction.LEFT then
        if indexDiff == 0 then
            if shape == RoomShape.ROOMSHAPE_1x1 or shape == RoomShape.ROOMSHAPE_IH or shape == RoomShape.ROOMSHAPE_1x2 or shape == RoomShape.ROOMSHAPE_2x1 or shape == RoomShape.ROOMSHAPE_IIH or shape == RoomShape.ROOMSHAPE_2x2 or shape == RoomShape.ROOMSHAPE_LTR or shape == RoomShape.ROOMSHAPE_LBL or shape == RoomShape.ROOMSHAPE_LBR or shape == RoomShape.ROOMSHAPE_IV or shape == RoomShape.ROOMSHAPE_IIV then
                return DoorSlot.LEFT0
            end
        end
        if indexDiff == 1 then
            if shape == RoomShape.ROOMSHAPE_LTL then
                return DoorSlot.LEFT0
            end
        end
        if indexDiff == ROOM_COL_COUNT then
            if shape == RoomShape.ROOMSHAPE_1x2 or shape == RoomShape.ROOMSHAPE_2x2 or shape == RoomShape.ROOMSHAPE_LTL or shape == RoomShape.ROOMSHAPE_LTR or shape == RoomShape.ROOMSHAPE_LBR or shape == RoomShape.ROOMSHAPE_LBR or shape == RoomShape.ROOMSHAPE_IV or shape == RoomShape.ROOMSHAPE_IIV then
                return DoorSlot.LEFT1
            end
        end
        if indexDiff == ROOM_COL_COUNT + 1 then
            if shape == RoomShape.ROOMSHAPE_LBL then
                return DoorSlot.LEFT1
            end
        end
    end

    if dir == Direction.RIGHT then
        if indexDiff == 0 then
            if shape == RoomShape.ROOMSHAPE_1x1 or shape == RoomShape.ROOMSHAPE_IH or shape == RoomShape.ROOMSHAPE_1x2 or shape == RoomShape.ROOMSHAPE_LTR or shape == RoomShape.ROOMSHAPE_LBR or shape == RoomShape.ROOMSHAPE_IV or shape == RoomShape.ROOMSHAPE_IIV then
                return DoorSlot.RIGHT0
            end
        end
        if indexDiff == 1 then
            if shape == RoomShape.ROOMSHAPE_2x1 or shape == RoomShape.ROOMSHAPE_IIH or shape == RoomShape.ROOMSHAPE_2x2 or shape == RoomShape.ROOMSHAPE_LTL or shape == RoomShape.ROOMSHAPE_LBL or shape == RoomShape.ROOMSHAPE_LBR then
                return DoorSlot.RIGHT0
            end
        end
        if indexDiff == ROOM_COL_COUNT then
            if shape == RoomShape.ROOMSHAPE_1x2 or shape == RoomShape.ROOMSHAPE_LBR or shape == RoomShape.ROOMSHAPE_LBR or shape == RoomShape.ROOMSHAPE_IV or shape == RoomShape.ROOMSHAPE_IIV then
                return DoorSlot.RIGHT1
            end
        end
        if indexDiff == ROOM_COL_COUNT + 1 then
            if shape == RoomShape.ROOMSHAPE_2x2 or shape == RoomShape.ROOMSHAPE_LTL or shape == RoomShape.ROOMSHAPE_LTR or shape == RoomShape.ROOMSHAPE_LBL then
                return DoorSlot.RIGHT1
            end
        end
    end


    return DoorSlot.NO_DOOR_SLOT
end

function MechUtil.Funcs:GetEntranceDirFromDoorSlot(doorSlot)
    if doorSlot == DoorSlot.DOWN0 or doorSlot == DoorSlot.DOWN1 then
        return Direction.UP
    end

    if doorSlot == DoorSlot.UP0 or doorSlot == DoorSlot.UP1 then
        return Direction.DOWN
    end

    if doorSlot == DoorSlot.LEFT0 or doorSlot == DoorSlot.LEFT1 then
        return Direction.RIGHT
    end

    if doorSlot == DoorSlot.RIGHT0 or doorSlot == DoorSlot.RIGHT1 then
        return Direction.LEFT
    end


    return Direction.NO_DIRECTION
end

function MechUtil.Funcs:GetAdjustedFireDelay(player)
    local retVal = player.MaxFireDelay
    local weapon = player:GetWeapon(1);
    if weapon then
        --Brimstone mod
        if weapon:GetWeaponType() == WeaponType.WEAPON_BRIMSTONE then
            retVal = retVal // 3
        end
        --Neptunus mod
        if weapon:GetWeaponType() == WeaponType.WEAPON_TEARS and weapon:GetModifiers() & WeaponModifier.NEPTUNUS ~= 0 then
            local chargeVal = weapon:GetCharge()
            retVal = math.floor(retVal * (100 / (100 + chargeVal * 10)))
        end
    end
    return retVal
end

function MechUtil.Funcs:GetPlayerDPS(player)
    --Returns estimated dps ignoring non stat-related damage sources
    local dps = player.Damage * 30 / (MechUtil.Funcs:GetAdjustedFireDelay(player) + 1) *
    player:GetMultiShotParams():GetNumTears()
    --Exception for brimstome cause dont like gimping mech stuff when brimstone is obtained
    if player:HasCollectible(CollectibleType.COLLECTIBLE_BRIMSTONE) then
        dps = dps * 3
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_MONSTROS_LUNG) then
        dps = dps * 2
    end
    return dps
end

function MechUtil.Funcs:GetPlayerContactDamage(player)
    local damage = 0
    if player:HasCollectible(CollectibleType.COLLECTIBLE_VIRUS) then
        damage = damage + 12
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_MOMS_HEELS) then
        damage = damage + 12
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_MIDAS_TOUCH) then
        damage = damage + 3.5 + (.2 + player:GetNumCoins())
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_ISAACS_HEART) then
        damage = damage + (player.Damage * 2)
    end

    --Seems to have collision effect when velocity length is 4 or more
    if player:HasCollectible(CollectibleType.COLLECTIBLE_ARIES) and player.Velocity:LengthSquared() > 16 then
         damage = damage + 25
    end

    if player:HasCollectible(CollectibleType.COLLECTIBLE_LITTLE_HORN) then
        damage = damage + 3.5
    end

    if player:GetEffects():HasCollectibleEffect(CollectibleType.COLLECTIBLE_MY_LITTLE_UNICORN) then
        damage = damage + 20
    end

    if player:GetEffects():HasCollectibleEffect(CollectibleType.COLLECTIBLE_THE_NAIL) then
        damage = damage + 20
    end

    if player:GetEffects():HasCollectibleEffect(CollectibleType.COLLECTIBLE_GAMEKID) then
        damage = damage + 20
    end

    return damage
end

local challengeCouldStart = false
local challengeJustStarted = false
function MechUtil.Funcs:ChallengeStartedThisFrame()
    return challengeJustStarted
end

function MechUtil.Funcs:HasBirthcake(player)
    if not BirthcakeRebaked then
        return false
    end
    if player:GetPlayerType() ~= MechUtil.Players.MECHA and player:GetPlayerType() ~= MechUtil.Players.MINISAAC then
        return false
    end

    return player:HasTrinket(BirthcakeRebaked.Birthcake.ID)
end

function MechUtil.Funcs:AnyMechHasBirthcake(requiresMech)
    if not BirthcakeRebaked then
        return false
    end
    requiresMech = requiresMech or false
    if PlayerManager.AnyPlayerTypeHasTrinket(MechUtil.Players.MECHA, BirthcakeRebaked.Birthcake.ID) then
        return true
    end
    if requiresMech then
        return false
    else
        return PlayerManager.AnyPlayerTypeHasTrinket(MechUtil.Players.MINISAAC, BirthcakeRebaked.Birthcake.ID)
    end
end

function MechUtil.Funcs:CurrentlyInCombat()
    return (not Game():GetRoom():IsClear() or Game():GetRoom():IsAmbushActive())
end

--Taken from https://love2d.org/wiki/HSV_color
function MechUtil.Funcs:HSV(h, s, v)
    if s <= 0 then return v, v, v end
    h = h * 6
    local c = v * s
    local x = (1 - math.abs((h % 2) - 1)) * c
    local m, r, g, b = (v - c), 0, 0, 0
    if h < 1 then
        r, g, b = c, x, 0
    elseif h < 2 then
        r, g, b = x, c, 0
    elseif h < 3 then
        r, g, b = 0, c, x
    elseif h < 4 then
        r, g, b = 0, x, c
    elseif h < 5 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end
    return Color(1, 1, 1, 1, r + m, g + m, b + m)
end

-- Taken from Sheriff
function MechUtil.Funcs:GetTearAnimationNumber(scale)
    local size = 1
    -- size thresholds
    local list = { 0, 0.2, 0.45, 0.7, 0.9, 1, 1.3, 1.55, 1.8, 2, 2.2, 2.5, 2.8 }
    for i = 1, #list do
        if scale > list[i] then
            size = i-1
        end
        size = math.max(1, size)
    end
    return size
end

--Callback Funcs--
function MechUtil.CallBackFuncs:PostRender()
    mouseLastFrame = mouseThisFrame
    mouseThisFrame = Input.IsMouseBtnPressed(Mouse.MOUSE_BUTTON_1)
end

function MechUtil.CallBackFuncs:PostUpdate()
    MechUtil.Funcs:ReplaceObjectPickupSound()

    if challengeJustStarted then
        challengeJustStarted = false
    end

    if challengeCouldStart and Game():GetRoom():IsAmbushActive() then
        challengeCouldStart = false
        challengeJustStarted = true
    end
end

function MechUtil.CallBackFuncs:PrePickupCollision(pickup, collider, low)
    MechUtil.Funcs:QueueObjectPickupSoundReplacement(pickup, collider, low)
end

function MechUtil.CallBackFuncs:PostNewRoom()
    if Game():GetRoom():GetType() == RoomType.ROOM_CHALLENGE then
        challengeCouldStart = true
    else
        challengeCouldStart = false
    end
    challengeJustStarted = false
end

function MechUtil.CallBackFuncs:PostGameStarted(isContinued)
    MechUtil.GibRNG = RNG()
    MechUtil.GibRNG:SetSeed(Game():GetSeeds():GetStartSeed(), MechUtil.RECOMMENDED_SHIFT_IDX)
end

return MechUtil
