package.loaded["lua-engine-form"] = nil
package.loaded["lua-engine-json-viewer"] = nil
package.loaded["pes6_match_data_api"] = nil

table.insert(package.searchers, 1, function(moduleName)
    local shortName = moduleName:match("([^%.\\/]+)$") or moduleName
    local file = findTableFile(moduleName)
        or findTableFile(moduleName .. ".lua")
        or findTableFile(shortName)
        or findTableFile(shortName .. ".lua")

    if file then
        local stream = file.Stream
        stream.Position = 0
        ---@diagnostic disable-next-line: undefined-global
        local code = readStringLocal(stream.Memory, stream.Size)
        assert(code and #code > 0, "[TableFile Loader] Empty file: " .. shortName)
        return assert(load(code, "@" .. shortName .. ".lua"))
    end
    return "\n\tno TableFile '" .. moduleName .. ".lua'"
end)

local LEF = require("lua-engine-form")
local luaJV = require("lua-engine-json-viewer")
local pes6_api = require("pes6_match_data_api")

LEF.FormFactory:clear()

local jsonViewerFM = luaJV.JsonViewerCreator:init()
local aboutFM = luaJV.AboutCreator:init()

pes6_api:updateData()

jsonViewerFM.actions:loadJson(pes6_api:exportJson(false, true), "GameData")

LEF.FormFactory:start()

