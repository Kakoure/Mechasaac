-- Using thing from https://wofsauge.github.io/IsaacDocs/rep/tutorials/Using-Additional-Lua-Files.html
--[[ main.lua ]]--

local MOD_NAME = "mechasaac_scripts" -- Cannot have spaces, since it represents a path.

-- Players can boot the game with an launch option called "--luadebug", which will enable additional
-- functionality that is considered to be unsafe. For more information about this flag, see the
-- wiki: https://bindingofisaacrebirth.fandom.com/wiki/Launch_Options
--
-- When this flag is enabled, the global environment will be slightly different. The differences are
-- documented here: https://wofsauge.github.io/IsaacDocs/rep/Globals.html
--
-- This function uses the `package` global variable as a proxy to determine if the "--luadebug" flag
-- is enabled or not.
local function isLuaDebugEnabled()
  return package ~= nil
end

-- The require hack uses a global variable to store the paths that are cached for this particular
-- mod. This cannot be a local variable because the state of any local variables is lost when the
-- "luamod" command is executed. Rename the variable to correspond with the name of your mod.
local function initGlobalVariable()
  if __MECHASAAC_REQUIRED_PATHS == nil then
    __MECHASAAC_REQUIRED_PATHS = {} -- This must be a global variable
  end
end

-- Reference the global variable to reset the caching status for every path used in the mod.
local function unloadEverything()
  for k, v in pairs(__MECHASAAC_REQUIRED_PATHS) do
    package.loaded[k] = nil
  end
end

-- Back up the vanilla require function so that we can restore it later.
local vanillaRequire = require

-- Define a custom require function that will keep track of which paths are required.
local function patchedRequire(file)
  if file ~= "json" then --I have issues with luamod breaking when using standard requirements so Imma ignore those
    __MECHASAAC_REQUIRED_PATHS[file] = true
  end
  return vanillaRequire(file)
end

local function init()
  if isLuaDebugEnabled() then
    initGlobalVariable()
    unloadEverything()
    require = patchedRequire
  end

  -- We put all mod-related code in a separate file in order to keep the hack code separated.
  local modInit = require(MOD_NAME .. ".init")
  modInit:init()

  if isLuaDebugEnabled() then
    -- Restore the vanilla functionality.
    require = vanillaRequire
  end
end

init()