package.path = "./src/lib/?.lua;./src/lib/?/init.lua;./dist/?.lua;./dist/?/init.lua;" .. package.path

local LEF = require("lua-engine-form")
local luaJV = require("lua-engine-json-viewer")
local pes6_api = require("pes6-match-data-api")

LEF.FormFactory:clear()

local jsonViewerFM = luaJV.JsonViewerCreator:init()
luaJV.AboutCreator:init()

pes6_api:updateData()

jsonViewerFM.actions:loadJson(pes6_api:exportJson(false, false), "GameData")

LEF.FormFactory:start()