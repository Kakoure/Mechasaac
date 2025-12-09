local MechUtil = require("mechasaac_scripts.common")
local Challenge = {}

local CHALLENGE_SIZE_MULT = .75

local CHALLENGE_PROJ_SIZE_MULT = .5

--Callback Funcs--
function Challenge:PostNPCInit(npc)
    if Isaac.GetChallenge() == MechUtil.Challenges.SMALLWORLD then
        npc.Scale = npc.Scale * CHALLENGE_SIZE_MULT
    end
end

function Challenge:PostProjectileInit(projectile)
    if Isaac.GetChallenge() == MechUtil.Challenges.SMALLWORLD then
       projectile.Scale = projectile.Scale * CHALLENGE_PROJ_SIZE_MULT
    end
end

--Challenge Funcs--

return Challenge
