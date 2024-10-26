local FutureCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = MechasaacMod

function FutureCompat:init()
    if not TheFuture then
        return
    end

    FutureCompat:AddStevenDialogue()
end


function FutureCompat:AddStevenDialogue()
    TheFuture.ModdedCharacterDialogue["Mechasaac"] = {
        "hey lil guy",
        "nice suit you got there",
        "you should try taking that to the future"
    }

    TheFuture.ModdedCharacterDialogue["Minisaac"] = {
        "hey lil guy",
        "split off from a giant cell?",
        "why don't you come on in?"
    }
end


return FutureCompat