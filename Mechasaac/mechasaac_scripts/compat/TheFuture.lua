local FutureCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = MechasaacMod

function FutureCompat:init()
    if not TheFuture then
        return
    end

    TheFuture.ModdedCharacterDialogue["Mechasaac"] = {
        "hey lil guy",
        "...",
        "maybe you'll be bigger in the future"
    }

    TheFuture.ModdedCharacterDialogue["Minisaac"] = {
        "hey lil guy",
        "...",
        "maybe you'll be bigger in the future"
    }
end



return FutureCompat