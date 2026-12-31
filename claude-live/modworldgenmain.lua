-- Runs before any other mod's files are read (see priority in modinfo.lua).
-- If an update was received earlier, the other mods get their newer files from it.
local G = GLOBAL
if G.rawget(G, "ModManager") ~= nil and not G.ModManager.worldgen and not G.IsInFrontEnd() then
    G.require("live/patch").Boot()
end
