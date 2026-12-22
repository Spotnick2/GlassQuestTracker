-- The manifest, a quiet login, and the library's media.
dofile("tests/wow_stubs.lua")
dofile("tests/harness.lua")

-- The kit's: interface 16001, the packager's version token, every listed
-- .lua file exists, every line listed once (the library's XML line too).
Kit.checkToc("GlassQuestTracker.toc")

local toc = io.open("GlassQuestTracker.toc"):read("*a")
check(toc:find("## SavedVariables: GlassQuestTrackerDB", 1, true), "saved variables declared")
check(toc:find("## X-License: MIT", 1, true), "MIT, like its siblings")
check(io.open("LICENSE"):read("*a"):find("MIT License", 1, true), "LICENSE is MIT")
eq(tocLines()[1], LIBGLASS_XML, "LibGlass-1.0 loads first")
eq(tocFiles()[1], "Compat.lua", "Compat is the first addon file")
eq(tocFiles()[#tocFiles()], "GlassQuestTracker.lua", "bootstrap loads last")
-- The packager replaces its tokens in EVERY file: never write one whole in Lua.
for _, f in ipairs(tocFiles()) do
    local src = io.open(f, "rb"):read("*a")
    local token = src:match("@project%-[%w-]+@") or src:match("@file%-[%w-]+@")
    check(not token, f .. " holds no packager token (found " .. tostring(token) .. ")")
end
local GQT = loadAddon()

-- Every texture the library names ships with it. No Media of our own.
local root = libGlassRoot()
for size, S in pairs(GQT.Glass.SIZES) do
    for _, key in ipairs({ "mask", "rim", "dark", "shadow" }) do
        local f = root .. "/Media/" .. S[key] .. ".tga"
        check(io.open(f, "rb") ~= nil, size .. " texture exists: " .. f)
    end
end
eq(GQT.Glass.MEDIA, "Interface\\AddOns\\GlassQuestTracker\\Libs\\LibGlass-1.0\\Media\\",
   "Glass.MEDIA is the embedded copy's")
check(GQT.Glass ~= LibStub("LibGlass-1.0"), "Glass is our own instance, not the library")
eq(GQT.Glass.STYLE.thinRim, true, "the clean preset (thin rims)")

-- No addon announces the build it was checked on: the whole login (every
-- event the bootstrap handles, from a cleared chat) prints nothing on another
-- build, in a development copy (the deploy's version, and the packager's token
-- left unreplaced) as in a release.
WoW.build = "79999"
for _, version in ipairs({ "dev", "@project" .. "-version@", "v0.1.0" }) do
    WoW.version = version
    local copy = loadAddon()
    eq(copy.IsDev(), version ~= "v0.1.0", version .. ": a development copy or not")
    eq(table.concat(WoW.chat, "\n"), "", version .. ": the login prints nothing")
end
WoW.build, WoW.version = "70374", "v0.1.0"

done("test_toc")
