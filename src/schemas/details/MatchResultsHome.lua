---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local MatchStats = require("MatchStats")

---@class MatchResultsHome : Data
---@field matchStats MatchStats Detailed match statistics and heatmaps for the home team (`baseAddress = "010D0D50"`).
---Static entry point representing the home team's "Match Results" ("Resultados del partido - Local") statistics menu in PES 6.
MatchResultsHome = {}
MatchResultsHome.__index = MatchResultsHome

setmetatable(MatchResultsHome, { __index = Data })

MatchResultsHome.matchStats = MatchStats:new({ baseAddress = "010D0D50", side = "home" })

---@see Data.setData
function MatchResultsHome:setData()
    if self.matchStats then
        self.matchStats:setData()
    end
end

---@see Root.getSimpleName
function MatchResultsHome:getSimpleName()
    return "MatchResultsHome"
end

return MatchResultsHome