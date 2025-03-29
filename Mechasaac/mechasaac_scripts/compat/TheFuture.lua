local FutureCompat = {}
local MechUtil = require("mechasaac_scripts.common")
local mod = Mechasaac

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
        "looking for a stress test?",
        "come on in and give it a whirl"
    }

    TheFuture.ModdedCharacterDialogue["Minisaac"] = {
        "hey lil guy",
        "you look a little smaller than what i usually get",
        "don't sweat it though",
        "size isn't everything"
    }

    TheFuture.ModdedCharacterDialogue["Minisaac-Plain"] = {
        "hey lil guy",
        "you look a little smaller than what i usually get",
        "don't sweat it though",
        "size isn't everything"
    }
end


return FutureCompat